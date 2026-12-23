[English](README.md) | **Türkçe**

# Olist: Müşteriler neden geri gelmiyor?

**Ana bulgu:** Olist neredeyse tamamen yeni müşteriyle büyüyor; 93.096 müşterinin yalnızca **%2,13'ü** ilk alışverişinden sonra geri gelmiş. Geç teslimat yorum puanlarını belirgin biçimde düşürüyor, ancak düşük geri gelme oranını açıklamıyor: **4-5 yıldız veren müşterilerin de yalnızca %2'si 180 gün içinde geri geliyor.**

![Panel, 1. sayfa: müşterilerin geri gelmesi](dashboard_retention.png)

## İş soruları

1. Müşteriler neden geri gelmiyor?
2. Hangi müşterilere yatırım yapmaya değer?

## Veri

- Kaynak: [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle, CC BY-NC-SA 4.0). Ham veri bu depoda yer almıyor.
- Gerçek ve anonim siparişler; 9 tablonun 8'i kullanıldı, merkezde `orders` tablosu var.
- Analiz kapsamı: Ocak 2017 – Ağustos 2018 arasında teslim edilmiş 96.203 sipariş, 13,18 milyon R$ ürün satışı. Bu aralığın dışındaki aylar eksik.

## Ana bulgular

**1. Yaygın olarak kullanılan %3'lük oran gerçeğin üzerinde.** Müşterilerin %3,00'ünün birden fazla siparişi var. Ancak bu müşterilerin 850'si ikinci siparişini bir gün dolmadan, 711'i ilk beş dakika içinde vermiş; ortanca fark bir saniye. Bu siparişler ikiye bölünmüş tek bir sepete işaret ediyor. Yalnızca en az bir gün sonraki alışverişler sayıldığında oran %2,13'e iniyor.

**2. En önemli dönem ilk 90 gün.** Bir yıl boyunca izlenebilen 22.054 müşterinin 298'i ilk 90 günde geri gelmiş; sonraki 90 günlük dönemlerde bu sayı 171, 136 ve 126.

**3. Geç teslimat yorum puanlarını belirgin biçimde düşürüyor.** Geç gelen siparişlerin %62'si, zamanında gelenlerin %9'u 1-2 yıldız alıyor (farkın %95 güven aralığı 52,0 ile 54,4 puan arasında). Fark en büyük altı eyaletin her birinde sürüyor. Gecikme eşit dağılmıyor: geç teslimat oranı Mart 2018'de %19'a çıkmış; Ceará'da %13,8, São Paulo'da %4,5.

![Gecikmeye göre kötü yorum oranı](late_delivery_reviews.png)

**4. Teslimatın düzeltilmesi tek başına geri gelme oranını belirgin biçimde artırmaz.** 180 gün içinde, ilk siparişine kötü yorum yazanların %1,65'i, memnun olanların %2,01'i geri geliyor. Fark küçük ve anlamlılık sınırında (p = 0,041; iki test için düzeltilmiş eşik 0,025). Siparişini geç teslim alanlar, zamanında alanlar kadar geri gelseydi 56.192 müşteride yaklaşık 16 kişi daha dönerdi ve oran %1,95'ten %1,97'ye çıkardı.

![Yorum puanına göre geri gelme oranı](reviews_return_rate.png)

**5. Satışların çoğu müşterilerin dörtte birinden geliyor.** Yeni ve uyuyan yüksek harcamalı müşteriler birlikte müşterilerin %24'ü, satışların %59'u.

| Segment | Müşteri | Müşteri payı | Ortalama harcama (R$) | Satış payı |
| --- | --- | --- | --- | --- |
| Sadık (geri gelen) | 1.984 | %2,1 | 272 | %4,1 |
| **Yeni, yüksek harcama** | **8.822** | **%9,5** | **358** | **%24,0** |
| Yeni, standart | 27.674 | %29,7 | 71 | %15,0 |
| Uyuyan, yüksek harcama | 13.192 | %14,2 | 349 | %35,0 |
| Uyuyan, standart | 41.424 | %44,5 | 70 | %22,0 |

*Yeni: son siparişi 1 Eylül 2018'den önceki 180 gün içinde. Yüksek harcama: en üst %25 (154 R$ ve üzeri).*

## Öneriler

1. **Yeni ve yüksek harcamalı müşteriler için geri kazanım kampanyası yapılmalı.** Bu segmentteki 8.822 müşteriye alışverişlerinden sonraki 90 gün içinde ulaşılmalı ve etki A/B testiyle ölçülmeli.
2. **Geç teslimat, yorum puanlarını korumak için azaltılmalı** ve müşteri tutma bütçesinden ayrı planlanmalı. Öncelik, 4 gün ve üzeri gecikme riski taşıyan siparişlerde olmalı; bu grupta yorumların çoğu 1-2 yıldız.

## Panel

Yıldız şema üzerine kurulu iki sayfalık Power BI raporu: ortada siparişler, çevresinde müşteri, takvim ve eyalet tabloları.

- **Customer retention:** satış, cohort, müşteri segmentleri ve ilk yorum puanına göre geri gelme
- **Delivery and reviews:** gecikmeye göre kötü yorum, aya ve eyalete göre geç teslimat oranı

![Panel, 2. sayfa: teslimat ve yorumlar](dashboard_delivery.png)

[olist_dashboard.pbix](olist_dashboard.pbix) dosyası Power BI Desktop ile açılır; veri dosyanın içinde. Bu veri Olist veri setinden türetildi ve aynı CC BY-NC-SA 4.0 lisansına tabi.

## Sınırlar

- Veri gözlemsel: ilişkileri gösterir, nedenselliği kanıtlamaz ve bir kampanyanın işe yarayıp yaramayacağını söyleyemez.
- Olist dışındaki alışverişler görünmüyor; "kaybedilen" müşterilerin bir kısmı başka yerden almış olabilir.

## Yaklaşım

| Adım | Dosya |
| --- | --- |
| Tablolar ve yükleme | [01](sql/01_tablolar.sql), [01b](sql/01b_csv_yukle.sql), [02](sql/02_yukleme_kontrolu.sql) |
| Veri kalitesi kontrolleri | [03](sql/03_veri_kalitesi.sql) |
| Temiz sipariş görünümü | [04](sql/04_temiz_tablo.sql) |
| Cohort analizi | [05](sql/05_cohort.sql) |
| Müşteri segmentleri (RFM) | [06](sql/06_rfm.sql) |
| Teslimat gecikmesi, yorumlar ve geri gelme | [notebook](teslimat_analizi.ipynb) |
| Power BI için yıldız şema | [07](sql/07_powerbi.sql) |
| DAX ölçüleri ve tema | [olculer.dax](powerbi/olculer.dax), [tema.json](powerbi/tema.json) |
| Panel | [olist_dashboard.pbix](olist_dashboard.pbix) |

Her adımın kararları ve sonuçları: [bulgular.md](bulgular.md).

**Segmentasyon yöntemi.** Standart RFM puanlaması denendi ve elendi: müşterilerin %97'sinin tek siparişi olduğu için sipariş sayısına göre beş eşit gruba bölündüğünde aynı davranan müşteriler farklı puan alıyor. Segmentlerde bunun yerine müşterinin geri gelip gelmediği kullanıldı.

## Nasıl çalıştırılır?

1. Veri setini Kaggle'dan indirip `data/` klasörüne yerleştirin.
2. PostgreSQL'de `sql/01_tablolar.sql` dosyasını çalıştırın.
3. Proje klasöründe: `psql -d bootcamp -f sql/01b_csv_yukle.sql`
4. 02'den 07'ye kadar olan dosyaları sırayla çalıştırın.
5. `pip install -r requirements.txt`, ardından `teslimat_analizi.ipynb` dosyasını çalıştırın. PostgreSQL şifrenizi sorar.
6. `olist_dashboard.pbix` dosyasını açın. Veriyi yenilemek için kendi PostgreSQL veritabanınıza bağlayın.

## Araçlar

PostgreSQL (CTE, pencere fonksiyonları, view) · DBeaver · Python (pandas, SciPy, statsmodels, matplotlib) · Power BI (yıldız şema, DAX)
