-- Olist 3. adım: veri kalitesi kontrolleri
-- Her sorguyu tek tek, üzerine tıklayıp Ctrl+Enter ile çalıştır.

-- ------------------------------------------------------------
-- Kontrol 0: Boş değerler NULL olarak mı yüklendi?
-- ------------------------------------------------------------
SELECT 'yorum başlığı boş' AS kontrol, COUNT(*) AS satir, 87656 AS beklenen
FROM olist.order_reviews WHERE review_comment_title IS NULL
UNION ALL
SELECT 'yorum metni boş', COUNT(*), 58247
FROM olist.order_reviews WHERE review_comment_message IS NULL
UNION ALL
SELECT 'kategorisi boş ürün', COUNT(*), 610
FROM olist.products WHERE product_category_name IS NULL
UNION ALL
SELECT 'teslim tarihi boş sipariş', COUNT(*), 2965
FROM olist.orders WHERE order_delivered_customer_date IS NULL;

-- Kategori 610 yerine 0 çıkarsa boş metin olarak yüklenmiştir. Düzeltmesi:
-- UPDATE olist.products SET product_category_name = NULL WHERE product_category_name = '';

-- ------------------------------------------------------------
-- Kontrol 1: Hangi aylar analize uygun?
-- ------------------------------------------------------------
SELECT TO_CHAR(order_purchase_timestamp, 'YYYY-MM') AS ay,
       COUNT(*) AS siparis
FROM olist.orders
GROUP BY 1
ORDER BY 1;

-- ------------------------------------------------------------
-- Kontrol 2: Siparişlerin durumu ne?
-- ------------------------------------------------------------
SELECT order_status,
       COUNT(*) AS siparis,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pay_yuzde
FROM olist.orders
GROUP BY order_status
ORDER BY siparis DESC;

-- ------------------------------------------------------------
-- Kontrol 3: Gerçek müşteri hangi sütunda?
-- ------------------------------------------------------------
WITH musteri AS (
    SELECT c.customer_unique_id,
           COUNT(*) AS siparis_sayisi
    FROM olist.orders o
    JOIN olist.customers c ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT siparis_sayisi,
       COUNT(*) AS musteri_sayisi,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pay_yuzde
FROM musteri
GROUP BY siparis_sayisi
ORDER BY siparis_sayisi;

-- ------------------------------------------------------------
-- Kontrol 4: Birbiriyle çelişen kayıt var mı?
-- ------------------------------------------------------------
SELECT COUNT(*) FILTER (WHERE order_status = 'delivered'
                          AND order_delivered_customer_date IS NULL)             AS teslim_ama_tarihi_yok,
       COUNT(*) FILTER (WHERE order_status = 'canceled'
                          AND order_delivered_customer_date IS NOT NULL)         AS iptal_ama_teslim_edilmis,
       COUNT(*) FILTER (WHERE order_delivered_customer_date
                              < order_delivered_carrier_date)                    AS kargodan_once_teslim,
       COUNT(*) FILTER (WHERE order_delivered_customer_date
                              < order_purchase_timestamp)                        AS siparisten_once_teslim
FROM olist.orders;

-- ------------------------------------------------------------
-- Kontrol 5: Ürün + kargo tutarı, ödenen tutara eşit mi?
-- Önce her tablo sipariş başına tek satıra indiriliyor, sonra birleştiriliyor.
-- ------------------------------------------------------------
WITH kalem AS (
    SELECT order_id, SUM(price + freight_value) AS kalem_tutari
    FROM olist.order_items
    GROUP BY order_id
),
odeme AS (
    SELECT order_id, SUM(payment_value) AS odenen
    FROM olist.order_payments
    GROUP BY order_id
)
SELECT COUNT(*)                                                         AS siparis,
       COUNT(*) FILTER (WHERE ABS(k.kalem_tutari - o.odenen) <= 0.05)   AS esit,
       COUNT(*) FILTER (WHERE ABS(k.kalem_tutari - o.odenen) >  0.05)   AS farkli
FROM kalem k
JOIN odeme o ON o.order_id = k.order_id;

-- ------------------------------------------------------------
-- Kontrol 6: Bir siparişe birden fazla yorum yazılmış mı?
-- ------------------------------------------------------------
WITH yorum AS (
    SELECT order_id, COUNT(*) AS yorum_sayisi
    FROM olist.order_reviews
    GROUP BY order_id
)
SELECT yorum_sayisi, COUNT(*) AS siparis
FROM yorum
GROUP BY yorum_sayisi
ORDER BY yorum_sayisi;
