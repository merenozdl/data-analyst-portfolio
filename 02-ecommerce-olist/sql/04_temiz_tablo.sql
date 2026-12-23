-- Temiz sipariş görünümü: bir satır = teslim edilmiş bir sipariş
-- Veri kalitesi kararları burada toplanır; bütün analizler aynı tanımları kullanır

CREATE OR REPLACE VIEW olist.v_siparis AS
WITH kalem AS (                       -- sipariş başına tek satır: ürün ve kargo tutarı
    SELECT order_id,
           COUNT(*)           AS urun_adedi,
           SUM(price)         AS urun_tutari,
           SUM(freight_value) AS kargo_tutari
    FROM olist.order_items
    GROUP BY order_id
),
yorum AS (                            -- en son yorum 1 numarayı alır
    SELECT order_id, review_score,
           ROW_NUMBER() OVER (PARTITION BY order_id
                              ORDER BY review_answer_timestamp DESC, review_id) AS sira
    FROM olist.order_reviews
)
SELECT o.order_id,
       c.customer_unique_id                                AS musteri_id,
       c.customer_state                                    AS eyalet,
       o.order_purchase_timestamp                          AS siparis_zamani,
       DATE_TRUNC('month', o.order_purchase_timestamp)::date AS siparis_ayi,
       o.order_delivered_customer_date                     AS teslim_zamani,
       o.order_estimated_delivery_date                     AS tahmini_teslim,
       o.order_delivered_customer_date::date
           - o.order_estimated_delivery_date::date         AS gecikme_gun,   -- artı: geç, eksi: erken
       k.urun_adedi,
       k.urun_tutari,
       k.kargo_tutari,
       y.review_score                                      AS puan           -- yorum yoksa NULL
FROM olist.orders o
JOIN olist.customers c ON c.customer_id = o.customer_id
JOIN kalem k           ON k.order_id = o.order_id
LEFT JOIN yorum y      ON y.order_id = o.order_id AND y.sira = 1
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01';

-- Satır sayısının tekil sipariş sayısına eşit olması, birleştirmenin satır çoğaltmadığını gösterir
SELECT COUNT(*)                   AS satir,
       COUNT(DISTINCT order_id)   AS siparis,
       COUNT(DISTINCT musteri_id) AS musteri,
       SUM(urun_tutari)           AS toplam_satis
FROM olist.v_siparis;
