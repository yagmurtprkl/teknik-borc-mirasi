# frozen_string_literal: true

require_relative "test_helper"

class CLITest < Minitest::Test
  class FakeClient
    include DecisionHelper
    attr_reader :calls

    def initialize(abstain: false)
      @calls = []
      @abstain = abstain
    end

    def decide(**args)
      @calls << args
      options = args.fetch(:options)
      chosen = @abstain ? "other" : options.keys.first
      decision(options.to_h { |key, _| [key, key == chosen ? 1.0 : 0.0] })
    end
  end

  def test_complete_round_and_context
    client = FakeClient.new
    output = StringIO.new
    status = Yenilik::CLI.new(client: client, input: StringIO.new("API yavaş\n1\n1\n1\nh\n"), output: output).run
    assert_equal 0, status
    assert_equal 3, client.calls.size
    assert_equal "API yavaş", client.calls.first.fetch(:state).fetch("intent")
    refute client.calls.first.fetch(:state).key?("improve")
    assert_equal Yenilik::Matrix::PROBLEMS.fetch("latency"), client.calls[1].fetch(:state).fetch("improve")
    assert_includes output.string, "Toplam ceza: 0/30"
    assert_includes output.string, "125.0 ms"
  end

  def test_model_other_stops_downstream_requests
    client = FakeClient.new(abstain: true)
    output = StringIO.new
    Yenilik::CLI.new(client: client, input: StringIO.new("Belirsiz problem\n1\nh\n"), output: output).run
    assert_equal 1, client.calls.size
    assert_includes output.string, "Tur puan dışı"
    refute_includes output.string, "Toplam ceza:"
  end

  def test_invalid_input_and_multiple_rounds
    client = FakeClient.new
    output = StringIO.new
    input = StringIO.new("Yavaş\n0\nabc\n1\n1\n1\ne\nYavaş\n1\n1\n1\nh\n")
    Yenilik::CLI.new(client: client, input: input, output: output).run
    assert_equal 6, client.calls.size
    assert_equal 2, output.string.scan("Toplam ceza:").size
    assert_includes output.string, "arasında bir seçenek"
  end

  def test_user_other_stops_round
    client = FakeClient.new
    output = StringIO.new
    Yenilik::CLI.new(client: client, input: StringIO.new("Kapsam dışı\n6\nh\n"), output: output).run
    assert_equal 1, client.calls.size
    assert_includes output.string, "Tur puan dışı"
  end

  def test_api_failure_does_not_assign_score
    client = Object.new
    def client.decide(**)
      raise Yenilik::Error, "Bağlantı yok."
    end
    output = StringIO.new
    status = Yenilik::CLI.new(client: client, input: StringIO.new("Yavaş\n1\n"), output: output).run
    assert_equal 1, status
    assert_includes output.string, "Puan verilmedi"
    refute_includes output.string, "Toplam ceza:"
  end

  def test_three_linked_cases_use_consequences_and_stop_at_limit
    client = FakeClient.new
    output = StringIO.new
    input = StringIO.new("API yavaş\n1\n1\n1\ne\n\n1\n1\n2\ne\n\n5\n1\n1\n")
    assert_equal 0, Yenilik::CLI.new(client: client, input: input, output: output).run
    assert_equal 9, client.calls.size
    assert_equal Yenilik::Legacy::CONSEQUENCES.fetch("bounded_cache")[1], client.calls[3].fetch(:state).fetch("intent")
    assert_equal 1, client.calls[3].fetch(:state).fetch("legacy").size
    assert_equal Yenilik::Legacy::CONSEQUENCES.fetch("queue")[1], client.calls[6].fetch(:state).fetch("intent")
    assert_includes output.string, "Tamamlanan vaka: 3/3"
    assert_includes output.string, "Sonraki geliştiriciye açık iş:"
    assert_equal 3, output.string.scan("ÜÇ GÜN SONRA").size
  end

  def test_quitting_mid_case_does_not_create_fictional_outcome
    output = StringIO.new
    Yenilik::CLI.new(client: FakeClient.new, input: StringIO.new("Yavaş\n1\nq\n"), output: output).run
    assert_includes output.string, "Tamamlanan vaka: 0/3"
    refute_includes output.string, "ÜÇ GÜN SONRA"
  end

  def test_failed_second_case_preserves_first_case
    client = FakeClient.new
    original_decide = client.method(:decide)
    count = 0
    client.define_singleton_method(:decide) do |**args|
      count += 1
      raise Yenilik::Error, "Ağ kesildi." if count == 4

      original_decide.call(**args)
    end
    output = StringIO.new
    input = StringIO.new("Yavaş\n1\n1\n1\ne\n\n1\n")
    assert_equal 1, Yenilik::CLI.new(client: client, input: input, output: output).run
    assert_includes output.string, "Tamamlanan vaka: 1/3"
    assert_equal 1, output.string.scan("ÜÇ GÜN SONRA").size
  end

  def test_request_runs_during_input_and_decision_stays_hidden_until_report
    requests = Queue.new
    replies = Queue.new
    client = FakeClient.new
    original_decide = client.method(:decide)
    client.define_singleton_method(:decide) do |**args|
      requests << args
      replies.pop
      original_decide.call(**args)
    end
    output = StringIO.new
    answers = ["Yavaş\n", "1\n", "1\n", "1\n", "h\n"]
    index = 0
    input = Object.new
    input.define_singleton_method(:gets) do
      if index.between?(1, 3)
        Timeout.timeout(3) { requests.pop }
        raise "Model karne öncesinde görünür oldu" if output.string.include?("Model:")
        replies << true
      end
      value = answers[index]
      index += 1
      value
    end
    assert_equal 0, Yenilik::CLI.new(client: client, input: input, output: output).run
    assert_equal 3, client.calls.size
    assert_includes output.string, "Model:"
  end
end
