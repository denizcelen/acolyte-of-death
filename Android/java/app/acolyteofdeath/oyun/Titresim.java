package app.acolyteofdeath.oyun;
import android.content.Context;
import android.media.AudioAttributes;
import android.os.*;
/** Vuruş titreşimleri: her sınıfın kendi deseni (App/Titrestirici.swift'in karşılığı). Kolla oynarken kol titrer. Tablette motor yoksa sessizce geçer. */
final class Titresim {
    // Olay.Titresim sırası: yok, hafif, orta, guclu, cift, cinlama, son. Süreler ms: bekle, titre, bekle, titre… · güç 0–255
    private static final long[][] SURE = {null, {0, 20}, {0, 20, 0, 40}, {0, 30, 0, 90}, {0, 25, 30, 45}, {0, 30, 0, 90}, {100, 40, 0, 280}}, KOL_SURE = {null, {0, 50}, {0, 90}, {0, 180}, {0, 50, 40, 70}, {0, 160}, {100, 400}};
    private static final int[][] GUC = {null, {0, 120}, {0, 215, 0, 110}, {0, 255, 0, 170}, {0, 255, 0, 200}, {0, 255, 0, 140}, {0, 255, 0, 200}}, KOL_GUC = {null, {0, 90}, {0, 155}, {0, 255}, {0, 205, 0, 155}, {0, 205}, {0, 255}};
    private static final AudioAttributes OYUN = new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_GAME).setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION).build();
    private final Vibrator cihaz; private volatile Vibrator kol;
    Titresim(Context c) { Vibrator v = c.getSystemService(Vibrator.class); cihaz = v != null && v.hasVibrator() ? v : null; }
    void kolBagla(Vibrator v) { kol = v != null && v.hasVibrator() ? v : null; }
    @SuppressWarnings("deprecation") void cal(int tur, float yuzde, boolean koldan) {
        Vibrator k = kol; boolean kolda = koldan && k != null; Vibrator v = kolda ? k : cihaz; if (v == null || yuzde <= 0 || tur >= SURE.length) return;
        int[] g = (kolda ? KOL_GUC : GUC)[tur].clone(); for (int i = 0; i < g.length; i++) if (g[i] > 0) g[i] = Math.max(1, Math.min(255, Math.round(g[i] * yuzde / 100)));
        try { v.vibrate(VibrationEffect.createWaveform((kolda ? KOL_SURE : SURE)[tur], g, -1), OYUN); } catch (RuntimeException e) { android.util.Log.w("Acolyte", "titreşim", e); }
    }
}
