# frozen_string_literal: true

require "net/http"
require "uri"
require "json"
require_relative "decision"

module Yenilik
  class Client
    ENDPOINT = URI("https://openrouter.ai/api/alpha/decisions").freeze
    MODEL = "perplexity/pplx-decider-v1.3:free"

    def initialize(api_key: ENV.fetch("OPENROUTER_API_KEY"), model: MODEL, transport: nil)
      raise Error, "OPENROUTER_API_KEY boş olamaz." if api_key.strip.empty?
      raise Error, "Yalnızca doğrulanmış ücretsiz karar modeli kullanılabilir." unless model == MODEL

      @api_key = api_key
      @model = model
      @transport = transport || method(:perform)
    end

    def decide(state:, instructions:, options:)
      request = Net::HTTP::Post.new(ENDPOINT)
      request["Authorization"] = "Bearer #{@api_key}"
      request["Content-Type"] = "application/json"
      request.body = JSON.generate(
        model: @model, state: state,
        questions: { decision: { type: "choice", instructions: instructions, criteria: options } }
      )
      started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      response = @transport.call(ENDPOINT, request)
      elapsed = (Process.clock_gettime(Process::CLOCK_MONOTONIC) - started) * 1000
      raise Error, http_error(response.code) unless response.code == "200"

      body = JSON.parse(response.body)
      unless body.is_a?(Hash) && body["answers"].is_a?(Hash)
        raise Error, "API yanıtında answers nesnesi eksik."
      end
      Decision.new(answer: body.fetch("answers").fetch("decision"), options: options, elapsed_ms: elapsed)
    rescue JSON::ParserError, KeyError
      raise Error, "API yanıtı beklenen JSON şemasına uymuyor."
    rescue Timeout::Error, SocketError, SystemCallError, IOError, OpenSSL::SSL::SSLError
      raise Error, "API bağlantısı kurulamadı veya zaman aşımına uğradı."
    end

    private

    def perform(uri, request)
      Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 5, read_timeout: 15, write_timeout: 10) do |http|
        http.max_retries = 0
        http.request(request)
      end
    end

    def http_error(code)
      hint = { "401" => "API anahtarını kontrol edin.", "402" => "Ücretsiz model erişimi reddedildi; bakiye yüklemeyin, erişim koşullarını kontrol edin.",
               "429" => "İstek sınırı aşıldı; daha sonra deneyin." }.fetch(code, "İstek tamamlanamadı.")
      "OpenRouter HTTP #{code}: #{hint}"
    end
  end
end
