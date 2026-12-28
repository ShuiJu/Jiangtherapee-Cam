package com.prismraw.camera;

import java.io.*;
import java.nio.charset.StandardCharsets;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicLong;
import static com.prismraw.camera.BoundedWait.*;
import static com.prismraw.camera.BoundedWaitTest.timeout;

public final class WorkerChannelTest {
    private static void command(WorkerChannel channel, String line) throws IOException {
        channel.writer.write(line);
        channel.writer.newLine();
        channel.writer.flush();
    }

    private static void pipes() throws Exception {
        String java = new File(System.getProperty("java.home"), "bin/java").getPath();
        Process child = new ProcessBuilder(java, "-cp", System.getProperty("java.class.path"),
                WorkerChannelTest.class.getName(), "child").start();
        try (WorkerChannel channel = new WorkerChannel(child)) {
            assert "source".equals(channel.next(() -> false));
            channel.idle();
            command(channel, "render-\u591c");
            assert "render-\u591c".equals(channel.next(() -> false));
            assert channel.next(() -> false) == null;
            assert exit(child, new Deadline(Stage.EXIT)) == 0;
        } finally { stop(child); }
        assert !child.isAlive();
    }

    private static void backpressure() throws Exception {
        CountDownLatch writing = new CountDownLatch(1), release = new CountDownLatch(1);
        BoundedWaitTest.Child child = new BoundedWaitTest.Child() {
            @Override public OutputStream getOutputStream() {
                return new OutputStream() {
                    public void write(int value) throws IOException {
                        writing.countDown();
                        try { release.await(); }
                        catch (InterruptedException error) { throw new IOException(error); }
                    }
                };
            }
        };
        AtomicLong clock = new AtomicLong();
        WorkerChannel channel = new WorkerChannel(child, clock::get);
        try {
            clock.set(Stage.JTL_START.idle);
            timeout(Stage.JTL_START, () -> channel.next(() -> false));
            channel.idle();
            clock.addAndGet(Stage.JTL_COMMAND.limit);
            channel.advanced(); // no outstanding work
            assert channel.next(() -> true) == null;
            command(channel, "one");
            assert writing.await(2, TimeUnit.SECONDS);
            command(channel, "two");
            clock.addAndGet(Stage.JTL_COMMAND.idle - 1);
            channel.advanced();
            clock.addAndGet(1);
            channel.advanced();
            clock.addAndGet(Stage.JTL_COMMAND.idle);
            try { command(channel, "three"); throw new AssertionError("queue overflow"); }
            catch (IOException expected) { assert expected.getMessage().contains("rejected"); }
            timeout(Stage.JTL_COMMAND, () -> channel.next(() -> false));
        } finally {
            channel.close();
            release.countDown();
        }
        assert channel.next(() -> false) == null;
        try { command(channel, "closed"); throw new AssertionError("send after close"); }
        catch (IOException expected) {}
    }

    public static void main(String[] args) throws Exception {
        if (args.length != 0) {
            // Fill a real stderr pipe before producing any stdout. End with an unterminated line.
            System.err.write(new byte[256 * 1024]);
            System.err.flush();
            System.out.print("source\r\n");
            System.out.flush();
            String line = new BufferedReader(new InputStreamReader(System.in, StandardCharsets.UTF_8)).readLine();
            System.out.write(line.getBytes(StandardCharsets.UTF_8));
            System.out.flush();
            return;
        }
        pipes();
        backpressure();
        System.out.println("WorkerChannelTest passed");
    }
}
