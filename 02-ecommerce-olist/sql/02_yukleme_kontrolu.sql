-- Yükleme kontrolü: satır sayıları kaynak dosyalarla karşılaştırılır
WITH sayim AS (
    SELECT 'customers' AS tablo, COUNT(*) AS satir, 99441 AS beklenen FROM olist.customers
    UNION ALL SELECT 'sellers',              COUNT(*), 3095   FROM olist.sellers
    UNION ALL SELECT 'products',             COUNT(*), 32951  FROM olist.products
    UNION ALL SELECT 'category_translation', COUNT(*), 71     FROM olist.category_translation
    UNION ALL SELECT 'orders',               COUNT(*), 99441  FROM olist.orders
    UNION ALL SELECT 'order_items',          COUNT(*), 112650 FROM olist.order_items
    UNION ALL SELECT 'order_payments',       COUNT(*), 103886 FROM olist.order_payments
    UNION ALL SELECT 'order_reviews',        COUNT(*), 99224  FROM olist.order_reviews
)
SELECT tablo, satir, beklenen,
       CASE WHEN satir = beklenen THEN 'TAMAM' ELSE 'EKSİK/FAZLA' END AS durum
FROM sayim;

-- Satır sayısı doğru olsa bile değerler hatalı okunmuş olabilir; bu yüzden tutar toplamları da
-- veri setinin Kaggle sürümüyle karşılaştırılır
SELECT 'ürün tutarı' AS kontrol, SUM(price) AS satir_toplami, 13591643.70 AS beklenen FROM olist.order_items
UNION ALL
SELECT 'kargo tutarı', SUM(freight_value), 2251909.54 FROM olist.order_items
UNION ALL
SELECT 'ödenen tutar', SUM(payment_value), 16008872.12 FROM olist.order_payments;
