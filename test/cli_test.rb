require_relative "test_helper"

class CLITest < Minitest::Test
  def run_session(text)
    output = StringIO.new
    Battleship::CLI.new(input: StringIO.new(text), output: output).run
    output.string
  end

  def test_help_then_quit_does_not_read_following_command
    expected = "Battleship practice shell\n#{Battleship::CLI::HELP}\nGoodbye.\n"
    assert_equal expected, run_session("HELP\nQUIT\nHELP\n")
  end

  def test_eof_without_newline
    result = run_session("HELP")
    assert_includes result, Battleship::CLI::HELP
    assert result.end_with?("Goodbye.\n")
  end

  def test_empty_input_exits_cleanly
    assert_equal "Battleship practice shell\nGoodbye.\n", run_session("")
  end

  def test_unknown_command_does_not_end_session
    result = run_session("wat\nhelp\nq\n")
    assert_includes result, "Unknown command. Type HELP."
    assert_includes result, Battleship::CLI::HELP
  end
end
