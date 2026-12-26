package app.acolyteofdeath.oyun;
import android.content.res.AssetManager;
import android.media.*;
import java.util.concurrent.ConcurrentHashMap;
/** Kısa sesler: önceden yüklenir, 20 kanal. Müzik ve ortam sesi deneme sürümünde yok. */
final class Ses {
    private final SoundPool havuz = new SoundPool.Builder().setMaxStreams(20).setAudioAttributes(new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_GAME).setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION).build()).build();
    private final ConcurrentHashMap<String, Integer> no = new ConcurrentHashMap<>();
    /** Dosyalar arka planda açılır: açılış ekranı ses yüzünden beklemez */
    Ses(AssetManager v) { new Thread(() -> yukle(v), "ses").start(); }
    private void yukle(AssetManager v) { try { for (String s : v.list("ses")) no.put(s.substring(0, s.length() - 4), havuz.load(v.openFd("ses/" + s), 1)); } catch (java.io.IOException e) { android.util.Log.e("Acolyte", "ses", e); } }
    void baslat() { havuz.autoResume(); }
    void durdur() { havuz.autoPause(); }
    void cal(String ad, int cesit, int perde, int binde, int yer) {
        Integer n = no.get(ad + "_" + cesit); if (n == null) n = no.get(ad + "_0"); if (n == null || binde <= 0) return;
        float d = Math.min(1, binde / 1000f), p = yer / 160f; havuz.play(n, d * Math.min(1, 1 - p), d * Math.min(1, 1 + p), 1, 0, Math.max(0.5f, Math.min(2, perde / 100f)));
    }
}
