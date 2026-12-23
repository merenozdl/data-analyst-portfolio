-- RFM yaklaşımıyla müşteri segmentleri
-- R (Recency): son siparişten geçen süre · F (Frequency): sipariş sıklığı · M (Monetary): toplam harcama

-- ------------------------------------------------------------
-- Sorgu 1: Standart RFM puanlamasının (NTILE) veriye uygunluğu
-- Müşterilerin %97'sinin tek siparişi olduğu için aynı davranan müşteriler farklı puan alıyor
-- ------------------------------------------------------------
WITH musteri AS (
    SELECT musteri_id, COUNT(*) AS siparis_sayisi
    FROM olist.v_siparis
    GROUP BY musteri_id
),
puanli AS (
    SELECT siparis_sayisi,
           NTILE(5) OVER (ORDER BY siparis_sayisi) AS f_puani
    FROM musteri
)
SELECT f_puani,
       COUNT(*)            AS musteri,
       MIN(siparis_sayisi) AS en_az_siparis,
       MAX(siparis_sayisi) AS en_cok_siparis
FROM puanli
GROUP BY f_puani
ORDER BY f_puani;

-- ------------------------------------------------------------
-- Sorgu 2: Veriye uyarlanmış segmentler
-- F için geri gelme bilgisi, R için 180 gün, M için üst %25 sınırı kullanılır
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW olist.v_musteri AS
WITH siparisler AS (
    SELECT musteri_id, siparis_zamani, urun_tutari, puan, gecikme_gun,
           MIN(siparis_zamani) OVER (PARTITION BY musteri_id) AS ilk_siparis
    FROM olist.v_siparis
),
musteri AS (                            -- bir satır = bir müşteri
    SELECT musteri_id,
           MIN(ilk_siparis)::date                                    AS ilk_siparis,
           DATE '2018-09-01' - MAX(siparis_zamani)::date             AS son_siparisten_gun,   -- R
           BOOL_OR(siparis_zamani >= ilk_siparis + INTERVAL '1 day') AS geri_geldi,           -- F
           SUM(urun_tutari)                                          AS toplam_harcama        -- M
    FROM siparisler
    GROUP BY musteri_id
),
sinir AS (                              -- harcamada üst %25'in başladığı tutar
    SELECT PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY toplam_harcama) AS yuksek_harcama
    FROM musteri
)
SELECT m.*,
       CASE
           WHEN m.geri_geldi                                                          THEN '1) Sadık'
           WHEN m.son_siparisten_gun <= 180 AND m.toplam_harcama >= s.yuksek_harcama  THEN '2) Yeni, yüksek harcama'
           WHEN m.son_siparisten_gun <= 180                                           THEN '3) Yeni, standart'
           WHEN m.toplam_harcama >= s.yuksek_harcama                                  THEN '4) Uyuyan, yüksek harcama'
           ELSE                                                                            '5) Uyuyan, standart'
       END AS segment
FROM musteri m
CROSS JOIN sinir s;

-- ------------------------------------------------------------
-- Sorgu 3: Segmentlerin özeti
-- ------------------------------------------------------------
SELECT segment,
       COUNT(*)                                                                  AS musteri,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)                        AS musteri_yuzde,
       ROUND(AVG(toplam_harcama), 0)                                             AS ort_harcama,
       ROUND(100.0 * SUM(toplam_harcama) / SUM(SUM(toplam_harcama)) OVER (), 1)  AS satis_yuzde,
       ROUND(AVG(son_siparisten_gun), 0)                                         AS ort_gun
FROM olist.v_musteri
GROUP BY segment
ORDER BY segment;

-- ------------------------------------------------------------
-- Sorgu 4: İlk alışveriş tutarına göre geri gelme oranı
-- Toplam harcama geri gelenlerde zaten yüksek olacağı için yalnızca ilk alışverişin tutarı kullanılır;
-- 180 günü tamamen gözlenebilen müşteriler alınır
-- ------------------------------------------------------------
WITH siparisler AS (
    SELECT musteri_id, siparis_zamani, urun_tutari,
           MIN(siparis_zamani) OVER (PARTITION BY musteri_id) AS ilk_siparis
    FROM olist.v_siparis
),
musteri AS (
    SELECT musteri_id,
           MIN(ilk_siparis) AS ilk_siparis,
           MIN(siparis_zamani) FILTER (WHERE siparis_zamani >= ilk_siparis + INTERVAL '1 day') AS donus,
           SUM(urun_tutari)    FILTER (WHERE siparis_zamani <  ilk_siparis + INTERVAL '1 day') AS ilk_tutar
    FROM siparisler
    GROUP BY musteri_id
)
SELECT CASE WHEN ilk_tutar >= (SELECT PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY toplam_harcama)
                               FROM olist.v_musteri)
            THEN 'Yüksek harcama' ELSE 'Standart' END AS grup,
       COUNT(*) AS musteri,
       COUNT(*) FILTER (WHERE donus < ilk_siparis + INTERVAL '180 days') AS geri_gelen,
       ROUND(100.0 * COUNT(*) FILTER (WHERE donus < ilk_siparis + INTERVAL '180 days')
             / COUNT(*), 2) AS geri_gelme_yuzde
FROM musteri
WHERE ilk_siparis < TIMESTAMP '2018-09-01' - INTERVAL '180 days'
GROUP BY 1
ORDER BY 1 DESC;
