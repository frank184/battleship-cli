require_relative "test_helper"

class CLITest < Minitest::Test
  def run_session(text, interactive: false)
    output = StringIO.new
    Battleship::CLI.new(
      input: StringIO.new(text),
      output: output,
      interactive: interactive
    ).run
    output.string
  end

  def expected_output(*messages)
    messages.join("\n") + "\n"
  end

  def test_cli_initialization
    assert_instance_of Battleship::CLI, Battleship::CLI.new
  end

  def test_help_then_quit_does_not_read_following_command
    expected = expected_output(
      Battleship::CLI::HEADER,
      Battleship::CLI::HELP,
      Battleship::CLI::BYE
    )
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
    assert_includes result, Battleship::CLI::UNKNOWN
  end

  def test_help_prints_available_commands
    result = run_session("HELP\n")
    assert_includes result, Battleship::CLI::HELP
  end

  def test_run_handles_end_of_input
    expected = expected_output(
      Battleship::CLI::HEADER,
      Battleship::CLI::HELP,
      Battleship::CLI::BYE
    )
    result = run_session("HELP\n")
    assert_equal expected, result
  end

  def test_execute_quit_returns_quit
    cli = Battleship::CLI.new
    ["QUIT\n", "Q\n"].each do |command|
      assert_equal :quit, cli.execute(command)
    end
  end

  def test_quit_commands
    expected = expected_output(
      Battleship::CLI::HEADER,
      Battleship::CLI::BYE
    )
    ["QUIT\n", "Q\n"].each do |command|
      result = run_session(command)
      assert_equal expected, result
    end
  end

  def test_cli_interactive_mode
    result = run_session("HELP\nQUIT\n", interactive: true)
    assert_includes result, "> "
    assert_includes result, Battleship::CLI::HELP
    assert_includes result, Battleship::CLI::BYE
  end
end
