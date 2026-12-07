# frozen_string_literal: true

module Battleship
  # Represents the Battleship game, managing players, turns, and game state.
  class Game
    attr_accessor :mode, :current_player, :state, :winner
    attr_reader :boards, :bot

    def initialize(mode: :multi_player, fleet: { cruiser: 1, patrol: 1 })
      @current_player = :player_1
      @mode = mode
      @state = :setup
      @winner = nil
      @boards = {
        player_1: Board.new(fleet),
        player_2: Board.new(fleet)
      }
      @bot = Bot.new(self) if single_player?
    end

    class StateError < StandardError; end
    STATES = %i[setup start over].freeze
    STATES.each do |state|
      define_method("#{state}?") { @state == state }
      define_method("#{state}_error!") do |action|
        raise StateError, "Cannot #{action}, game not in #{state} state" unless send("#{state}?")
      end
    end

    def place(type, coord, dir)
      setup_error!('place ship')
      coords = player_board.place(type, coord, dir)
      evaluate_state
      coords
    end

    def start
      raise StateError, 'Cannot start the game while boards are not ready' unless ready?
      raise StateError, 'Cannot start the game while game is over' if over?

      start!
      self
    end

    def fire(at)
      start_error!('fire')
      hit = opponent_board.fire(at)
      evaluate_state
      hit
    end

    def show(player)
      case player
      when @current_player  then player_board.show(hide: false)
      when next_player, nil then opponent_board.show(hide: true)
      else raise ArgumentError, "Invalid player: #{player}"
      end
    end

    def next_player
      case @current_player
      when :player_1 then :player_2
      when :player_2 then :player_1
      end
    end

    def player_board
      @boards[@current_player]
    end

    def opponent_board
      @boards[next_player]
    end

    def ready?
      @boards[:player_1].ready? && @boards[:player_2].ready?
    end

    def single_player?
      @mode == :single_player
    end

    def multi_player?
      @mode == :multi_player
    end

    def bot_turn
      return unless single_player? && @current_player == :player_2 && !over?

      case @state
      when :setup then @bot.setup_board
      when :start then @bot.fire
      end
    end

    private

    STATES.each do |state|
      define_method("#{state}!") { @state = state }
    end

    def evaluate_state
      case @state
      when :setup then @current_player = next_player if player_board.ready?
      when :start then evaluate_active_turn
      end
    end

    def evaluate_active_turn
      return @current_player = next_player unless opponent_board.defeat?

      @winner = @current_player
      over!
    end
  end
end
