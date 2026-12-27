package app.acolyteofdeath.oyun;
import java.nio.ByteBuffer;
/** Swift çekirdeği (Sources/Acolyte/Kopru.swift). Hepsi çizim iş parçacığından çağrılır. */
final class Cekirdek {
    static { System.loadLibrary("Acolyte"); }
    static native void baslat(String gorsel, String surum, String klasor, long tohum, int tablet);
    static native void olc(int en, int boy, int kenar, float[] cikti);
    static native int adim(ByteBuffer olay, int kap);
    static native int ses(float[] cikti);
    static native String kayitMetni();
    static native void kayitGeldi(String s);
    static native int ciz(ByteBuffer kose, int kap, ByteBuffer kume, int kumeKap);
    static native int atlaslar(ByteBuffer no, int kap);
    static native String ad(int tur, int no);
    static native void dokun(int tur, int id, float x, float y);
    static native void kol(int bagli, int x, int y, int yx, int yy, int tus);
    static native void surum(String s);
    static native void arka();
    static native int geri();
}
