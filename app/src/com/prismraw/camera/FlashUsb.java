package com.prismraw.camera;

import android.app.PendingIntent;
import android.content.*;
import android.hardware.usb.*;
import android.os.Handler;
import android.os.HandlerThread;
import android.os.Process;
import android.os.SystemClock;
import android.util.Log;
import java.lang.ref.WeakReference;
import java.nio.ByteBuffer;
import java.util.Arrays;
import java.util.concurrent.locks.LockSupport;
import java.util.function.BooleanSupplier;
import java.util.function.Consumer;

public final class FlashUsb {
    private static final String GRANT = "com.jcam.camera.beta.USB_PERMISSION";
    private int ticket;
    private String waiting;
    private static WeakReference<FlashUsb> owner = new WeakReference<>(null);

    public static final class PermissionReceiver extends BroadcastReceiver {
        @Override public void onReceive(Context context, Intent intent) {
            FlashUsb current = owner.get();
            if (current == null || !GRANT.equals(intent.getAction())) return;
            if (current.waiting==null || intent.getIntExtra("ticket",-1)!=current.ticket) return;
            String expected=current.waiting;
            current.waiting=null;
            UsbDevice d = intent.getParcelableExtra(UsbManager.EXTRA_DEVICE);
            if (d == null || !expected.equals(d.getDeviceName()) || !intent.getBooleanExtra(UsbManager.EXTRA_PERMISSION_GRANTED, false)) {
                current.status.accept("USB 授权被拒绝");
            } else {
                current.available.run();
            }
        }
    }

    static final class Transfer {
        String status, detail;
        long submit, complete;
        int bytes;
        Transfer(String status, String detail) { this.status = status; this.detail = detail; }
    }

    private static final class Link {
        final UsbDevice device;
        final UsbDeviceConnection connection;
        final UsbInterface intf;
        final UsbEndpoint out;
        Link(UsbDevice d, UsbDeviceConnection c, UsbInterface i, UsbEndpoint e) {
            device = d; connection = c; intf = i; out = e;
        }
        void close() {
            try { connection.releaseInterface(intf); }
            catch (RuntimeException e) { Log.w("JCamFlash", "USB release", e); }
            finally { connection.close(); }
        }
    }

    private final Context context;
    private final UsbManager manager;
    private final Handler worker;
    private final Consumer<String> status;
    private final Runnable available;
    private volatile Link link;
    private final BroadcastReceiver detach = new BroadcastReceiver() {
        @Override public void onReceive(Context c, Intent i) {
            UsbDevice d = i.getParcelableExtra(UsbManager.EXTRA_DEVICE);
            if (UsbManager.ACTION_USB_DEVICE_ATTACHED.equals(i.getAction())) {
                if (d!=null && hid(d)!=null && !ready()) available.run();
                return;
            }
            if (d!=null && d.getDeviceName().equals(waiting)) {
                waiting=null;
                status.accept("等待连接 X3-C");
            }
            Link old = link;
            if (old != null && d != null && d.equals(old.device)) {
                release();
                status.accept("设备已断开，请唤醒 X3-C");
            }
        }
    };

    FlashUsb(Context context, Consumer<String> status,Runnable available) {
        this.context = context;
        this.status = status;
        this.available=available;
        manager = context.getSystemService(UsbManager.class);
        HandlerThread thread = new HandlerThread("X3-interrupt-OUT", Process.THREAD_PRIORITY_URGENT_DISPLAY);
        thread.start();
        worker = new Handler(thread.getLooper());
        owner = new WeakReference<>(this);
        IntentFilter filter=new IntentFilter(UsbManager.ACTION_USB_DEVICE_DETACHED);
        filter.addAction(UsbManager.ACTION_USB_DEVICE_ATTACHED);
        if (android.os.Build.VERSION.SDK_INT>=33) context.registerReceiver(detach,filter,Context.RECEIVER_NOT_EXPORTED);
        else context.registerReceiver(detach,filter);
    }

    private static UsbEndpoint endpoint(UsbInterface intf, int address) {
        for (int n = 0; n < intf.getEndpointCount(); n++) {
            UsbEndpoint e = intf.getEndpoint(n);
            if (e.getAddress() == address && e.getType() == UsbConstants.USB_ENDPOINT_XFER_INT
                    && e.getMaxPacketSize() == 64) return e;
        }
        return null;
    }

    private static UsbInterface hid(UsbDevice d) {
        if (d.getVendorId() != 0x0483 || d.getProductId() != 0x572b) return null;
        for (int n = 0; n < d.getInterfaceCount(); n++) {
            UsbInterface i = d.getInterface(n);
            if (i.getId() == 0 && i.getInterfaceClass() == UsbConstants.USB_CLASS_HID
                    && endpoint(i, 0x01) != null && endpoint(i, 0x81) != null) return i;
        }
        return null;
    }

    // A process may be killed immediately after queue(). Conservatively cover
    // its 500 ms completion timeout and the recycle interval on cold start.
    private static volatile long lastTransfer=SystemClock.elapsedRealtimeNanos()+500_000_000L;
    long lastTransferNs() { return lastTransfer; }
    Object identity() { return link; }
    String deviceName() { Link l=link; return l==null?"":l.device.getDeviceName(); }

    boolean waiting() { return waiting!=null; }
    boolean ready() { return link != null; }

    private static UsbDevice permitted(Context context) {
        try {
            UsbManager manager=context.getSystemService(UsbManager.class);
            UsbDevice found=null;
            if (manager!=null) for (UsbDevice d:manager.getDeviceList().values()) {
                if (hid(d)==null) continue;
                if (found!=null || !manager.hasPermission(d)) return null;
                found=d;
            }
            return found;
        } catch (RuntimeException ex) { return null; }
    }
    static boolean available(Context context) { return permitted(context)!=null; }
    boolean attached() {
        try {
            if (manager!=null) for (UsbDevice d:manager.getDeviceList().values())
                if (hid(d)!=null) return true;
        } catch (RuntimeException ignored) {}
        return false;
    }

    // Main thread only. Never send anything while opening or claiming the interface.
    void connect() {
        release();
        try {
            if (manager==null) { status.accept("设备不支持 USB 主机"); return; }
            UsbDevice found = null;
            for (UsbDevice d : manager.getDeviceList().values()) {
                if (hid(d) == null) continue;
                if (found != null) { status.accept("只能连接一个 X3-C"); return; }
                found = d;
            }
            if (found == null) { status.accept("等待连接 X3-C"); return; }
            if (manager.hasPermission(found)) { claim(found); return; }
            waiting=found.getDeviceName();
            ticket=new java.security.SecureRandom().nextInt();
            Intent grant = new Intent(context, PermissionReceiver.class).setAction(GRANT).putExtra("ticket",ticket);
            PendingIntent intent = PendingIntent.getBroadcast(context, ticket, grant,
                    PendingIntent.FLAG_MUTABLE | PendingIntent.FLAG_ONE_SHOT | PendingIntent.FLAG_CANCEL_CURRENT);
            status.accept("等待 USB 授权");
            manager.requestPermission(found, intent);
        } catch (RuntimeException e) { waiting=null; status.accept("USB 授权失败"); Log.e("JCamFlash", "USB permission", e); }
    }

    private void claim(UsbDevice d) {
        UsbDeviceConnection c = null;
        try {
            UsbDevice attached = manager.getDeviceList().get(d.getDeviceName());
            UsbInterface intf = attached == null ? null : hid(attached);
            if (intf == null || !manager.hasPermission(attached)) {
                status.accept("设备已变更，请重新连接"); return;
            }
            release();
            c = manager.openDevice(attached);
            if (c == null || !c.claimInterface(intf, true)) {
                status.accept("USB 忙，请关闭其他引闪应用"); return;
            }
            link = new Link(attached, c, intf, endpoint(intf, 1));
            status.accept("X3-C 已连接");
            Log.i("JCamFlash", "Claimed HID 0, INT OUT 01 / IN 81, 64 B");
        } catch (RuntimeException e) {
            status.accept("无法独占 USB 接口"); Log.e("JCamFlash", "Claim", e);
        } finally {
            if (c != null && link == null) c.close();
        }
    }

    void release() {
        waiting=null;
        Link old;
        synchronized (FlashGate.LOCK) { old=link; link=null; }
        if (old != null) { Log.i("JCamFlash","Release HID"); worker.post(old::close); }
    }

    void destroy() {
        if (owner.get() == this) owner.clear();
        context.unregisterReceiver(detach);
        release();
        worker.getLooper().quitSafely();
    }

    void send(FlashTiming plan, FlashGate gate, BooleanSupplier armed, Consumer<Transfer> done) {
        Link expected=link;
        Runnable task = () -> {
            Transfer tx = new Transfer("USB_ERROR", "Detached or disarmed");
            try {
                if (expected != null && expected == link && armed.getAsBoolean())
                    transfer(expected, plan, armed, gate, tx);
            } catch (Exception e) {
                tx.detail = e.toString();
                Log.w("JCamFlash", "USB request failed", e);
            }
            Log.i("JCamFlash", tx.status + " submit=" + tx.submit + " completion=" + tx.complete
                    + " bytes=" + tx.bytes + " " + tx.detail);
            if ("USB_ERROR".equals(tx.status) && expected!=null) {
                synchronized (FlashGate.LOCK) {
                    if (link==expected) { link=null; expected.close(); }
                }
            }
            done.accept(tx);
        };
        if (!worker.post(task)) done.accept(new Transfer("USB_ERROR", "USB thread stopped"));
    }

    private void transfer(Link l, FlashTiming plan, BooleanSupplier armed, FlashGate gate, Transfer tx) throws Exception {
        byte[] frame = new byte[64];
        frame[0] = 0x5A; frame[1] = (byte)0xA5; frame[2] = 1; frame[3] = 1;
        Arrays.fill(frame, 7, 64, (byte)0xA6);
        ByteBuffer buffer = ByteBuffer.allocateDirect(64);
        buffer.put(frame).flip();
        UsbRequest request = new UsbRequest();
        try {
            if (!request.initialize(l.connection, l.out)) { tx.detail = "Initialize failed"; return; }
            {
                if (!plan.canSchedule(SystemClock.elapsedRealtimeNanos())) {
                    tx.status = "MISSED_DEADLINE";
                    tx.detail = plan.usable ? "Target passed before scheduling" : "No safe overlap";
                    return;
                }
                while (true) {
                    if (link != l || !armed.getAsBoolean()) return;
                    long left = plan.send - SystemClock.elapsedRealtimeNanos();
                    if (left <= 0) break;
                    // Leave time for scheduler wake-up jitter without widening the submission window.
                    if (left > 3_200_000L) LockSupport.parkNanos(left - 3_000_000L);
                }
            }
            if (link != l || !armed.getAsBoolean()) return;
            synchronized (FlashGate.LOCK) {
                long now=SystemClock.elapsedRealtimeNanos();
                if (link!=l || !armed.getAsBoolean()) return;
                if (!gate.consume(plan,now,lastTransfer)) {
                    tx.status="MISSED_DEADLINE"; tx.detail="Expired, stale or recycle guard"; return;
                }
                tx.submit=now;
                if (!request.queue(buffer)) { tx.detail="Queue rejected"; return; }
            }
            UsbRequest finished;
            try {
                finished = l.connection.requestWait(500);
            } catch (Exception e) {
                request.cancel();
                throw e;
            }
            tx.complete = SystemClock.elapsedRealtimeNanos();
            tx.bytes = buffer.position();
            if (finished == request && tx.bytes == 64) {
                tx.status = "FIRED"; tx.detail = "Interrupt OUT completed";
            } else {
                tx.detail = "Incomplete interrupt OUT";
            }
        } finally {
            if (tx.submit>0) lastTransfer=SystemClock.elapsedRealtimeNanos();
            request.close();
        }
    }
}
