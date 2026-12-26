package app.acolyteofdeath.oyun;
/** Kolun o anki durumu. Arayüz iş parçacığı yazar, çizim iş parçacığı her adımda okur. */
final class Kol {
    private static final int LT = 1 << 6, RT = 1 << 7;
    private boolean bagli, eskiBagli; private int x, y, hx, hy, dx, dy, tus, tetik, kenar;      // kenar: iki adım arasında basılıp bırakılan tuş kaybolmaz
    synchronized void bagla(boolean v) { bagli = v; if (!v) { x = y = hx = hy = dx = dy = tus = tetik = kenar = 0; } }
    synchronized void tus(int b, boolean bas) { if (bas) { tus |= b; kenar |= b; bagli = true; } else tus &= ~b; }
    synchronized void yon(int a, int b, boolean bas) { if (a != 0) dx = bas ? a : 0; if (b != 0) dy = bas ? b : 0; }
    synchronized void cubuk(float a, float b, int u, int v, boolean lt, boolean rt) { bagli = true; x = Math.round(a * 100); y = Math.round(b * 100); hx = u; hy = v; int t = (lt ? LT : 0) | (rt ? RT : 0); kenar |= t & ~tetik; tetik = t; }
    synchronized void yolla() {
        if (!bagli && !eskiBagli) return;
        Cekirdek.kol(bagli ? 1 : 0, x, y, hx != 0 ? hx : dx, hy != 0 ? hy : dy, tus | tetik | kenar); kenar = 0; eskiBagli = bagli;
    }
}
