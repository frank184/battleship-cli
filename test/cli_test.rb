# frozen_string_literal: true

require_relative 'test_helper'

class CLITest < Minitest::Test
  def setup
    @output = StringIO.new
    @input = StringIO.new
    @cli = build_cli(input: @input, interactive: false)
    @game = @cli.game
  end

  def build_cli(input:, interactive: false)
    Battleship::CLI.new(input: input, output: @output, interactive: interactive)
  end

  def run_session(text, interactive: false)
    output = StringIO.new
    cli = Battleship::CLI.new(input: StringIO.new(text), output: output, interactive: interactive)
    cli.run
    output.string
  end

  class InterfaceTest < CLITest
    def test_initialization
      assert_instance_of Battleship::CLI, @cli
    end

    def test_run
      @cli.run

      assert_includes @output.string, Battleship::CLI::MSG[:HEADER] % @game.mode
    end

    def test_help
      @cli.help

      assert_includes @output.string, Battleship::CLI::MSG[:HELP]
    end

    def test_place
      @cli.place(:cruiser, [0, 0], :horizontal)

      assert_includes @output.string, 'Ship placed.'
    end

    def test_start
      setup_player_board(:player_1)
      setup_player_board(:player_2)

      assert_equal :player_1, @cli.game.current_player
      @cli.start

      assert_includes @output.string, 'Game started.'
    end

    def test_show
      @cli.show(:player_1)

      assert_includes @output.string, "Showing player_1's board:"
    end

    def test_fire
      setup_player_board(:player_1)
      setup_player_board(:player_2)

      assert_equal :player_1, @cli.game.current_player
      @cli.start
      @cli.fire([0, 0])

      assert_includes @output.string, 'Hit!'
    end

    def test_current
      assert_equal :player_1, @cli.game.current_player
      @cli.current

      assert_includes @output.string, "Current player: #{@cli.game.current_player}"
    end
  end

  class RunLoopTest < CLITest
    def test_help_then_quit_does_not_read_following_command
      expected = expected_output(
        Battleship::CLI::MSG[:HEADER] % @game.mode,
        Battleship::CLI::MSG[:HELP],
        Battleship::CLI::MSG[:BYE]
      )

      assert_equal expected, run_session("HELP\nQUIT\nHELP\n")
    end

    def test_eof_without_newline
      result = run_session('HELP')

      assert_includes result, Battleship::CLI::MSG[:HELP]
      assert result.end_with?("Goodbye.\n")
    end

    def test_empty_input_exits_cleanly
      expected = expected_output(
        Battleship::CLI::MSG[:HEADER] % @game.mode,
        Battleship::CLI::MSG[:BYE]
      )

      assert_equal expected, run_session('')
    end

    def test_unknown_command_does_not_end_session
      result = run_session("wat\nhelp\nq\n")

      assert_includes result, Battleship::CLI::MSG[:UNKNOWN] % 'wat'
    end

    def test_help_prints_available_commands
      result = run_session("HELP\n")

      assert_includes result, Battleship::CLI::MSG[:HELP]
    end

    def test_run_handles_end_of_input
      expected = expected_output(
        Battleship::CLI::MSG[:HEADER] % @game.mode,
        Battleship::CLI::MSG[:HELP],
        Battleship::CLI::MSG[:BYE]
      )

      assert_equal expected, run_session("HELP\n")
    end

    def test_quit_commands
      expected = expected_output(
        Battleship::CLI::MSG[:HEADER] % @game.mode,
        Battleship::CLI::MSG[:BYE]
      )

      %W[QUIT\n Q\n].each do |command|
        assert_equal expected, run_session(command)
      end
    end

    def test_interactive_prompt
      result = run_session("QUIT\n", interactive: true)

      assert_includes result, '> '
    end

    def test_rescue_game_state
      result = run_session("PLACE A1 H\n")

      assert_includes result, 'Invalid PLACE command format: PLACE <type> <coord> <dir>'
    end

    def test_evaluate_prints_turn_changes_in_multi_player_mode
      @game.mode = :multi_player
      @cli.place(:cruiser, Vector[0, 0], :horizontal)
      @cli.place(:patrol, Vector[1, 0], :vertical)

      assert_includes @output.string, 'Ship placed.'
      assert_includes @output.string, "Now it's #{@cli.game.current_player}'s turn."
    end

    def test_evaluate_turn_prints_winner
      @game.winner = :player_1
      @game.state = :over

      @cli.evaluate_turn { '' }

      assert_includes @output.string, 'Winner! player_1 has won.'
    end
  end
end

class CmdParserTest < Minitest::Test
  def setup
    @game = Battleship::Game.new(
      mode: :single_player,
      fleet: { cruiser: 1, patrol: 1 }
    )
    @parser = Battleship::CmdParser.new(@game)
  end

  def test_parse_initialize
    assert_instance_of Battleship::CmdParser, @parser
  end

  def test_parse_coord
    [nil, '', 'A', '1', 'AA', '11', 'A1A'].each do |coord|
      err = assert_raises(ArgumentError) { Battleship::CmdParser.parse_coord(coord) }
      assert_match(/Invalid coordinate/, err.message)
    end

    assert_equal Vector[0, 0], Battleship::CmdParser.parse_coord('A1')
  end

  def test_format_coord
    assert_equal 'A1', Battleship::CmdParser.format_coord([0, 0])
  end

  def test_parse_dir
    assert_equal :horizontal, Battleship::CmdParser.parse_dir('H')
    assert_equal :vertical, Battleship::CmdParser.parse_dir('V')
    assert_raises(ArgumentError) { Battleship::CmdParser.parse_dir('X') }
  end

  def test_parse_quit_command
    Battleship::CmdParser::CMD[:quit].each do |cmd|
      assert_equal [:quit], @parser.parse(cmd)
    end
  end

  def test_parse_help_command
    Battleship::CmdParser::CMD[:help].each do |cmd|
      assert_equal [:help], @parser.parse(cmd)
    end
  end

  def test_parse_place_command
    Battleship::CmdParser::CMD[:place].each do |cmd|
      assert_equal [:place, :cruiser, Vector[0, 0], :horizontal],
                   @parser.parse("#{cmd} CRUISER A1 H")
    end
  end

  def test_parse_start_command
    Battleship::CmdParser::CMD[:start].each do |cmd|
      assert_equal [:start], @parser.parse(cmd)
    end
  end

  def test_parse_fire_command
    Battleship::CmdParser::CMD[:fire].each do |cmd|
      assert_equal [:fire, Vector[0, 0]], @parser.parse("#{cmd} A1")
    end
  end

  def test_parse_show_command
    Battleship::CmdParser::CMD[:show].each do |cmd|
      assert_equal :player_1, @game.current_player
      assert_equal %i[show player_2], @parser.parse(cmd.to_s)
      assert_equal %i[show player_1], @parser.parse("#{cmd} ME")
      assert_equal %i[show player_1], @parser.parse("#{cmd} player_1")
      assert_equal %i[show player_2], @parser.parse("#{cmd} player_2")
      assert_raises(ArgumentError) { @parser.parse("#{cmd} invalid") }
    end
  end

  def test_parse_current_command
    Battleship::CmdParser::CMD[:current].each do |cmd|
      assert_equal [:current], @parser.parse(cmd)
    end
  end

  def test_parse_clear_command
    Battleship::CmdParser::CMD[:clear].each do |cmd|
      assert_equal [:clear], @parser.parse(cmd)
    end
  end

  def test_parse_unknown_command
    assert_equal [:unknown, 'wat'], @parser.parse('wat')
  end
end
