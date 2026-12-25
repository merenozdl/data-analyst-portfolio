-- CSV dosyasının yüklenmesi
-- \copy dosyayı istemci tarafında okur; veritabanı sunucusunun klasöre erişim izni gerekmez
\copy fraud.transactions FROM 'data/paysim.csv' WITH (FORMAT csv, HEADER)

-- 6,3 milyon satırlık tabloda planlayıcının doğru plan seçmesi için istatistikler güncellenir
ANALYZE fraud.transactions;
