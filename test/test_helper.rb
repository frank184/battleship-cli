require "bundler/setup"
require "minitest/autorun"
require "stringio"
require_relative "../lib/battleship"
require "minitest/reporters"

Minitest::Reporters.use!(
  Minitest::Reporters::DefaultReporter.new(color: true)
)
