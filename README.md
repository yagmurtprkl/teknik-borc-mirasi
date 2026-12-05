# Teknik Borç Mirası

*Yazılım Mühendisliği için Yenilik Algoritması — Ruby terminal oyunu.*

Public GitHub deposu: https://github.com/yagmurtprkl/teknik-borc-mirasi

> Önceki geliştiricinin notu: “Ufak bir optimizasyon yaptım. Sorun çıkmaması lazım.”

Eski bir projeyi devralırsın. İlk problemi sen yazarsın; yaptığın iyileştirmenin
bedelini seçer, TRIZ çözümünü uygularsın. Üç gün sonra bu çözümün yeni bir sorunu
karşına çıkar. En fazla üç bağlı vakanın sonunda sonraki geliştiriciye bıraktığın
karar zinciri, takip notları ve açık iş **Miras Raporu** olarak gösterilir.

Örneğin asenkron kuyruk, sonraki vakada yinelenen iş sorununu; küçük PR'lar ise
parçalar arası bağlam kaybını doğurur. 11 çözümün her birinin ayrı bir devam olayı var.
Bu olaylar önceden yazılmış eğitim kurgusudur; Karar modelinin tahmini, ölçülmüş bir üretim
sonucu veya çözümün her zaman başarısız olacağı iddiası değildir.

Her vakada kullanıcı ve gerçek karar modeli aynı problem, çelişki ve çözüm seçeneklerini
değerlendirir. Karar modelinin kararı karneye kadar gizlenir. Hikâye sonraki vakayı oyuncunun
çözümüne göre belirler; Karar modeliyle uyuşma cezası bundan ayrı hesaplanır.

Durum: **Uygulama hazır; ücretsiz gerçek Decision API ile iki vaka tamamlandı ve
oyun miras raporuyla kapandı. Ağsız Minitest testleri geçiyor.**
Canlı çalışma kanıtı, kullanıcının 5 Aralık 2026'da kendi terminalinden paylaştığı
karne ve kapanış çıktısıdır. API anahtarı paylaşılmadı veya depoya eklenmedi.

## Ortam
Ruby 3.4; net/http, uri, json ve minitest. Ek gem gerekmiyor.

```powershell
ruby script/check_environment.rb
```

API sağlayıcısı **OpenRouter**, model **Perplexity Decider V1.3 (free)**.
Ücretli modele otomatik geçiş yoktur; model kimliği kodda sabittir.
API anahtarı yalnızca `ENV.fetch("OPENROUTER_API_KEY")` üzerinden okunur.
`.env.example` şablondur; .env otomatik yüklenmez.

- Hesap: https://openrouter.ai/
- Anahtar oluşturma: https://openrouter.ai/settings/keys
- Model: https://openrouter.ai/perplexity/pplx-decider-v1.3:free
- Gerçek Decisions API: https://openrouter.ai/docs/guides/features/decisions
- Uç nokta: POST https://openrouter.ai/api/alpha/decisions
- Kota: https://openrouter.ai/docs/api-reference/limits

5 Aralık 2026 kontrolünde modelin giriş/çıkış fiyatı sıfırdır. Belgelenen düşük
katman kotası dakikada 20, günde toplam 50 ücretsiz istektir. Üç vakalık bölüm
9 karar isteği kullanır; kota diğer ücretsiz kullanımla ortaktır. Bakiye yüklemek
zorunlu değildir. Kota veya erişim hatasında program durur; ücretli model denemez.
Kullanıcı kendi anahtarıyla bağlantı kontrolünü ve iki vakalık canlı oyunu tamamladı.

## Çalıştırma ve test

Proje klasöründe:

```powershell
ruby script/test.rb
```

API olmadan tasarımı incelemek için yalnızca test amaçlı kayıt:

```powershell
ruby test/preview.rb
```

Bu komut girdileri önceden belirlenmiş üç vakalık bir entegrasyon test sahnesidir;
normal oyun değildir ve ödevin gerçek API koşulunun yerine geçmez. Olasılıklar ve
125 ms süreleri test verisidir. Üretilmiş tam çıktı [ornek-terminal.txt](ornek-terminal.txt)
dosyasında bulunur. Normal oyun `ruby yenilik.rb` ile ücretsiz OpenRouter Decision API kullanır.

OpenRouter hesabı ve ücretsiz API anahtarı oluşturulduktan sonra Windows'ta:

```powershell
powershell -File script/start.ps1 -CheckApi
powershell -File script/start.ps1
```

Betik anahtarı gizli girişle sorar, yalnızca süreç ortamına atar ve bitince önceki
ortam değerini geri yükler. Anahtarı dosyaya yazmaz. İlk komut gerçek bir API isteği
yapar; oyun ise her tamamlanan vakada üç, üç vakalık bölümde en fazla dokuz istek
yapar. Yalnızca ücretsiz model kullanılır; ücretsiz kota dolarsa istek durur. Seçimden vazgeçildiğinde başlamış bir istek de
sağlayıcı tarafından işlenmiş olabilir.
Sistem betik çalıştırmayı engellerse yürütme politikasını otomatik değiştirmeyin.
Ortam değişkeni zaten tanımlıysa doğrudan şu komutlar kullanılabilir:

```powershell
ruby script/check_api.rb
ruby yenilik.rb
```

Önce niyet yazılır, ardından numaralı seçenekler seçilir. Model yanıtları karneye
kadar gizlidir. Sonraki sorunun bağlamı kullanıcının önceki seçimine göre belirlenir.
Geçersiz giriş tekrar sorulur; EOF/q oyunu bitirip tamamlanan vakaların raporunu açar.
Vaka sonunda devam için `e`, ardından sonuç olayını niyet olarak kullanmak için
Enter seçilebilir; istenirse yeni niyet yazılabilir. Üç vaka sonunda bölüm kapanır.
TTY terminalde renkli karne açılır; `NO_COLOR` ile kapanır.

API yanıt şeması OpenRouter Decisions belgesine göre uygulanmıştır:
https://openrouter.ai/docs/guides/features/decisions
Testler sahte HTTP taşıyıcısı ve sahte karar istemcisi kullanır; gerçek ağa çıkmaz.
Test verilerindeki anahtarlar yer tutucudur. Testte alınan süreler gerçek karar modeli
performansı olarak sunulmaz. Normal uygulamada sahte/rastgele model modu yoktur.

## Fortune 500 + Jev araştırması
Kontrol tarihi: 5 Aralık 2026.

**Şirket:** Workday; Fortune'un 2026 profilinde Fortune 500 sırası 430.
Kaynak: https://fortune.com/company/workday/

**Doğrulanmış kullanım:** Workday'in 13 Ekim 2026 duyurusu, Sana'nın göreve göre
değişen arayüz deneyiminde TypeSafe Jev kullanıldığını belirtiyor. Amaç, çalışanı
gereksiz ekran geçişlerinden kurtarıp ilgili işlem arayüzüne ulaştırmak.
Kaynak: https://investor.workday.com/news-and-events/press-releases/news-details/2026/Sana-Is-the-New-Workday-Home-A-Dynamic-Agentic-Experience-Built-to-Finish-the-Work-Not-Just-Answer-Questions/default.aspx

**Neden bu karar adımında LLM yerine Jev?** Workday mühendisi Scott Roberts'ın
AI Engineer CODE 2026 sunumu, ajan döngüsünün her küçük kararında LLM çağırmanın
yavaş ve pahalı olduğunu açıklıyor. Jev, kullanıcının niyetini yazarken belirleyip
uygun işlem kartını seçmek için kullanılıyor. Hız ve maliyet, bu kararı sık sık
tekrarlayarak arayüzü etkileşimli biçimde hazırlamayı mümkün kılıyor.

Birincil kaynak: konferansın kendi sunum sayfası ve tam zaman damgalı transkripti:
https://ai.engineer/code/2026/talks/scott-roberts
- 06:25:53–06:26:40: LLM çağrılarının gecikmesi, maliyeti ve istenen özellikler.
- 06:30:10–06:30:35: yazarken niyete göre arayüzün hazırlanması.
- 06:31:46–06:32:29: hız/maliyet gerekçesi ve işlem kartının seçilmesi.
- 06:29:06–06:29:18: gösterilerin sentetik veri kullandığı ve üretimde olmadığı uyarısı.

**Kanıt sınırı:** Sana ürün duyurusu ile konferanstaki deneyler ayrı kanıtlardır.
Konferans prototipinin bütünüyle üretime alındığı veya Sana'daki tüm LLM'lerin
kaldırıldığı söylenemez. Transkript makine üretimidir; zaman damgaları orijinal
yayının saatini kullanır. Burada bağımsız bir hız veya doğruluk ölçümü iddia edilmiyor.

TypeSafe'ın model yaklaşımı için birincil kaynak:
https://typesafe.ai/blog/introducing-system-one-models-and-jev

**Ek örnek (Fortune 500 koşulunu karşılıyor diye kullanılmayacak):** Jack & Jill
aday ön elemesinde Gemini'den Jev'e geçişini anlatan bir vaka çalışmasıdır.
Bu, model değişimi için yardımcı kanıttır; Workday'in seçim gerekçesini kanıtlamaz.
https://typesafe.ai/blog/jack-jill-jev-case-study

## Erişim ve maliyet
Uygulama ücretsiz OpenRouter modeline geçirilmiştir. TypeSafe'ın doğrudan hizmeti
ücretli olduğundan artık TypeSafe hesabı veya bakiyesi gerekmiyor. Fortune 500 +
Jev araştırması ödevin ayrı bir şartıdır; uygulamada başka Decision API kullanımı
ödev tarafından kabul edilir. Araştırma bu nedenle korunmuştur.
Ücretli model veya ücretli fallback bu uygulamada seçilemez. Sağlayıcının gelecekteki
ücretsiz erişim koşulları garanti edilemez; değişirse ödeme yapmadan önce kontrol edilir.

## Teslim ve yeniden çalıştırma
Public GitHub repo bağlantısını dersin ödev teslim alanına gönderin.
Yeniden çalıştıracak kişi kendi `OPENROUTER_API_KEY` değerini tanımlamalıdır;
anahtarın repoda bulunmaması ödevin güvenlik şartıdır. `ruby yenilik.rb` bu ortam
değişkeniyle çalışır; Windows'ta `script/start.ps1` gizli girişi sağlar.
Oyun en fazla üç vaka sürer. İki vakadan sonra `h` ile çıkmak geçerli bir kapanıştır;
tamamlanan iki vakanın altı karar isteği ve miras raporu korunur.

Uygulanan problem alanları: gecikme, kaynak tüketimi, inceleme darboğazı,
bakım/kod tekrarı, güvenilirlik; ayrıca other/none.
Matris yazılım mühendisliğine uyarlanmıştır; klasik TRIZ matrisinin birebir
karşılığı veya bilimsel olarak tek doğru çözüm gibi sunulmaz.

Puanlama: adım cezası = round(10 × (en yüksek olasılık − kullanıcı
seçiminin olasılığı)). Üç adım toplamı 0–30; düşük ceza model ile daha fazla
uyuşmayı gösterir. other/none durumunda öneri durdurulur ve tur puan dışı kalır.

Bölüm cezası yalnızca tamamlanmış vakaların toplamıdır: en fazla 90. Unvan,
tamamlanan vakaların yuvarlanmış ortalama cezasına göre verilir: 0–3 Gelecekteki
Kendini Düşünen Geliştirici; 4–10 Teknik Borç İz Sürücüsü; 11–30 Mirasın Üzerinde
Çalışıyor. Unvan toplam ceza yerine vaka başına ortalamaya dayanır. Bu model ile uyuşma
oyunudur; doğru mühendislik çözümünün otomatik değerlendirmesi değildir.

## Gerçek API ile örnek terminal karnesi

5 Aralık 2026; kullanıcının yerel Windows terminalinden paylaştığı gerçek çıktı.
Model: `perplexity/pplx-decider-v1.3:free`, OpenRouter Decisions API.
İlk niyet: “AI ile çok hızlı kod üretiyoruz ama kod incelemeleri yetişmiyor.”
İlk vakada kod inceleme → kalite kaybı → risk temelli inceleme seçildi.
İkinci vaka, kritik bir yetki değişikliğinin yanlış risk sınıfına alınmasıydı.
İlk vakanın ayrıntılı karnesi paylaşılmadığından burada üretilmemiştir.

```text
KARNE
Problem | Model: %63.6 Kod inceleme: review darboğazını azaltmak | 2. güçlü: %35.2 Güvenilirlik: hataları ve kesintileri azaltmak
  Sen: Güvenilirlik: hataları ve kesintileri azaltmak
  Ceza: 3 | Karar modeli: 746.0 ms
Çelişki | Model: %89.9 Doğrulama nedeniyle yanıt süresi uzar | 2. güçlü: %7.1 İşletme maliyeti artar
  Sen: Doğrulama nedeniyle yanıt süresi uzar
  Ceza: 0 | Karar modeli: 777.4 ms
Çözüm | Model: %95.3 Kademeli doğrulama — TRIZ 21: atlama; pahalı kontrolü gerektiğinde çalıştır | 2. güçlü: %4.3 Asenkron kuyruk — TRIZ 1: bölme; işleri küçük bağımsız parçalara ayır
  Sen: Kademeli doğrulama — TRIZ 21: atlama; pahalı kontrolü gerektiğinde çalıştır
  Ceza: 0 | Karar modeli: 803.0 ms
Toplam ceza: 3/30 | Rozet: Gelecekteki Kendini Düşünen Geliştirici
Süreler HTTP gidiş-dönüş ölçümüdür; kullanıcı bekleme süresi dahil değildir.
LLM kıyası: ödev metnindeki 5.000–11.000 ms referanstır; bu oturumda LLM ölçülmedi.

Mirasınla yüzleşip sonraki vakaya geçmek ister misin? (e/h): h

MİRAS RAPORU
Tamamlanan vaka: 2/3
1. Kod inceleme: review darboğazını azaltmak → Risk temelli kademeli inceleme — TRIZ 3: yerel kalite; kritik koda derin inceleme
   Geride bıraktığın takip notu: Risk sınıflandırmasının kör noktaları
2. Güvenilirlik: hataları ve kesintileri azaltmak → Kademeli doğrulama — TRIZ 21: atlama; pahalı kontrolü gerektiğinde çalıştır
   Geride bıraktığın takip notu: Geciken hata tespiti
Karar modeli ile uyuşma cezası: 3/60 | Vaka ortalaması: 2/30
Miras unvanın: Gelecekteki Kendini Düşünen Geliştirici
Sonraki geliştiriciye açık iş: Hızlı kontrolden geçen hatalı değişiklik gece bulundu. Yanıt süresini uzatmadan güvenilirliği artırmalıyız.
Takip notları çözüldü olarak sayılmaz; gerçek sistem performansı simüle edilmedi.
Devir teslim tamamlandı.
```

### Ölçüm notu

İkinci vakanın üç HTTP yanıt süresi 746,0 / 777,4 / 803,0 ms; aritmetik ortalaması
775,5 ms'dir. Öncesindeki bağımsız bağlantı kontrolünde 858,4 ms gözlendi; bu değer
vaka ortalamasına katılmadı. Süreler monotonik saatle istekten yanıt gelene kadar
ölçülür; ağ, TLS ve sağlayıcı süresini kapsar, kullanıcının düşünme süresini kapsamaz.
Ödev metnindeki generative LLM için 5–11 saniye, yalnızca bağlamsal referanstır.
Aynı görevde LLM ölçülmediğinden karşılaştırmalı benchmark veya genel hız üstünlüğü
iddia edilmiyor. Üç isteklik örnekten p95 ya da kalibrasyon başarımı çıkarılamaz.

## Ağsız test sahnesinden ek örnek

Aşağıdaki bölüm `ruby test/preview.rb` ile üretilmiştir; canlı API sonucu değildir.
Bu sahnede model %80 sınırlı önbellek, %10 kuyruk, %10 other verir; oyuncu kuyruğu
seçer ve çözüm adımında 7 ceza alır. Sonraki vaka yinelenen iş sorununa geçer.

```text
ÜÇ GÜN SONRA — sonuç zarfı
Uzun işler asenkron kuyruğa taşındı.
Yeniden denenen bir ödeme işi iki kez çalıştı.

MİRAS RAPORU
Tamamlanan vaka: 3/3
Karar modeliyle uyuşma cezası: 7/90 | Vaka ortalaması: 2/30
Miras unvanın: Gelecekteki Kendini Düşünen Geliştirici
```

Çıktı yukarıda kısaltılmıştır; tam kayıt ornek-terminal.txt dosyasındadır.

## Teslim kontrolü
- [x] yenilik.rb ve modüler lib/ dosyaları
- [x] Gerçek API ile tamamlanan akış: kullanıcının iki canlı vakası ve normal kapanış
- [x] Çelişki matrisi ve puanlama için yeşil ağsız Minitest testleri
- [x] .ruby-version ve AGENTS.md
- [x] CLAUDE.md, Git'te `120000` modunda AGENTS.md hedefine sembolik bağ olarak kaydedildi. Windows çalışma kopyasında `core.symlinks=false` nedeniyle hedef adını içeren metin olarak görünür; bağlantı destekleyen bir sistemde klonlandığında sembolik bağdır.
- [x] Araştırmadaki LLM yerine seçim gerekçesi: Workday mühendisi sunumu, birincil kaynak ve zaman damgaları
- [x] Gerçek örnek terminal karnesi: ikinci vaka ve iki vakalık miras raporu
- [x] Canlı Decider ms ölçümü ve sınırları açıklanmış LLM referans notu
- [x] other/none, renkli karne, çoklu tur (ağsız CLI testleriyle kontrol edildi)
- [x] Son kontrolde tüm Git geçmişindeki bloblar ve izlenen çalışma dosyaları bilinen gizli anahtar kalıpları için tarandı; eşleşme bulunmadı. Anahtar kullanıcı tarafından gizli yerel girişle kullanıldı.
- [x] Public GitHub repo bağlantısı: https://github.com/yagmurtprkl/teknik-borc-mirasi

Teslim: 7 Aralık 2026 Pazartesi 09:00 (Europe/Istanbul).
