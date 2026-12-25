-- Kuralların ve modelin ortak kullandığı özellik tablosu
-- Yalnızca işlem anında bilinen bilgileri içerir; bakiye sütunları sızıntı nedeniyle alınmamıştır.
-- Tablo olarak saklanır: alıcı geçmişi her sorguda 6,3 milyon satırdan yeniden hesaplanmaz.

DROP TABLE IF EXISTS fraud.ozellikler;

CREATE TABLE fraud.ozellikler AS
WITH alici_ilk AS (
    SELECT namedest,
           MIN(step) AS ilk_saat
    FROM fraud.transactions
    GROUP BY namedest
)
SELECT t.step,
       t.step % 24            AS saat,
       t.type,
       t.amount,
       t.step = a.ilk_saat    AS ilk_alici,
       t.isfraud,
       t.isflaggedfraud
FROM fraud.transactions t
JOIN alici_ilk a ON a.namedest = t.namedest
WHERE t.type IN ('TRANSFER', 'CASH_OUT');

ANALYZE fraud.ozellikler;
