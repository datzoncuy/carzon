package org.carzon.lab;

import android.app.Activity;
import android.content.Intent;
import android.content.IntentFilter;
import android.os.BatteryManager;
import android.os.Build;
import android.os.Debug;
import android.os.PowerManager;
import android.widget.Toast;
import java.io.*;
import org.godotengine.godot.Godot;

// Godot 3.6 SingletonBase ABI. No services, dangerous permissions or network.
public final class LabBridge extends Godot.SingletonBase implements SensorWorker.Source {
    private final SensorWorker worker=new SensorWorker(this);
    public int sample(int id,int memory) { return worker.request(id,memory); }
    public String snapshot() { return worker.snapshot(); }
    private final Activity activity;
    private static final int SAVE = 2207;
    private File pending;

    public static Godot.SingletonBase initialize(Activity activity) {
        return new LabBridge(activity);
    }
    private LabBridge(Activity a) {
        activity = a;
        registerClass("CarzonLab", new String[]{"sdk", "sample", "snapshot", "shareText", "saveFile", "requestRefresh", "displayHz"});
    }
    // Never query WindowManager or wait on the UI thread in the render loop.
    // A window preference is a hint, not evidence of delivered frame rate.
    private volatile int refreshMilliHz;
    private volatile boolean reading;
    private void readDisplay() {
        try {
            float hz = activity.getWindowManager().getDefaultDisplay().getRefreshRate();
            refreshMilliHz = hz > 0 ? Math.round(hz * 1000) : 0;
        } catch (RuntimeException ignored) { refreshMilliHz = 0; }
    }
    public int displayHz() {
        if (!reading) {
            reading = true;
            activity.runOnUiThread(() -> {
                try { readDisplay(); } finally { reading = false; }
            });
        }
        return refreshMilliHz;
    }
    public void requestRefresh(final int target) {
        activity.runOnUiThread(() -> {
            try {
                android.view.Window window = activity.getWindow();
                android.view.WindowManager.LayoutParams p = window.getAttributes();
                // Reset previous requests, avoid unsupported or resolution-changing modes.
                p.preferredRefreshRate = 0;
                if (Build.VERSION.SDK_INT >= 23 && target > 60) {
                    android.view.Display display = activity.getWindowManager().getDefaultDisplay();
                    android.view.Display.Mode current = display.getMode();
                    float best = 0;
                    for (android.view.Display.Mode m : display.getSupportedModes()) {
                        if (m.getPhysicalWidth() != current.getPhysicalWidth() ||
                            m.getPhysicalHeight() != current.getPhysicalHeight()) continue;
                        float rate = m.getRefreshRate();
                        if (rate + .6f >= target && (best == 0 || rate < best)) best = rate;
                    }
                    p.preferredRefreshRate = best;
                }
                window.setAttributes(p);
            } catch (RuntimeException ignored) { /* OS default remains valid */ }
            readDisplay();
        });
    }
    public int sdk() { return Build.VERSION.SDK_INT; }
    public int thermal() {
        try {
            if (Build.VERSION.SDK_INT >= 29)
                return ((PowerManager)activity.getSystemService(Activity.POWER_SERVICE)).getCurrentThermalStatus();
        } catch (RuntimeException ignored) {}
        return -1;
    }
    public int battery() {
        try {
            Intent i = activity.registerReceiver(null, new IntentFilter(Intent.ACTION_BATTERY_CHANGED));
            if (i != null) return i.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, -999);
        } catch (RuntimeException ignored) {}
        return -999;
    }
    public int pss() {
        try {
            Debug.MemoryInfo info = new Debug.MemoryInfo();
            Debug.getMemoryInfo(info);
            return info.getTotalPss();
        } catch (RuntimeException ignored) { return -1; }
    }
    private void notice(String text) {
        activity.runOnUiThread(() -> Toast.makeText(activity,text,Toast.LENGTH_LONG).show());
    }
    public void shareText(String text) {
        activity.runOnUiThread(() -> {
            try {
                Intent i = new Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT,text);
                activity.startActivity(Intent.createChooser(i,"Bagikan laporan CARZON"));
            } catch (RuntimeException e) { notice("Gunakan Salin"); }
        });
    }
    public void saveFile(String path) {
        activity.runOnUiThread(() -> {
            try {
                File f = new File(path).getCanonicalFile();
                String filesRoot = activity.getFilesDir().getCanonicalPath()+"/";
                if (!f.getPath().startsWith(filesRoot) || !f.isFile()) throw new IOException();
                String relative = f.getPath().substring(filesRoot.length());
                boolean labFile = relative.matches("lab-[0-9-]+[.](txt|json|csv|png)");
                boolean inspectionFile = relative.matches("inspection_reports/[0-9-]{3,64}/(screenshot[.]png|report[.](json|txt))");
                boolean reportZip = relative.matches("inspection_exports/CARZON_VisualReports_[0-9_]+[.]zip");
                boolean photo = relative.matches("CARZON-[0-9]+-[0-9]+[.]png");
                if (!labFile && !inspectionFile && !reportZip && !photo) throw new IOException();
                String suggestedName = inspectionFile ? "inspection-"+f.getParentFile().getName()+"-"+f.getName() : f.getName();
                pending = f;
                String mime = reportZip ? "application/zip" : path.endsWith(".png") ? "image/png" : path.endsWith(".json") ?
                    "application/json" : path.endsWith(".csv") ? "text/csv" : "text/plain";
                activity.startActivityForResult(new Intent(Intent.ACTION_CREATE_DOCUMENT)
                        .addCategory(Intent.CATEGORY_OPENABLE).setType(mime)
                        .putExtra(Intent.EXTRA_TITLE,suggestedName), SAVE);
            } catch (Exception e) { pending = null; notice("Ekspor gagal. Gunakan Salin"); }
        });
    }
    @Override protected void onMainActivityResult(int request, int result, Intent data) {
        if (request != SAVE) return;
        File source = pending;
        pending = null;
        if (result != Activity.RESULT_OK || data == null || source == null) return;
        new Thread(() -> {
            try (InputStream in = new FileInputStream(source);
                 OutputStream out = activity.getContentResolver().openOutputStream(data.getData(),"wt")) {
                byte[] buf = new byte[16384];
                for (int n; (n=in.read(buf)) != -1;) out.write(buf,0,n);
            } catch (Exception e) { notice("Ekspor gagal"); return; }
            notice("Tersimpan: "+source.getName());
        }).start();
    }
}
