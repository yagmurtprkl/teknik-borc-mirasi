# Proje kuralları

## Kapsam
Ruby 3.4 ile bireysel TRIZ karar oyunu. OpenRouter ücretsiz Decider entegrasyonu,
5 Aralık 2026'da kullanıcının yerel terminalde tamamladığı iki vakayla doğrulandı.
Gerçek çalışma kaydı kullanıcının paylaştığı çıktıdır; ajan tarafından tekrar ölçülmüş değildir.
Oyun adı Teknik Borç Mirası. En fazla üç bağlı vaka; seçilen çözümün yazılmış
sonucu sonraki vakayı oluşturur. Hikâye kuralları lib/yenilik/legacy.rb dosyasındadır.
Yalnızca standart kütüphane ve Minitest kullan. Monkey patch ve method_missing yasak.

## Mimari hedefi
- yenilik.rb: terminal giriş noktası.
- lib/yenilik/: API istemcisi, seçenekler, çelişki matrisi, puanlama ve CLI.
- test/: ağsız Minitest testleri; fake/stub yalnızca testlerde.
- script/check_environment.rb: hazırlık ortam kontrolü.

## Komutlar
- Ortam: ruby script/check_environment.rb
- Test sahnesi: ruby test/preview.rb (ağsız, açıkça etiketlenmiş test verileri).
- Çalıştırma: ruby yenilik.rb (OPENROUTER_API_KEY gerekli).
- Test: ruby script/test.rb
- Canlı bağlantı kontrolü: ruby script/check_api.rb (gerçek API kullanımı).
- Windows gizli anahtar girişi: powershell -File script/start.ps1 (-CheckApi bağlantı kontrolü için).

## API ve veri
Net::HTTP, URI ve JSON kullan. Anahtar yalnızca ENV.fetch("OPENROUTER_API_KEY") ile okunur.
Anahtarı, Authorization başlığını veya ortam değişkenlerini loglama.
JSON anahtarları String; uygulama içi Symbol dönüşümleri açıkça yapılmalı.
fetch/dig/&. kullanımını verinin zorunluluğuna göre seç; zorunlu alanları sessiz nil ile geçiştirme.
Timeout, HTTP hata kodları ve bozuk yanıtlar açık hata üretmeli; rastgele veya chatbot yedeğine geçilmemeli.
Olasılık dağılımının anahtarları, sonlu değerleri, aralığı ve toplamı doğrulanmalı.

## Oyun kuralları
Her seçimde kullanıcı ile model aynı aday kümesini görür. Model isteği kullanıcı seçmeden başlar.
Model yanıtı karneye kadar gizli kalır; kullanıcının o adımdaki seçimi modele gönderilmez.
Sonraki adım, kullanıcının önceki seçiminden ilerler; iki taraf aynı bağlamı değerlendirir.
other/none her aşamada bulunur. Uygun aday yoksa veya yanıt geçersizse zorla öneri verilmez.
Süre Process.clock_gettime(Process::CLOCK_MONOTONIC) ile ölçülür.
Model ile uyuşma nesnel mühendislik doğruluğu olarak sunulmaz.
Yalnızca tam ve puanlanabilen vaka mirasa yazılır; yarım vaka, other veya API
hatası yeni hikâye sonucu üretmez. Eski tamamlanmış vakalar raporda korunur.
Takip notlarını çözüldü veya gerçek üretim sonucu gibi gösterme.

## Araştırma ve teslim
README'de doğrulanmış olgu ile mühendislik yorumunu ayır. Kaynaksız kurumsal seçim gerekçesi yazma.
Gerçek API çağrısı doğrulanmadan entegrasyonu çalışıyor diye raporlama.
Public repo ve teslim tarihi: 7 Aralık 2026, 09:00 Europe/Istanbul.
