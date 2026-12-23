[English](README.md) | **Türkçe**

# Olist: Müşteriler neden geri gelmiyor?

> **Durum: devam ediyor.** Veri hazırlığı, cohort analizi ve müşteri segmentleri SQL ile tamamlandı. Sırada Python ile teslimat ve yorum analizi, sonra Power BI paneli var.

**Şimdiye kadarki bulgu:** Olist neredeyse tamamen yeni müşteriyle büyüyor. 93.096 müşterinin yalnızca **%2,13'ü** ilk alışverişinden sonra geri gelmiş. Hiçbir aylık grupta, sonraki altı ayın herhangi birinde geri gelme oranı %1'e ulaşmıyor.

## İş soruları

1. Müşteriler neden geri gelmiyor?
2. Hangi müşterilere yatırım yapmaya değer?

## Veri

- Kaynak: [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle, CC BY-NC-SA 4.0). Ham veri bu repoda yok.
- Gerçek ve anonim siparişler; 9 tablonun 8'i kullanıldı, merkezde `orders` tablosu var.
- Analiz kapsamı: Ocak 2017 – Ağustos 2018 arasında teslim edilmiş 96.203 sipariş, 13,18 milyon R$ ürün satışı. Bu aralığın dışındaki aylar eksik.

## Ana bulgular

**1. Bilinen %3'lük oran gerçeği olduğundan iyi gösteriyor.** Müşterilerin %3,00'ünün birden fazla siparişi var. Ama 850'si ikinci siparişini bir gün dolmadan vermiş; 711'i ilk beş dakikada, ortanca fark bir saniye. Bunlar ikiye bölünmüş tek sepet gibi görünüyor. En az bir gün sonraki alışverişler sayılınca oran %2,13'e iniyor.

**2. En önemli dönem ilk 90 gün.** Bir yıl boyunca izlenebilen 22.054 müşterinin 298'i ilk 90 günde geri gelmiş; sonraki 90 günlük dönemlerde bu sayı 171, 136 ve 126.

**3. Müşterilerin dörtte biri satışın çoğunu getiriyor.** Yeni ve uyuyan yüksek harcamalı müşteriler birlikte müşterilerin %24'ü, satışların %59'u.

| Segment | Müşteri | Müşteri payı | Ortalama harcama (R$) | Satış payı |
| --- | --- | --- | --- | --- |
| Sadık (geri gelen) | 1.984 | %2,1 | 272 | %4,1 |
| **Yeni, yüksek harcama** | **8.822** | **%9,5** | **358** | **%24,0** |
| Yeni, standart | 27.674 | %29,7 | 71 | %15,0 |
| Uyuyan, yüksek harcama | 13.192 | %14,2 | 349 | %35,0 |
| Uyuyan, standart | 41.424 | %44,5 | 70 | %22,0 |

*Yeni: son siparişi 1 Eylül 2018'den önceki 180 gün içinde. Yüksek harcama: en üst %25 (154 R$ ve üzeri).*

**Şimdiki öneri:** Yeni ve yüksek harcamalı müşterilere, alışverişlerinden sonraki 90 gün içinde ulaşmak ve etkisini A/B testiyle ölçmek. Bir kampanyanın işe yarayıp yaramayacağını bu veri gösteremez.

## Yaklaşım

| Adım | Dosya | Durum |
| --- | --- | --- |
| Tablolar ve yükleme | [01](sql/01_tablolar.sql), [01b](sql/01b_csv_yukle.sql), [02](sql/02_yukleme_kontrolu.sql) | Tamam |
| Veri kalitesi kontrolleri | [03](sql/03_veri_kalitesi.sql) | Tamam |
| Temiz sipariş görünümü | [04](sql/04_temiz_tablo.sql) | Tamam |
| Cohort analizi | [05](sql/05_cohort.sql) | Tamam |
| Müşteri segmentleri (RFM) | [06](sql/06_rfm.sql) | Tamam |
| Teslimat gecikmesi, yorumlar ve geri gelme | Python notebook | Sırada |
| Panel | Power BI | Planlandı |

Her adımın kararları ve sonuçları: [bulgular.md](bulgular.md).

**Neden standart RFM puanı değil?** Müşterilerin %97'sinin tek siparişi var. Sipariş sayısına göre beş eşit gruba bölünce aynı davranan müşteriler farklı puan alıyor. Bu yüzden segmentlerde "geri geldi / gelmedi" bilgisi kullanıldı.

## Nasıl çalıştırılır?

1. Veri setini Kaggle'dan indirip `data/` klasörüne koyun.
2. PostgreSQL'de `sql/01_tablolar.sql` dosyasını çalıştırın.
3. Proje klasöründe: `psql -d bootcamp -f sql/01b_csv_yukle.sql`
4. 02'den 06'ya kadar olan dosyaları sırayla çalıştırın.

## Araçlar

PostgreSQL (CTE, pencere fonksiyonları, view) · DBeaver · sırada Python ve Power BI
