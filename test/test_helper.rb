require "bundler/setup"

require "simplecov"
SimpleCov.start { skip "/test/" }

require "stringio"
require_relative "../lib/battleship"

require "minitest/autorun"
require "minitest/reporters"
Minitest::Reporters.use!(
  Minitest::Reporters::DefaultReporter.new(color: true)
)

  def expected_output(*messages)
    messages.join("\n") + "\n"
  end
