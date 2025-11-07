
-- OBS ÇEKİRDEĞİ - LİSE FEN BİLİMLERİ 
-- 5 Öğrenci: Ali Yavuz, Zeynep Eren, Emre Kaya, Elif Şahin, Can Öztürk
-- 4 Hoca: Ahmet Yılmaz (Mat), Ayşe Kara (Fiz), Mehmet Demir (Kim), Fatma Çelik (Biy)


-- 1. ŞEMA
DROP TABLE IF EXISTS ogrenci_dersleri, ogrenciler, dersler, ogretmenler, bolumler CASCADE;

CREATE TABLE bolumler (
    bolum_id SERIAL PRIMARY KEY,
    bolum_adi VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE ogretmenler (
    ogretmen_id SERIAL PRIMARY KEY,
    ad VARCHAR(50) NOT NULL,
    soyad VARCHAR(50) NOT NULL,
    unvan VARCHAR(30) DEFAULT 'Öğretmen',
    bolum_id INT REFERENCES bolumler(bolum_id) ON DELETE SET NULL
);

CREATE TABLE dersler (
    ders_id SERIAL PRIMARY KEY,
    ders_kodu VARCHAR(10) NOT NULL UNIQUE,
    ders_adi VARCHAR(100) NOT NULL,
    kredi INT NOT NULL CHECK (kredi > 0),
    ogretmen_id INT REFERENCES ogretmenler(ogretmen_id) ON DELETE SET NULL
);

CREATE TABLE ogrenciler (
    ogrenci_id SERIAL PRIMARY KEY,
    ogrenci_no VARCHAR(10) NOT NULL UNIQUE,
    ad VARCHAR(50) NOT NULL,
    soyad VARCHAR(50) NOT NULL,
    sinif INT CHECK (sinif BETWEEN 9 AND 12),
    bolum_id INT REFERENCES bolumler(bolum_id) ON DELETE SET NULL
);

CREATE TABLE ogrenci_dersleri (
    kayit_id SERIAL PRIMARY KEY,
    ogrenci_id INT REFERENCES ogrenciler(ogrenci_id) ON DELETE CASCADE,
    ders_id INT REFERENCES dersler(ders_id) ON DELETE CASCADE,
    vize_notu NUMERIC(5,2) CHECK (vize_notu BETWEEN 0 AND 100),
    final_notu NUMERIC(5,2) CHECK (final_notu BETWEEN 0 AND 100),
    yil INT NOT NULL,
    donem INT NOT NULL CHECK (donem IN (1, 2)),
    UNIQUE(ogrenci_id, ders_id, yil, donem)
);

select * from dersler where ders_adi='Matematik'

select * from bolumler where bolum_adi='Fen Bilimleri'

select ad,soyad from ogretmenler where bolum_id in (1,2)

--Her bolumdeki ogrenci sayisini hesaplama
select b.bolum_adi, count(o.bolum_id ) as Ogrenci_Sayisi from ogrenciler o inner join bolumler b on o.bolum_id=b.bolum_id 
group by b.bolum_adi 

--	Bir öğrencinin aldığı tüm derslerin adlarını, kredilerini ve aldığı notları listeleme 
select o.ad,d.ders_adi,d.kredi,od.vize_notu,od.final_notu from ogrenciler o 
inner join ogrenci_dersleri od on o.ogrenci_id=od.ogrenci_id 
inner join dersler d on d.ders_id=od.ders_id 

--Her dersin adını ve o dersi veren öğretmenin adını listeleme. 
SELECT 
    d.ders_adi,
    COALESCE(CONCAT(t.ad, t.soyad), 'Öğretmen Atanmamış') AS ogretmen_adi
FROM dersler d
LEFT JOIN ogretmenler t ON d.ogretmen_id = t.ogretmen_id
ORDER BY d.ders_adi;


-- 2. VERİ
INSERT INTO bolumler (bolum_adi) VALUES ('Fen Bilimleri');

INSERT INTO ogretmenler (ad, soyad, unvan, bolum_id) VALUES
('Ahmet', 'Yılmaz', 'Matematik Öğretmeni', 1),
('Ayşe', 'Kara', 'Fizik Öğretmeni', 1),
('Mehmet', 'Demir', 'Kimya Öğretmeni', 1),
('Fatma', 'Çelik', 'Biyoloji Öğretmeni', 1);

INSERT INTO dersler (ders_kodu, ders_adi, kredi, ogretmen_id) VALUES
('MAT101', 'Matematik', 4, 1), ('FIZ101', 'Fizik', 3, 2),
('KIM101', 'Kimya', 3, 3), ('BIY101', 'Biyoloji', 3, 4);

INSERT INTO ogrenciler (ogrenci_no, ad, soyad, sinif, bolum_id) VALUES
('S001', 'Ali', 'Yavuz', 11, 1), ('S002', 'Zeynep', 'Eren', 11, 1),
('S003', 'Emre', 'Kaya', 11, 1), ('S004', 'Elif', 'Şahin', 11, 1),
('S005', 'Can', 'Öztürk', 11, 1);

INSERT INTO ogrenci_dersleri (ogrenci_id, ders_id, vize_notu, final_notu, yil, donem) VALUES
(1,1,78,82,2024,1),(1,2,65,70,2024,1),(1,3,55,60,2024,1),
(2,1,92,95,2024,1),(2,2,88,90,2024,1),(2,4,85,88,2024,1),
(3,3,48,62,2024,1),(3,4,70,75,2024,1),
(4,1,80,85,2024,1),(4,4,90,92,2024,1),
(5,2,50,45,2024,1),(5,3,60,55,2024,1),(5,1,72,68,2024,1);

-- 3. FONKSİYONLAR
CREATE OR REPLACE FUNCTION fn_harf_notu_hesapla(vize NUMERIC, final NUMERIC) RETURNS VARCHAR AS $$
DECLARE ortalama NUMERIC := (vize*0.4)+(final*0.6);
BEGIN
    IF ortalama>=90 THEN RETURN 'AA';
    ELSIF ortalama>=80 THEN RETURN 'BA';
    ELSIF ortalama>=70 THEN RETURN 'BB';
    ELSIF ortalama>=60 THEN RETURN 'CC';
    ELSIF ortalama>=50 THEN RETURN 'DD';
    ELSE RETURN 'FF'; END IF;
END; $$ LANGUAGE plpgsql;

select fn_harf_notu_hesapla (50,70) as harfnotu

CREATE OR REPLACE FUNCTION fn_ders_gecme_durumu(vize NUMERIC, final NUMERIC) RETURNS TEXT AS $$
DECLARE ortalama NUMERIC := (vize*0.4)+(final*0.6);
BEGIN
    IF final<45 THEN RETURN 'Kaldı (Final <45)';
    ELSIF ortalama>=50 THEN RETURN 'Geçti';
    ELSE RETURN 'Kaldı (Ortalama <50)'; END IF;
END; $$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION fn_gno_hesapla(p_ogrenci_id INT) RETURNS NUMERIC AS $$
DECLARE t_kredi INT:=0; t_puan NUMERIC:=0; k INT; ort NUMERIC;
BEGIN
    FOR k,ort IN SELECT d.kredi,(od.vize_notu*0.4+od.final_notu*0.6)
                 FROM ogrenci_dersleri od JOIN dersler d ON od.ders_id=d.ders_id
                 WHERE od.ogrenci_id=p_ogrenci_id AND od.vize_notu IS NOT NULL LOOP
        t_kredi:=t_kredi+k; t_puan:=t_puan+(ort*k);
    END LOOP;
    IF t_kredi=0 THEN RETURN 0; END IF;
    RETURN ROUND(t_puan/t_kredi,2);
END; $$ LANGUAGE plpgsql;

-- 4. PROSEDÜRLER
CREATE OR REPLACE PROCEDURE sp_ogrenci_derse_kayit(p_ogrenci_id INT,p_ders_id INT,p_yil INT,p_donem INT)
LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS(SELECT 1 FROM ogrenci_dersleri WHERE ogrenci_id=p_ogrenci_id AND ders_id=p_ders_id AND yil=p_yil AND donem=p_donem)
    THEN RAISE EXCEPTION 'Öğrenci bu dersi zaten almış.'; END IF;
    INSERT INTO ogrenci_dersleri(ogrenci_id,ders_id,yil,donem) VALUES(p_ogrenci_id,p_ders_id,p_yil,p_donem);
    RAISE NOTICE 'Kayıt başarılı.';
END; $$;

CREATE OR REPLACE PROCEDURE sp_not_girisi(p_kayit_id INT,p_vize NUMERIC,p_final NUMERIC)
LANGUAGE plpgsql AS $$
BEGIN
    IF p_vize NOT BETWEEN 0 AND 100 OR p_final NOT BETWEEN 0 AND 100
    THEN RAISE EXCEPTION 'Notlar 0-100 olmalı.'; END IF;
    UPDATE ogrenci_dersleri SET vize_notu=p_vize, final_notu=p_final WHERE kayit_id=p_kayit_id;
    RAISE NOTICE 'Notlar güncellendi.';
END; $$;

-- 5. VIEW'LAR
CREATE OR REPLACE VIEW view_transkript AS
SELECT o.ogrenci_no, o.ad||' '||o.soyad AS ad_soyad, o.sinif,
       d.ders_kodu, d.ders_adi, d.kredi, od.vize_notu, od.final_notu,
       ROUND((od.vize_notu*0.4+od.final_notu*0.6),2) AS ortalama,
       fn_harf_notu_hesapla(od.vize_notu,od.final_notu) AS harf,
       fn_ders_gecme_durumu(od.vize_notu,od.final_notu) AS durum,
       od.yil, od.donem
FROM ogrenciler o JOIN ogrenci_dersleri od ON o.ogrenci_id=od.ogrenci_id
JOIN dersler d ON od.ders_id=d.ders_id;

CREATE OR REPLACE VIEW view_bolum_ders_listesi AS
SELECT b.bolum_adi, d.ders_kodu, d.ders_adi, d.kredi,
       og.unvan||' '||og.ad||' '||og.soyad AS ogretmen
FROM bolumler b JOIN ogretmenler og ON b.bolum_id=og.bolum_id
JOIN dersler d ON og.ogretmen_id=d.ogretmen_id;

CREATE OR REPLACE VIEW view_gno_raporu AS
SELECT o.ogrenci_no, o.ad||' '||o.soyad AS ad_soyad,
       COUNT(od.ders_id) AS ders_sayisi, SUM(d.kredi) AS toplam_kredi,
       fn_gno_hesapla(o.ogrenci_id) AS gno
FROM ogrenciler o LEFT JOIN ogrenci_dersleri od ON o.ogrenci_id=od.ogrenci_id AND od.vize_notu IS NOT NULL
LEFT JOIN dersler d ON od.ders_id=d.ders_id
GROUP BY o.ogrenci_id;

-- 6. TESTLER
-- Transkript (Ali Yavuz)
SELECT * FROM view_transkript WHERE ogrenci_no='S001';
-- GNO Raporu
SELECT * FROM view_gno_raporu ORDER BY gno DESC;
-- Ders Ortalamaları
SELECT ders_adi, ROUND(AVG(ortalama),2) AS ders_ort FROM view_transkript GROUP BY ders_adi;
-- FF Alanlar
SELECT ad_soyad, ders_adi, harf FROM view_transkript WHERE harf='FF';
-- GNO Testi
SELECT fn_gno_hesapla(1);
-- Prosedür Testi
-- CALL sp_ogrenci_derse_kayit(1,4,2024,1);
-- CALL sp_not_girisi(1,85,90);