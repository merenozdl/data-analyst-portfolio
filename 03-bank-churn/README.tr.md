[English](README.md) | **Türkçe**

# Banka müşteri kaybı: hangi müşteriler aranmalı?

**Ana bulgu:** Kartını kapatan müşterileri yaş ya da gelir değil, davranış ayırıyor. Varsayılan maliyetlerle, 3.039 müşterilik test grubunun tamamını aramak **39.375 dolar zarar** ettiriyor. Yalnızca riskli müşterileri aramak ise modelin kullandığı bilgilere göre **2.325 ile 20.550 dolar arasında kazandırıyor.**

![Aranan müşteri sayısına göre net kazanç](campaign_gain.png)

## İş soruları

1. Kartını kapatan müşterileri diğerlerinden ne ayırıyor?
2. Bir model, ayrılma riski yüksek müşterileri önceden gösterebilir mi?
3. Müşteriyi elde tutma kampanyası hangi koşulda kâr getirir?

## Veri

- Kaynak: [Credit Card customers](https://www.kaggle.com/datasets/sakshigoyal7/credit-card-customers) (Kaggle). Ham veri bu depoda yer almıyor.
- 10.127 kredi kartı müşterisi; 1.627'si kartını kapatmış (%16,1).
- Her satır bir müşteridir. Demografik bilgiler ile son 12 ayın kart kullanımı yer alır; tarih bilgisi yoktur.

## Ana bulgular

**1. Ayrılan müşterileri davranış ayırt ediyor, demografi etmiyor.** Yılda en çok 60 işlem yapan müşterilerin %34'ü, 81 ve üzeri işlem yapanların %1,2'si ayrılmış. Gelir gruplarında ise kayıp %13 ile %17 arasında kalıyor.

![Davranışa ve gelire göre müşteri kaybı](churn_drivers.png)

| Özellik | İlişkinin gücü (Cramér's V) | Gruplara göre kayıp |
| --- | --- | --- |
| Yıllık işlem sayısı | 0,41 | %1,2 – %37,0 |
| İşlem sayısındaki yıl içi değişim | 0,39 | %7,4 – %60,0 |
| Devreden borç | 0,34 | %4,6 – %36,2 |
| Bankayla görüşme sayısı | 0,24 | %1,8 – %33,5 |
| Kartın kullanılmadığı ay | 0,20 | %4,5 – %29,9 |
| Ürün sayısı | 0,17 | %10,5 – %27,8 |
| Cinsiyet, gelir, eğitim, yaş, medeni durum, kart türü | 0,04 ve altı | %13,3 – %21,1 |

*Cramér's V: 0 ilişki yok, 1 tam ilişki. Oranlarda 100 müşteriden küçük gruplar dikkate alınmadı.*

**2. Veri setindeki iki sütun cevabı içeriyor.** Adı "Naive_Bayes" ile başlayan sütunlar başka bir modelin çıktısıdır ve ayrılanları hatasız gösterir. Kullanıldıklarında her model kusursuz görüneceği için çıkarıldılar.

**3. Bazı davranışlar ayrılığın nedeni değil, sonucu olabilir.** Kartını kapatan müşterinin işlemi ve borcu doğal olarak azalır. Bankayla altı kez görüşen 54 müşterinin tamamı ayrılmış; bu görüşmeler kart kapatma talebi olabilir. Veride tarih olmadığı için bu ayrım yapılamıyor. Bu nedenle sonuçlar iki sürümle hesaplandı:

- **Tüm davranış (en iyi durum):** bütün bilgiler
- **Erken sinyaller (temkinli durum):** işlem, borç ve görüşme bilgileri hariç

**4. Model iki sürümde de rastgele seçimden daha iyi.** Müşterilerin %70'iyle eğitildi, kalan 3.039 müşteriyle test edildi. Tabloda en riskli %20'lik grubun, ayrılanların ne kadarını içerdiği görülüyor; rastgele seçimde bu oran %20 olurdu.

| Model | Tüm davranış | Erken sinyaller |
| --- | --- | --- |
| Lojistik regresyon | %76,0 | %36,5 |
| Karar ağacı | %86,3 | %40,2 |
| **Gradyan artırmalı ağaçlar** | **%95,9** | **%44,5** |

**5. Kampanyanın kârı doğru listeye bağlı.** Bir müşteri, ayrılma riski *arama maliyeti / (ikna oranı × müşterinin yıllık değeri)* sonucundan yüksekse aranmaya değer. Aşağıdaki hesapta bu sınır %33'tür.

| Kim aranıyor? | Aranan | Ulaşılan ayrılacak müşteri | Net kazanç |
| --- | --- | --- | --- |
| Herkes | 3.039 | 488 | −39.375 $ |
| Basit kural: en çok 60 işlem ve sıfır borç | 344 | 222 | 8.050 $ |
| Model, erken sinyaller | 348 | 147 | 2.325 $ |
| **Model, tüm davranış** | **495** | **439** | **20.550 $** |

*Varsayımlar: arama ve teklif 25 $, ikna oranı %25, elde tutulan müşterinin yıllık değeri 300 $. Basit kural da işlem ve borç bilgisine dayanır; bu nedenle tüm davranış modeliyle aynı şüpheyi taşır.*

**6. Kazanç, ikna oranına çok duyarlı.** Oran %10'a düştüğünde en iyi model bile 1.380 dolar kazandırıyor. Oran %40'a çıktığında kazanç 40.750 dolara ulaşıyor; herkesi aramak bu durumda da zarar ettiriyor.

## Öneriler

1. **Herkesi aramak yerine riskli müşterilerden başlanmalı.** İşlemi azalan ve az ürün kullanan müşteriler önceliklidir.
2. **Kampanya önce pilotla denenmeli.** Riskli müşteriler rastgele iki gruba ayrılır; yalnızca bir grup aranır. Gruplar arasındaki fark, bugün varsayım olan ikna oranını ölçer.
3. **Müşteri bilgileri her ay sonunda saklanmalı.** Böylece hangi davranışın ayrılıktan önce geldiği doğrulanır ve model gerçek bir gelecek tahminiyle sınanabilir.

## Panel

İki sayfalık Power BI raporu, analizin sonuçlarını karar vericiye taşır.

- **Who leaves:** işlem sayısı, ürün sayısı, kullanılmayan ay ve gelire göre müşteri kaybı
- **Campaign planner:** ikna oranı, arama maliyeti ve müşteri değeri değiştirildiğinde kimin aranması gerektiği ve net kazanç

![Panel, 1. sayfa: kim ayrılıyor?](dashboard_customers.png)

![Panel, 2. sayfa: kampanya planlayıcı](dashboard_campaign.png)

[churn_dashboard.pbix](churn_dashboard.pbix) dosyası Power BI Desktop ile açılır. Veriler dosyanın içindedir; ayrıca bağlantı gerekmez.

## Sınırlar

- Veride tarih yoktur. Model, "bugünün bilgisiyle gelecek ayı tahmin etme" biçiminde sınanamadı.
- Maliyet, ikna oranı ve müşteri değeri varsayımdır. Tablolar yöntemi gösterir; karar için gerçek değerler kullanılmalıdır.
- Her müşterinin değeri eşit kabul edildi. Gerçekte harcaması yüksek müşteriler önceliklidir.
- İlişkiler neden-sonuç göstermez. Örneğin müşteriye yeni bir ürün satmanın kaybı azaltacağı bu veriyle söylenemez.

## Yaklaşım

| Adım | Dosya |
| --- | --- |
| Veri kontrolü ve keşif | [01](01_veri_ve_kesif.ipynb) |
| Modeller ve bilgilerin önemi | [02](02_model.ipynb) |
| Kampanya hesabı | [03](03_kampanya.ipynb) |
| DAX ölçüleri ve tema | [olculer.dax](powerbi/olculer.dax), [tema.json](powerbi/tema.json) |
| Panel | [churn_dashboard.pbix](churn_dashboard.pbix) |

## Nasıl çalıştırılır?

1. Veri setini Kaggle'dan indirip `data/BankChurners.csv` adıyla kaydedin.
2. `pip install -r requirements.txt`, ardından 01, 02 ve 03 numaralı notebook'ları sırayla çalıştırın.
3. `churn_dashboard.pbix` dosyasını açın.

## Araçlar

Python (pandas, SciPy, scikit-learn, matplotlib) · Power BI (DAX)
