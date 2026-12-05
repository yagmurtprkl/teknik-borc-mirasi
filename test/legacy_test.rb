# frozen_string_literal: true

require_relative "test_helper"
require_relative "../lib/yenilik/legacy"

class LegacyTest < Minitest::Test
  def record(legacy, solution: "bounded_cache")
    legacy.record(intent: "API yavaş", problem: "latency", effect: "memory", solution: solution, penalty: 2)
  end

  def test_solution_changes_next_case
    cache = record(Yenilik::Legacy.new)
    queue = record(Yenilik::Legacy.new, solution: "queue")
    refute_equal cache.fetch(:next_intent), queue.fetch(:next_intent)
    assert_includes queue.fetch(:next_intent), "iki kez"
    assert_includes cache.fetch(:next_intent), "API tekrar yavaşlıyor"
  end

  def test_each_matrix_solution_has_a_followup
    Yenilik::Matrix::PAIRS.each do |(problem, effect), solutions|
      solutions.each do |solution|
        entry = Yenilik::Legacy.new.record(intent: "Problem", problem: problem, effect: effect, solution: solution, penalty: 0)
        refute_empty entry.fetch(:event)
        refute_empty entry.fetch(:next_intent)
        refute_empty entry.fetch(:debt)
      end
    end
  end

  def test_invalid_or_abstained_round_is_not_recorded
    legacy = Yenilik::Legacy.new
    %w[other risk_review].each do |solution|
      assert_raises(Yenilik::Error) { record(legacy, solution: solution) }
    end
    assert_empty legacy.entries
  end

  def test_three_case_limit_and_context_without_model_scores
    legacy = Yenilik::Legacy.new
    3.times { record(legacy) }
    assert legacy.full?
    assert_raises(Yenilik::Error) { record(legacy) }
    assert_equal 3, legacy.entries.size
    assert_equal %w[previous_solution story_consequence], legacy.context.first.keys
    assert legacy.entries.frozen?
  end
end
