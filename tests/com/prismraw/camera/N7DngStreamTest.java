package com.prismraw.camera;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;

public final class N7DngStreamTest {
    public static void main(String[] args) throws Exception {
        Path job = Files.createTempDirectory("n7-stream-test");
        Path request = job.resolve("n7-stream");
        try {
            String first = N7DngStream.begin(job.toFile());
            assert first.matches("[0-9a-f]{32}");
            assert !Files.exists(job.resolve("n7-request.tmp"));
            assert N7DngStream.begin(job.toFile()) == null;
            assert first.equals(new String(Files.readAllBytes(request), StandardCharsets.US_ASCII));
            Files.delete(request);
            for (String name : new String[]{"n7-rows", "n7-rows.json", "n7-stream.json", "n7-dng.json", "result.dng"}) {
                Path stale = Files.createFile(job.resolve(name));
                assert N7DngStream.begin(job.toFile()) == null && !Files.exists(request);
                Files.delete(stale);
            }
            String second = N7DngStream.begin(job.toFile());
            assert second != null && !second.equals(first);
        } finally {
            Files.deleteIfExists(request);
            Files.delete(job);
        }
        System.out.println("N7DngStreamTest passed");
    }
}
