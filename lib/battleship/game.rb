# frozen_string_literal: true

module Battleship
  # Represents the Battleship game, managing players, turns, and game state.
  class Game
    attr_accessor :current_player
    attr_reader :mode, :state, :boards, :winner

    def initialize(mode: :single_player, fleet: { cruiser: 1, patrol: 1 })
      @current_player = :player_1
      @mode = mode
      @state = 'setup'
      @winner = nil
      @boards = {
        player_1: Board.new(fleet),
        player_2: Board.new(fleet)
      }
    end

    class StateError < StandardError; end
    STATES = %w[setup start over].freeze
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
      when @current_player
        player_board.show(hide: false)
      when next_player
        opponent_board.show(hide: true)
      when nil
        opponent_board.show
      else
        raise ArgumentError, "Invalid player: #{player}"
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

    private

    STATES.each do |state|
      define_method("#{state}!") { @state = state }
    end

    def evaluate_state
      case @state
      when 'setup' then @current_player = next_player if player_board.ready?
      when 'start' then evaluate_active_turn
      end
    end

    def evaluate_active_turn
      return @current_player = next_player unless opponent_board.defeat?

      @winner = @current_player
      over!
    end
  end
end
