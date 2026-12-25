-- Keşif: dolandırıcılığın hangi işlemlerde yoğunlaştığının incelenmesi


-- 1) İşlem türü
-- Dolandırıcılık yalnızca TRANSFER ve CASH_OUT işlemlerinde görülür.
-- Bu nedenle sonraki sorgular bu iki türle sınırlandırılmıştır (6,36 milyon -> 2,77 milyon işlem).
SELECT type                                              AS islem_turu,
       COUNT(*)                                          AS islem,
       SUM(isfraud)                                      AS dolandiricilik,
       ROUND(100.0 * SUM(isfraud) / COUNT(*), 3)         AS dolandiricilik_yuzde,
       ROUND(AVG(amount) FILTER (WHERE isfraud = 1), 0)  AS ort_dolandirilan,
       ROUND(AVG(amount) FILTER (WHERE isfraud = 0), 0)  AS ort_normal
FROM fraud.transactions
GROUP BY type
ORDER BY dolandiricilik DESC;


-- 2) Tutar aralığı
-- Risk tutarla birlikte artar; ancak 1 milyon üzerindeki işlemler dolandırıcılıkların yalnızca %33'üdür.
WITH araliklar AS (
    SELECT isfraud,
           CASE WHEN amount <    10000 THEN '1) 10 bin altı'
                WHEN amount <   100000 THEN '2) 10-100 bin'
                WHEN amount <   200000 THEN '3) 100-200 bin'
                WHEN amount <   500000 THEN '4) 200-500 bin'
                WHEN amount <  1000000 THEN '5) 500 bin - 1 milyon'
                WHEN amount < 10000000 THEN '6) 1-10 milyon'
                ELSE                        '7) 10 milyon ve üzeri'
           END AS tutar_araligi
    FROM fraud.transactions
    WHERE type IN ('TRANSFER', 'CASH_OUT')
)
SELECT tutar_araligi,
       COUNT(*)                                                    AS islem,
       SUM(isfraud)                                                AS dolandiricilik,
       ROUND(100.0 * SUM(isfraud) / COUNT(*), 2)                   AS risk_yuzde,
       ROUND(100.0 * SUM(isfraud) / SUM(SUM(isfraud)) OVER (), 1)  AS dolandiriciliktaki_pay
FROM araliklar
GROUP BY tutar_araligi
ORDER BY tutar_araligi;


-- 3) Gönderenin bakiyesi (veri sızıntısı kontrolü)
-- "Hesabın tamamı" grubunda tek bir normal işlem yoktur; normal işlemlerin %90'ında ise
-- bakiye sıfırdır ya da tutarın altındadır. Bakiye sütunları gerçek davranışı değil,
-- simülasyonun üretim biçimini yansıttığı için kurallarda ve modelde kullanılmaz.
WITH bakiye_durumu AS (
    SELECT isfraud,
           CASE WHEN oldbalanceorg = 0      THEN '1) Bakiye 0 görünüyor'
                WHEN amount = oldbalanceorg THEN '2) Hesabın tamamı'
                WHEN amount > oldbalanceorg THEN '3) Bakiyeden fazlası'
                ELSE                             '4) Bakiyenin bir kısmı'
           END AS cekilen
    FROM fraud.transactions
    WHERE type IN ('TRANSFER', 'CASH_OUT')
)
SELECT cekilen,
       COUNT(*)                                   AS islem,
       SUM(isfraud)                               AS dolandiricilik,
       COUNT(*) - SUM(isfraud)                    AS normal,
       ROUND(100.0 * SUM(isfraud) / COUNT(*), 2)  AS risk_yuzde
FROM bakiye_durumu
GROUP BY cekilen
ORDER BY cekilen;


-- 4) Günün saati
-- Dolandırıcılık sayısı gün boyunca benzer düzeydedir. Gece riskin artmasının nedeni normal işlemlerin azalmasıdır.
-- Simülasyonun gece yarısı başladığı varsayılmıştır.
SELECT step % 24                                  AS saat,
       COUNT(*)                                   AS islem,
       SUM(isfraud)                               AS dolandiricilik,
       ROUND(100.0 * SUM(isfraud) / COUNT(*), 2)  AS risk_yuzde
FROM fraud.transactions
WHERE type IN ('TRANSFER', 'CASH_OUT')
GROUP BY step % 24
ORDER BY saat;


-- 5) Alıcı hesabın geçmişi
-- Transferlerdeki dolandırıcılığın tamamına yakını daha önce hiç para almamış hesaplara yapılır.
-- Hesabın ilk göründüğü saat işlem anında bilindiği için bu bilgi sızıntı oluşturmaz.
WITH alici_ilk AS (
    SELECT namedest,
           MIN(step) AS ilk_saat
    FROM fraud.transactions
    GROUP BY namedest
)
SELECT t.type                                       AS islem_turu,
       CASE WHEN t.step = a.ilk_saat THEN '1) İlk kez para alan hesap'
            ELSE                          '2) Daha önce para almış hesap'
       END                                          AS alici,
       COUNT(*)                                     AS islem,
       SUM(t.isfraud)                               AS dolandiricilik,
       ROUND(100.0 * SUM(t.isfraud) / COUNT(*), 2)  AS risk_yuzde
FROM fraud.transactions t
JOIN alici_ilk a ON a.namedest = t.namedest
WHERE t.type IN ('TRANSFER', 'CASH_OUT')
GROUP BY 1, 2
ORDER BY 1, 2;
