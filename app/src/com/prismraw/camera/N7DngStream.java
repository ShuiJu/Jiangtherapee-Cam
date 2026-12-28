package com.prismraw.camera;

import java.io.File;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.util.UUID;

/** One launcher per private job directory. Keep the token until the raster is committed. */
final class N7DngStream {
    private N7DngStream() {}

    static String begin(File job) throws IOException {
        Path root = job.toPath();
        for (String name : new String[]{"n7-stream", "n7-stream.json", "n7-rows", "n7-rows.json",
                                        "n7-dng.json", "result.dng"}) {
            if (Files.exists(root.resolve(name))) return null;
        }
        String token = UUID.randomUUID().toString().replace("-", "");
        Path tmp = root.resolve("n7-request.tmp");
        try {
            Files.write(tmp, token.getBytes(StandardCharsets.US_ASCII));
            Files.move(tmp, root.resolve("n7-stream"), StandardCopyOption.ATOMIC_MOVE);
            return token;
        } finally {
            Files.deleteIfExists(tmp);
        }
    }
}
