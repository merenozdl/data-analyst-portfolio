# Olist: Bulgular ve Kararlar

Bu doküman, analizin her adımındaki bulguları ve alınan kararları gerekçeleriyle özetler. Tutarlar Brezilya reali (R$) cinsindendir.

## 1. Yükleme

- 8 tablo eksiksiz yüklendi; satır sayıları ve tutar toplamları kontrol edildi ([02](sql/02_yukleme_kontrolu.sql)).
- Yorum dosyasında ters bölü (`\`) ile biten bir yorum, bu işareti kaçış karakteri sayan araçlarda yüklemeyi yarıda kesiyor. Yorumlar, bu işaret düzeltilmiş ve satır sayısı doğrulanmış bir kopyadan yüklendi. `01b_csv_yukle.sql` içindeki `\copy` komutu bu sorundan etkilenmiyor.
- **Sınır:** Yorumlar Olist'in GitHub'da yayımladığı sürümden (99.224 yorum). Veri setinin eski bir kopyasında 776 yorum daha var; ortak yorumların puanları birebir aynı.
- 610 ürünün boş metin olarak yüklenen kategorisi `NULL` değerine çevrildi.

## 2. Veri kalitesi

| Bulgu | Sayı | Karar |
| --- | --- | --- |
| 2016 ile Eylül–Ekim 2018 eksik (çoğunda 1–16 sipariş) | 5 ay | Analiz Ocak 2017 – Ağustos 2018 ile sınırlı |
| Teslim edilmemiş siparişler | %2,98 | Yalnızca `delivered` |
| Teslim edildi ama teslim tarihi yok | 8 | Kapsam dışı bırakıldı |
| Kargoya verilmeden teslim edilmiş görünen | 23 | Kapsamda tutuldu; kargoya veriliş tarihi analizde kullanılmıyor |
| Ürün + kargo tutarı ödemeyle uyuşmayan sipariş | 260 (%0,26) | Satış için ödeme değil, ürün fiyatı kullanılıyor |
| Birden fazla yorumu olan sipariş | 547 | En son yorum alındı |

**Müşteri kimliği:** `customer_id` her siparişte değişiyor. Kişiyi `customer_unique_id` gösteriyor; bütün müşteri analizleri onunla yapıldı.

**Satır çoğalması:** Ürün ve ödeme tabloları doğrudan birleştirilirse ürün satışı 13,59 yerine 14,21 milyon görünüyor. Bu yüzden her tablo önce sipariş başına tek satıra indirildi.

Bu kararlar `olist.v_siparis` görünümünde toplandı: 96.203 sipariş, 93.096 müşteri, 13.179.777,95 R$ ürün satışı.

## 3. Cohort

- Hiçbir cohort, sonraki 6 ayın hiçbirinde %1'e ulaşmıyor. En yüksek değer %0,72 (Ekim 2017 grubu, 1. ay).
- Veri dönemi dışında kalan aylar tabloda 0 yerine boş bırakıldı.
- **Geri gelme tanımı:** ilk siparişten en az 1 gün sonra yeni sipariş. Aynı gün verilen 850 ikinci siparişin 711'i ilk 5 dakikada, ortanca fark 1 saniye. Oran %3,00'ten %2,13'e indi.

**Elenen açıklama:** 180 günlük geri gelme oranı 2017'nin son çeyreğinde en düşük düzeyde (%2,64). Bu düşüşün Black Friday müşterilerinden kaynaklandığı varsayımı sınandı; Kasım (%2,80) Ekim'den (%2,70) ve Aralık'tan (%2,36) düşük olmadığı için elendi.

*Bu paragraftaki 180 günlük oranlar aynı gün verilen siparişleri de içerir.*

## 4. Müşteri segmentleri

| Ölçüt | Kural | Gerekçe |
| --- | --- | --- |
| F | İlk siparişten en az 1 gün sonra yeniden alışveriş | Müşterilerin %97'sinin tek siparişi var; `NTILE` puanları ayırt edici değil |
| R | Son siparişin 180 gün içinde olması | Cohort analizindeki gözlem süresiyle aynı |
| M | Harcamanın üst %25'te olması (154 R$ ve üzeri) | Aynı tutarda harcayan müşterileri farklı gruplara ayırmaz |

**Öncelik önerisi:** Yeni ve yüksek harcamalı 8.822 müşteri. Müşterilerin %9,5'i, satışların %24'ü ve geri gelmenin en olası olduğu döneme en yakın grup.

**Sınırlar:** Yüksek harcayanlar belirgin biçimde daha sık geri gelmiyor (180 günde %2,08'e karşı %1,90). Kampanyanın etkisi ancak A/B testiyle ölçülebilir.

## 5. Teslimat, yorum ve geri gelme ([notebook](teslimat_analizi.ipynb))

**Geç teslimat yorum puanını belirgin biçimde düşürüyor.**

| Teslimat | Sipariş | Ortalama puan | 1-2 yıldız |
| --- | --- | --- | --- |
| Zamanında | 89.182 | 4,29 | %9,2 |
| 1-3 gün geç | 1.851 | 3,29 | %32,1 |
| 4-7 gün geç | 1.748 | 2,10 | %67,7 |
| 8-14 gün geç | 1.446 | 1,67 | %80,2 |
| 15+ gün geç | 1.333 | 1,72 | %78,3 |

Mann-Whitney U testi p < 0,001. Fark en büyük altı eyaletin hepsinde sürüyor, bölgeyle açıklanmıyor.

**Kötü deneyim, düşük geri gelme oranının ana nedeni değil.**

| İlk sipariş | Müşteri | 180 günde geri gelen | Test |
| --- | --- | --- | --- |
| Geç / zamanında | 3.928 / 52.264 | %1,58 / %1,97 | p = 0,083 |
| 1-2 / 4-5 yıldız | 7.446 / 43.441 | %1,65 / %2,01 | p = 0,041 |

- İki test yapıldığı için Bonferroni eşiği 0,025; iki fark da bu eşiği geçmiyor.
- 180 gün teslim tarihinden sayıldığında sonuç aynı yönde (p = 0,063 ve 0,026).
- Gecikme tamamen önlenseydi yaklaşık 16 müşteri daha geri gelirdi (%1,95 → %1,97).

**Sonuç:** Teslimatın iyileştirilmesi yorum puanı için değerli, ancak müşteri tutma sorununu tek başına çözmez. Memnun müşteriler de geri gelmediği için öncelik, müşteriye geri gelme nedeni sunan çalışmalarda olmalı.

**Test seçimi:** Puan 1-5 arası sıralı bir ölçek ve dağılımı çarpık (çoğu 5). Bu nedenle ortalamaya dayanan t-testi yerine sıralamaya dayanan Mann-Whitney U testi kullanıldı.

## 6. Panel ([Power BI](olist_dashboard.pbix))

Veri modeli yıldız şema ([07](sql/07_powerbi.sql)): ortada siparişler, çevresinde müşteri, takvim ve eyalet tabloları. Ölçüler [olculer.dax](powerbi/olculer.dax) dosyasında.

| Karar | Gerekçe |
| --- | --- |
| Cohort tablosu diğerlerine bağlı değil | Satırları sipariş değil, cohort ve ay özeti; yalnızca ısı haritasını besliyor |
| Yorum puanı grafiğinde 180 günlük oran | Yalnızca 180 günü tamamen görülebilen müşteriler karşılaştırılıyor |
| Eyalet grafiğinde en az 1.000 sipariş | Az siparişli eyaletlerde birkaç geç teslimat oranı çok değiştiriyor |

**Panelde öne çıkan yeni bulgu:** Gecikme eşit dağılmıyor. Geç teslimat oranı Kasım 2017'de %12, Şubat 2018'de %14, Mart 2018'de %19. Eyaletlerde en yüksek Ceará (%13,8), Bahia (%12,2) ve Rio de Janeiro (%12,1); São Paulo %4,5. Veri bu artışların nedenini açıklamıyor; kargo firması kayıtlarının incelenmesi gerekir.
