# frozen_string_literal: true

module Battleship
  class CLI
    MSG = {
      HEADER: 'Battleship practice shell',
      HELP: <<~HELP.chomp,
        usage:
          HELP                        Print helper message
          QUIT                        Exit the game
          PLACE <coord> <dir>         Place a ship on the board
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

    CMD = {
      QUIT: %w[QUIT Q EXIT],
      HELP: ['HELP', '?'],
      PLACE: %w[PLACE P],
      START: ['START', '!'],
      FIRE: %w[FIRE F],
      SHOW: %w[SHOW S],
      CURRENT: %w[CURRENT C],
      CLEAR: %w[CLEAR CL]
    }.freeze

    attr_reader :game

    def initialize(input: $stdin, output: $stdout, interactive: false)
      @input = input
      @output = output
      @interactive = interactive
      @game = Game.new
    end

    def run
      @output.puts MSG[:HEADER]

      loop do
        if @interactive
          @output.print "#{@game.current_player} > "
          @output.flush
        end
        command = @input.gets
        break if command.nil?

        cmd, *args = parse_command(command)
        break if [:quit, :skip].include?(cmd)
        send(cmd, *args)
      rescue ArgumentError, Game::StateError => e
        @output.puts e.message
      end

      @output.puts MSG[:BYE]
    end

    def parse_command(command)
      cmd, *args = command.strip.split(/\s+/)
      case cmd&.strip&.upcase
      when *CMD[:PLACE] then [:place, *parse_place_args(args)]
      when *CMD[:START] then [:start]
      when *CMD[:SHOW]  then [:show, parse_player(args[0])]
      when *CMD[:CURRENT] then [:current]
      when *CMD[:CLEAR] then [:clear]
      when *CMD[:FIRE]  then [:fire, self.class.parse_coord(args[0])]
      when *CMD[:HELP]  then [:help]
      when *CMD[:QUIT]  then [:quit]
      else [:unknown, cmd]
      end
    rescue ArgumentError => e
      @output.puts e.message
      :skip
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
      @output.puts(board.map { |row| row.join(' ') })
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

    # Helper to convert "B3" -> Vector[1, 2] (row 1, col 2)
    def self.parse_coord(label)
      row = label[0].upcase.ord - 'A'.ord
      col = label[1..].to_i - 1
      Vector[row, col]
    end

    # Helper to convert Vector[1, 2] -> "B3"
    def self.format_coord(vec)
      row_char = ('A'.ord + vec[0]).chr
      "#{row_char}#{vec[1] + 1}"
    end

    # Helper to convert "H" -> :horizontal and "V" -> :vertical
    def self.parse_dir(label)
      case label&.upcase
      when 'H' then :horizontal
      when 'V' then :vertical
      else raise ArgumentError, "Invalid direction: #{label}"
      end
    end

    private

    def evaluate_turn
      previous_player = @game.current_player
      message = yield
      player_changed = previous_player != @game.current_player

      clear if player_changed
      @output.puts(message) if message
      @output.puts("Now it's #{@game.current_player}'s turn.") if player_changed
      @output.puts("Winner! #{@game.winner} has won.") if @game.over?
    end

    def parse_player(label)
      case label&.downcase
      when 'me' then @game.current_player
      when 'opponent', nil then @game.next_player
      when 'player_1' then :player_1
      when 'player_2' then :player_2
      else
        raise ArgumentError, "Invalid player: #{label}"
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
