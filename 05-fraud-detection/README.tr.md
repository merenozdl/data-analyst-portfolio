[English](README.md) | **Türkçe**

# Dolandırıcılık tespiti: hangi alarmlar incelenmeye değer?

**Ana bulgu:** Mevcut sistem 8.213 dolandırıcılık işleminin yalnızca 16'sını yakalıyor. Üç basit SQL kuralı bu sayıyı 4.041'e çıkarıyor. Makine öğrenmesi modeli ise **kuralların kurtardığı parayı günde 422 yerine 165 alarmla** kurtarıyor.

![Günlük alarm sayısına göre kurtarılan para](alert_capacity.png)

## İş soruları

1. Hangi kurallar dolandırıcılığı en az yanlış alarmla yakalar?
2. Bir model, aynı inceleme yüküyle kurallardan daha iyi sonuç verir mi?
3. Alarm sınırı nereye konmalı?

## Veri

- Kaynak: [PaySim](https://www.kaggle.com/datasets/ealaxi/paysim1) (Kaggle). Ham veri bu depoda yer almıyor.
- **Veri sentetiktir:** gerçek bir mobil para hizmetinin kayıtlarından yola çıkan bir simülasyonla üretilmiştir.
- 31 güne yayılan 6.362.620 işlem; 8.213'ü dolandırıcılık (%0,13).

## Ana bulgular

**1. Dolandırıcılık yalnızca iki işlem türünde görülüyor.** Transfer ve nakit çekme dışındaki 3,6 milyon işlemde hiç dolandırıcılık yok. Analiz bu iki türle sınırlandı.

**2. Bakiye sütunları veri sızıntısı içeriyor.** "Hesabın tamamını boşaltan işlem" kuralı dolandırıcılıkların %97,6'sını hiç yanlış alarm vermeden yakalıyor. Bu sonuç gerçekçi değil: normal işlemlerin %90'ında bakiye sıfır ya da tutarın altında. Bakiyeler gerçek davranışı değil simülasyonun üretim biçimini yansıttığı için ne kurallarda ne modelde kullanıldı. Veri setini hazırlayanlar da bu sütunların kullanılmamasını öneriyor.

**3. Gece riski artıran, dolandırıcılığın çoğalması değil.** Dolandırıcılık sayısı günün her saatinde benzer düzeyde. 02:00–07:59 arasında normal işlemler azaldığı için dolandırıcılığın payı %27,8'e çıkıyor.

**4. Üç kural birbirini tamamlıyor.** Birlikte dolandırıcılık işlemlerinin yarısını yakalıyor.

| Kural | Alarm | Yakalanan | Precision | Recall |
| --- | --- | --- | --- | --- |
| Mevcut sistem | 16 | 16 | %100,0 | %0,2 |
| Gece 02:00–07:59 | 7.292 | 2.024 | %27,8 | %24,6 |
| Yeni alıcıya 1 milyon ve üzeri transfer | 18.389 | 1.359 | %7,4 | %16,5 |
| 1 milyon ve üzeri nakit çekme | 1.648 | 1.345 | %81,6 | %16,4 |
| **Üç kuraldan en az biri** | **26.592** | **4.041** | **%15,2** | **%49,2** |

*Precision: alarmların yüzde kaçı doğru. Recall: dolandırıcılıkların yüzde kaçı yakalandı.*

**5. Model, aynı alarm sayısıyla kuralları geçiyor.** Model ilk 12 günden öğrendi, 16–31. günlerde sınandı ve her yönteme 6.727 alarm hakkı verildi.

| Yöntem | Precision | Yakalanan olay | Kurtarılan tutar |
| --- | --- | --- | --- |
| Üç kural | %32,0 | %51,4 | %91,1 |
| Karar ağacı | %34,8 | %74,8 | %92,6 |
| **Gradyan artırmalı ağaçlar** | **%37,3** | **%71,9** | **%95,1** |

*Olay: aynı saatte aynı tutarla yapılan transfer ve nakit çekme. İki işlemden birinin yakalanması parayı kurtarmaya yeter; tutar her olay için bir kez sayıldı.*

![Precision ve recall](precision_recall.png)

**6. Doğru alarm sınırı inceleme maliyetine bağlı.** Veri setinde bu maliyet bulunmadığı için üç varsayım denendi. Sınır, testten ayrı bir dönemde (13–15. gün) seçildi.

| Bir incelemenin maliyeti (varsayım) | Günlük alarm | Precision | Kurtarılan tutar |
| --- | --- | --- | --- |
| 1.000 | 1.144 | %18,1 | %99,6 |
| 5.000 | 399 | %38,7 | %94,9 |
| 10.000 | 165 | %66,9 | %91,3 |

Bu sınırlar test dönemi için en iyi nokta değildir: günlük işlem sayısı 178 binden 32 bine düştüğü için aynı sınır daha az alarm üretir. İşlem hacmi değiştiğinde sınır yeniden belirlenmelidir.

## Öneriler

1. **Üç kural hemen devreye alınmalı.** Uygulaması hızlı, açıklaması kolay ve mevcut sistemden çok daha etkili.
2. **Alarmlar model puanına göre sıralanmalı.** Ekip en riskli işlemden başladığında aynı parayı daha az incelemeyle kurtarır.
3. **Alarm sınırı, gerçek inceleme maliyeti ve ekip kapasitesiyle belirlenmeli,** işlem hacmi değiştikçe güncellenmeli. Tablodaki maliyetler yalnızca yöntemi gösterir.

## Sınırlar

- Veri sentetik olduğu için oranlar gerçek bir kuruma doğrudan taşınamaz. Örneğin gerçek dolandırıcılık günün saatlerine bu kadar eşit dağılmaz.
- Test döneminin büyük bölümünde normal işlem sayısı düşük. Bu, precision değerlerini yükseltir; yöntemler arasındaki karşılaştırma ise yoğun ve sakin günlerde ayrı ayrı doğrulandı.
- Kuralların sınırları verinin tamamına bakılarak seçildi; bu durum karşılaştırmada kuralların lehine.
- Yakalanan bir olayda paranın tamamının kurtarıldığı varsayıldı.
- Simülasyonun gece yarısı başladığı varsayıldı.

## Yaklaşım

| Adım | Dosya |
| --- | --- |
| Tablo ve yükleme | [01](sql/01_tablo.sql), [01b](sql/01b_csv_yukle.sql), [02](sql/02_yukleme_kontrolu.sql) |
| Keşif ve sızıntı kontrolü | [03](sql/03_kesif.sql) |
| Kurallar ve model için özellik tablosu | [04](sql/04_ozellikler.sql) |
| Kuralların karşılaştırılması | [05](sql/05_kurallar.sql) |
| Model, alarm sınırı ve maliyet | [notebook](fraud_modeli.ipynb) |

## Nasıl çalıştırılır?

1. Veri setini Kaggle'dan indirip `data/paysim.csv` adıyla kaydedin.
2. PostgreSQL'de `sql/01_tablo.sql` dosyasını çalıştırın.
3. Proje klasöründe: `psql -d bootcamp -f sql/01b_csv_yukle.sql`
4. 02'den 05'e kadar olan dosyaları sırayla çalıştırın.
5. `pip install -r requirements.txt`, ardından `fraud_modeli.ipynb` dosyasını çalıştırın. PostgreSQL şifrenizi sorar.

## Araçlar

PostgreSQL (CTE, FILTER, LATERAL) · DBeaver · Python (pandas, scikit-learn, matplotlib)
