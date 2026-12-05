# frozen_string_literal: true

require_relative "test_helper"

class ScoreTest < Minitest::Test
  include DecisionHelper

  def test_probability_gap_penalty
    result = decision({ "cache" => 0.8, "parallel" => 0.15, "other" => 0.05 })
    assert_equal 0, Yenilik::Score.penalty(result, "cache")
    assert_equal 7, Yenilik::Score.penalty(result, "parallel")
    assert_nil Yenilik::Score.penalty(result, "other")
  end

  def test_model_abstention_is_unscored
    assert_nil Yenilik::Score.penalty(decision({ "cache" => 0.1, "other" => 0.9 }), "cache")
  end

  def test_ties_do_not_penalize
    assert_equal 0, Yenilik::Score.penalty(decision({ "a" => 0.5, "b" => 0.5 }), "b")
  end
end
