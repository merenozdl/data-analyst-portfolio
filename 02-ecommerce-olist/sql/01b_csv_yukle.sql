-- Olist: CSV'leri tek komutla yükle (DBeaver'daki Import Data yerine kullanılabilir)
-- Proje klasöründe, CSV'ler data/ içindeyken terminalden çalıştır:
--   psql -d bootcamp -f sql/01b_csv_yukle.sql
--
-- Neden bu yol da var? order_reviews dosyasında ters bölü (\) ile biten bir yorum var.
-- DBeaver bu işareti kaçış karakteri sayıp yüklemeyi yarıda kesiyor; \copy sorunsuz okuyor.
-- Sıra önemli: önce bağlanılan tablolar, sonra bağlananlar (yabancı anahtar).

\copy olist.customers            FROM 'data/olist_customers_dataset.csv'            WITH (FORMAT csv, HEADER, ENCODING 'UTF8')
\copy olist.sellers              FROM 'data/olist_sellers_dataset.csv'              WITH (FORMAT csv, HEADER, ENCODING 'UTF8')
\copy olist.products             FROM 'data/olist_products_dataset.csv'             WITH (FORMAT csv, HEADER, ENCODING 'UTF8')
\copy olist.category_translation FROM 'data/product_category_name_translation.csv'  WITH (FORMAT csv, HEADER, ENCODING 'UTF8')
\copy olist.orders               FROM 'data/olist_orders_dataset.csv'               WITH (FORMAT csv, HEADER, ENCODING 'UTF8')
\copy olist.order_items          FROM 'data/olist_order_items_dataset.csv'          WITH (FORMAT csv, HEADER, ENCODING 'UTF8')
\copy olist.order_payments       FROM 'data/olist_order_payments_dataset.csv'       WITH (FORMAT csv, HEADER, ENCODING 'UTF8')
\copy olist.order_reviews        FROM 'data/olist_order_reviews_dataset.csv'        WITH (FORMAT csv, HEADER, ENCODING 'UTF8')

-- İstatistikleri güncelle; yapılmazsa sonraki sorgular dakikalarca sürebilir
ANALYZE olist.customers;
ANALYZE olist.sellers;
ANALYZE olist.products;
ANALYZE olist.category_translation;
ANALYZE olist.orders;
ANALYZE olist.order_items;
ANALYZE olist.order_payments;
ANALYZE olist.order_reviews;
