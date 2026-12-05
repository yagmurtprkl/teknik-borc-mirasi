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

Durum: **CLI, Decision API istemcisi, çelişki matrisi ve puanlama uygulandı; ağsız testler geçiyor.**
Canlı API doğrulaması ve teslim kontrolleri bitmedi; henüz teslim edilebilir ödev değildir.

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
Canlı bağlantı kullanıcı anahtarıyla henüz doğrulanmadı.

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

## Sıradaki adımlar
1. OpenRouter anahtarı yalnızca yerel gizli girişte tanımlanır; kart/bakiye gerekmez.
2. `script/check_api.rb` ile gerçek Choice yanıtı doğrulanır; ardından canlı oyun denenir.
3. Araştırma, sunumun zaman damgalarıyla birlikte teslim öncesi gözden geçirilir.
4. Gerçek terminal örneği README'ye eklenir; son kontrollerden sonra public repo teslim edilir.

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

## Test sahnesinden örnek karne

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

## Teslim kontrolü — henüz tamamlanmadı
- [x] yenilik.rb ve modüler lib/ dosyaları
- [ ] Gerçek API ile tamamlanan akış
- [x] Çelişki matrisi ve puanlama için yeşil ağsız Minitest testleri
- [x] .ruby-version ve AGENTS.md
- [x] CLAUDE.md, Git'te `120000` modunda AGENTS.md hedefine sembolik bağ olarak kaydedildi. Windows çalışma kopyasında `core.symlinks=false` nedeniyle hedef adını içeren metin olarak görünür; bağlantı destekleyen bir sistemde klonlandığında sembolik bağdır.
- [x] Araştırmadaki LLM yerine seçim gerekçesi: Workday mühendisi sunumu, birincil kaynak ve zaman damgaları
- [ ] Gerçek örnek terminal karnesi
- [ ] Canlı Decider ms ölçümünün gerçek API ile doğrulanması (ölçüm kodu ve ödev metnindeki LLM referans notu hazır)
- [x] other/none, renkli karne, çoklu tur (ağsız CLI testleriyle kontrol edildi)
- [x] İlk yerel kayıt öncesinde izlenen dosyalarda bilinen anahtar kalıpları tarandı; gerçek anahtar bulunmadı. İlk commit yalnızca bu dosyalardan oluşur. Yayın öncesi yeniden kontrol edilmeli.
- [x] Public GitHub repo bağlantısı: https://github.com/yagmurtprkl/teknik-borc-mirasi

Teslim: 7 Aralık 2026 Pazartesi 09:00 (Europe/Istanbul).
