-- Olist 5. adım: cohort analizi (müşteriler geri geliyor mu, ne zaman?)
-- Cohort = ilk siparişini aynı ayda vermiş müşteriler

-- ------------------------------------------------------------
-- Sorgu 1: Her siparişe, müşterinin ilk sipariş ayını ekle
-- (yalnızca mantığı görmek için, birden fazla siparişi olan bir müşteri)
-- ------------------------------------------------------------
SELECT musteri_id,
       siparis_ayi,
       MIN(siparis_ayi) OVER (PARTITION BY musteri_id) AS cohort
FROM olist.v_siparis
WHERE musteri_id = '8d50f5eadf50201ccdcedfb9e2ac8455'
ORDER BY siparis_zamani;

-- ------------------------------------------------------------
-- Sorgu 2: Cohort tablosu
-- m0 = ilk sipariş ayı, m1 = bir ay sonrası ... Değerler: o ay geri gelenlerin yüzdesi
-- ------------------------------------------------------------
WITH siparisler AS (                    -- 1. adım: ilk sipariş ayı
    SELECT musteri_id, siparis_ayi,
           MIN(siparis_ayi) OVER (PARTITION BY musteri_id) AS cohort
    FROM olist.v_siparis
),
aylar AS (                              -- 2. adım: ilk siparişten kaç ay sonra?
    SELECT DISTINCT musteri_id, cohort,
           (EXTRACT(YEAR  FROM siparis_ayi) - EXTRACT(YEAR  FROM cohort)) * 12
         + (EXTRACT(MONTH FROM siparis_ayi) - EXTRACT(MONTH FROM cohort)) AS ay_no
    FROM siparisler
),
sayim AS (                              -- 3. adım: satırdan sütuna çevir
    SELECT cohort,
           COUNT(*) FILTER (WHERE ay_no = 0) AS musteri,
           COUNT(*) FILTER (WHERE ay_no = 1) AS a1,
           COUNT(*) FILTER (WHERE ay_no = 2) AS a2,
           COUNT(*) FILTER (WHERE ay_no = 3) AS a3,
           COUNT(*) FILTER (WHERE ay_no = 4) AS a4,
           COUNT(*) FILTER (WHERE ay_no = 5) AS a5,
           COUNT(*) FILTER (WHERE ay_no = 6) AS a6
    FROM aylar
    GROUP BY cohort
)
SELECT cohort, musteri,                 -- 4. adım: yüzde. Henüz yaşanmamış aylar 0 değil, boş
       CASE WHEN cohort + INTERVAL '1 month' <= DATE '2018-08-01' THEN ROUND(100.0 * a1 / musteri, 2) END AS m1,
       CASE WHEN cohort + INTERVAL '2 month' <= DATE '2018-08-01' THEN ROUND(100.0 * a2 / musteri, 2) END AS m2,
       CASE WHEN cohort + INTERVAL '3 month' <= DATE '2018-08-01' THEN ROUND(100.0 * a3 / musteri, 2) END AS m3,
       CASE WHEN cohort + INTERVAL '4 month' <= DATE '2018-08-01' THEN ROUND(100.0 * a4 / musteri, 2) END AS m4,
       CASE WHEN cohort + INTERVAL '5 month' <= DATE '2018-08-01' THEN ROUND(100.0 * a5 / musteri, 2) END AS m5,
       CASE WHEN cohort + INTERVAL '6 month' <= DATE '2018-08-01' THEN ROUND(100.0 * a6 / musteri, 2) END AS m6
FROM sayim
ORDER BY cohort;

-- ------------------------------------------------------------
-- Sorgu 3: Adil karşılaştırma, ilk siparişten sonraki 180 gün
-- Yalnızca 180 günü tamamen gözlenebilen müşteriler (ilk sipariş 4 Mart 2018 ve öncesi)
-- ------------------------------------------------------------
WITH sirali AS (
    SELECT musteri_id, siparis_zamani,
           ROW_NUMBER() OVER (PARTITION BY musteri_id ORDER BY siparis_zamani, order_id) AS sira,
           LEAD(siparis_zamani) OVER (PARTITION BY musteri_id ORDER BY siparis_zamani, order_id) AS sonraki
    FROM olist.v_siparis
)
SELECT DATE_TRUNC('quarter', siparis_zamani)::date AS ilk_siparis_ceyregi,
       COUNT(*) AS musteri,
       COUNT(*) FILTER (WHERE sonraki <= siparis_zamani + INTERVAL '180 days') AS geri_gelen,
       ROUND(100.0 * COUNT(*) FILTER (WHERE sonraki <= siparis_zamani + INTERVAL '180 days')
             / COUNT(*), 2) AS geri_gelme_yuzde
FROM sirali
WHERE sira = 1
  AND siparis_zamani < TIMESTAMP '2018-09-01' - INTERVAL '180 days'
GROUP BY 1
ORDER BY 1;

-- ------------------------------------------------------------
-- Sorgu 4: Geri gelenler ne kadar sürede geliyor?
-- ------------------------------------------------------------
WITH sirali AS (
    SELECT musteri_id, siparis_zamani,
           ROW_NUMBER() OVER (PARTITION BY musteri_id ORDER BY siparis_zamani, order_id) AS sira,
           LEAD(siparis_zamani) OVER (PARTITION BY musteri_id ORDER BY siparis_zamani, order_id) AS sonraki
    FROM olist.v_siparis
),
ikinci AS (
    SELECT EXTRACT(EPOCH FROM (sonraki - siparis_zamani)) / 86400 AS gun
    FROM sirali
    WHERE sira = 1 AND sonraki IS NOT NULL
)
SELECT COUNT(*) AS geri_gelen_musteri,
       ROUND(100.0 * COUNT(*) FILTER (WHERE gun < 1)   / COUNT(*), 1) AS ayni_gun_yuzde,
       ROUND(100.0 * COUNT(*) FILTER (WHERE gun <= 30) / COUNT(*), 1) AS otuz_gun_ici_yuzde,
       ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY gun))::numeric, 0) AS medyan_gun,
       COUNT(*) FILTER (WHERE gun >= 1) AS gercekten_donen
FROM ikinci;

-- ------------------------------------------------------------
-- Sorgu 5: Aynı gün verilen ikinci siparişler gerçekten geri gelme mi?
-- ------------------------------------------------------------
WITH sirali AS (
    SELECT siparis_zamani,
           ROW_NUMBER() OVER (PARTITION BY musteri_id ORDER BY siparis_zamani, order_id) AS sira,
           LEAD(siparis_zamani) OVER (PARTITION BY musteri_id ORDER BY siparis_zamani, order_id) AS sonraki
    FROM olist.v_siparis
)
SELECT COUNT(*) AS ayni_gun_ikinci_siparis,
       COUNT(*) FILTER (WHERE sonraki <= siparis_zamani + INTERVAL '5 minutes') AS bes_dakika_ici,
       PERCENTILE_CONT(0.5) WITHIN GROUP (
           ORDER BY EXTRACT(EPOCH FROM (sonraki - siparis_zamani))) AS medyan_saniye
FROM sirali
WHERE sira = 1
  AND sonraki < siparis_zamani + INTERVAL '1 day';

-- ------------------------------------------------------------
-- Sorgu 6: Gerçek geri gelme oranı (ilk siparişten en az 1 gün sonra)
-- ------------------------------------------------------------
WITH siparisler AS (
    SELECT musteri_id, siparis_zamani,
           MIN(siparis_zamani) OVER (PARTITION BY musteri_id) AS ilk_siparis
    FROM olist.v_siparis
)
SELECT COUNT(DISTINCT musteri_id) AS musteri,
       COUNT(DISTINCT musteri_id) FILTER (WHERE siparis_zamani >= ilk_siparis + INTERVAL '1 day') AS geri_gelen,
       ROUND(100.0 * COUNT(DISTINCT musteri_id) FILTER (WHERE siparis_zamani >= ilk_siparis + INTERVAL '1 day')
             / COUNT(DISTINCT musteri_id), 2) AS geri_gelme_yuzde
FROM siparisler;

-- ------------------------------------------------------------
-- Sorgu 7: Geri gelme ihtimali en çok hangi dönemde?
-- Yalnızca ilk siparişinden sonra 360 günü tamamen gözlenebilen müşteriler
-- ------------------------------------------------------------
WITH siparisler AS (
    SELECT musteri_id, siparis_zamani,
           MIN(siparis_zamani) OVER (PARTITION BY musteri_id) AS ilk_siparis
    FROM olist.v_siparis
),
musteri AS (
    SELECT musteri_id,
           MIN(ilk_siparis) AS ilk_siparis,
           MIN(siparis_zamani) FILTER (WHERE siparis_zamani >= ilk_siparis + INTERVAL '1 day') AS donus
    FROM siparisler
    GROUP BY musteri_id
)
SELECT COUNT(*) AS musteri,
       COUNT(*) FILTER (WHERE donus <  ilk_siparis + INTERVAL '90 days')  AS ilk_90_gun,
       COUNT(*) FILTER (WHERE donus >= ilk_siparis + INTERVAL '90 days'
                          AND donus <  ilk_siparis + INTERVAL '180 days') AS gun_90_180,
       COUNT(*) FILTER (WHERE donus >= ilk_siparis + INTERVAL '180 days'
                          AND donus <  ilk_siparis + INTERVAL '270 days') AS gun_180_270,
       COUNT(*) FILTER (WHERE donus >= ilk_siparis + INTERVAL '270 days'
                          AND donus <  ilk_siparis + INTERVAL '360 days') AS gun_270_360
FROM musteri
WHERE ilk_siparis < TIMESTAMP '2018-09-01' - INTERVAL '360 days';

-- ------------------------------------------------------------
-- Sorgu 8: Black Friday (Kasım 2017) müşterileri daha mı az geri geliyor?
-- Sorgu 3'ün ay bazındaki hâli
-- ------------------------------------------------------------
WITH sirali AS (
    SELECT siparis_zamani, siparis_ayi,
           ROW_NUMBER() OVER (PARTITION BY musteri_id ORDER BY siparis_zamani, order_id) AS sira,
           LEAD(siparis_zamani) OVER (PARTITION BY musteri_id ORDER BY siparis_zamani, order_id) AS sonraki
    FROM olist.v_siparis
)
SELECT siparis_ayi AS ilk_siparis_ayi,
       COUNT(*) AS musteri,
       ROUND(100.0 * COUNT(*) FILTER (WHERE sonraki <= siparis_zamani + INTERVAL '180 days')
             / COUNT(*), 2) AS geri_gelme_yuzde
FROM sirali
WHERE sira = 1
  AND siparis_ayi BETWEEN DATE '2017-10-01' AND DATE '2017-12-01'
GROUP BY 1
ORDER BY 1;
