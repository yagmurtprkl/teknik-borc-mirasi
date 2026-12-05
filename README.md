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
Bu olaylar önceden yazılmış eğitim kurgusudur; Jev'in tahmini, ölçülmüş bir üretim
sonucu veya çözümün her zaman başarısız olacağı iddiası değildir.

Her vakada kullanıcı ve gerçek Jev aynı problem, çelişki ve çözüm seçeneklerini
değerlendirir. Jev'in kararı karneye kadar gizlenir. Hikâye sonraki vakayı oyuncunun
çözümüne göre belirler; Jev ile uyuşma cezası bundan ayrı hesaplanır.

Durum: **CLI, Jev istemcisi, çelişki matrisi ve puanlama uygulandı; ağsız testler geçiyor.**
Canlı API doğrulaması ve teslim kontrolleri bitmedi; henüz teslim edilebilir ödev değildir.

## Ortam
Ruby 3.4; net/http, uri, json ve minitest. Ek gem gerekmiyor.

```powershell
ruby script/check_environment.rb
```

API için planlanan sağlayıcı doğrudan TypeSafe Jev'dir. Resmî başlangıç belgesi:
https://docs.typesafe.ai/introduction/quickstart
Konsol: https://console.typesafe.ai/
Belgelenen uç nokta: POST https://api.typesafe.ai/v1/systemone
Choice soruları önceden tanımlı seçenekler için olasılık döndürür.

Gerçek anahtar ortam değişkeni TYPESAFE_API_KEY üzerinden okunur.
.env.example yalnızca şablondur; .env dosyası otomatik yüklenmez.
Anahtar henüz alınmadı veya doğrulanmadı; canlı çağrı yapılmadı.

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
dosyasında bulunur. Normal oyun `ruby yenilik.rb` ile gerçek API kullanır.

Hesap açıldıktan ve API kullanım bakiyesi kontrol edildikten sonra Windows'ta:

```powershell
powershell -File script/start.ps1 -CheckApi
powershell -File script/start.ps1
```

Betik anahtarı gizli girişle sorar, yalnızca süreç ortamına atar ve bitince önceki
ortam değerini geri yükler. Anahtarı dosyaya yazmaz. İlk komut gerçek bir API isteği
yapar; oyun ise her tamamlanan vakada üç, üç vakalık bölümde en fazla dokuz istek
yapar. API kullanımı ücretli olabilir. Seçimden vazgeçildiğinde başlamış bir istek de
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

API yanıt şeması resmî Choice belgesine göre uygulanmıştır:
https://docs.typesafe.ai/primitives/choice
Testler sahte HTTP taşıyıcısı ve sahte karar istemcisi kullanır; gerçek ağa çıkmaz.
Test verilerindeki anahtarlar yer tutucudur. Testte alınan süreler gerçek Jev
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
TypeSafe'ın güncel yardım sayfası ücretsiz deneme kredisi sunulmadığını belirtiyor.
Bu nedenle hesap/bakiye gereksinimi canlı entegrasyondan önce kontrol edilmeli.
https://help.typesafe.ai/articles/5187202169-how-much-does-jev-cost
https://typesafe.ai/pricing
Ücretli işlem veya hesap kurulumu yapılmadı. Ücretsiz bir alternatif seçilirse
gerçek Decision API ve seçenek olasılıkları ayrıca doğrulanacak.

## Sıradaki adımlar
1. TypeSafe hesabı, API anahtarı ve bakiye erişimi kullanıcı tarafından hazırlanır.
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
Jev ile uyuşma cezası: 7/90 | Vaka ortalaması: 2/30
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
- [ ] Canlı ms ölçümünün gerçek API ile doğrulanması (ölçüm kodu ve ödev metnindeki LLM referans notu hazır)
- [x] other/none, renkli karne, çoklu tur (ağsız CLI testleriyle kontrol edildi)
- [x] İlk yerel kayıt öncesinde izlenen dosyalarda bilinen anahtar kalıpları tarandı; gerçek anahtar bulunmadı. İlk commit yalnızca bu dosyalardan oluşur. Yayın öncesi yeniden kontrol edilmeli.
- [x] Public GitHub repo bağlantısı: https://github.com/yagmurtprkl/teknik-borc-mirasi

Teslim: 7 Aralık 2026 Pazartesi 09:00 (Europe/Istanbul).
