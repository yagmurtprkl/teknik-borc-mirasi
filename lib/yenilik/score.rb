# frozen_string_literal: true

require_relative "decision"

module Yenilik
  module Score
    def self.penalty(decision, user_choice)
      probability = decision.probabilities.fetch(user_choice)
      return nil if user_choice == "other" || decision.none?

      (10 * (decision.probabilities.values.max - probability)).round
    end

    def self.badge(total)
      return "Gelecekteki Kendini Düşünen Geliştirici" if total <= 3
      return "Teknik Borç İz Sürücüsü" if total <= 10

      "Mirasın Üzerinde Çalışıyor"
    end
  end
end
