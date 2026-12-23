# Olist: adım adım bulgular ve kararlar

Her adımda ne sorduk, ne bulduk, ne karar verdik. Tutarlar Brezilya reali (R$).

## 1. Yükleme

- 8 tablo eksiksiz yüklendi; satır sayıları ve tutar toplamları kontrol edildi ([02](sql/02_yukleme_kontrolu.sql)).
- Yorum dosyasında ters bölü (`\`) ile biten bir yorum, DBeaver'ın yüklemesini yarıda kesti. Yorumlar, bu işaret düzeltilmiş ve satır sayısı doğrulanmış bir kopyadan yüklendi. `01b_csv_yukle.sql` bu sorunu yaşamaz.
- **Sınır:** Yorumlar Olist'in GitHub'da yayımladığı sürümden (99.224 yorum). Veri setinin eski bir kopyasında 776 yorum daha var; ortak yorumların puanları birebir aynı.
- 610 ürünün kategorisi boş metin olarak yüklenmişti, `NULL` yapıldı.

## 2. Veri kalitesi

| Bulgu | Sayı | Karar |
| --- | --- | --- |
| 2016 ile Eylül–Ekim 2018 eksik (çoğunda 1–16 sipariş) | 5 ay | Analiz Ocak 2017 – Ağustos 2018 ile sınırlı |
| Teslim edilmemiş siparişler | %2,98 | Yalnızca `delivered` |
| Teslim edildi ama teslim tarihi yok | 8 | Çıkarıldı |
| Kargoya verilmeden teslim edilmiş görünen | 23 | Kaldı; kargoya veriliş tarihi kullanılmıyor |
| Ürün + kargo tutarı ödemeyle uyuşmayan sipariş | 260 (%0,26) | Satış için ödeme değil, ürün fiyatı kullanılıyor |
| Birden fazla yorumu olan sipariş | 547 | En son yorum alındı |

**Müşteri kimliği:** `customer_id` her siparişte değişiyor. Kişiyi `customer_unique_id` gösteriyor; bütün müşteri analizleri onunla yapıldı.

**Satır çoğalması:** Ürün ve ödeme tabloları doğrudan birleştirilirse ürün satışı 13,59 yerine 14,21 milyon görünüyor. Bu yüzden her tablo önce sipariş başına tek satıra indirildi.

Bu kararlar `olist.v_siparis` görünümünde toplandı: 96.203 sipariş, 93.096 müşteri, 13.179.777,95 R$ ürün satışı.

## 3. Cohort

- Hiçbir cohort, sonraki 6 ayın hiçbirinde %1'e ulaşmıyor. En yüksek değer %0,72 (Ekim 2017 grubu, 1. ay).
- Henüz yaşanmamış aylar tabloda 0 değil, boş bırakıldı.
- **Geri gelme tanımı:** ilk siparişten en az 1 gün sonra yeni sipariş. Aynı gün verilen 850 ikinci siparişin 711'i ilk 5 dakikada, ortanca fark 1 saniye. Oran %3,00'ten %2,13'e indi.

**Elenen açıklama:** 2017'nin son çeyreğinde 180 günlük geri gelme oranı en düşük (%2,64). Black Friday müşterileri suçlu olabilir diye düşünüldü, ama Kasım (%2,80) Ekim'den (%2,70) ve Aralık'tan (%2,36) düşük değil.

*Bu paragraftaki 180 günlük oranlar aynı gün verilen siparişleri de içerir.*

## 4. Müşteri segmentleri

| Ölçüt | Kural | Neden? |
| --- | --- | --- |
| F | İlk siparişten en az 1 gün sonra yeniden aldı mı? | Müşterilerin %97'sinin tek siparişi var, `NTILE` puanları anlamsız |
| R | Son sipariş 180 gün içinde mi? | Cohort'taki gözlem süresiyle aynı |
| M | Harcaması üst %25'te mi? (154 R$ ve üzeri) | Aynı harcayan müşterileri farklı gruplara ayırmaz |

**Öncelik önerisi:** Yeni ve yüksek harcamalı 8.822 müşteri. Müşterilerin %9,5'i, satışların %24'ü ve geri gelmenin en olası olduğu döneme en yakın grup.

**Sınırlar:** Yüksek harcayanlar belirgin biçimde daha sık geri gelmiyor (180 günde %2,08'e karşı %1,90). Kampanyanın etkisi ancak A/B testiyle ölçülebilir.

## 5. Sıradaki sorular

1. Geç teslimat yorum puanını düşürüyor mu?
2. Kötü deneyim yaşayan müşteri daha mı az geri geliyor?
