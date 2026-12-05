# frozen_string_literal: true

module Yenilik
  module Matrix
    OTHER = { "other" => "Diğer / hiçbiri: uygun seçenek yok veya bilgi yetersiz" }.freeze
    PROBLEMS = {
      "latency" => "Gecikme: yanıt süresini azaltmak",
      "resources" => "Kaynak tüketimi: bellek / CPU / maliyeti azaltmak",
      "review" => "Kod inceleme: review darboğazını azaltmak",
      "maintenance" => "Bakım: kod tekrarını ve değişiklik yükünü azaltmak",
      "reliability" => "Güvenilirlik: hataları ve kesintileri azaltmak"
    }.merge(OTHER).freeze
    EFFECTS = {
      "latency" => { "memory" => "Bellek tüketimi artar", "consistency" => "Verinin güncelliği / tutarlılığı azalır" },
      "resources" => { "latency" => "Yanıt süresi uzar", "reliability" => "Dayanıklılık azalır" },
      "review" => { "quality" => "Hata yakalama ve kod kalitesi düşer", "expertise" => "Ekibin koda hâkimiyeti azalır" },
      "maintenance" => { "dependency" => "Dış bağımlılık artar", "complexity" => "Soyutlama karmaşıklığı artar" },
      "reliability" => { "latency" => "Doğrulama nedeniyle yanıt süresi uzar", "cost" => "İşletme maliyeti artar" }
    }.transform_values { |options| options.merge(OTHER).freeze }.freeze
    SOLUTIONS = {
      "cache" => "Önbellekleme — TRIZ 10: önceden eylem; tekrar hesaplamayı önle",
      "bounded_cache" => "Sınırlı LRU önbellek — TRIZ 3: yerel kalite; yalnızca sıcak veriyi sakla",
      "ttl" => "TTL ve olayla geçersizleştirme — TRIZ 23: geri besleme; güncelliği denetle",
      "queue" => "Asenkron kuyruk — TRIZ 1: bölme; işleri küçük bağımsız parçalara ayır",
      "adaptive" => "Uyarlamalı kaynak yönetimi — TRIZ 15: dinamizm; yüke göre kapasite ayarla",
      "risk_review" => "Risk temelli kademeli inceleme — TRIZ 3: yerel kalite; kritik koda derin inceleme",
      "small_pr" => "Küçük PR ve sahiplik rotasyonu — TRIZ 1: bölme; bağlamı yönetilebilir tut",
      "adapter" => "Adaptör sınırı — TRIZ 24: aracı; dış kütüphaneyi ince bir arayüzle yalıt",
      "simple_modules" => "Küçük modüller — TRIZ 2: ayırma; yalnızca ortak sorumluluğu çıkar",
      "staged_checks" => "Kademeli doğrulama — TRIZ 21: atlama; pahalı kontrolü gerektiğinde çalıştır",
      "selective_redundancy" => "Kritik bileşene yedeklilik — TRIZ 3: yerel kalite; yedeği riske göre uygula"
    }.freeze
    PAIRS = {
      ["latency", "memory"] => %w[bounded_cache queue],
      ["latency", "consistency"] => %w[ttl cache],
      ["resources", "latency"] => %w[cache adaptive],
      ["resources", "reliability"] => %w[adaptive selective_redundancy],
      ["review", "quality"] => %w[risk_review small_pr],
      ["review", "expertise"] => %w[small_pr risk_review],
      ["maintenance", "dependency"] => %w[adapter simple_modules],
      ["maintenance", "complexity"] => %w[simple_modules adapter],
      ["reliability", "latency"] => %w[staged_checks queue],
      ["reliability", "cost"] => %w[selective_redundancy adaptive]
    }.freeze

    def self.effects(problem)
      EFFECTS.fetch(problem)
    end

    def self.solutions(problem, effect)
      PAIRS.fetch([problem, effect]).to_h { |key| [key, SOLUTIONS.fetch(key)] }.merge(OTHER)
    end
  end
end
