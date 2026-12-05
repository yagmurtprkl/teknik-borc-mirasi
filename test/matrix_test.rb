# frozen_string_literal: true

require_relative "test_helper"

class MatrixTest < Minitest::Test
  def test_review_quality_preserves_deep_review_for_risky_code
    options = Yenilik::Matrix.solutions("review", "quality")
    assert_includes options, "risk_review"
    assert_includes options, "small_pr"
    assert_includes options, "other"
    refute_includes options, "cache"
  end

  def test_memory_contradiction_does_not_offer_unbounded_cache
    options = Yenilik::Matrix.solutions("latency", "memory")
    assert_includes options, "bounded_cache"
    refute_includes options, "cache"
  end

  def test_every_supported_contradiction_has_solutions_and_abstention
    Yenilik::Matrix::PROBLEMS.each_key do |problem|
      next if problem == "other"

      effects = Yenilik::Matrix.effects(problem)
      assert_includes effects, "other"
      effects.each_key do |effect|
        next if effect == "other"

        options = Yenilik::Matrix.solutions(problem, effect)
        assert_includes options, "other"
        assert_operator options.size, :>=, 3
      end
    end
  end

  def test_unknown_pair_does_not_silently_get_generic_solution
    assert_raises(KeyError) { Yenilik::Matrix.solutions("review", "memory") }
  end
end
