-- PaySim veri modeli: her satır bir para hareketi
-- Sütun adları kaynak dosyadaki sırayla aynıdır

CREATE SCHEMA IF NOT EXISTS fraud;

CREATE TABLE fraud.transactions (
    step            INTEGER       NOT NULL,   -- simülasyonun kaçıncı saati
    type            VARCHAR(10)   NOT NULL,
    amount          NUMERIC(14,2) NOT NULL,
    nameorig        VARCHAR(20)   NOT NULL,   -- gönderen
    oldbalanceorg   NUMERIC(14,2) NOT NULL,
    newbalanceorig  NUMERIC(14,2) NOT NULL,
    namedest        VARCHAR(20)   NOT NULL,   -- alıcı
    oldbalancedest  NUMERIC(14,2) NOT NULL,
    newbalancedest  NUMERIC(14,2) NOT NULL,
    isfraud         SMALLINT      NOT NULL,   -- gerçek durum
    isflaggedfraud  SMALLINT      NOT NULL    -- mevcut sistemin işaretlediği işlem
);
