-- ============================================================
-- DRONE LINK
-- Türkçe PostgreSQL / Supabase Veritabanı
-- ============================================================

-- ============================================================
-- 1. PROFİLLER
-- ============================================================

CREATE TABLE IF NOT EXISTS public.profiller (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    ad_soyad TEXT NOT NULL,
    telefon TEXT,
    e_posta TEXT,
    shgm_kayit_no TEXT,
    lisans_turu TEXT,
    lisans_numarasi TEXT,
    lisans_gecerlilik_tarihi DATE,
    toplam_ucus_suresi_dakika INTEGER DEFAULT 0,
    toplam_ucus_sayisi INTEGER DEFAULT 0,
    profil_fotografi_url TEXT,
    biyografi TEXT,
    aktif BOOLEAN DEFAULT TRUE,
    olusturulma_tarihi TIMESTAMPTZ DEFAULT NOW(),
    guncellenme_tarihi TIMESTAMPTZ DEFAULT NOW()
);


-- ============================================================
-- 2. DRONELAR
-- ============================================================

CREATE TABLE IF NOT EXISTS public.dronelar (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    kullanici_id UUID NOT NULL
        REFERENCES public.profiller(id) ON DELETE CASCADE,

    marka TEXT NOT NULL,
    model TEXT NOT NULL,
    seri_numarasi TEXT,

    agirlik_gram INTEGER,
    maksimum_ucus_suresi_dakika INTEGER,
    maksimum_yatay_hiz_ms NUMERIC(8,2),
    maksimum_ruzgara_dayanim_kmh NUMERIC(8,2),

    kamera_modeli TEXT,
    kamera_cozunurlugu TEXT,
    gimbal_var BOOLEAN DEFAULT TRUE,
    engel_algilama_var BOOLEAN DEFAULT FALSE,
    gps_var BOOLEAN DEFAULT TRUE,

    resim_url TEXT,

    aktif BOOLEAN DEFAULT TRUE,
    notlar TEXT,

    olusturulma_tarihi TIMESTAMPTZ DEFAULT NOW(),
    guncellenme_tarihi TIMESTAMPTZ DEFAULT NOW()
);


-- ============================================================
-- 3. BATARYALAR
-- ============================================================

CREATE TABLE IF NOT EXISTS public.bataryalar (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    kullanici_id UUID NOT NULL
        REFERENCES public.profiller(id) ON DELETE CASCADE,

    drone_id UUID NOT NULL
        REFERENCES public.dronelar(id) ON DELETE CASCADE,

    batarya_adi TEXT,
    seri_numarasi TEXT,

    toplam_dongu_sayisi INTEGER DEFAULT 0,
    mevcut_sarj_yuzdesi NUMERIC(5,2) DEFAULT 100,
    saglik_yuzdesi NUMERIC(5,2) DEFAULT 100,
    ucus_suresi_dk NUMERIC(5,2),

    son_sarj_tarihi TIMESTAMPTZ,
    son_kullanim_tarihi TIMESTAMPTZ,

    durum TEXT DEFAULT 'Hazır',

    notlar TEXT,

    olusturulma_tarihi TIMESTAMPTZ DEFAULT NOW(),
    guncellenme_tarihi TIMESTAMPTZ DEFAULT NOW()
);


-- ============================================================
-- 4. LOKASYONLAR
-- ============================================================

CREATE TABLE IF NOT EXISTS public.lokasyonlar (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    kullanici_id UUID
        REFERENCES public.profiller(id) ON DELETE CASCADE,

    ad TEXT NOT NULL,
    aciklama TEXT,

    il TEXT,
    ilce TEXT,
    mahalle TEXT,

    enlem NUMERIC(10,7) NOT NULL,
    boylam NUMERIC(10,7) NOT NULL,

    deniz_seviyesinden_yukseklik_m NUMERIC(10,2),

    varsayilan_guvenli_irtifa_m NUMERIC(10,2),

    lokasyon_turu TEXT,

    cekim_durumu TEXT DEFAULT 'Kesfedilmedi',

    favori BOOLEAN DEFAULT FALSE,

    olusturulma_tarihi TIMESTAMPTZ DEFAULT NOW(),
    guncellenme_tarihi TIMESTAMPTZ DEFAULT NOW()
);


-- ============================================================
-- 5. TEHLİKELER / FİZİKSEL ENGELLER
-- ============================================================

CREATE TABLE IF NOT EXISTS public.tehlikeler (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    kullanici_id UUID
        REFERENCES public.profiller(id) ON DELETE CASCADE,

    lokasyon_id UUID
        REFERENCES public.lokasyonlar(id) ON DELETE CASCADE,

    tehlike_turu TEXT NOT NULL,

    aciklama TEXT,

    enlem NUMERIC(10,7),
    boylam NUMERIC(10,7),

    yukseklik_m NUMERIC(10,2),
    mesafe_m NUMERIC(10,2),

    risk_seviyesi TEXT DEFAULT 'Orta',

    kaynak TEXT,
    kaynak_url TEXT,

    pilot_tarafindan_dogrulandi BOOLEAN DEFAULT FALSE,

    aktif BOOLEAN DEFAULT TRUE,

    olusturulma_tarihi TIMESTAMPTZ DEFAULT NOW(),
    guncellenme_tarihi TIMESTAMPTZ DEFAULT NOW()
);


-- ============================================================
-- 6. KALKIŞ / İNİŞ NOKTALARI
-- ============================================================

CREATE TABLE IF NOT EXISTS public.kalkis_inis_noktalari (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    kullanici_id UUID
        REFERENCES public.profiller(id) ON DELETE CASCADE,

    lokasyon_id UUID
        REFERENCES public.lokasyonlar(id) ON DELETE CASCADE,

    ad TEXT NOT NULL,

    nokta_turu TEXT NOT NULL,

    enlem NUMERIC(10,7) NOT NULL,
    boylam NUMERIC(10,7) NOT NULL,

    arazi_yuksekligi_m NUMERIC(10,2),

    aciklama TEXT,

    uygunluk_durumu TEXT DEFAULT 'Bilinmiyor',

    fotograf_url TEXT,

    aktif BOOLEAN DEFAULT TRUE,

    olusturulma_tarihi TIMESTAMPTZ DEFAULT NOW()
);


-- ============================================================
-- 7. HAVA DURUMU KAYITLARI
-- ============================================================

CREATE TABLE IF NOT EXISTS public.hava_durumu_kayitlari (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    kullanici_id UUID
        REFERENCES public.profiller(id) ON DELETE CASCADE,

    lokasyon_id UUID
        REFERENCES public.lokasyonlar(id) ON DELETE CASCADE,

    tarih_saat TIMESTAMPTZ NOT NULL,

    sicaklik_c NUMERIC(6,2),
    hissedilen_sicaklik_c NUMERIC(6,2),

    ruzgar_hizi_kmh NUMERIC(8,2),
    ruzgar_yonu_derece NUMERIC(8,2),
    ruzgar_yonu TEXT,

    hamleli_ruzgari_kmh NUMERIC(8,2),

    nem_yuzdesi NUMERIC(5,2),
    yagis_ihtimali_yuzde NUMERIC(5,2),
    yagis_mm NUMERIC(8,2),

    gorus_mesafesi_km NUMERIC(8,2),

    bulutluluk_yuzde NUMERIC(5,2),

    basinc_hpa NUMERIC(8,2),

    hava_durumu TEXT,
    kaynak TEXT,

    olusturulma_tarihi TIMESTAMPTZ DEFAULT NOW()
);


-- ============================================================
-- 8. HAVA SAHASI / NOTAM UYARILARI
-- ============================================================

CREATE TABLE IF NOT EXISTS public.hava_sahasi_uyarilari (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    lokasyon_id UUID
        REFERENCES public.lokasyonlar(id) ON DELETE CASCADE,

    kullanici_id UUID
        REFERENCES public.profiller(id) ON DELETE CASCADE,

    uyari_turu TEXT NOT NULL,

    baslik TEXT NOT NULL,
    aciklama TEXT,

    kaynak TEXT,
    kaynak_url TEXT,

    baslangic_tarihi TIMESTAMPTZ,
    bitis_tarihi TIMESTAMPTZ,

    merkez_enlem NUMERIC(10,7),
    merkez_boylam NUMERIC(10,7),

    yaricap_m NUMERIC(12,2),

    minimum_irtifa_m NUMERIC(10,2),
    maksimum_irtifa_m NUMERIC(10,2),

    aktif BOOLEAN DEFAULT TRUE,

    olusturulma_tarihi TIMESTAMPTZ DEFAULT NOW()
);


-- ============================================================
-- 9. RİSK DEĞERLENDİRMELERİ
-- ============================================================

CREATE TABLE IF NOT EXISTS public.risk_degerlendirmeleri (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    kullanici_id UUID
        REFERENCES public.profiller(id) ON DELETE CASCADE,

    lokasyon_id UUID
        REFERENCES public.lokasyonlar(id) ON DELETE CASCADE,

    hava_riski TEXT,
    ruzgar_riski TEXT,
    yagis_riski TEXT,
    gorus_riski TEXT,

    hava_sahasi_riski TEXT,
    engel_riski TEXT,
    insan_yogunlugu_riski TEXT,
    arazi_riski TEXT,
    gps_riski TEXT,

    toplam_risk TEXT,

    risk_puani INTEGER,

    analiz_notu TEXT,

    analiz_tarihi TIMESTAMPTZ DEFAULT NOW()
);


-- ============================================================
-- 10. UÇUŞ PLANLARI
-- ============================================================

CREATE TABLE IF NOT EXISTS public.ucus_planlari (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    kullanici_id UUID NOT NULL
        REFERENCES public.profiller(id) ON DELETE CASCADE,

    drone_id UUID
        REFERENCES public.dronelar(id) ON DELETE SET NULL,

    lokasyon_id UUID
        REFERENCES public.lokasyonlar(id) ON DELETE SET NULL,

    ad TEXT NOT NULL,

    aciklama TEXT,

    plan_turu TEXT DEFAULT 'Manuel',

    durum TEXT DEFAULT 'Taslak',

    planlanan_baslangic TIMESTAMPTZ,
    planlanan_bitis TIMESTAMPTZ,

    maksimum_irtifa_m NUMERIC(10,2),
    maksimum_hiz_ms NUMERIC(8,2),

    terrain_follow BOOLEAN DEFAULT FALSE,

    grid_acisi_derece NUMERIC(8,2),

    varsayilan_gimbal_acisi NUMERIC(8,2),

    tahmini_ucus_suresi_dakika INTEGER,

    tahmini_batarya_sayisi INTEGER,

    guvenlik_rezervi_yuzde NUMERIC(5,2) DEFAULT 30,

    notlar TEXT,

    olusturulma_tarihi TIMESTAMPTZ DEFAULT NOW(),
    guncellenme_tarihi TIMESTAMPTZ DEFAULT NOW()
);


-- ============================================================
-- 11. WAYPOINT / YOL NOKTALARI
-- ============================================================

CREATE TABLE IF NOT EXISTS public.yol_noktalari (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    kullanici_id UUID NOT NULL
        REFERENCES public.profiller(id) ON DELETE CASCADE,

    ucus_plani_id UUID NOT NULL
        REFERENCES public.ucus_planlari(id) ON DELETE CASCADE,

    sira_no INTEGER NOT NULL,

    ad TEXT,

    enlem NUMERIC(10,7) NOT NULL,
    boylam NUMERIC(10,7) NOT NULL,

    irtifa_m NUMERIC(10,2),

    hiz_ms NUMERIC(8,2),

    gimbal_acisi NUMERIC(8,2),

    yon_derece NUMERIC(8,2),

    bekleme_suresi_saniye INTEGER DEFAULT 0,

    donus_noktasi BOOLEAN DEFAULT FALSE,

    acil_inis_noktasi BOOLEAN DEFAULT FALSE,

    notlar TEXT,

    olusturulma_tarihi TIMESTAMPTZ DEFAULT NOW()
);


-- ============================================================
-- 12. KONTROL LİSTESİ ŞABLONLARI
-- ============================================================

CREATE TABLE IF NOT EXISTS public.kontrol_listesi_sablonlari (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    kullanici_id UUID
        REFERENCES public.profiller(id) ON DELETE CASCADE,

    ad TEXT NOT NULL,

    aciklama TEXT,

    kategori TEXT,

    aktif BOOLEAN DEFAULT TRUE,

    olusturulma_tarihi TIMESTAMPTZ DEFAULT NOW()
);


-- ============================================================
-- 13. KONTROL LİSTESİ MADDELERİ
-- ============================================================

CREATE TABLE IF NOT EXISTS public.kontrol_listesi_maddeleri (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    sablon_id UUID NOT NULL
        REFERENCES public.kontrol_listesi_sablonlari(id) ON DELETE CASCADE,

    sira_no INTEGER NOT NULL,

    kategori TEXT NOT NULL,

    madde TEXT NOT NULL,

    zorunlu BOOLEAN DEFAULT TRUE,

    aciklama TEXT,

    aktif BOOLEAN DEFAULT TRUE
);


-- ============================================================
-- 14. UÇUŞ KONTROL SONUÇLARI
-- ============================================================

CREATE TABLE IF NOT EXISTS public.ucus_kontrol_sonuclari (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    kullanici_id UUID NOT NULL
        REFERENCES public.profiller(id) ON DELETE CASCADE,

    ucus_plani_id UUID
        REFERENCES public.ucus_planlari(id) ON DELETE CASCADE,

    madde_id UUID
        REFERENCES public.kontrol_listesi_maddeleri(id) ON DELETE CASCADE,

    tamamlandi BOOLEAN DEFAULT FALSE,

    notlar TEXT,

    tamamlanma_tarihi TIMESTAMPTZ
);


-- ============================================================
-- 15. UÇUŞLAR
-- ============================================================

CREATE TABLE IF NOT EXISTS public.ucuslar (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    kullanici_id UUID NOT NULL
        REFERENCES public.profiller(id) ON DELETE CASCADE,

    drone_id UUID
        REFERENCES public.dronelar(id) ON DELETE SET NULL,

    lokasyon_id UUID
        REFERENCES public.lokasyonlar(id) ON DELETE SET NULL,

    ucus_plani_id UUID
        REFERENCES public.ucus_planlari(id) ON DELETE SET NULL,

    batarya_id UUID
        REFERENCES public.bataryalar(id) ON DELETE SET NULL,

    tarih DATE NOT NULL DEFAULT CURRENT_DATE,

    baslangic_zamani TIMESTAMPTZ,
    bitis_zamani TIMESTAMPTZ,

    toplam_sure_dakika INTEGER,

    maksimum_irtifa_m NUMERIC(10,2),
    maksimum_hiz_ms NUMERIC(8,2),

    toplam_mesafe_m NUMERIC(12,2),

    baslangic_batarya_yuzde NUMERIC(5,2),
    bitis_batarya_yuzde NUMERIC(5,2),

    kullanilan_batarya_sayisi INTEGER,

    durum TEXT DEFAULT 'Planlandı',

    basarili BOOLEAN,

    pilot_notlari TEXT,

    checklist_tamamlandi BOOLEAN DEFAULT FALSE,

    risk_degerlendirmesi_id UUID
        REFERENCES public.risk_degerlendirmeleri(id) ON DELETE SET NULL,

    olusturulma_tarihi TIMESTAMPTZ DEFAULT NOW()
);


-- ============================================================
-- 16. ÇEKİM LİSTELERİ
-- ============================================================

CREATE TABLE IF NOT EXISTS public.cekim_listeleri (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    kullanici_id UUID NOT NULL
        REFERENCES public.profiller(id) ON DELETE CASCADE,

    lokasyon_id UUID
        REFERENCES public.lokasyonlar(id) ON DELETE SET NULL,

    ucus_plani_id UUID
        REFERENCES public.ucus_planlari(id) ON DELETE SET NULL,

    ad TEXT NOT NULL,

    aciklama TEXT,

    hedef_sure_dakika INTEGER,

    cekim_turu TEXT,

    durum TEXT DEFAULT 'Taslak',

    olusturulma_tarihi TIMESTAMPTZ DEFAULT NOW(),
    guncellenme_tarihi TIMESTAMPTZ DEFAULT NOW()
);


-- ============================================================
-- 17. ÇEKİMLER / SHOTLAR
-- ============================================================

CREATE TABLE IF NOT EXISTS public.cekimler (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    kullanici_id UUID NOT NULL
        REFERENCES public.profiller(id) ON DELETE CASCADE,

    cekim_listesi_id UUID NOT NULL
        REFERENCES public.cekim_listeleri(id) ON DELETE CASCADE,

    sira_no INTEGER NOT NULL,

    ad TEXT NOT NULL,

    cekim_turu TEXT,

    aciklama TEXT,

    baslangic_irtifasi_m NUMERIC(10,2),
    bitis_irtifasi_m NUMERIC(10,2),

    hiz_ms NUMERIC(8,2),

    gimbal_baslangic NUMERIC(8,2),
    gimbal_bitis NUMERIC(8,2),

    yon_derece NUMERIC(8,2),

    sure_saniye INTEGER,

    orbit_yaricapi_m NUMERIC(10,2),

    orbit_derecesi NUMERIC(8,2),

    tamamlandi BOOLEAN DEFAULT FALSE,

    tekrar_gerekli BOOLEAN DEFAULT FALSE,

    notlar TEXT,

    olusturulma_tarihi TIMESTAMPTZ DEFAULT NOW()
);


-- ============================================================
-- 18. MEDYA DOSYALARI
-- ============================================================

CREATE TABLE IF NOT EXISTS public.medya_dosyalari (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    kullanici_id UUID NOT NULL
        REFERENCES public.profiller(id) ON DELETE CASCADE,

    ucus_id UUID
        REFERENCES public.ucuslar(id) ON DELETE SET NULL,

    cekim_id UUID
        REFERENCES public.cekimler(id) ON DELETE SET NULL,

    lokasyon_id UUID
        REFERENCES public.lokasyonlar(id) ON DELETE SET NULL,

    dosya_adi TEXT NOT NULL,

    dosya_turu TEXT,

    dosya_url TEXT NOT NULL,

    onizleme_url TEXT,

    dosya_boyutu_bytes BIGINT,

    mime_turu TEXT,

    cekim_tarihi TIMESTAMPTZ,

    favori BOOLEAN DEFAULT FALSE,

    portfoyde_goster BOOLEAN DEFAULT FALSE,

    aciklama TEXT,

    olusturulma_tarihi TIMESTAMPTZ DEFAULT NOW()
);


-- ============================================================
-- 19. PORTFÖYLER
-- ============================================================

CREATE TABLE IF NOT EXISTS public.portfoyler (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    kullanici_id UUID NOT NULL
        REFERENCES public.profiller(id) ON DELETE CASCADE,

    baslik TEXT NOT NULL,

    aciklama TEXT,

    kapak_fotografi_url TEXT,

    slug TEXT UNIQUE,

    herkese_acik BOOLEAN DEFAULT FALSE,
    
    goruntulenme_sayisi INTEGER DEFAULT 0,

    aktif BOOLEAN DEFAULT TRUE,

    olusturulma_tarihi TIMESTAMPTZ DEFAULT NOW(),
    guncellenme_tarihi TIMESTAMPTZ DEFAULT NOW()
);


-- ============================================================
-- 20. PORTFÖY MEDYA İLİŞKİSİ
-- ============================================================

CREATE TABLE IF NOT EXISTS public.portfoy_medyalari (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    portfoy_id UUID NOT NULL
        REFERENCES public.portfoyler(id) ON DELETE CASCADE,

    medya_id UUID NOT NULL
        REFERENCES public.medya_dosyalari(id) ON DELETE CASCADE,

    sira_no INTEGER DEFAULT 0,

    baslik TEXT,

    aciklama TEXT,

    olusturulma_tarihi TIMESTAMPTZ DEFAULT NOW(),

    UNIQUE(portfoy_id, medya_id)
);


-- ============================================================
-- 21. İNDEKSLER
-- ============================================================

CREATE INDEX IF NOT EXISTS idx_dronelar_kullanici
ON public.dronelar(kullanici_id);

CREATE INDEX IF NOT EXISTS idx_bataryalar_kullanici
ON public.bataryalar(kullanici_id);

CREATE INDEX IF NOT EXISTS idx_bataryalar_drone
ON public.bataryalar(drone_id);

CREATE INDEX IF NOT EXISTS idx_lokasyonlar_kullanici
ON public.lokasyonlar(kullanici_id);

CREATE INDEX IF NOT EXISTS idx_tehlikeler_lokasyon
ON public.tehlikeler(lokasyon_id);

CREATE INDEX IF NOT EXISTS idx_hava_durumu_lokasyon
ON public.hava_durumu_kayitlari(lokasyon_id);

CREATE INDEX IF NOT EXISTS idx_hava_sahasi_lokasyon
ON public.hava_sahasi_uyarilari(lokasyon_id);

CREATE INDEX IF NOT EXISTS idx_ucus_planlari_kullanici
ON public.ucus_planlari(kullanici_id);

CREATE INDEX IF NOT EXISTS idx_yol_noktalari_plan
ON public.yol_noktalari(ucus_plani_id);

CREATE INDEX IF NOT EXISTS idx_ucuslar_kullanici
ON public.ucuslar(kullanici_id);

CREATE INDEX IF NOT EXISTS idx_ucuslar_lokasyon
ON public.ucuslar(lokasyon_id);

CREATE INDEX IF NOT EXISTS idx_cekim_listeleri_lokasyon
ON public.cekim_listeleri(lokasyon_id);

CREATE INDEX IF NOT EXISTS idx_cekimler_liste
ON public.cekimler(cekim_listesi_id);

CREATE INDEX IF NOT EXISTS idx_medya_kullanici
ON public.medya_dosyalari(kullanici_id);

CREATE INDEX IF NOT EXISTS idx_medya_lokasyon
ON public.medya_dosyalari(lokasyon_id);

CREATE INDEX IF NOT EXISTS idx_portfoy_kullanici
ON public.portfoyler(kullanici_id);


-- ============================================================
-- 22. GÜNCELLENME TARİHİ TRIGGER'I
-- ============================================================

CREATE OR REPLACE FUNCTION public.guncellenme_tarihini_yenile()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.guncellenme_tarihi = NOW();
    RETURN NEW;
END;
$$;


DROP TRIGGER IF EXISTS trg_profiller_guncelleme
ON public.profiller;

CREATE TRIGGER trg_profiller_guncelleme
BEFORE UPDATE ON public.profiller
FOR EACH ROW
EXECUTE FUNCTION public.guncellenme_tarihini_yenile();


DROP TRIGGER IF EXISTS trg_dronelar_guncelleme
ON public.dronelar;

CREATE TRIGGER trg_dronelar_guncelleme
BEFORE UPDATE ON public.dronelar
FOR EACH ROW
EXECUTE FUNCTION public.guncellenme_tarihini_yenile();


DROP TRIGGER IF EXISTS trg_bataryalar_guncelleme
ON public.bataryalar;

CREATE TRIGGER trg_bataryalar_guncelleme
BEFORE UPDATE ON public.bataryalar
FOR EACH ROW
EXECUTE FUNCTION public.guncellenme_tarihini_yenile();


DROP TRIGGER IF EXISTS trg_lokasyonlar_guncelleme
ON public.lokasyonlar;

CREATE TRIGGER trg_lokasyonlar_guncelleme
BEFORE UPDATE ON public.lokasyonlar
FOR EACH ROW
EXECUTE FUNCTION public.guncellenme_tarihini_yenile();


DROP TRIGGER IF EXISTS trg_tehlikeler_guncelleme
ON public.tehlikeler;

CREATE TRIGGER trg_tehlikeler_guncelleme
BEFORE UPDATE ON public.tehlikeler
FOR EACH ROW
EXECUTE FUNCTION public.guncellenme_tarihini_yenile();


DROP TRIGGER IF EXISTS trg_ucus_planlari_guncelleme
ON public.ucus_planlari;

CREATE TRIGGER trg_ucus_planlari_guncelleme
BEFORE UPDATE ON public.ucus_planlari
FOR EACH ROW
EXECUTE FUNCTION public.guncellenme_tarihini_yenile();


DROP TRIGGER IF EXISTS trg_cekim_listeleri_guncelleme
ON public.cekim_listeleri;

CREATE TRIGGER trg_cekim_listeleri_guncelleme
BEFORE UPDATE ON public.cekim_listeleri
FOR EACH ROW
EXECUTE FUNCTION public.guncellenme_tarihini_yenile();


DROP TRIGGER IF EXISTS trg_portfoyler_guncelleme
ON public.portfoyler;

CREATE TRIGGER trg_portfoyler_guncelleme
BEFORE UPDATE ON public.portfoyler
FOR EACH ROW
EXECUTE FUNCTION public.guncellenme_tarihini_yenile();


-- ============================================================
-- 23. RLS AKTİFLEŞTİRME
-- ============================================================

ALTER TABLE public.profiller ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.dronelar ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bataryalar ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lokasyonlar ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tehlikeler ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.kalkis_inis_noktalari ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hava_durumu_kayitlari ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hava_sahasi_uyarilari ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.risk_degerlendirmeleri ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ucus_planlari ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.yol_noktalari ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.kontrol_listesi_sablonlari ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.kontrol_listesi_maddeleri ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ucus_kontrol_sonuclari ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ucuslar ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cekim_listeleri ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cekimler ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.medya_dosyalari ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.portfoyler ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.portfoy_medyalari ENABLE ROW LEVEL SECURITY;


-- ============================================================
-- 24. PROFİL RLS
-- ============================================================

CREATE POLICY "Herkes profilleri gorebilir"
ON public.profiller
FOR SELECT
USING (true);

CREATE POLICY "Kullanici kendi profilini olusturabilir"
ON public.profiller
FOR INSERT
WITH CHECK (auth.uid() = id);

CREATE POLICY "Kullanici kendi profilini guncelleyebilir"
ON public.profiller
FOR UPDATE
USING (auth.uid() = id)
WITH CHECK (auth.uid() = id);


-- ============================================================
-- 25. SAHİPLİK RLS POLİTİKALARI
-- ============================================================

CREATE POLICY "Kullanici kendi dronelarini gorebilir"
ON public.dronelar
FOR SELECT
USING (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici drone ekleyebilir"
ON public.dronelar
FOR INSERT
WITH CHECK (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici kendi dronelarini guncelleyebilir"
ON public.dronelar
FOR UPDATE
USING (auth.uid() = kullanici_id)
WITH CHECK (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici kendi dronelarini silebilir"
ON public.dronelar
FOR DELETE
USING (auth.uid() = kullanici_id);


CREATE POLICY "Kullanici kendi bataryalarini gorebilir"
ON public.bataryalar
FOR SELECT
USING (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici batarya ekleyebilir"
ON public.bataryalar
FOR INSERT
WITH CHECK (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici kendi bataryalarini guncelleyebilir"
ON public.bataryalar
FOR UPDATE
USING (auth.uid() = kullanici_id)
WITH CHECK (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici kendi bataryalarini silebilir"
ON public.bataryalar
FOR DELETE
USING (auth.uid() = kullanici_id);


CREATE POLICY "Kullanici kendi lokasyonlarini gorebilir"
ON public.lokasyonlar
FOR SELECT
USING (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici lokasyon ekleyebilir"
ON public.lokasyonlar
FOR INSERT
WITH CHECK (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici kendi lokasyonlarini guncelleyebilir"
ON public.lokasyonlar
FOR UPDATE
USING (auth.uid() = kullanici_id)
WITH CHECK (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici kendi lokasyonlarini silebilir"
ON public.lokasyonlar
FOR DELETE
USING (auth.uid() = kullanici_id);


CREATE POLICY "Kullanici kendi tehlikelerini gorebilir"
ON public.tehlikeler
FOR SELECT
USING (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici tehlike ekleyebilir"
ON public.tehlikeler
FOR INSERT
WITH CHECK (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici kendi tehlikelerini guncelleyebilir"
ON public.tehlikeler
FOR UPDATE
USING (auth.uid() = kullanici_id)
WITH CHECK (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici kendi tehlikelerini silebilir"
ON public.tehlikeler
FOR DELETE
USING (auth.uid() = kullanici_id);


CREATE POLICY "Kullanici kendi kalkis noktalarini gorebilir"
ON public.kalkis_inis_noktalari
FOR SELECT
USING (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici kalkis noktasi ekleyebilir"
ON public.kalkis_inis_noktalari
FOR INSERT
WITH CHECK (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici kendi kalkis noktalarini guncelleyebilir"
ON public.kalkis_inis_noktalari
FOR UPDATE
USING (auth.uid() = kullanici_id)
WITH CHECK (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici kendi kalkis noktalarini silebilir"
ON public.kalkis_inis_noktalari
FOR DELETE
USING (auth.uid() = kullanici_id);


CREATE POLICY "Kullanici kendi hava verisini gorebilir"
ON public.hava_durumu_kayitlari
FOR SELECT
USING (auth.uid() = kullanici_id);

CREATE POLICY "Hava verisi eklenebilir"
ON public.hava_durumu_kayitlari
FOR INSERT
WITH CHECK (auth.uid() = kullanici_id);


CREATE POLICY "Kullanici kendi hava sahasi uyarilarini gorebilir"
ON public.hava_sahasi_uyarilari
FOR SELECT
USING (auth.uid() = kullanici_id);


CREATE POLICY "Kullanici kendi risk analizlerini gorebilir"
ON public.risk_degerlendirmeleri
FOR SELECT
USING (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici risk analizi ekleyebilir"
ON public.risk_degerlendirmeleri
FOR INSERT
WITH CHECK (auth.uid() = kullanici_id);


CREATE POLICY "Kullanici kendi ucus planlarini gorebilir"
ON public.ucus_planlari
FOR SELECT
USING (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici ucus plani ekleyebilir"
ON public.ucus_planlari
FOR INSERT
WITH CHECK (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici kendi ucus planini guncelleyebilir"
ON public.ucus_planlari
FOR UPDATE
USING (auth.uid() = kullanici_id)
WITH CHECK (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici kendi ucus planini silebilir"
ON public.ucus_planlari
FOR DELETE
USING (auth.uid() = kullanici_id);


CREATE POLICY "Kullanici kendi yol noktalarini gorebilir"
ON public.yol_noktalari
FOR SELECT
USING (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici yol noktasi ekleyebilir"
ON public.yol_noktalari
FOR INSERT
WITH CHECK (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici kendi yol noktasini guncelleyebilir"
ON public.yol_noktalari
FOR UPDATE
USING (auth.uid() = kullanici_id)
WITH CHECK (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici kendi yol noktasini silebilir"
ON public.yol_noktalari
FOR DELETE
USING (auth.uid() = kullanici_id);


-- ============================================================
-- 26. CHECKLIST RLS
-- ============================================================

CREATE POLICY "Kullanici kendi checklist sablonlarini gorebilir"
ON public.kontrol_listesi_sablonlari
FOR SELECT
USING (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici checklist sablonu ekleyebilir"
ON public.kontrol_listesi_sablonlari
FOR INSERT
WITH CHECK (auth.uid() = kullanici_id);

CREATE POLICY "Checklist maddelerini gorebilir"
ON public.kontrol_listesi_maddeleri
FOR SELECT
USING (
    EXISTS (
        SELECT 1
        FROM public.kontrol_listesi_sablonlari s
        WHERE s.id = sablon_id
        AND s.kullanici_id = auth.uid()
    )
);


CREATE POLICY "Kullanici kendi checklist sonuclarini gorebilir"
ON public.ucus_kontrol_sonuclari
FOR SELECT
USING (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici checklist sonucu ekleyebilir"
ON public.ucus_kontrol_sonuclari
FOR INSERT
WITH CHECK (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici checklist sonucunu guncelleyebilir"
ON public.ucus_kontrol_sonuclari
FOR UPDATE
USING (auth.uid() = kullanici_id)
WITH CHECK (auth.uid() = kullanici_id);


-- ============================================================
-- 27. UÇUŞ RLS
-- ============================================================

CREATE POLICY "Kullanici kendi ucuslarini gorebilir"
ON public.ucuslar
FOR SELECT
USING (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici ucus ekleyebilir"
ON public.ucuslar
FOR INSERT
WITH CHECK (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici kendi ucusunu guncelleyebilir"
ON public.ucuslar
FOR UPDATE
USING (auth.uid() = kullanici_id)
WITH CHECK (auth.uid() = kullanici_id);


-- ============================================================
-- 28. ÇEKİM RLS
-- ============================================================

CREATE POLICY "Kullanici kendi cekim listelerini gorebilir"
ON public.cekim_listeleri
FOR SELECT
USING (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici cekim listesi ekleyebilir"
ON public.cekim_listeleri
FOR INSERT
WITH CHECK (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici kendi cekim listesini guncelleyebilir"
ON public.cekim_listeleri
FOR UPDATE
USING (auth.uid() = kullanici_id)
WITH CHECK (auth.uid() = kullanici_id);


CREATE POLICY "Kullanici kendi cekimlerini gorebilir"
ON public.cekimler
FOR SELECT
USING (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici cekim ekleyebilir"
ON public.cekimler
FOR INSERT
WITH CHECK (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici kendi cekimini guncelleyebilir"
ON public.cekimler
FOR UPDATE
USING (auth.uid() = kullanici_id)
WITH CHECK (auth.uid() = kullanici_id);


-- ============================================================
-- 29. MEDYA RLS
-- ============================================================

CREATE POLICY "Kullanici kendi medyalarini gorebilir"
ON public.medya_dosyalari
FOR SELECT
USING (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici medya ekleyebilir"
ON public.medya_dosyalari
FOR INSERT
WITH CHECK (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici kendi medyasini guncelleyebilir"
ON public.medya_dosyalari
FOR UPDATE
USING (auth.uid() = kullanici_id)
WITH CHECK (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici kendi medyasini silebilir"
ON public.medya_dosyalari
FOR DELETE
USING (auth.uid() = kullanici_id);


-- ============================================================
-- 30. PORTFÖY RLS
-- ============================================================

CREATE POLICY "Herkese acik portfoyler gorulebilir"
ON public.portfoyler
FOR SELECT
USING (
    herkese_acik = TRUE
    OR auth.uid() = kullanici_id
);

CREATE POLICY "Kullanici portfoy ekleyebilir"
ON public.portfoyler
FOR INSERT
WITH CHECK (auth.uid() = kullanici_id);

CREATE POLICY "Kullanici kendi portfoyunu guncelleyebilir"
ON public.portfoyler
FOR UPDATE
USING (auth.uid() = kullanici_id)
WITH CHECK (auth.uid() = kullanici_id);


CREATE POLICY "Portfoy medyalari gorulebilir"
ON public.portfoy_medyalari
FOR SELECT
USING (
    EXISTS (
        SELECT 1
        FROM public.portfoyler p
        WHERE p.id = portfoy_id
        AND (
            p.herkese_acik = TRUE
            OR p.kullanici_id = auth.uid()
        )
    )
);

CREATE POLICY "Kullanici portfoy medyasi ekleyebilir"
ON public.portfoy_medyalari
FOR INSERT
WITH CHECK (
    EXISTS (
        SELECT 1
        FROM public.portfoyler p
        WHERE p.id = portfoy_id
        AND p.kullanici_id = auth.uid()
    )
);


-- ============================================================
-- 31. YENİ KULLANICI OLUŞUNCA PROFİL OLUŞTURMA
-- ============================================================

CREATE OR REPLACE FUNCTION public.yeni_kullanici_profili_olustur()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN

    INSERT INTO public.profiller (
        id,
        ad_soyad,
        e_posta
    )
    VALUES (
        NEW.id,
        COALESCE(
            NEW.raw_user_meta_data ->> 'full_name',
            NEW.email
        ),
        NEW.email
    );

    RETURN NEW;

END;
$$;


DROP TRIGGER IF EXISTS yeni_kullanici_profili
ON auth.users;

CREATE TRIGGER yeni_kullanici_profili
AFTER INSERT ON auth.users
FOR EACH ROW
EXECUTE FUNCTION public.yeni_kullanici_profili_olustur();


-- ============================================================
-- 32. BAŞLANGIÇ CHECKLIST ŞABLONU
-- ============================================================

INSERT INTO public.kontrol_listesi_sablonlari
(
    ad,
    aciklama,
    kategori,
    aktif
)
SELECT
    'Standart İHA Uçuş Öncesi Kontrol Listesi',
    'Uçuş öncesi temel drone ve saha kontrol listesi.',
    'Uçuş Öncesi',
    TRUE
WHERE NOT EXISTS (
    SELECT 1
    FROM public.kontrol_listesi_sablonlari
    WHERE ad = 'Standart İHA Uçuş Öncesi Kontrol Listesi'
);


-- ============================================================
-- 33. KONTROL LİSTESİ MADDELERİ
-- ============================================================

INSERT INTO public.kontrol_listesi_maddeleri
(
    sablon_id,
    sira_no,
    kategori,
    madde,
    zorunlu
)
SELECT
    s.id,
    v.sira_no,
    v.kategori,
    v.madde,
    TRUE
FROM public.kontrol_listesi_sablonlari s
CROSS JOIN (
    VALUES
    (1, 'Drone', 'Pervaneler fiziksel olarak kontrol edildi.'),
    (2, 'Drone', 'Motorlar kontrol edildi.'),
    (3, 'Drone', 'Gövde ve kollar kontrol edildi.'),
    (4, 'Batarya', 'Batarya fiziksel olarak kontrol edildi.'),
    (5, 'Batarya', 'Batarya şarj seviyesi kontrol edildi.'),
    (6, 'Kumanda', 'Kumanda batarya seviyesi kontrol edildi.'),
    (7, 'GPS', 'GPS/GNSS bağlantısı kontrol edildi.'),
    (8, 'GPS', 'Home Point kontrol edildi.'),
    (9, 'Sistem', 'RTH ayarı kontrol edildi.'),
    (10, 'Sistem', 'Pusula durumu kontrol edildi.'),
    (11, 'Sistem', 'IMU durumu kontrol edildi.'),
    (12, 'Kamera', 'Lens temizliği kontrol edildi.'),
    (13, 'Kamera', 'SD kart kontrol edildi.'),
    (14, 'Hava', 'Rüzgar hızı kontrol edildi.'),
    (15, 'Hava', 'Rüzgar yönü kontrol edildi.'),
    (16, 'Hava', 'Yağış ihtimali kontrol edildi.'),
    (17, 'Saha', 'Kalkış alanı kontrol edildi.'),
    (18, 'Saha', 'İnsan yoğunluğu kontrol edildi.'),
    (19, 'Saha', 'Fiziksel engeller kontrol edildi.'),
    (20, 'Saha', 'Enerji hatları kontrol edildi.'),
    (21, 'Saha', 'Acil iniş noktası belirlendi.'),
    (22, 'Hava Sahası', 'Hava sahası/kısıtlamalar kontrol edildi.'),
    (23, 'Uçuş', 'Uçuş planı kontrol edildi.'),
    (24, 'Uçuş', 'Batarya dönüş rezervi kontrol edildi.')
) AS v(sira_no, kategori, madde)
WHERE s.ad = 'Standart İHA Uçuş Öncesi Kontrol Listesi'
AND NOT EXISTS (
    SELECT 1
    FROM public.kontrol_listesi_maddeleri m
    WHERE m.sablon_id = s.id
);

-- Portföy Görüntülenme Sayısını Artırma (RPC)
CREATE OR REPLACE FUNCTION increment_portfolio_view(p_id UUID)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  UPDATE public.portfoyler
  SET goruntulenme_sayisi = COALESCE(goruntulenme_sayisi, 0) + 1
  WHERE id = p_id;
END;
$$;