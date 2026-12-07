# frozen_string_literal: true

require_relative 'test_helper'
require 'open3'
require 'rbconfig'

class ExecutableTest < Minitest::Test
  def test_help_then_quit
    executable = File.expand_path('../bin/battleship', __dir__)

    # Run the battleship executable with HELP and QUIT commands
    stdout, stderr, status = Open3.capture3(
      RbConfig.ruby,
      executable,
      stdin_data: "HELP\nQUIT\n"
    )

    assert_predicate status, :success?, stderr
    assert_equal '', stderr
    expected = expected_output(
      Battleship::CLI::MSG[:HEADER] % :multi_player,
      Battleship::CLI::MSG[:HELP],
      Battleship::CLI::MSG[:BYE]
    )

    assert_equal expected, stdout
  end
end
