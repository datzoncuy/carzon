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
        registerClass("CarzonLab", new String[]{"sdk", "sample", "snapshot", "shareText", "saveFile"});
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
                if (!labFile && !inspectionFile && !reportZip) throw new IOException();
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
