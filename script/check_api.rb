# frozen_string_literal: true

require_relative "../lib/yenilik/client"

begin
  client = Yenilik::Client.new
  decision = client.decide(
    state: "API isteğim 8 saniyede yanıtlanıyor; yanıt süresini azaltmak istiyorum.",
    instructions: "Bu niyete en uygun hedefi seç. Uygun seçenek yoksa other seç.",
    options: { "latency" => "Yanıt süresini azaltmak", "other" => "Hiçbiri / bilgi yetersiz" }
  )
  puts "Gerçek OpenRouter Decision API bağlantısı başarılı (ücretsiz Decider modeli)."
  puts "Seçim: #{decision.choice}; olasılıklar: #{decision.probabilities}; süre: #{decision.elapsed_ms.round(1)} ms"
rescue KeyError
  warn "OPENROUTER_API_KEY tanımlı değil. Anahtarı ortam değişkenine tanımlayın."
  exit 1
rescue Yenilik::Error => e
  warn e.message
  exit 1
end
