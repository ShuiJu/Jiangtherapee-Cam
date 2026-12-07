"""Export a merged normalized Bayer HDR using the JSR full-preview CFA DNG container."""
import json
import math
from pathlib import Path
import sys
from types import SimpleNamespace

import tifffile

from dng import prepare_export, export
from classic_dng_profile import _dng_tag_numbers


def main(job):
    spec = json.loads((job / 'job.json').read_text('utf8'))
    shape = (spec['height'], spec['width'])
    peak = float(spec['linearWhite'])
    if not math.isfinite(peak) or peak <= 0:
        raise ValueError('Invalid linear HDR white scale')
    source = job / 'reference.dng'
    with tifffile.TiffFile(source) as f:
        tag = f.pages[0].tags.get(50730)
        source_baseline = _dng_tag_numbers(tag)[0] if tag is not None else 0.
    spec['baselineExposure'] = float(source_baseline + math.log2(peak))
    ref = SimpleNamespace(peak=1. / .999, white=[16383] * 4, black=[0] * 4,
                          cfa=tuple(spec['cfa']), orientation=spec['orientation'],
                          preview_gain=peak, raw_code_white=spec.get('rawCodeWhite'))
    lut, gain = prepare_export(job, source, shape, ref)
    export(job, shape, ref, spec, lut, gain)


if __name__ == '__main__':
    main(Path(sys.argv[1]))
