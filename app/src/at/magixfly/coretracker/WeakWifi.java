package at.magixfly.coretracker;

import android.content.Context;
import android.os.SystemClock;
import android.util.Log;

/** V2.74: weak Wi-Fi (below -72 dBm for 30 s) while the SIM has data -> switch the Wi-Fi client off, everything goes over LTE
 *  (own hotspot keeps running). Every 5 min Wi-Fi is switched on again to see whether it got better. Setting "weakWifi" (on). */
class WeakWifi {
    static volatile boolean running = false, off = false;
    static final int LIMIT = -72;

    static void start(final Context c) {
        if (running) return;
        running = true;
        new Thread() { public void run() {
            long weakSince = 0, offAt = 0;
            while (true) {
                SystemClock.sleep(10000);
                try {
                    if (!c.getSharedPreferences("ct", 0).getBoolean("weakWifi", true)) continue;
                    long now = SystemClock.elapsedRealtime();
                    if (off) {
                        if (now - offAt > 5 * 60 * 1000L || !cellOk(c)) {   // try Wi-Fi again (or LTE gone)
                            HotspotBoot.shell("cmd wifi set-wifi-enabled enabled");
                            off = false; weakSince = 0; Log.d("CTWW", "Wi-Fi on again (re-test)");
                            SystemClock.sleep(30000);
                        }
                        continue;
                    }
                    int rssi = rssi(c);
                    if (rssi == 0 || rssi >= LIMIT) { weakSince = 0; continue; }
                    if (weakSince == 0) { weakSince = now; continue; }
                    if (now - weakSince < 30000 || !cellOk(c)) continue;
                    HotspotBoot.shell("cmd wifi set-wifi-enabled disabled");
                    off = true; offAt = now; Log.d("CTWW", "Wi-Fi weak (" + rssi + " dBm) -> off, internet over LTE");
                } catch (Throwable t) { Log.d("CTWW", "" + t); }
            }
        } }.start();
    }

    /** RSSI of the connected Wi-Fi, 0 = not connected */
    static int rssi(Context c) {
        try {
            android.net.wifi.WifiManager w = (android.net.wifi.WifiManager) c.getApplicationContext().getSystemService(Context.WIFI_SERVICE);
            android.net.wifi.WifiInfo i = w.getConnectionInfo();
            if (i == null || i.getNetworkId() == -1) return 0;
            return i.getRssi();
        } catch (Throwable t) { return 0; }
    }

    static boolean cellOk(Context c) {
        try {
            android.net.ConnectivityManager cm = (android.net.ConnectivityManager) c.getSystemService(Context.CONNECTIVITY_SERVICE);
            for (android.net.Network nw : cm.getAllNetworks()) {
                android.net.NetworkCapabilities nc = cm.getNetworkCapabilities(nw);
                if (nc != null && nc.hasTransport(android.net.NetworkCapabilities.TRANSPORT_CELLULAR) && nc.hasCapability(android.net.NetworkCapabilities.NET_CAPABILITY_INTERNET)) {
                    /* V2.78: only if the LTE signal is really usable (level 2 of 4 or better) - in the basement LTE is worse than weak Wi-Fi */
                    try { android.telephony.TelephonyManager tm = (android.telephony.TelephonyManager) c.getSystemService(Context.TELEPHONY_SERVICE);
                        Object ss = tm.getClass().getMethod("getSignalStrength").invoke(tm); if (ss != null && (Integer) ss.getClass().getMethod("getLevel").invoke(ss) < 2) return false; } catch (Throwable t) { }
                    return true; }
            }
        } catch (Throwable t) { }
        return false;
    }
}
