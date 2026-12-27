package app.acolyteofdeath.oyun;
import android.content.res.AssetManager;
import android.media.*;
import java.util.concurrent.ConcurrentHashMap;
/** Kısa sesler: önceden yüklenir, 20 kanal. Müzik ve ortam: Muzik.java. */
final class Ses {
    private final SoundPool havuz = new SoundPool.Builder().setMaxStreams(20).setAudioAttributes(new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_GAME).setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION).build()).build();
    private final ConcurrentHashMap<String, Integer> no = new ConcurrentHashMap<>();
    /** Dosyalar arka planda açılır: açılış ekranı ses yüzünden beklemez */
    Ses(AssetManager v) { new Thread(() -> yukle(v), "ses").start(); }
    private void yukle(AssetManager v) { try { for (String s : v.list("ses")) no.put(s.substring(0, s.length() - 4), havuz.load(v.openFd("ses/" + s), 1)); } catch (java.io.IOException e) { android.util.Log.e("Acolyte", "ses", e); } }
    private final int[] kanal = new int[20]; private final float[] sol = new float[20], sag = new float[20]; private int sira; private float genel = 1;
    /** Son vuruştan önceki sessizlik: çalanlar da kısılır, bitince geri açılır */
    void kis(float g) { if (g == genel) return; genel = g; for (int i = 0; i < 20; i++) if (kanal[i] != 0) havuz.setVolume(kanal[i], sol[i] * g, sag[i] * g); }
    void baslat() { havuz.autoResume(); }
    void durdur() { havuz.autoPause(); }
    void cal(String ad, int cesit, int perde, int binde, int yer) {
        Integer n = no.get(ad + "_" + cesit); if (n == null) n = no.get(ad + "_0"); if (n == null || binde <= 0) return;
        float d = Math.min(1, binde / 1000f), p = yer / 160f; sol[sira] = d * Math.min(1, 1 - p); sag[sira] = d * Math.min(1, 1 + p);
        kanal[sira] = havuz.play(n, sol[sira] * genel, sag[sira] * genel, 1, 0, Math.max(0.5f, Math.min(2, perde / 100f))); sira = (sira + 1) % 20;
    }
}
