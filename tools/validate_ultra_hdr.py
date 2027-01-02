"""Validate a JCam JPEG/R file independently of the Android/JVM writer. Requires Pillow."""
from argparse import ArgumentParser
from io import BytesIO
import json
import math
from pathlib import Path
import re
import struct
import xml.etree.ElementTree as ET

from PIL import Image, ImageCms

XMP = b'http://ns.adobe.com/xap/1.0/\0'
ISO = b'urn:iso:std:iso:ts:21496:-1\0'
ICC = b'ICC_PROFILE\0'
NS = dict(r='http://www.w3.org/1999/02/22-rdf-syntax-ns#',
          c='http://ns.google.com/photos/1.0/container/',
          i='http://ns.google.com/photos/1.0/container/item/',
          g='http://ns.adobe.com/hdr-gain-map/1.0/')


def require(ok, message):
    if not ok:
        raise ValueError(message)


def jpeg(data, start):
    require(data[start:start+2] == b'\xff\xd8', 'missing SOI')
    pos = start + 2
    segments = []
    while True:
        require(data[pos:pos+1] == b'\xff', 'missing marker')
        while data[pos] == 255:
            pos += 1
        code = data[pos]
        require(code and not 0xd0 <= code <= 0xd9, 'unexpected marker')
        size, = struct.unpack_from('>H', data, pos+1)
        end = pos + 1 + size
        require(size >= 2 and end <= len(data), 'segment length')
        segments.append((code, pos+3, data[pos+3:end]))
        pos = end
        if code == 0xda:
            # JCam emits baseline sequential scans. Skip stuffed FF and restart markers.
            stop = re.compile(b'\xff+([^\x00\xff\xd0-\xd7])').search(data, pos)
            require(stop and stop[1] == b'\xd9', 'missing EOI or extra scan')
            return segments, stop.end()


def segment(parts, code, prefix=b''):
    found = [(at+len(prefix), p[len(prefix):]) for c, at, p in parts
             if c == code and p.startswith(prefix)]
    require(len(found) == 1, f'expected one {code:02x} {prefix!r}')
    return found[0]


def describe(parts):
    root = ET.fromstring(segment(parts, 0xe1, XMP)[1])
    descriptions = root.findall('r:RDF/r:Description', NS)
    require(len(descriptions) == 1, 'XMP Description')
    d = descriptions[0]
    require(d.get('{' + NS['g'] + '}Version') == '1.0', 'hdrgm version')
    return d


def validate(path):
    data = Path(path).read_bytes()
    primary, split = jpeg(data, 0)
    secondary, end = jpeg(data, split)
    require(end == len(data), 'trailing data')
    length = end - split
    tiff, mp = segment(primary, 0xe2, b'MPF\0')
    require(mp[:2] in (b'MM', b'II'), 'MPF byte order')
    order = '>' if mp[:2] == b'MM' else '<'
    def read(fmt, at):
        return struct.unpack_from(order+fmt, mp, at)
    require(read('HIH', 2) == (42, 8, 3), 'MP index header')
    require(read('HHI4s', 10) == (0xb000, 7, 4, b'0100'), 'MP version')
    require(read('HHII', 22) == (0xb001, 4, 1, 2), 'MP image count')
    require(read('HHIII', 34) == (0xb002, 7, 32, 50, 0) and len(mp) == 82, 'MP table')
    require(read('IIII', 50) == (0x030000, split, 0, 0), 'MP primary')
    require(read('IIII', 66) == (0, length, split-tiff, 0), 'MP gain offset/size')

    directory = describe(primary).find('c:Directory/r:Seq', NS)
    require(directory is not None and len(directory) == 2, 'XMP directory')
    for li, role in zip(directory, ['Primary', 'GainMap']):
        item = li.find('c:Item', NS)
        require(li.tag == '{'+NS['r']+'}li' and li.get('{'+NS['r']+'}parseType') == 'Resource'
                and len(li) == 1 and item is not None, 'XMP item')
        attr = '{'+NS['i']+'}'
        require(item.get(attr+'Semantic') == role and item.get(attr+'Mime') == 'image/jpeg'
                and item.get(attr+'Padding', '0') == '0', 'directory item type')
        require(item.get(attr+'Length') == (str(length) if role == 'GainMap' else None), 'XMP length')

    require(segment(primary, 0xe2, ISO)[1] == bytes(4), 'ISO primary version')
    block = segment(secondary, 0xe2, ISO)[1]
    require(len(block) == 61 and block[:5] == b'\0\0\0\0\x40', 'ISO version/flags')
    desc = describe(secondary)
    hdr = '{'+NS['g']+'}'
    require(desc.get(hdr+'BaseRenditionIsHDR') == 'False', 'HDR direction')
    fields = ('HDRCapacityMin', 'HDRCapacityMax', 'GainMapMin', 'GainMapMax', 'Gamma', 'OffsetSDR', 'OffsetHDR')
    ev = {}
    for i, key in enumerate(fields):
        num, den = struct.unpack_from('>iI' if i in (2, 3, 5, 6) else '>II', block, 5+8*i)
        require(den > 0 and num/den == float(desc.attrib[hdr+key]), f'ISO/XMP {key}')
        ev[key] = num/den
    # Headroom is in stops. A fraction of a stop still gives a ratio above unity.
    require(-6 <= ev['GainMapMin'] <= 0 and 0 < ev['GainMapMax'] <= 9
            and ev['HDRCapacityMin'] == 0 and ev['HDRCapacityMax'] == ev['GainMapMax']
            and ev['Gamma'] == 1 and ev['OffsetSDR'] == ev['OffsetHDR'] == 1/64, 'gain range')

    segment(primary, 0xe1, b'Exif\0\0')
    profile = segment(primary, 0xe2, ICC)[1]
    require(len(profile) == 590 and profile[:2] == b'\1\1' and profile[2:6] == struct.pack('>I', 588)
            and profile[38:42] == b'acsp' and 'srgb' in ImageCms.getProfileName(
                ImageCms.ImageCmsProfile(BytesIO(profile[2:]))).lower(), 'sRGB ICC')
    for parts, sampling in ((primary, [0x22, 0x11, 0x11]), (secondary, [0x11])):
        frame = segment(parts, 0xc0)[1]
        require(frame[0] == 8 and frame[5] == len(sampling) and list(frame[7::3]) == sampling,
                'baseline depth/chroma sampling')
    with Image.open(BytesIO(data[:split])) as base, Image.open(BytesIO(data[split:])) as gain:
        w, h = base.size
        require(gain.mode == 'L' and gain.size == ((w+3)//4, (h+3)//4), 'gain map geometry')
        require(base.quantization[0][:8] == [2, 1, 1, 2, 2, 4, 5, 6], 'primary q95')
        exif = base.getexif()
        require(34853 not in exif and exif[274] in (1, 3, 6, 8), 'GPS or orientation')
        sub = exif.get_ifd(34665)
        iso, exposure = int(sub[34855]), float(sub[33434])
        require(iso > 0 and math.isfinite(exposure) and exposure > 0, 'ISO/exposure')
        base.load()
        gain.load()
        return dict(primary=split, secondary=length, bytes=end, width=w, height=h, iso=iso,
                    seconds=exposure, orientation=exif[274], **ev)


if __name__ == '__main__':
    parser = ArgumentParser(description=__doc__)
    parser.add_argument('files', type=Path, nargs='+')
    for filename in parser.parse_args().files:
        print(filename, json.dumps(validate(filename)))
