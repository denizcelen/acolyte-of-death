package app.acolyteofdeath.oyun;
import android.app.Activity;
import android.content.*;
import android.hardware.input.InputManager;
import android.opengl.GLSurfaceView;
import android.os.Bundle;
import android.view.*;

/** Pencere, dokunuş ve oyun kolu. Kural içermez: ne olduğu Swift çekirdeğinde yazar. */
public final class Oyun extends Activity implements InputManager.InputDeviceListener {
    private GLSurfaceView yuzey; private Cizer cizer; private InputManager girdi;
    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        getWindow().getAttributes().layoutInDisplayCutoutMode = WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES;
        cizer = new Cizer(this); yuzey = new GLSurfaceView(this) {
            @Override public boolean onTouchEvent(MotionEvent e) { dokun(e); return true; }
        };
        yuzey.setEGLContextClientVersion(3); yuzey.setEGLConfigChooser(8, 8, 8, 0, 0, 0); yuzey.setPreserveEGLContextOnPause(true); yuzey.setRenderer(cizer);
        yuzey.setFocusable(true); yuzey.setFocusableInTouchMode(true); setContentView(yuzey); yuzey.requestFocus();
        girdi = getSystemService(InputManager.class); girdi.registerInputDeviceListener(this, null); kolAra(); paylasilan(getIntent());
    }
    @Override protected void onNewIntent(Intent i) { super.onNewIntent(i); paylasilan(i); }
    @Override protected void onResume() { super.onResume(); yuzey.onResume(); cizer.ses.baslat(); cizer.muzik.baslat(); }
    @Override protected void onPause() { yuzey.queueEvent(cizer::arka); yuzey.onPause(); cizer.ses.durdur(); cizer.muzik.durdur(); super.onPause(); }
    @Override protected void onDestroy() { girdi.unregisterInputDeviceListener(this); super.onDestroy(); }
    @SuppressWarnings("deprecation") @Override public void onWindowFocusChanged(boolean v) {
        super.onWindowFocusChanged(v);
        if (v) getWindow().getDecorView().setSystemUiVisibility(View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY | View.SYSTEM_UI_FLAG_FULLSCREEN | View.SYSTEM_UI_FLAG_HIDE_NAVIGATION | View.SYSTEM_UI_FLAG_LAYOUT_STABLE | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION);
    }
    private void dokun(MotionEvent e) {
        int a = e.getActionMasked();
        if (a == MotionEvent.ACTION_MOVE || a == MotionEvent.ACTION_CANCEL) { for (int i = 0; i < e.getPointerCount(); i++) yolla(a == MotionEvent.ACTION_MOVE ? 1 : 2, e, i); return; }
        if (a == MotionEvent.ACTION_DOWN || a == MotionEvent.ACTION_POINTER_DOWN) yolla(0, e, e.getActionIndex());
        else if (a == MotionEvent.ACTION_UP || a == MotionEvent.ACTION_POINTER_UP) yolla(2, e, e.getActionIndex());
    }
    private void yolla(int tur, MotionEvent e, int i) { int id = e.getPointerId(i) + 1; float x = e.getX(i), y = e.getY(i); yuzey.queueEvent(() -> { if (Cizer.hazir()) Cekirdek.dokun(tur, id, x, y); }); }

    // Kayıt aktarma: gönderirken sistemin paylaşma penceresi, alırken pano ya da başka uygulamadan "Paylaş"
    void paylas(String metin) { try { startActivity(Intent.createChooser(new Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, metin), "Kaydı gönder")); } catch (ActivityNotFoundException e) { android.util.Log.e("Acolyte", "paylaş", e); } }
    void panoOku() { ClipData c = getSystemService(ClipboardManager.class).getPrimaryClip(); CharSequence s = c == null || c.getItemCount() == 0 ? null : c.getItemAt(0).coerceToText(this); cizer.kayitGeldi(s == null ? "" : s.toString()); }
    private void paylasilan(Intent i) { if (i != null && Intent.ACTION_SEND.equals(i.getAction())) { CharSequence s = i.getCharSequenceExtra(Intent.EXTRA_TEXT); i.setAction(Intent.ACTION_MAIN); if (s != null) cizer.kayitGeldi(s.toString()); } }

    // Oyun kolu (Xbox düzeni). Bit sırası Kol.swift KolTus ile aynı: a b x y lb rb lt rt l3 r3 menu harita
    private static final int[] TUS = {KeyEvent.KEYCODE_BUTTON_A, KeyEvent.KEYCODE_BUTTON_B, KeyEvent.KEYCODE_BUTTON_X, KeyEvent.KEYCODE_BUTTON_Y, KeyEvent.KEYCODE_BUTTON_L1, KeyEvent.KEYCODE_BUTTON_R1, KeyEvent.KEYCODE_BUTTON_L2, KeyEvent.KEYCODE_BUTTON_R2, KeyEvent.KEYCODE_BUTTON_THUMBL, KeyEvent.KEYCODE_BUTTON_THUMBR, KeyEvent.KEYCODE_BUTTON_START, KeyEvent.KEYCODE_BUTTON_SELECT};
    private static boolean kolMu(InputDevice d) { return d != null && !d.isVirtual() && (d.getSources() & InputDevice.SOURCE_GAMEPAD) == InputDevice.SOURCE_GAMEPAD && (d.getSources() & InputDevice.SOURCE_JOYSTICK) == InputDevice.SOURCE_JOYSTICK; }
    @SuppressWarnings("deprecation") private void kolAra() { InputDevice k = null; for (int i : InputDevice.getDeviceIds()) { InputDevice d = InputDevice.getDevice(i); if (kolMu(d)) k = d; } cizer.kol.bagla(k != null); cizer.titresim.kolBagla(k == null ? null : k.getVibrator()); }
    @Override public void onInputDeviceAdded(int i) { kolAra(); }
    @Override public void onInputDeviceRemoved(int i) { kolAra(); }
    @Override public void onInputDeviceChanged(int i) { kolAra(); }
    @Override public boolean dispatchKeyEvent(KeyEvent e) {
        int k = e.getKeyCode(); boolean bas = e.getAction() == KeyEvent.ACTION_DOWN;
        for (int i = 0; i < TUS.length; i++) if (TUS[i] == k) { cizer.kol.tus(1 << i, bas); return true; }
        if ((e.getSource() & InputDevice.SOURCE_GAMEPAD) == InputDevice.SOURCE_GAMEPAD || kolMu(e.getDevice())) switch (k) {
            case KeyEvent.KEYCODE_DPAD_LEFT: cizer.kol.yon(-1, 0, bas); return true;
            case KeyEvent.KEYCODE_DPAD_RIGHT: cizer.kol.yon(1, 0, bas); return true;
            case KeyEvent.KEYCODE_DPAD_UP: cizer.kol.yon(0, 1, bas); return true;
            case KeyEvent.KEYCODE_DPAD_DOWN: cizer.kol.yon(0, -1, bas); return true;
        }
        if (k == KeyEvent.KEYCODE_BACK) { if (!bas) yuzey.queueEvent(() -> { if (!Cizer.hazir() || Cekirdek.geri() == 0) runOnUiThread(() -> moveTaskToBack(true)); }); return true; }
        return super.dispatchKeyEvent(e);
    }
    @Override public boolean dispatchGenericMotionEvent(MotionEvent e) {
        if ((e.getSource() & InputDevice.SOURCE_JOYSTICK) != InputDevice.SOURCE_JOYSTICK || e.getActionMasked() != MotionEvent.ACTION_MOVE) return super.dispatchGenericMotionEvent(e);
        float lt = Math.max(e.getAxisValue(MotionEvent.AXIS_LTRIGGER), e.getAxisValue(MotionEvent.AXIS_BRAKE)), rt = Math.max(e.getAxisValue(MotionEvent.AXIS_RTRIGGER), e.getAxisValue(MotionEvent.AXIS_GAS));
        cizer.kol.cubuk(e.getAxisValue(MotionEvent.AXIS_X), -e.getAxisValue(MotionEvent.AXIS_Y), Math.round(e.getAxisValue(MotionEvent.AXIS_HAT_X)), -Math.round(e.getAxisValue(MotionEvent.AXIS_HAT_Y)), lt > 0.3f, rt > 0.3f); return true;
    }
}
