-- Kuralların karşılaştırılması
-- Kuralların sınırları keşif bulgularına dayanır (03_kesif.sql: 2, 4 ve 5. sorgular).
-- precision: alarmlar içinde gerçek dolandırıcılıkların payı
-- recall   : dolandırıcılık işlemleri içinde yakalananların payı
-- tutar    : dolandırıcılık işlemlerinin toplam tutarı içinde yakalananların payı
-- Kaçırılan işlemler de paydada kalmalıdır; bu nedenle alarm koşulu WHERE yerine FILTER ile verilir.
WITH kurallar AS (
    SELECT isfraud,
           amount,
           isflaggedfraud = 1                                      AS mevcut,
           saat BETWEEN 2 AND 7                                    AS k1,
           type = 'TRANSFER' AND ilk_alici AND amount >= 1000000   AS k2,
           type = 'CASH_OUT' AND amount >= 1000000                 AS k3
    FROM fraud.ozellikler
)
SELECT v.kural,
       COUNT(*) FILTER (WHERE v.alarm)                                          AS alarm,
       SUM(isfraud) FILTER (WHERE v.alarm)                                      AS yakalanan,
       COUNT(*) FILTER (WHERE v.alarm AND isfraud = 0)                          AS yanlis_alarm,
       ROUND(100.0 * SUM(isfraud) FILTER (WHERE v.alarm)
                   / COUNT(*) FILTER (WHERE v.alarm), 1)                        AS precision_yuzde,
       ROUND(100.0 * SUM(isfraud) FILTER (WHERE v.alarm) / SUM(isfraud), 1)     AS recall_yuzde,
       ROUND(100.0 * SUM(amount) FILTER (WHERE v.alarm AND isfraud = 1)
                   / SUM(amount) FILTER (WHERE isfraud = 1), 1)                 AS yakalanan_tutar_yuzde
FROM kurallar
CROSS JOIN LATERAL (VALUES
    ('0) Mevcut sistem',                    mevcut),
    ('1) Gece 02:00-07:59',                 k1),
    ('2) Yeni alıcıya 1 milyon+ transfer',  k2),
    ('3) 1 milyon+ nakit çekme',            k3),
    ('4) Üç kuraldan en az biri',           k1 OR k2 OR k3)
) AS v(kural, alarm)
GROUP BY v.kural
ORDER BY v.kural;
