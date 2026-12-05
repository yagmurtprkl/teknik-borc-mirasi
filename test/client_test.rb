# frozen_string_literal: true

require_relative "test_helper"

class ClientTest < Minitest::Test
  Response = Data.define(:code, :body)
  OPTIONS = { "latency" => "Gecikme", "other" => "Hiçbiri" }.freeze

  def answer
    { "type" => "choice", "choice" => "latency", "confidence" => 0.8,
      "probabilities" => { "latency" => 0.9, "other" => 0.1 } }
  end

  def call_with(body, code: "200", &inspect_request)
    transport = lambda do |uri, request|
      inspect_request&.call(uri, request)
      Response.new(code: code, body: body)
    end
    Yenilik::Client.new(api_key: "unit-test-placeholder", transport: transport).decide(
      state: "Yavaş API", instructions: "Hedef seç", options: OPTIONS
    )
  end

  def test_official_wire_shape_and_request
    result = call_with(JSON.generate("answers" => { "decision" => answer })) do |uri, request|
      assert_equal "https://openrouter.ai/api/alpha/decisions", uri.to_s
      assert_equal "POST", request.method
      assert_equal "Bearer unit-test-placeholder", request["Authorization"]
      body = JSON.parse(request.body)
      assert_equal "perplexity/pplx-decider-v1.3:free", body.fetch("model")
      assert_equal OPTIONS, body.fetch("questions").fetch("decision").fetch("criteria")
      assert_equal "choice", body.dig("questions", "decision", "type")
      assert_equal "Yavaş API", body.fetch("state")
    end
    assert_equal "latency", result.choice
    assert_equal 0.9, result.probabilities.fetch("latency")
    assert_operator result.elapsed_ms, :>=, 0
  end

  def test_rejects_bad_json_missing_fields_and_non_objects
    ["not json", "null", "[]", '{}', '{"answers":[]}'].each do |body|
      assert_raises(Yenilik::Error) { call_with(body) }
    end
  end

  def test_rejects_invalid_probability_distributions
    [ { "latency" => 0.9 }, { "latency" => 0.9, "other" => 0.9 },
      { "latency" => -0.1, "other" => 1.1 }, { "latency" => "0.9", "other" => 0.1 },
      { "latency" => 0.8, "unexpected" => 0.2 } ].each do |probabilities|
      invalid = answer.merge("probabilities" => probabilities)
      assert_raises(Yenilik::Error) { call_with(JSON.generate("answers" => { "decision" => invalid })) }
    end
  end

  def test_rejects_inconsistent_choice_and_missing_confidence
    [answer.merge("choice" => "other"), answer.reject { |key, _| key == "confidence" }].each do |invalid|
      assert_raises(Yenilik::Error) { call_with(JSON.generate("answers" => { "decision" => invalid })) }
    end
  end

  def test_http_errors_do_not_expose_response_body
    %w[401 402 429 500].each do |code|
      error = assert_raises(Yenilik::Error) { call_with("sensitive-server-body", code: code) }
      assert_includes error.message, code
      refute_includes error.message, "sensitive-server-body"
    end
  end

  def test_timeout_is_controlled
    client = Yenilik::Client.new(api_key: "test", transport: ->(*) { raise Net::ReadTimeout })
    assert_raises(Yenilik::Error) { client.decide(state: "x", instructions: "x", options: OPTIONS) }
  end

  def test_empty_key_fails_before_network
    assert_raises(Yenilik::Error) { Yenilik::Client.new(api_key: " ") }
  end

  def test_paid_models_cannot_be_selected
    assert_raises(Yenilik::Error) { Yenilik::Client.new(api_key: "test", model: "typesafe/jev-1.14") }
  end

  def test_refusal_does_not_become_a_decision
    assert_raises(Yenilik::Error) do
      call_with(JSON.generate("answers" => { "decision" => { "type" => "refusal" } }))
    end
  end
end
