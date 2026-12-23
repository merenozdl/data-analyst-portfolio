-- Olist 7. adım: Power BI için yıldız şema
-- Ortada siparişler (orders), çevresinde müşteri, tarih ve eyalet tabloları.
-- Panel İngilizce olacağı için sütun adları da İngilizce.
-- Alt+X ile hepsini çalıştır.

-- Ayrı bir şema: Power BI'da listeyi sade tutar
CREATE SCHEMA IF NOT EXISTS olist_bi;

-- ------------------------------------------------------------
-- Olgu (fact) tablosu: bir satır = bir sipariş
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW olist_bi.orders AS
SELECT order_id,
       musteri_id                      AS customer_id,
       siparis_zamani::date            AS order_date,
       eyalet                          AS state_code,
       urun_tutari                     AS product_sales,
       gecikme_gun                     AS delay_days,
       CASE WHEN gecikme_gun <= 0  THEN 'On time'
            WHEN gecikme_gun <= 3  THEN '1-3 days'
            WHEN gecikme_gun <= 7  THEN '4-7 days'
            WHEN gecikme_gun <= 14 THEN '8-14 days'
            ELSE '15+ days' END        AS delay_group,
       CASE WHEN gecikme_gun <= 0  THEN 1
            WHEN gecikme_gun <= 3  THEN 2
            WHEN gecikme_gun <= 7  THEN 3
            WHEN gecikme_gun <= 14 THEN 4
            ELSE 5 END                 AS delay_order,     -- grafikte doğru sıralama için
       puan                            AS review_score
FROM olist.v_siparis;

-- ------------------------------------------------------------
-- Boyut (dimension): bir satır = bir müşteri
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW olist_bi.customers AS
WITH sirali AS (                        -- her siparişin yanına müşterinin ilk sipariş zamanı ve sırası
    SELECT musteri_id, siparis_zamani, puan,
           MIN(siparis_zamani) OVER (PARTITION BY musteri_id)                                AS ilk,
           ROW_NUMBER()        OVER (PARTITION BY musteri_id ORDER BY siparis_zamani, order_id) AS sira
    FROM olist.v_siparis
),
deneyim AS (                            -- ilk siparişin puanı ve 180 gün içinde geri gelme
    SELECT musteri_id,
           MAX(puan) FILTER (WHERE sira = 1)                          AS ilk_puan,
           MIN(ilk) < TIMESTAMP '2018-09-01' - INTERVAL '180 days'    AS izlenebilir,
           BOOL_OR(siparis_zamani >= ilk + INTERVAL '1 day'
               AND siparis_zamani <  ilk + INTERVAL '180 days')       AS geri_geldi_180
    FROM sirali
    GROUP BY musteri_id
)
SELECT m.musteri_id   AS customer_id,
       m.ilk_siparis  AS first_order_date,
       m.geri_geldi   AS returned,
       CASE LEFT(m.segment, 1)
            WHEN '1' THEN 'Returned'
            WHEN '2' THEN 'Recent, high spend'
            WHEN '3' THEN 'Recent, standard'
            WHEN '4' THEN 'Dormant, high spend'
            ELSE          'Dormant, standard' END AS segment,
       LEFT(m.segment, 1)::int                    AS segment_order,
       CASE WHEN d.ilk_puan <= 2 THEN '1-2 stars'
            WHEN d.ilk_puan = 3  THEN '3 stars'
            WHEN d.ilk_puan >= 4 THEN '4-5 stars' END AS first_review,   -- yorum yoksa NULL
       d.izlenebilir                              AS observed_180,       -- 180 günü tamamen görülebiliyor mu?
       d.geri_geldi_180                           AS returned_180
FROM olist.v_musteri m
JOIN deneyim d ON d.musteri_id = m.musteri_id;

-- ------------------------------------------------------------
-- Boyut: takvim, her gün için bir satır
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW olist_bi.calendar AS
SELECT g::date                          AS date,
       EXTRACT(YEAR FROM g)::int        AS year,
       TO_CHAR(g, 'YYYY-MM')            AS year_month,
       DATE_TRUNC('month', g)::date     AS month_start
FROM GENERATE_SERIES(DATE '2017-01-01', DATE '2018-08-31', INTERVAL '1 day') AS g;

-- ------------------------------------------------------------
-- Boyut: Brezilya eyaletleri
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW olist_bi.states AS
SELECT * FROM (VALUES
    ('AC','Acre'), ('AL','Alagoas'), ('AM','Amazonas'), ('AP','Amapá'), ('BA','Bahia'),
    ('CE','Ceará'), ('DF','Distrito Federal'), ('ES','Espírito Santo'), ('GO','Goiás'),
    ('MA','Maranhão'), ('MG','Minas Gerais'), ('MS','Mato Grosso do Sul'), ('MT','Mato Grosso'),
    ('PA','Pará'), ('PB','Paraíba'), ('PE','Pernambuco'), ('PI','Piauí'), ('PR','Paraná'),
    ('RJ','Rio de Janeiro'), ('RN','Rio Grande do Norte'), ('RO','Rondônia'), ('RR','Roraima'),
    ('RS','Rio Grande do Sul'), ('SC','Santa Catarina'), ('SE','Sergipe'), ('SP','São Paulo'),
    ('TO','Tocantins')
) AS s (state_code, state);

-- ------------------------------------------------------------
-- Cohort özeti: 05_cohort.sql, Sorgu 2'nin alt alta (uzun) hâli
-- Diğer tablolara bağlanmaz, yalnızca ısı haritasını besler
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW olist_bi.cohorts AS
WITH aylar AS (
    SELECT DISTINCT musteri_id, cohort,
           ((EXTRACT(YEAR  FROM siparis_ayi) - EXTRACT(YEAR  FROM cohort)) * 12
          + (EXTRACT(MONTH FROM siparis_ayi) - EXTRACT(MONTH FROM cohort)))::int AS ay_no
    FROM (SELECT musteri_id, siparis_ayi,
                 MIN(siparis_ayi) OVER (PARTITION BY musteri_id) AS cohort
          FROM olist.v_siparis) s
),
buyukluk AS (
    SELECT cohort, COUNT(*) AS musteri FROM aylar WHERE ay_no = 0 GROUP BY cohort
)
SELECT TO_CHAR(b.cohort, 'YYYY-MM')  AS cohort,
       n.ay_no                       AS month_number,
       b.musteri                     AS cohort_size,
       COUNT(a.musteri_id)           AS returned_customers
FROM buyukluk b
CROSS JOIN GENERATE_SERIES(1, 6) AS n (ay_no)
LEFT JOIN aylar a ON a.cohort = b.cohort AND a.ay_no = n.ay_no
WHERE b.cohort + n.ay_no * INTERVAL '1 month' <= DATE '2018-08-01'   -- yaşanmamış aylar yok
GROUP BY b.cohort, n.ay_no, b.musteri;

-- ------------------------------------------------------------
-- Kontrol: Power BI'da göreceğin satır sayıları
-- ------------------------------------------------------------
SELECT 'orders' AS tablo, COUNT(*) AS satir, 96203 AS beklenen FROM olist_bi.orders
UNION ALL SELECT 'customers', COUNT(*), 93096 FROM olist_bi.customers
UNION ALL SELECT 'calendar',  COUNT(*), 608   FROM olist_bi.calendar
UNION ALL SELECT 'states',    COUNT(*), 27    FROM olist_bi.states
UNION ALL SELECT 'cohorts',   COUNT(*), 99    FROM olist_bi.cohorts;
