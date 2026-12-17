[English](README.md) | **Türkçe**

# A/B Testi: Yeni sayfa dönüşüm oranını artırdı mı?

## Özet

**Öneri: yeni sayfa yayına alınmamalı.** 290.584 kullanıcıyla yapılan 22 günlük testte yeni sayfa dönüşüm oranını artırmadı (%11,88'e karşı %12,04, p = 0,19). Fark için %95 güven aralığı −0,39 ile +0,08 puan arasında. Yani en iyimser senaryoda bile kazanç 0,1 puanın altında.

![Haftalık dönüşüm oranı](weekly_conversion.png)

## İş sorusu

Bir e-ticaret şirketi yeniden tasarlanan bir açılış sayfasını mevcut sayfayla karşılaştırdı. Yeni sayfa eskisinin yerini almalı mı?

## Veri

- Kaynak: [Kaggle – A/B testing](https://www.kaggle.com/zhangluyuan/ab-testing) (ham veri bu depoda yer almıyor)
- 294.478 satır: `user_id`, `timestamp`, `group`, `landing_page`, `converted`
- Test dönemi: 2–24 Ocak 2017

## Yöntem

1. **Hipotez ve metrik.** Birincil metrik: dönüşüm oranı. H0: iki sayfanın dönüşüm oranı aynı. H1: dönüşüm oranları farklı. α = 0,05.
2. **Veri kalite kontrolleri.**
   - Grubu ile gördüğü sayfa eşleşmeyen 3.893 satır (%1,3) çıkarıldı; örneğin yeni sayfayı gören kontrol grubu kullanıcıları.
   - Tekrar eden 1 kullanıcı çıkarıldı; geriye 290.584 tekil kullanıcı kaldı.
   - Grup dengesi kontrolü: gruplar dengeli (145.274'e karşı 145.310, ki-kare p = 0,95).
3. **Test.** İki oran z-testi ve fark için %95 güven aralığı.
4. **Sağlamlık kontrolleri.**
   - Güç analizi: 1 puanlık bir artış ≈ 1,00 güçle yakalanırdı. Yani fark bulunamaması örneklemin küçüklüğünden kaynaklanmıyor.
   - Haftalık kırılım: fark her hafta −0,15 ile −0,16 puan arasında sabit, yenilik etkisi yok.
   - Hafta içi / hafta sonu kırılımı.

## Sonuçlar

| Grup | Kullanıcı | Dönüşüm | Dönüşüm oranı |
| --- | --- | --- | --- |
| Eski sayfa (control) | 145.274 | 17.489 | %12,04 |
| Yeni sayfa (treatment) | 145.310 | 17.264 | %11,88 |

Fark: −0,16 puan · p = 0,19 · %95 güven aralığı: −0,39 ile +0,08 puan

## Bulgular ve öneriler

- **Yeni sayfa yayına alınmamalı.** Hiçbir dönemde ya da segmentte dönüşümü artırmıyor.
- **Hafta sonu etkisi (keşifsel).** Hafta sonları yeni sayfanın dönüşümü 0,48 puan daha düşük (p = 0,037). İki segment test edildiği için yapılan düzeltmeden sonra (Bonferroni eşiği 0,025) bu fark anlamlı değil. Hafta sonuna yönelik bir değişiklik planlanırsa ayrıca test edilmeli.
- **Dış etken.** Dört hafta boyunca dönüşüm iki grupta da arttı. Bu, kontrol grubunun neden şart olduğunu gösteriyor: yalnızca yeni sayfa ölçülseydi, ona ait olmayan bir artış ona mal edilecekti.
- **Deney kurulumu.** Trafiğin %1,3'ü yanlış sayfayı gördü. Bir sonraki testten önce kullanıcı atama sistemi kontrol edilmeli.

## Araçlar

Python (pandas, SciPy, statsmodels, matplotlib), Jupyter

## Çalıştırma

1. Yukarıdaki Kaggle bağlantısından `ab_data.csv` dosyasını indirip bir `data/` klasörüne koy.
2. `ab_test.ipynb` dosyasını çalıştır.