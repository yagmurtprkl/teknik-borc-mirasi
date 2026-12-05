# frozen_string_literal: true

require "minitest/autorun"
require "stringio"
require_relative "../lib/yenilik/client"
require_relative "../lib/yenilik/matrix"
require_relative "../lib/yenilik/score"
require_relative "../lib/yenilik/cli"

module DecisionHelper
  def decision(probabilities, choice: probabilities.max_by { |_key, probability| probability }.first)
    Yenilik::Decision.new(
      answer: { "type" => "choice", "choice" => choice, "confidence" => 0.8, "probabilities" => probabilities },
      options: probabilities.transform_values { "Açıklama" }, elapsed_ms: 125.0
    )
  end
end
