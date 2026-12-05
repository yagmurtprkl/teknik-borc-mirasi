# frozen_string_literal: true

module Yenilik
  class Error < StandardError; end

  class Decision
    attr_reader :probabilities, :choice, :confidence, :elapsed_ms

    def initialize(answer:, options:, elapsed_ms:)
      raise Error, "Geçersiz karar yanıtı." unless answer.is_a?(Hash)

      @probabilities = answer.fetch("probabilities")
      @choice = answer.fetch("choice")
      @confidence = answer.fetch("confidence")
      valid = answer.fetch("type") == "choice" && probabilities.is_a?(Hash) &&
              probabilities.keys.sort == options.keys.sort &&
              probabilities.values.all? { |p| probability?(p) } &&
              (probabilities.values.sum - 1.0).abs <= 0.001 &&
              probabilities.key?(choice) && probability?(confidence)
      raise Error, "Karar olasılıkları veya seçenekleri geçersiz." unless valid
      raise Error, "Model seçimi en yüksek olasılıkla tutarsız." unless probabilities.fetch(choice) == probabilities.values.max

      @probabilities = probabilities.dup.freeze
      @elapsed_ms = elapsed_ms
      freeze
    rescue KeyError
      raise Error, "Karar yanıtında zorunlu alan eksik."
    end

    def ranking
      probabilities.sort_by { |key, probability| [-probability, key] }
    end

    def none?
      choice == "other"
    end

    private

    def probability?(value)
      value.is_a?(Numeric) && value.finite? && value.between?(0, 1)
    end
  end
end
