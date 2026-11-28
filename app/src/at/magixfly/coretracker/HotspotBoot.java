package at.magixfly.coretracker;

import android.content.Context;
import android.os.SystemClock;
import android.util.Log;

import java.io.DataInputStream;
import java.io.OutputStream;
import java.net.Socket;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;

/**
 * V1.39: Nach dem Start der Box den WLAN-Hotspot (Internet über SIM) automatisch einschalten.
 * Android hat dafür keinen Shell-Befehl → die App verbindet sich mit dem eigenen ADB der Box
 * (127.0.0.1:5555, persist.adb.tcp.port, ohne Bestätigung) und tippt in den Hotspot-Einstellungen
 * auf den Schalter. Name, Passwort und Band bleiben wie vom User eingestellt.
 */
class HotspotBoot {
    static volatile boolean started = false;

    /** Nur in den ersten 10 min nach dem Einschalten und nur einmal pro Start. */
    static void maybe(final Context c) {
        WlanOrder.watch(c.getApplicationContext());
        ScreenShare.server(c.getApplicationContext());              // V2.00: remote page :8090 also without the app being opened
        BoxBridge.start(c.getApplicationContext());
        RadioFix.maybe();
        WeakWifi.start(c.getApplicationContext());   // V2.74: weak Wi-Fi -> LTE   // V2.73: SIM / mobile data even if the radio start script did not run
        try { TileStore.get(c.getApplicationContext()); } catch (Throwable t) { Log.d("CTMAP", "boot tiles: " + t); }   // V2.64: check the area list and load maps right at power-on                // V1.91: Fernwartung direkt auf der Box (GitHub boxin/boxout)                // V1.88: dauerhaft – besseres WLAN / kein WLAN → Hotspot
        if (started || SystemClock.elapsedRealtime() > 10 * 60 * 1000L) return;
        if (!c.getSharedPreferences("ct", 0).getBoolean("apAuto", true)) return;
        started = true;
        A11y.enable(c);                                            // V1.52: Bedienungshilfe statt ADB
        new Thread(new Runnable() { public void run() {
            try {
                Thread.sleep(6000);   // V2.70: earlier (was 20 s)
                if (apOn(c)) { Log.d("CTAP", "Hotspot schon an"); return; }   // V2.57: hotspot already on -> do not open its settings page (it covered the navi)
                if (c.getSharedPreferences("ct", 0).getBoolean("wlanAuto", true)) { WlanOrder.boot(c); return; }   // V1.88: Media → XVII → Optimus Prime, sonst Hotspot
                if (wifiConnected(c)) { Log.d("CTAP", "WLAN verbunden (z. B. Heim-WLAN) -> kein Hotspot"); return; }   // V1.82: zu Hause nicht aus dem WLAN werfen
                A11y.want("ap");
                c.startActivity(new android.content.Intent("android.settings.TETHER_SETTINGS").addFlags(android.content.Intent.FLAG_ACTIVITY_NEW_TASK));
                Log.d("CTAP", "Hotspot-Seite geöffnet");
            } catch (Throwable t) { Log.d("CTAP", "Hotspot-Fehler: " + t); }
        } }).start();
    }

    /** V1.82: ist die Box als Client mit einem WLAN verbunden? */
    static boolean wifiConnected(Context c) {
        try {
            android.net.ConnectivityManager cm = (android.net.ConnectivityManager) c.getSystemService(Context.CONNECTIVITY_SERVICE);
            android.net.NetworkInfo ni = cm.getNetworkInfo(android.net.ConnectivityManager.TYPE_WIFI);
            return ni != null && ni.isConnected();
        } catch (Throwable t) { return false; }
    }

    /** Hotspot an? (versteckte WifiManager-Methode) */
    static boolean apOn(Context c) {
        try {
            Object wm = c.getApplicationContext().getSystemService(Context.WIFI_SERVICE);
            return (Boolean) wm.getClass().getMethod("isWifiApEnabled").invoke(wm);
        } catch (Throwable t) { return false; }
    }

    // ---- minimaler ADB-Client (ohne RSA, da ro.adb.secure=0) ----
    static final int CNXN = 0x4e584e43, OPEN = 0x4e45504f, OKAY = 0x59414b4f, WRTE = 0x45545257, CLSE = 0x45534c43;

    static String shell(String cmd) throws Exception {
        Socket s = new Socket("127.0.0.1", 5555);
        s.setSoTimeout(30000);
        OutputStream o = s.getOutputStream();
        DataInputStream in = new DataInputStream(s.getInputStream());
        send(o, CNXN, 0x01000001, 256 * 1024, "host::\0".getBytes("UTF-8"));
        int[] h = read(in);
        if (h[0] != CNXN) { s.close(); throw new Exception("kein CNXN (" + Integer.toHexString(h[0]) + ")"); }
        send(o, OPEN, 1, 0, ("shell:" + cmd + "\0").getBytes("UTF-8"));
        StringBuilder out = new StringBuilder();
        int remote = 0;
        while (true) {
            h = read(in);
            if (h[0] == OKAY) remote = h[1];
            else if (h[0] == WRTE) { out.append(new String(last, "UTF-8")); send(o, OKAY, 1, h[1], new byte[0]); }
            else if (h[0] == CLSE) { send(o, CLSE, 1, remote, new byte[0]); break; }
        }
        s.close();
        return out.toString();
    }

    static byte[] last = new byte[0];

    static void send(OutputStream o, int cmd, int a0, int a1, byte[] data) throws Exception {
        ByteBuffer b = ByteBuffer.allocate(24 + data.length).order(ByteOrder.LITTLE_ENDIAN);
        int sum = 0; for (byte x : data) sum += (x & 0xff);
        b.putInt(cmd).putInt(a0).putInt(a1).putInt(data.length).putInt(sum).putInt(~cmd).put(data);
        o.write(b.array()); o.flush();
    }

    static int[] read(DataInputStream in) throws Exception {
        byte[] hb = new byte[24]; in.readFully(hb);
        ByteBuffer b = ByteBuffer.wrap(hb).order(ByteOrder.LITTLE_ENDIAN);
        int cmd = b.getInt(), a0 = b.getInt(), a1 = b.getInt(), len = b.getInt();
        last = new byte[len]; if (len > 0) in.readFully(last);
        return new int[]{cmd, a0, a1};
    }
}
