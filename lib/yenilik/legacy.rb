# frozen_string_literal: true

require_relative "matrix"
require_relative "decision"

module Yenilik
  # Authored fiction, never model predictions or measured system performance.
  class Legacy
    LIMIT = 3
    CONSEQUENCES = {
      "cache" => ["Tekrar hesaplanan sonuçlar önbelleğe alındı.", "Üç gün sonra eski fiyatlar görünmeye başladı. Hızı korurken verinin güncelliğini nasıl sağlayacağız?", "Önbellek güncelliği"],
      "bounded_cache" => ["Üst sınırı olan bir LRU önbellek kuruldu.", "Kampanya günü sıcak veri kümesi büyüdü; önbellek sürekli veri atıyor ve API tekrar yavaşlıyor. Bellek sınırını koruyarak gecikmeyi azaltmalıyız.", "Önbellek kapasitesi ve güncelliği"],
      "ttl" => ["TTL ve olayla geçersizleştirme akışı eklendi.", "Binlerce kayıt aynı anda zaman aşımına uğruyor; veri tabanı yükü sıçrıyor. Güncelliği korurken kaynak tüketimini azaltmalıyız.", "Toplu önbellek süresi dolumu"],
      "queue" => ["Uzun işler asenkron kuyruğa taşındı.", "Yeniden denenen bir ödeme işi iki kez çalıştı. Kullanıcı aynı sipariş için iki bildirim aldı. Yeniden denemelerde güvenilirliği artırmalıyız.", "Yinelenen işler ve kuyruk takibi"],
      "adaptive" => ["Kaynak kapasitesi yüke göre ayarlanıyor.", "Ani trafikte yeni örnekler hazır olana kadar istekler yavaşlıyor. Bütçeyi sınırsız artırmadan yanıt süresini azaltmalıyız.", "Soğuk başlangıç ve kapasite sınırı"],
      "risk_review" => ["Riskli koda derin, düşük riskli koda hafif inceleme kuruldu.", "Düşük riskli etiketlenen bir AI değişikliği ortak yetki kontrolünü değiştirmiş. İnceleme hızını korurken hataları daha iyi yakalamalıyız.", "Risk sınıflandırmasının kör noktaları"],
      "small_pr" => ["Küçük PR'lar ve sahiplik rotasyonu başladı.", "Bir özellik 18 PR'a bölündü; parçalar anlaşılır ama bütün akışı kimse takip edemiyor. Ekibin koda hâkimiyetini güçlendirmeliyiz.", "Parçalar arası bağlam kaybı"],
      "adapter" => ["Dış kütüphane bir adaptör arkasına alındı.", "Kütüphanenin yeni sürümü adaptörün varsayımlarını bozdu. Dış bağımlılığı yönetirken bakım karmaşıklığını azaltmalıyız.", "Adaptör sözleşmesi ve sürüm uyumu"],
      "simple_modules" => ["Ortak sorumluluklar küçük modüllere ayrıldı.", "Modüller tek başına sade ama aynı değişiklik altı modüle dokunuyor. Kod tekrarını azaltırken değişiklik yükünü kontrol etmeliyiz.", "Modüller arası bağımlılık"],
      "staged_checks" => ["Doğrulamalar hızlı ve derin aşamalara ayrıldı.", "Hızlı kontrolden geçen hatalı değişiklik gece bulundu. Yanıt süresini uzatmadan güvenilirliği artırmalıyız.", "Geciken hata tespiti"],
      "selective_redundancy" => ["Kritik bileşenler için seçici yedeklilik kuruldu.", "Ana servis toparlandı ama yedekler arası senkronizasyon maliyeti büyüttü. Dayanıklılığı koruyarak kaynak tüketimini azaltmalıyız.", "Yedekler arası senkronizasyon maliyeti"]
    }.transform_values { |values| values.map(&:freeze).freeze }.freeze

    def initialize
      @entries = []
    end

    def entries
      @entries.dup.freeze
    end

    def record(intent:, problem:, effect:, solution:, penalty:)
      raise Error, "Miras bölümü tamamlandı." if full?
      valid = Matrix.solutions(problem, effect).key?(solution) && solution != "other"
      raise Error, "Bu çelişki için çözüm geçersiz." unless valid
      raise Error, "Tur cezası geçersiz." unless penalty.is_a?(Integer) && penalty.between?(0, 30)

      event, next_intent, debt = CONSEQUENCES.fetch(solution)
      entry = { intent: intent.dup.freeze, problem: problem, effect: effect, solution: solution,
                penalty: penalty, event: event, next_intent: next_intent, debt: debt }.freeze
      @entries << entry
      entry
    end

    def full?
      @entries.size >= LIMIT
    end

    def context
      @entries.map do |entry|
        { "previous_solution" => Matrix::SOLUTIONS.fetch(entry.fetch(:solution)),
          "story_consequence" => entry.fetch(:next_intent) }
      end
    end
  end
end
