# frozen_string_literal: true

# A deterministic integration-test scene, never a replacement for the live API.
require "stringio"
require_relative "../lib/yenilik/cli"

class PreviewFixture
  CHOICES = %w[latency memory bounded_cache reliability latency staged_checks reliability cost selective_redundancy].freeze

  def initialize
    @index = 0
  end

  def decide(state:, instructions:, options:)
    choice = CHOICES.fetch(@index)
    @index += 1
    probabilities = options.to_h { |key, _| [key, key == choice ? 0.8 : 0.2 / (options.size - 1)] }
    Yenilik::Decision.new(
      answer: { "type" => "choice", "choice" => choice, "confidence" => 0.7, "probabilities" => probabilities },
      options: options, elapsed_ms: 125.0
    )
  end
end

puts "TEST KAYDI — Gerçek API kullanılmadı. Bütün olasılıklar ve 125 ms süreleri test verisidir."
puts "Girdiler: API yavaş → 1/1/2 (kuyruk) → e/Enter → 5/1/1 → e/Enter → 5/2/1"
input = StringIO.new("API yanıtları çok yavaş.\n1\n1\n2\ne\n\n5\n1\n1\ne\n\n5\n2\n1\n")
output = StringIO.new
status = Yenilik::CLI.new(client: PreviewFixture.new, input: input, output: output).run
puts output.string.lines.map(&:rstrip)
exit status
