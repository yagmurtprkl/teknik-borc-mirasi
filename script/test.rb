# frozen_string_literal: true

files = Dir[File.expand_path("../test/**/*_test.rb", __dir__)].sort
abort "Test dosyası bulunamadı." if files.empty?
files.each { |file| require file }
