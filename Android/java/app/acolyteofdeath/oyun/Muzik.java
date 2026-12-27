package app.acolyteofdeath.oyun;
import android.content.res.AssetManager;
import android.media.*;
import android.os.Process;
import java.io.*;
import java.nio.*;
import java.util.*;
/** İki katmanlı müzik ve bölgenin ortam döngüsü, tek akışta karıştırılır: katmanlar hep aynı anda döner, dikiş duyulmaz. Ne kadar açılacağını SesDengesi (Swift) söyler. */
final class Muzik {
    private static final int HIZ = 48000, BLOK = 480;      // 10 ms
    private static final class Parca { short[] d; float hiz; }
    private volatile Parca sakin, dovus; private volatile Map<String, Parca> ortamlar; private volatile Parca ortam; private volatile String ortamAd;
    private volatile float m0, m1, perde = 1, o0; private volatile boolean calisiyor; private Thread is;
    private double yer, ortamYer; private float a, b, c;      // yalnız ses iş parçacığı
    Muzik(AssetManager v) {
        new Thread(() -> {
            try {
                Map<String, Parca> m = new HashMap<>(); for (String s : v.list("muzik")) m.put(s.substring(0, s.length() - 4), oku(v, "muzik/" + s));
                sakin = m.remove("bolge1_sakin"); dovus = m.remove("bolge1_dovus"); ortamlar = m; ortam(ortamAd);
            } catch (IOException e) { android.util.Log.e("Acolyte", "müzik", e); }
        }, "muzik-oku").start();
    }
    /** 16 bit tek kanallı WAV */
    private static Parca oku(AssetManager v, String ad) throws IOException {
        byte[] h; try (InputStream s = v.open(ad)) { ByteArrayOutputStream o = new ByteArrayOutputStream(); byte[] t = new byte[65536]; for (int n; (n = s.read(t)) > 0; ) o.write(t, 0, n); h = o.toByteArray(); }
        ByteBuffer q = ByteBuffer.wrap(h).order(ByteOrder.LITTLE_ENDIAN); Parca p = new Parca(); int i = 12;
        while (i + 8 <= h.length) {
            int tur = q.getInt(i), boy = q.getInt(i + 4); if (tur == 0x20746d66) p.hiz = q.getInt(i + 12);      // "fmt "
            if (tur == 0x61746164) { p.d = new short[Math.min(boy, h.length - i - 8) / 2]; q.position(i + 8); q.asShortBuffer().get(p.d); break; }      // "data"
            i += 8 + boy + (boy & 1);
        }
        if (p.d == null || p.d.length < 2) throw new IOException(ad); return p;
    }
    void duzey(float sakinD, float dovusD, float hiz, float ortamD) { m0 = sakinD; m1 = dovusD; perde = hiz; o0 = ortamD; }
    /** Döngü yalnız sesi sıfıra inmişken değişir; dosyalar okunmadan istenirse okununca başlar */
    void ortam(String ad) { ortamAd = ad; Map<String, Parca> m = ortamlar; ortam = ad == null || m == null ? null : m.get(ad + "_0"); }
    synchronized void baslat() { if (is != null) return; calisiyor = true; is = new Thread(this::dongu, "muzik"); is.start(); }
    synchronized void durdur() { calisiyor = false; if (is != null) { try { is.join(500); } catch (InterruptedException e) { Thread.currentThread().interrupt(); } is = null; } }
    private void dongu() {
        Process.setThreadPriority(Process.THREAD_PRIORITY_AUDIO); float[] s = new float[BLOK];
        // sistemin ses hizmeti düşerse (yeniden başlar) akış baştan kurulur
        while (calisiyor) { AudioTrack t = ac(); if (t != null) { cal(t, s); t.release(); } if (calisiyor) try { Thread.sleep(300); } catch (InterruptedException e) { return; } }
    }
    private static AudioTrack ac() {
        int en = AudioTrack.getMinBufferSize(HIZ, AudioFormat.CHANNEL_OUT_MONO, AudioFormat.ENCODING_PCM_FLOAT);
        try {
            AudioTrack t = new AudioTrack.Builder().setAudioAttributes(new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_GAME).setContentType(AudioAttributes.CONTENT_TYPE_MUSIC).build())
                .setAudioFormat(new AudioFormat.Builder().setSampleRate(HIZ).setChannelMask(AudioFormat.CHANNEL_OUT_MONO).setEncoding(AudioFormat.ENCODING_PCM_FLOAT).build()).setBufferSizeInBytes(Math.max(en, BLOK * 4 * 8)).build();
            t.play(); return t;
        } catch (RuntimeException e) { android.util.Log.w("Acolyte", "müzik kanalı açılmadı, yine denenecek", e); return null; }
    }
    private void cal(AudioTrack t, float[] s) {
        Parca once = null; a = b = c = 0;
        while (calisiyor) {
            Arrays.fill(s, 0); Parca p = sakin, q = dovus, r = ortam; float x = m0, y = m1, z = o0;
            if (p != null) { double ad = p.hiz * perde / HIZ; kat(s, p, yer, ad, a, x); if (q != null) kat(s, q, yer, ad, b, y); yer = (yer + ad * BLOK) % p.d.length; a = x; b = y; }
            if (r != once) { once = r; ortamYer = 0; c = 0; }
            if (r != null) { double ad = r.hiz / HIZ; kat(s, r, ortamYer, ad, c, z); ortamYer = (ortamYer + ad * BLOK) % r.d.length; c = z; }
            for (int i = 0; i < BLOK; i++) s[i] = Math.max(-1, Math.min(1, s[i]));
            if (t.write(s, 0, BLOK, AudioTrack.WRITE_BLOCKING) < 0) return;
        }
        try { t.pause(); t.flush(); } catch (IllegalStateException e) { android.util.Log.w("Acolyte", "müzik", e); }
    }
    /** Döngüyü istenen hızda okur (doğrusal ara değer), düzey blok boyunca yumuşak kayar */
    private static void kat(float[] s, Parca p, double yer, double ad, float d0, float d1) {
        if (d0 < 0.0005f && d1 < 0.0005f) return; int n = p.d.length; double y = yer % n; float d = d0 / 32768, f = (d1 - d0) / 32768 / BLOK;
        for (int i = 0; i < BLOK; i++) { int k = (int) y; float u = (float) (y - k), g = p.d[k], h = p.d[k + 1 == n ? 0 : k + 1]; s[i] += (g + (h - g) * u) * d; d += f; y += ad; if (y >= n) y -= n; }
    }
}
