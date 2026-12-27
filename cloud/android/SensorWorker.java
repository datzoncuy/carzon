package org.carzon.lab;

import java.util.concurrent.*;
import java.util.concurrent.atomic.AtomicBoolean;

// Single flight across sessions. No Godot or View calls from this thread.
// Each response carries a request id so cancelled rows cannot leak measurements.
final class SensorWorker {
    interface Source {
        int thermal();
        int battery();
        int pss();
    }
    private final Source source;
    private final AtomicBoolean busy = new AtomicBoolean();
    private volatile String latest = "";
    private final ThreadPoolExecutor pool = new ThreadPoolExecutor(0,1,10,TimeUnit.SECONDS,
        new ArrayBlockingQueue<Runnable>(1), r -> {
            Thread t=new Thread(r,"CarzonSensors");
            t.setDaemon(true);
            return t;
        });

    SensorWorker(Source src) { source=src; }

    int request(int id,int memory) {
        if (!busy.compareAndSet(false,true)) return 0;
        final long requested=System.nanoTime();
        try {
            pool.execute(() -> {
                try {
                    long start=System.nanoTime();
                    int heat=source.thermal();
                    int battery=source.battery();
                    long probe=System.nanoTime();
                    // Publish dangerous readings promptly, never wait for PSS to stop.
                    int pss=(memory!=0 && heat<3 && battery<450) ? source.pss() : -1;
                    long done=System.nanoTime();
                    latest=id+","+heat+","+battery+","+pss+","+probe/1000+","+
                        (probe-requested)/1000+","+(done-start)/1000+","+(done-probe)/1000;
                } finally { busy.set(false); }
            });
            return id;
        } catch (RuntimeException err) {
            busy.set(false);
            return 0;
        }
    }
    String snapshot() { return latest; }
}
