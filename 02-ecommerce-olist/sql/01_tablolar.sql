-- Olist: e-ticarette müşteri tutma analizi
-- 1. adım: şema ve tablolar
-- DBeaver'da bootcamp veritabanına bağlıyken Alt+X ile bütün script'i çalıştır

CREATE SCHEMA IF NOT EXISTS olist;

-- Müşteri kaydı. DİKKAT: customer_id her siparişte değişir,
-- gerçek kişiyi customer_unique_id gösterir.
CREATE TABLE olist.customers (
    customer_id              CHAR(32)     PRIMARY KEY,
    customer_unique_id       CHAR(32)     NOT NULL,
    customer_zip_code_prefix VARCHAR(5)   NOT NULL,   -- baştaki 0 kaybolmasın diye metin
    customer_city            VARCHAR(100) NOT NULL,
    customer_state           CHAR(2)      NOT NULL
);

CREATE TABLE olist.sellers (
    seller_id              CHAR(32)     PRIMARY KEY,
    seller_zip_code_prefix VARCHAR(5)   NOT NULL,
    seller_city            VARCHAR(100) NOT NULL,
    seller_state           CHAR(2)      NOT NULL
);

-- "lenght" yazım hatası veri setinin kendisinde var; CSV başlığıyla eşleşsin diye korundu
CREATE TABLE olist.products (
    product_id                 CHAR(32) PRIMARY KEY,
    product_category_name      VARCHAR(100),          -- bazı ürünlerde boş
    product_name_lenght        INTEGER,
    product_description_lenght INTEGER,
    product_photos_qty         INTEGER,
    product_weight_g           INTEGER,
    product_length_cm          INTEGER,
    product_height_cm          INTEGER,
    product_width_cm           INTEGER
);

-- Kategori adlarının İngilizcesi (Portekizce -> İngilizce)
CREATE TABLE olist.category_translation (
    product_category_name         VARCHAR(100) PRIMARY KEY,
    product_category_name_english VARCHAR(100) NOT NULL
);

CREATE TABLE olist.orders (
    order_id                      CHAR(32)    PRIMARY KEY,
    customer_id                   CHAR(32)    NOT NULL REFERENCES olist.customers (customer_id),
    order_status                  VARCHAR(20) NOT NULL,
    order_purchase_timestamp      TIMESTAMP   NOT NULL,
    order_approved_at             TIMESTAMP,          -- teslim edilmeyen siparişlerde boş olabilir
    order_delivered_carrier_date  TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP   NOT NULL
);

CREATE TABLE olist.order_items (
    order_id            CHAR(32)      NOT NULL REFERENCES olist.orders (order_id),
    order_item_id       INTEGER       NOT NULL,       -- siparişteki sıra: 1, 2, 3...
    product_id          CHAR(32)      NOT NULL REFERENCES olist.products (product_id),
    seller_id           CHAR(32)      NOT NULL REFERENCES olist.sellers (seller_id),
    shipping_limit_date TIMESTAMP     NOT NULL,
    price               NUMERIC(10,2) NOT NULL,
    freight_value       NUMERIC(10,2) NOT NULL,       -- kargo ücreti
    PRIMARY KEY (order_id, order_item_id)
);

CREATE TABLE olist.order_payments (
    order_id             CHAR(32)      NOT NULL REFERENCES olist.orders (order_id),
    payment_sequential   INTEGER       NOT NULL,      -- bir sipariş birden fazla yolla ödenebilir
    payment_type         VARCHAR(20)   NOT NULL,
    payment_installments INTEGER       NOT NULL,      -- taksit sayısı
    payment_value        NUMERIC(10,2) NOT NULL,
    PRIMARY KEY (order_id, payment_sequential)
);

-- review_id tekrar edebiliyor, bu yüzden anahtar iki sütundan oluşuyor
CREATE TABLE olist.order_reviews (
    review_id               CHAR(32)  NOT NULL,
    order_id                CHAR(32)  NOT NULL REFERENCES olist.orders (order_id),
    review_score            INTEGER   NOT NULL CHECK (review_score BETWEEN 1 AND 5),
    review_comment_title    TEXT,
    review_comment_message  TEXT,
    review_creation_date    TIMESTAMP NOT NULL,
    review_answer_timestamp TIMESTAMP NOT NULL,
    PRIMARY KEY (review_id, order_id)
);
