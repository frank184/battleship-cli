# frozen_string_literal: true

require_relative 'test_helper'

class CLITest < Minitest::Test
  def setup
    @output = StringIO.new
    @input = StringIO.new
    @cli = build_cli(input: @input, interactive: false)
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

  def complete_setup_phase
    assert_equal :player_1, @cli.game.current_player
    @cli.place(:cruiser, [0, 0], :horizontal)
    @cli.place(:patrol, [1, 0], :vertical)
    assert_equal :player_2, @cli.game.current_player
    @cli.place(:cruiser, [0, 0], :horizontal)
    @cli.place(:patrol, [1, 0], :vertical)
  end

  class InterfaceTest < CLITest
    def test_initialization
      assert_instance_of Battleship::CLI, @cli
    end

    def test_run
      @cli.run
      assert_includes @output.string, Battleship::CLI::MSG[:HEADER]
    end

    def test_parse_command
      assert_equal [:quit], @cli.parse_command('QUIT')
      assert_equal [:help], @cli.parse_command('HELP')
      assert_equal [:place, :cruiser, Vector[0, 0], :horizontal],
                   @cli.parse_command('PLACE CRUISER A1 H')
      assert_equal [:start], @cli.parse_command('START')
      assert_equal [:fire, Vector[0, 0]], @cli.parse_command('FIRE A1')
      assert_equal %i[show player_2], @cli.parse_command('SHOW')
      assert_equal [:current], @cli.parse_command('CURRENT')
      assert_equal [:clear], @cli.parse_command('CLEAR')
      assert_equal [:unknown, 'UNKNOWN'], @cli.parse_command('UNKNOWN')
      assert_equal [:unknown, nil], @cli.parse_command('')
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
      complete_setup_phase
      assert_equal :player_1, @cli.game.current_player
      @cli.start
      assert_includes @output.string, 'Game started.'
    end

    def test_show
      @cli.show(:player_1)
      assert_includes @output.string, "Showing player_1's board:"
    end

    def test_fire
      complete_setup_phase
      assert_equal :player_1, @cli.game.current_player
      @cli.start
      @cli.fire([0, 0])
      assert_includes @output.string, 'Hit!'
    end

    def test_parse_coord
      assert_equal Vector[1, 2], Battleship::CLI.parse_coord('B3')
      assert_equal Vector[0, 0], Battleship::CLI.parse_coord('A1')
      assert_equal Vector[9, 9], Battleship::CLI.parse_coord('J10')
    end

    def test_format_coord
      assert_equal 'B3', Battleship::CLI.format_coord(Vector[1, 2])
      assert_equal 'A1', Battleship::CLI.format_coord(Vector[0, 0])
      assert_equal 'J10', Battleship::CLI.format_coord(Vector[9, 9])
    end

    def test_parse_dir
      assert_equal :horizontal, Battleship::CLI.parse_dir('H')
      assert_equal :vertical, Battleship::CLI.parse_dir('V')
    end
  end

  class RunLoopTest < CLITest
    def test_help_then_quit_does_not_read_following_command
      expected = expected_output(
        Battleship::CLI::MSG[:HEADER],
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
        Battleship::CLI::MSG[:HEADER],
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
        Battleship::CLI::MSG[:HEADER],
        Battleship::CLI::MSG[:HELP],
        Battleship::CLI::MSG[:BYE]
      )
      assert_equal expected, run_session("HELP\n")
    end

    def test_quit_commands
      expected = expected_output(
        Battleship::CLI::MSG[:HEADER],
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
  end

  class ParseCommandTest < CLITest
    def test_parse_quit_command
      Battleship::CLI::CMD[:QUIT].each do |cmd|
        assert_equal [:quit], @cli.parse_command(cmd)
      end
    end

    def test_parse_help_command
      Battleship::CLI::CMD[:HELP].each do |cmd|
        assert_equal [:help], @cli.parse_command(cmd)
      end
    end

    def test_parse_place_command
      Battleship::CLI::CMD[:PLACE].each do |cmd|
        assert_equal [:place, :cruiser, Vector[0, 0], :horizontal],
                     @cli.parse_command("#{cmd} CRUISER A1 H")
      end
    end

    def test_parse_start_command
      Battleship::CLI::CMD[:START].each do |cmd|
        assert_equal [:start], @cli.parse_command(cmd)
      end
    end

    def test_parse_fire_command
      Battleship::CLI::CMD[:FIRE].each do |cmd|
        assert_equal [:fire, Vector[0, 0]], @cli.parse_command("#{cmd} A1")
      end
    end

    def test_parse_show_command
      Battleship::CLI::CMD[:SHOW].each do |cmd|
        assert_equal :player_1, @cli.game.current_player
        assert_equal %i[show player_2], @cli.parse_command(cmd.to_s)
        assert_equal %i[show player_1], @cli.parse_command("#{cmd} ME")
        assert_equal %i[show player_1], @cli.parse_command("#{cmd} player_1")
        assert_equal %i[show player_2], @cli.parse_command("#{cmd} player_2")
      end
    end

    def test_parse_current_command
      Battleship::CLI::CMD[:CURRENT].each do |cmd|
        assert_equal [:current], @cli.parse_command(cmd)
      end
    end

    def test_parse_clear_command
      Battleship::CLI::CMD[:CLEAR].each do |cmd|
        assert_equal [:clear], @cli.parse_command(cmd)
      end
    end

    def test_parse_unknown_command
      assert_equal [:unknown, 'wat'], @cli.parse_command('wat')
    end
  end
end
