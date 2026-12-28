package com.prismraw.camera;

import java.io.*;
import java.nio.charset.StandardCharsets;
import java.util.concurrent.ArrayBlockingQueue;
import java.util.concurrent.TimeUnit;
import java.util.function.BooleanSupplier;
import java.util.function.LongSupplier;

/** Bounded line protocol for the persistent JTL child. Only pipe threads perform stream I/O. */
final class WorkerChannel implements AutoCloseable {
    private static final int MAX_CHARS = 2 * 1024 * 1024;
    private static final Object EOF = new Object();
    private final ArrayBlockingQueue<Object> events = new ArrayBlockingQueue<>(16);
    private final ArrayBlockingQueue<String> commands = new ArrayBlockingQueue<>(1);
    private final Thread receive, send;
    private final LongSupplier clock;
    private volatile BoundedWait.Deadline deadline;
    private volatile boolean closed;
    private volatile IOException writeFailure;

    WorkerChannel(Process child) { this(child, System::nanoTime); }

    WorkerChannel(Process child, LongSupplier clock) {
        this.clock = clock;
        deadline = new BoundedWait.Deadline(BoundedWait.Stage.JTL_START, clock);
        receive = BoundedWait.daemon("JCam-JTL-events", () -> read(child.getInputStream()));
        send = BoundedWait.daemon("JCam-JTL-commands", () -> write(child.getOutputStream()));
        BoundedWait.drain(child.getErrorStream());
        receive.start();
        send.start();
    }

    // JtlWorker.advance flushes one JSON command while holding its monitor.
    final BufferedWriter writer = new BufferedWriter(new Writer() {
        private final StringBuilder pending = new StringBuilder();
        @Override public void write(char[] chars, int offset, int count) throws IOException {
            if (closed || writeFailure != null) throw new IOException("JTL command channel closed");
            if (count > MAX_CHARS - pending.length()) {
                pending.setLength(0);
                writeFailure = new IOException("JTL command too large");
                throw writeFailure;
            }
            pending.append(chars, offset, count);
        }
        @Override public void flush() throws IOException {
            if (pending.length() == 0) return;
            String command = pending.toString();
            pending.setLength(0);
            if (closed || writeFailure != null || !commands.offer(command))
                throw new IOException("JTL command rejected", writeFailure);
            deadline = new BoundedWait.Deadline(BoundedWait.Stage.JTL_COMMAND, clock);
        }
        @Override public void close() { pending.setLength(0); }
    });

    private void write(OutputStream stream) {
        try (Writer out = new OutputStreamWriter(stream, StandardCharsets.UTF_8)) {
            while (!closed) {
                out.write(commands.take());
                out.flush();
            }
        } catch (IOException failure) { writeFailure = failure; }
        catch (InterruptedException stopped) { Thread.currentThread().interrupt(); }
    }

    private void read(InputStream stream) {
        Object last = EOF;
        try (Reader in = new BufferedReader(new InputStreamReader(stream, StandardCharsets.UTF_8))) {
            StringBuilder line = new StringBuilder();
            for (int c; !closed && (c = in.read()) != -1;) {
                if (c == '\n') {
                    events.put(line.toString());
                    line.setLength(0);
                } else if (c != '\r') {
                    if (line.length() >= MAX_CHARS) throw new IOException("JTL event too large");
                    line.append((char) c);
                }
            }
            if (!closed && line.length() != 0) events.put(line.toString());
        } catch (IOException failure) { last = failure; }
        catch (InterruptedException stopped) { Thread.currentThread().interrupt(); }
        try { if (!closed) events.put(last); }
        catch (InterruptedException stopped) { Thread.currentThread().interrupt(); }
    }

    private static final Object WAKE = new Object();
    interface Dispatch { void run() throws IOException; }

    void wake() { events.offer(WAKE); }

    String next(BooleanSupplier cancelled) throws IOException, InterruptedException {
        return next(cancelled, () -> {});
    }

    String next(BooleanSupplier cancelled, Dispatch dispatch) throws IOException, InterruptedException {
        while (!closed && !cancelled.getAsBoolean()) {
            if (writeFailure != null) throw writeFailure;
            dispatch.run();
            BoundedWait.Deadline active = deadline;
            long wait = TimeUnit.MILLISECONDS.toNanos(200);
            if (active != null) wait = Math.min(wait, active.remaining());
            Object item;
            try { item = events.poll(wait, TimeUnit.NANOSECONDS); }
            catch (InterruptedException interrupted) {
                Thread.currentThread().interrupt();
                throw interrupted;
            }
            if (closed || cancelled.getAsBoolean()) return null;
            if (active != null && deadline == active) active.remaining();
            if (item == WAKE) continue;
            if (item == EOF) return null;
            if (item instanceof IOException) throw (IOException) item;
            if (item != null) return (String) item;
        }
        return null;
    }

    void advanced() throws IOException {
        BoundedWait.Deadline active = deadline;
        if (active != null) active.advanced();
    }

    void idle() { deadline = null; } // Idle editors have no outstanding work.

    @Override public void close() {
        closed = true;
        commands.clear();
        events.clear();
        receive.interrupt();
        send.interrupt();
    }
}
