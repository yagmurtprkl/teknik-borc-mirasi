# frozen_string_literal: true

require_relative "lib/yenilik/cli"

if $PROGRAM_NAME == __FILE__
  begin
    exit Yenilik::CLI.new(client: Yenilik::Client.new).run
  rescue KeyError
    warn "OPENROUTER_API_KEY tanımlı değil. Kurulum için README.md dosyasını okuyun."
    exit 1
  rescue Yenilik::Error => e
    warn e.message
    exit 1
  rescue Interrupt
    warn "\nİşlem kullanıcı tarafından durduruldu."
    exit 130
  end
end
