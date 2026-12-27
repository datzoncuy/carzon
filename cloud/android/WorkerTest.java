package org.carzon.lab;
import java.util.concurrent.*;
public class WorkerTest implements SensorWorker.Source {
    volatile int heat;
    private final CountDownLatch inside=new CountDownLatch(1), release=new CountDownLatch(1);
    private volatile Thread thread;
    public int thermal() { thread=Thread.currentThread(); return heat; }
    public int battery() { return 366; }
    public int pss() {
        inside.countDown();
        try { release.await(2,TimeUnit.SECONDS); } catch (InterruptedException e) { throw new AssertionError(e); }
        return 45678;
    }
    static String waitFor(SensorWorker worker,String prefix) throws Exception {
        for (int i=0;i<200;i++) {
            String r=worker.snapshot();
            if (r.startsWith(prefix)) return r;
            Thread.sleep(5);
        }
        throw new AssertionError(worker.snapshot());
    }
    public static void main(String[] args) throws Exception {
        WorkerTest src=new WorkerTest();
        SensorWorker worker=new SensorWorker(src);
        if (worker.request(1,1)!=1 || !src.inside.await(1,TimeUnit.SECONDS)) throw new AssertionError();
        // Hold a slow PSS sample while the caller continues polling.
        long begin=System.nanoTime();
        for(int i=0;i<10000;i++)
            if (!worker.snapshot().isEmpty() || worker.request(2,0)!=0) throw new AssertionError();
        long us=(System.nanoTime()-begin)/1000;
        if(src.thread==Thread.currentThread()) throw new AssertionError();
        Thread.sleep(80);
        src.release.countDown();
        String first=waitFor(worker,"1,0,366,45678,");
        src.heat=3;
        while (worker.request(3,1)==0) Thread.sleep(1);
        waitFor(worker,"3,3,366,-1,");
        System.out.println("Worker OK. 10000 polls while blocked us="+us+" snapshot="+first);
    }
}
