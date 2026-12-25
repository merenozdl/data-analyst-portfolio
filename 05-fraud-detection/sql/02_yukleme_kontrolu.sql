-- Yükleme kontrolü: satır sayısı ve toplamlar kaynak dosyadan hesaplanan değerlerle karşılaştırılır
SELECT 'satır' AS kontrol, COUNT(*)::numeric AS sonuc, 6362620 AS beklenen FROM fraud.transactions
UNION ALL
SELECT 'toplam tutar', SUM(amount), 1144392944759.77 FROM fraud.transactions
UNION ALL
SELECT 'dolandırıcılık', SUM(isfraud), 8213 FROM fraud.transactions
UNION ALL
SELECT 'dolandırılan tutar', SUM(amount) FILTER (WHERE isfraud = 1), 12056415427.84 FROM fraud.transactions
UNION ALL
SELECT 'sistemin işaretlediği', SUM(isflaggedfraud), 16 FROM fraud.transactions;
