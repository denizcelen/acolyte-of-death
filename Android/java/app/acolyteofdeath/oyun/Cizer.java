package app.acolyteofdeath.oyun;
import static android.opengl.GLES30.*;
import android.content.res.AssetManager;
import android.graphics.*;
import android.opengl.*;
import android.util.Log;
import java.io.*;
import java.nio.*;
import java.util.*;
import javax.microedition.khronos.egl.EGLConfig;
import javax.microedition.khronos.opengles.GL10;

/** Döngü ve çizim: çekirdeğin üçgenleri 1 birim = 1 piksel yüzeye çizilir, yüzey ekrana keskin kenarla büyütülür (piksel sanat, düşük boyama yükü). */
final class Cizer implements GLSurfaceView.Renderer {
    private final String surum;      // derle.sh verir (versionName)
    private static final int KOSE = 9, KAP = 2400 * 6 * KOSE, KUME = 600;
    private static final String KV = "#version 300 es\nuniform vec2 alan, boy; layout(location=0) in vec4 yer; layout(location=1) in vec4 renk; layout(location=2) in float kip; out highp vec2 uv; out vec4 r; flat out float k;\n"
        + "void main() { gl_Position = vec4(yer.xy / alan * 2.0 - 1.0, 0.0, 1.0); uv = yer.zw / boy; r = renk; k = kip; }";
    // Renkler SpriteKit ile aynı kural: doku saydamlıkla çarpılmış gelir. Işıkta çıktı saydamlığı 0 olur: aynı karıştırma kipinde altındakine eklenir.
    private static final String KF = "#version 300 es\nprecision highp float; uniform sampler2D doku; in highp vec2 uv; in vec4 r; flat in float k; out vec4 c;\n"
        + "void main() { bool ekle = k > 3.5; float t = ekle ? k - 4.0 : k; vec4 d = texture(doku, uv);\n"
        + " if (t < 0.5) c = vec4(d.rgb * r.rgb, d.a); else if (t < 1.5) c = vec4(mix(d.rgb, vec3(0.977, 0.977, 0.941) * d.a, 0.55), d.a); else if (t < 2.5) c = vec4(r.rgb * d.a, d.a); else c = vec4(r.rgb, 1.0);\n"
        + " c *= r.a; if (ekle) c.a = 0.0; }";
    private static final String EV = "#version 300 es\nvoid main() { gl_Position = vec4(gl_VertexID == 1 ? 3.0 : -1.0, gl_VertexID == 2 ? 3.0 : -1.0, 0.0, 1.0); }";
    private static final String EF = "#version 300 es\nprecision highp float; uniform sampler2D doku; uniform vec2 boy; uniform float kat, ekranBoy; out vec4 c;\n"
        + "void main() { vec2 p = vec2(gl_FragCoord.x, ekranBoy - gl_FragCoord.y) / kat, t = floor(p), m = p - t - 0.5; float b = 0.5 - 0.5 / kat; c = vec4(texture(doku, (t + (m - clamp(m, -b, b)) * kat + 0.5) / boy).rgb, 1.0); }";
    private final Oyun oyun; private final AssetManager varlik; final Ses ses; final Muzik muzik; final Titresim titresim; final Kol kol = new Kol();
    private static volatile boolean basladi; private volatile String gelen;      // gelen: panodan ya da paylaşmadan, bir sonraki karede çekirdeğe
    private final float[] duzey = new float[7];
    private final ByteBuffer kose = yer(KAP * 4), kume = yer(KUME * 12), olay = yer(6 * 4 * 64), gerek = yer(4 * 128);
    private final IntBuffer kumeler = kume.asIntBuffer(), olaylar = olay.asIntBuffer(), gerekler = gerek.asIntBuffer();
    private final HashMap<Integer, int[]> doku = new HashMap<>(); private final HashMap<Integer, String> sesAd = new HashMap<>();
    private final float[] olcu = new float[6];
    private int dunya, ekran, vbo, fbo, yuzeyDoku, en, boy; private long son; private double birikim;
    // ölçüm: 10 saniyede bir günlüğe ve açılış ekranına
    private int kareler, uzun, tepe, tepeKume; private double sure, is;
    Cizer(Oyun o) {
        oyun = o; varlik = o.getAssets(); ses = new Ses(varlik); muzik = new Muzik(varlik); titresim = new Titresim(o); String v = "";
        try { v = o.getPackageManager().getPackageInfo(o.getPackageName(), 0).versionName; } catch (android.content.pm.PackageManager.NameNotFoundException e) { Log.e("Acolyte", "sürüm", e); }
        surum = "SÜRÜM " + v;
    }
    /** Çekirdek hazır değilken gelen dokunuş ve tuş yutulur */
    static boolean hazir() { return basladi; }
    void kayitGeldi(String s) { gelen = s; }
    private static ByteBuffer yer(int n) { return ByteBuffer.allocateDirect(n).order(ByteOrder.nativeOrder()); }
    void arka() { if (basladi) Cekirdek.arka(); son = 0; }

    @Override public void onSurfaceCreated(GL10 g, EGLConfig c) {
        doku.clear(); dunya = program(KV, KF); ekran = program(EV, EF); int[] t = new int[1]; glGenBuffers(1, t, 0); vbo = t[0]; fbo = yuzeyDoku = 0; son = 0;
        if (!basladi) { basladi = true; Cekirdek.baslat(metin("gorsel.txt"), surum, oyun.getFilesDir().getPath(), System.currentTimeMillis(), oyun.getResources().getConfiguration().smallestScreenWidthDp >= 600 ? 1 : 0); }
        Log.i("Acolyte", "yüzey " + glGetString(GL_RENDERER));
    }
    @Override public void onSurfaceChanged(GL10 g, int w, int h) {
        if (w < h) return;      // dönüş sırasında bir an dikey gelir
        en = w; boy = h; int kenar = 0; android.view.WindowInsets i = oyun.getWindow().getDecorView().getRootWindowInsets();
        if (i != null && i.getDisplayCutout() != null) kenar = Math.max(i.getDisplayCutout().getSafeInsetLeft(), i.getDisplayCutout().getSafeInsetRight());
        Cekirdek.olc(w, h, kenar, olcu); int[] t = new int[1];
        if (fbo == 0) { glGenFramebuffers(1, t, 0); fbo = t[0]; glGenTextures(1, t, 0); yuzeyDoku = t[0]; }
        glBindTexture(GL_TEXTURE_2D, yuzeyDoku); glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, (int) olcu[1], (int) olcu[2], 0, GL_RGBA, GL_UNSIGNED_BYTE, null); suz(GL_LINEAR);
        glBindFramebuffer(GL_FRAMEBUFFER, fbo); glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, yuzeyDoku, 0); glBindFramebuffer(GL_FRAMEBUFFER, 0);
        Log.i("Acolyte", "ölçü " + w + "x" + h + " " + Arrays.toString(olcu));
    }
    @Override public void onDrawFrame(GL10 g) {
        if (fbo == 0) { glClearColor(0.05f, 0.043f, 0.094f, 1); glClear(GL_COLOR_BUFFER_BIT); return; }
        long t = System.nanoTime(); double dt = son == 0 ? 1.0 / 60 : Math.min(0.1, (t - son) / 1e9); son = t; birikim += dt;
        // App/OyunView.swift ile aynı: 60 Hz'te kare başına tam bir adım; hızlı ekranda adım atlanır
        int n = Math.min(Math.max((int) Math.floor(birikim * 60 + 0.25), 0), 3); birikim -= n / 60.0; if (birikim > 0.05) birikim = 0;
        String y = gelen; if (y != null) { gelen = null; Cekirdek.kayitGeldi(y); }
        for (int i = 0; i < n; i++) {
            kol.yolla(); int m = Cekirdek.adim(olay, 6 * 64); for (int j = 0; j < m % 1000; j++) cal(j * 6);
            int o = Cekirdek.ses(duzey); ses.kis(duzey[4]); muzik.duzey(duzey[0], duzey[1], duzey[2], duzey[3]); if (o != -1) muzik.ortam(o == -2 ? null : ad(o));
            if (m / 1000 == 1) { String s = Cekirdek.kayitMetni(); oyun.runOnUiThread(() -> oyun.paylas(s)); } else if (m / 1000 == 2) oyun.runOnUiThread(oyun::panoOku);
        }
        if (n > 0) dunyaCiz();
        glViewport(0, 0, en, boy); glDisable(GL_BLEND); glUseProgram(ekran); glBindTexture(GL_TEXTURE_2D, yuzeyDoku);
        glUniform2f(glGetUniformLocation(ekran, "boy"), olcu[1], olcu[2]); glUniform1f(glGetUniformLocation(ekran, "kat"), olcu[0]); glUniform1f(glGetUniformLocation(ekran, "ekranBoy"), boy); glDrawArrays(GL_TRIANGLES, 0, 3);
        olcum(dt, (System.nanoTime() - t) / 1e6);
    }
    private void dunyaCiz() {
        int m = Cekirdek.atlaslar(gerek, 128);
        if (m >= 0) {      // yeni bölüm ya da silah: gerekmeyen atlas bellekten düşer, gereken şimdi yüklenir
            HashSet<Integer> l = new HashSet<>(); for (int i = 0; i < m; i++) l.add(gerekler.get(i));
            for (Iterator<Map.Entry<Integer, int[]>> i = doku.entrySet().iterator(); i.hasNext(); ) { Map.Entry<Integer, int[]> d = i.next(); if (!l.contains(d.getKey())) { glDeleteTextures(1, d.getValue(), 0); i.remove(); } }
            for (int a : l) al(a); kareler = uzun = 0; sure = is = 0;
        }
        int k = Cekirdek.ciz(kose, KAP, kume, KUME * 3); if (k == 0) return;
        int say = kumeler.get(k * 3 - 2) + kumeler.get(k * 3 - 1); tepe = Math.max(tepe, say / 6); tepeKume = Math.max(tepeKume, k);
        glBindBuffer(GL_ARRAY_BUFFER, vbo); kose.position(0); glBufferData(GL_ARRAY_BUFFER, say * KOSE * 4, kose, GL_STREAM_DRAW);
        glBindFramebuffer(GL_FRAMEBUFFER, fbo); glViewport(0, 0, (int) olcu[1], (int) olcu[2]); glClearColor(0.05f, 0.043f, 0.094f, 1); glClear(GL_COLOR_BUFFER_BIT);
        glUseProgram(dunya); glEnable(GL_BLEND); glBlendFunc(GL_ONE, GL_ONE_MINUS_SRC_ALPHA); glUniform2f(glGetUniformLocation(dunya, "alan"), olcu[1], olcu[2]); int b = glGetUniformLocation(dunya, "boy");
        for (int i = 0; i < 3; i++) { glEnableVertexAttribArray(i); glVertexAttribPointer(i, i == 2 ? 1 : 4, GL_FLOAT, false, KOSE * 4, i * 16); }
        for (int i = 0; i < k; i++) { int[] d = al(kumeler.get(i * 3)); glBindTexture(GL_TEXTURE_2D, d[0]); glUniform2f(b, d[1], d[2]); glDrawArrays(GL_TRIANGLES, kumeler.get(i * 3 + 1), kumeler.get(i * 3 + 2)); }
        for (int i = 0; i < 3; i++) glDisableVertexAttribArray(i);
        glBindBuffer(GL_ARRAY_BUFFER, 0); glBindFramebuffer(GL_FRAMEBUFFER, 0);
    }
    private int[] al(int a) {
        int[] d = doku.get(a); if (d != null) return d;
        BitmapFactory.Options o = new BitmapFactory.Options(); o.inScaled = false; Bitmap b = null; String ad = Cekirdek.ad(0, a);
        try (InputStream s = varlik.open(ad + ".png")) { b = BitmapFactory.decodeStream(s, null, o); } catch (IOException e) { Log.e("Acolyte", ad, e); }
        if (b == null) b = Bitmap.createBitmap(1, 1, Bitmap.Config.ARGB_8888);
        d = new int[]{0, b.getWidth(), b.getHeight()}; glGenTextures(1, d, 0); glBindTexture(GL_TEXTURE_2D, d[0]); GLUtils.texImage2D(GL_TEXTURE_2D, 0, b, 0); suz(GL_NEAREST); b.recycle(); doku.put(a, d); return d;
    }
    private void cal(int i) {
        int s = olaylar.get(i), t = olaylar.get(i + 5); if (t > 0) titresim.cal(t, duzey[5], duzey[6] > 0);
        if (s == -2) ses.kis(0.12f); else if (s >= 0) ses.cal(ad(s), olaylar.get(i + 1), olaylar.get(i + 2), olaylar.get(i + 3), olaylar.get(i + 4));
    }
    private String ad(int s) { String a = sesAd.get(s); if (a == null) sesAd.put(s, a = Cekirdek.ad(1, s)); return a; }
    private void olcum(double dt, double ms) {
        if (++kareler < 30) return; sure += dt; is += ms; if (dt > 0.025) uzun++;
        if (sure < 10) return; int k = kareler - 29; String s = String.format(Locale.US, "%.0f FPS · GEÇ %d/%d", k / sure, uzun, k);
        Log.i("Acolyte", s + String.format(Locale.US, " · iş %.1f ms · en çok parça %d küme %d", is / k, tepe, tepeKume)); Cekirdek.surum(surum + " · " + s); kareler = uzun = 0; sure = is = 0;
    }
    private static void suz(int f) { glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, f); glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, f); glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE); glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE); }
    private String metin(String ad) { try (InputStream s = varlik.open(ad)) { ByteArrayOutputStream o = new ByteArrayOutputStream(); byte[] b = new byte[65536]; for (int n; (n = s.read(b)) > 0; ) o.write(b, 0, n); return o.toString("UTF-8"); } catch (IOException e) { throw new RuntimeException(e); } }
    private static int program(String v, String f) {
        int p = glCreateProgram(); int[] k = new int[1]; String[] m = {v, f};
        for (int i = 0; i < 2; i++) { int s = glCreateShader(i == 0 ? GL_VERTEX_SHADER : GL_FRAGMENT_SHADER); glShaderSource(s, m[i]); glCompileShader(s); glGetShaderiv(s, GL_COMPILE_STATUS, k, 0); if (k[0] == 0) throw new RuntimeException(glGetShaderInfoLog(s)); glAttachShader(p, s); }
        glLinkProgram(p); glGetProgramiv(p, GL_LINK_STATUS, k, 0); if (k[0] == 0) throw new RuntimeException(glGetProgramInfoLog(p)); return p;
    }
}
