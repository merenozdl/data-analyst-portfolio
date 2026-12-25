-- PaySim veri modeli: her satır bir para hareketi
-- Sütun adları kaynak dosyadaki sırayla aynıdır

CREATE SCHEMA IF NOT EXISTS fraud;

CREATE TABLE fraud.transactions (
    step            INTEGER       NOT NULL,   -- simülasyonun kaçıncı saati
    type            VARCHAR(10)   NOT NULL,
    amount          NUMERIC(14,2) NOT NULL,
    nameorig        VARCHAR(20)   NOT NULL,   -- gönderen
    oldbalanceorg   NUMERIC(14,2) NOT NULL,   -- gönderenin işlem öncesi bakiyesi
    newbalanceorig  NUMERIC(14,2) NOT NULL,   -- gönderenin işlem sonrası bakiyesi
    namedest        VARCHAR(20)   NOT NULL,   -- alıcı
    oldbalancedest  NUMERIC(14,2) NOT NULL,   -- alıcının işlem öncesi bakiyesi
    newbalancedest  NUMERIC(14,2) NOT NULL,   -- alıcının işlem sonrası bakiyesi
    isfraud         SMALLINT      NOT NULL,   -- 1: dolandırıcılık, 0: normal işlem
    isflaggedfraud  SMALLINT      NOT NULL    -- 1: mevcut sistemin alarm verdiği işlem
);
