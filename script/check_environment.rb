# frozen_string_literal: true

require "net/http"
require "uri"
require "json"
require "minitest"

abort "Ruby 3.4 gerekli; bulunan: #{RUBY_VERSION}" unless RUBY_VERSION.start_with?("3.4.")

puts "Ruby #{RUBY_VERSION}: uygun"
puts "net/http, uri, json, minitest: hazır"
puts "API anahtarı: #{ENV.fetch('OPENROUTER_API_KEY', '').strip.empty? ? 'tanımlı değil' : 'tanımlı (değeri gizli)'}"
puts "Bu kontrol ağ isteği yapmaz ve uygulama testlerinin yerine geçmez."
