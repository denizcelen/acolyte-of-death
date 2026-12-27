#pragma once
#include <stdint.h>
// Swift tarafı (Kopru.swift). Hepsi çizim iş parçacığından çağrılır.
void ac_baslat(const char *gorsel, const char *surum, const char *klasor, int64_t tohum, int32_t tablet);
void ac_olc(int32_t en, int32_t boy, int32_t kenar, float *cikti);
int32_t ac_adim(int32_t *olay, int32_t kap);
int32_t ac_ses(float *cikti);
const char *ac_kayit_metni(void);
void ac_kayit_geldi(const char *s);
int32_t ac_ciz(float *kose, int32_t kap, int32_t *kume, int32_t kumeKap);
int32_t ac_atlaslar(int32_t *no, int32_t kap);
const char *ac_ad(int32_t tur, int32_t no);
void ac_dokun(int32_t tur, int32_t id, float x, float y);
void ac_kol(int32_t bagli, int32_t x, int32_t y, int32_t yx, int32_t yy, int32_t tus);
void ac_surum(const char *s);
void ac_arka(void);
int32_t ac_geri(void);
