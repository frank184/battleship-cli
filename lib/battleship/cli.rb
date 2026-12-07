# frozen_string_literal: true

module Battleship
  # Command-line interface for interacting with the Battleship game.
  class CLI
    MSG = {
      HEADER: 'Battleship practice shell [mode: %s]',
      HELP: <<~HELP.chomp,
        usage:
          HELP                        Print helper message
          QUIT                        Exit the game
          PLACE <type> <coord> <dir>  Place a ship on the board
          START                       Start the game
          FIRE  <coord>               Fire at a coordinate
          SHOW  <player>              Show the current board for the specified player
          CURRENT                     Show the current player's turn
          CLEAR                       Clear the board for the current player

        example:
          1. PLACE ships on the board (e.g., PLACE A1 H, PLACE B2 V)
          2. START the game           (e.g., START)
          3. FIRE at opponent's ships (e.g., FIRE C3)
          4. SHOW the current board   (e.g., SHOW)
          5. QUIT to exit             (e.g., QUIT)
      HELP
      UNKNOWN: 'Unknown command: %s (Type HELP for help)',
      BYE: 'Goodbye.'
    }.freeze

    attr_reader :game

    def initialize(input: $stdin, output: $stdout, interactive: false, game: Game.new)
      @game = game
      @input = input
      @output = output
      @interactive = interactive
      @parser = CmdParser.new(@game)
    end

    def run
      @output.puts MSG[:HEADER] % @game.mode
      loop do
        @game.bot_turn
        command = read_command
        break if command.nil? || !execute_command(command)
      end
      @output.puts MSG[:BYE]
    end

    def help
      @output.puts MSG[:HELP]
    end

    def unknown(cmd)
      @output.puts MSG[:UNKNOWN] % cmd
    end

    def start
      @output.puts 'Game started.' if @game.start
    end

    def place(type, coord, dir)
      evaluate_turn do
        @game.place(type, coord, dir)
        'Ship placed.'
      end
    end

    def show(player)
      board = @game.show(player)
      @output.puts "Showing #{player}'s board:"
      @output.puts(board.map(&:join))
    end

    def fire(coord)
      evaluate_turn do
        hit = @game.fire(coord)
        hit ? 'Hit!' : 'Miss.'
      end
    end

    def current
      @output.puts "Current player: #{@game.current_player}"
    end

    def clear
      @output.write("\ec")
      @output.flush
    end

    def evaluate_turn
      previous_player = @game.current_player
      message = yield
      player_changed = previous_player != @game.current_player && @game.multi_player?

      clear if player_changed
      @output.puts(message) if message
      @output.puts("Now it's #{@game.current_player}'s turn.") if player_changed
      @output.puts("Winner! #{@game.winner} has won.") if @game.over?
    end

    private

    def read_command
      if @interactive
        @output.print "#{@game.current_player} > "
        @output.flush
      end
      @input.gets
    end

    def execute_command(command)
      cmd, *args = @parser.parse(command)
      return false if %i[quit skip].include?(cmd)

      send(cmd, *args)
      true
    rescue ArgumentError, Game::StateError => e
      @output.puts e.message
      true
    end
  end

  # Command parser for the Battleship CLI. Parses user input into commands and arguments.
  class CmdParser
    CMD = {
      quit: %w[QUIT Q EXIT],
      help: ['HELP', '?'],
      place: %w[PLACE P],
      start: ['START', '!'],
      fire: %w[FIRE F],
      show: %w[SHOW S],
      current: %w[CURRENT C],
      clear: %w[CLEAR CL]
    }.freeze

    PARSERS = {
      place: :parse_place,
      show: :parse_show,
      fire: :parse_fire,
      quit: :parse_no_args,
      help: :parse_no_args,
      start: :parse_no_args,
      current: :parse_no_args,
      clear: :parse_no_args
    }.freeze

    def self.parse_coord(label)
      valid_label!(label)
      row = label[0].upcase.ord - 'A'.ord
      col = label[1..].to_i - 1
      Vector[row, col]
    end

    def self.valid_label!(label)
      raise ArgumentError, "Invalid coordinate: #{label}" if label.nil? || label.empty?
      raise ArgumentError, "Invalid coordinate: #{label}" if label.length != 2
      raise ArgumentError, "Invalid coordinate: #{label}" unless label[0] =~ /[A-Za-z]/ && label[1] =~ /\d/
    end

    private_class_method :valid_label!

    def self.format_coord(vec)
      vec = Vector[*vec] if vec.is_a?(Array)
      row_char = ('A'.ord + vec[0]).chr
      "#{row_char}#{vec[1] + 1}"
    end

    def self.parse_dir(label)
      case label&.upcase
      when 'H' then :horizontal
      when 'V' then :vertical
      else raise ArgumentError, "Invalid direction: #{label}"
      end
    end

    def initialize(game)
      @game = game
    end

    def parse(command)
      cmd, *args = command.strip.split(/\s+/)
      action = resolve_action(cmd)
      return [:unknown, cmd] unless action

      send(PARSERS[action], action, args)
    end

    def parse_no_args(action, _args) = [action]
    def parse_place(_action, args) = [:place, *parse_place_args(args)]
    def parse_show(_action, args) = [:show, parse_player(args[0])]
    def parse_fire(_action, args) = [:fire, self.class.parse_coord(args[0])]

    private

    def resolve_action(cmd)
      CMD.each do |action, aliases|
        return action if aliases.include?(cmd&.upcase)
      end
      nil
    end

    def parse_player(label)
      case label&.downcase
      when 'me' then @game.current_player
      when 'opponent', nil then @game.next_player
      when 'player_1' then :player_1
      when 'player_2' then :player_2
      else raise ArgumentError, "Invalid player: #{label}"
      end
    end

    def parse_place_args(args)
      raise ArgumentError, 'Invalid PLACE command format: PLACE <type> <coord> <dir>' if args.size < 3

      type = args[0]&.downcase&.to_sym
      coord = self.class.parse_coord(args[1])
      dir = self.class.parse_dir(args[2])
      [type, coord, dir]
    end
  end
end
