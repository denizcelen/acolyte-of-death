// Java ↔ Swift kapısı: yalnız tür çevirir, kural içermez.
#include <jni.h>
#include "kopru.h"
#define F(t, ad) JNIEXPORT t JNICALL Java_app_acolyteofdeath_oyun_Cekirdek_##ad
F(void, baslat)(JNIEnv *e, jclass c, jstring g, jstring s, jstring k, jlong t, jint tablet) {
    const char *a = (*e)->GetStringUTFChars(e, g, 0), *b = (*e)->GetStringUTFChars(e, s, 0), *d = (*e)->GetStringUTFChars(e, k, 0); ac_baslat(a, b, d, t, tablet);
    (*e)->ReleaseStringUTFChars(e, g, a); (*e)->ReleaseStringUTFChars(e, s, b); (*e)->ReleaseStringUTFChars(e, k, d);
}
F(void, olc)(JNIEnv *e, jclass c, jint en, jint boy, jint kenar, jfloatArray o) { jfloat v[6]; ac_olc(en, boy, kenar, v); (*e)->SetFloatArrayRegion(e, o, 0, 6, v); }
F(jint, adim)(JNIEnv *e, jclass c, jobject o, jint kap) { return ac_adim((*e)->GetDirectBufferAddress(e, o), kap); }
F(jint, ses)(JNIEnv *e, jclass c, jfloatArray o) { jfloat v[7]; jint n = ac_ses(v); (*e)->SetFloatArrayRegion(e, o, 0, 7, v); return n; }
F(jstring, kayitMetni)(JNIEnv *e, jclass c) { return (*e)->NewStringUTF(e, ac_kayit_metni()); }
F(void, kayitGeldi)(JNIEnv *e, jclass c, jstring s) { const char *b = (*e)->GetStringUTFChars(e, s, 0); ac_kayit_geldi(b); (*e)->ReleaseStringUTFChars(e, s, b); }
F(jint, ciz)(JNIEnv *e, jclass c, jobject k, jint kap, jobject m, jint kumeKap) { return ac_ciz((*e)->GetDirectBufferAddress(e, k), kap, (*e)->GetDirectBufferAddress(e, m), kumeKap); }
F(jint, atlaslar)(JNIEnv *e, jclass c, jobject o, jint kap) { return ac_atlaslar((*e)->GetDirectBufferAddress(e, o), kap); }
F(jstring, ad)(JNIEnv *e, jclass c, jint tur, jint no) { return (*e)->NewStringUTF(e, ac_ad(tur, no)); }
F(void, dokun)(JNIEnv *e, jclass c, jint tur, jint id, jfloat x, jfloat y) { ac_dokun(tur, id, x, y); }
F(void, kol)(JNIEnv *e, jclass c, jint b, jint x, jint y, jint yx, jint yy, jint t) { ac_kol(b, x, y, yx, yy, t); }
F(void, surum)(JNIEnv *e, jclass c, jstring s) { const char *b = (*e)->GetStringUTFChars(e, s, 0); ac_surum(b); (*e)->ReleaseStringUTFChars(e, s, b); }
F(void, arka)(JNIEnv *e, jclass c) { ac_arka(); }
F(jint, geri)(JNIEnv *e, jclass c) { return ac_geri(); }
