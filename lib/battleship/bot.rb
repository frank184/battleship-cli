# frozen_string_literal: true

module Battleship
  # Bot class for automated gameplay
  class Bot
    attr_reader :game, :board, :opponent

    def initialize(game, rng: Random.new)
      @game = game
      @rng = rng
      @opponent = @game.boards[:player_1]
      @board = @game.boards[:player_2]
      @unused_shuffled = all_coords.shuffle(random: @rng)
    end

    def setup_board
      ensure_turn!
      @board.ships.each { |ship| place_ship(ship) }
    end

    def fire(coord = nil)
      ensure_turn!
      coord ||= available_coords.sample(random: @rng)
      @game.fire(coord)
    end

    private

    class TurnError < StandardError; end

    def ensure_turn!
      return if @game.current_player == :player_2

      raise TurnError, 'Current player must be player 2'
    end

    class PlacementError < StandardError; end

    def place_ship(ship)
      candidates.each do |coord, orientation|
        return @game.place(ship.type, coord, orientation)
      rescue Board::PlacementError
        next
      end

      raise PlacementError, "No valid placement remains for #{ship.name}"
    end

    def all_coords
      @all_coords ||= (0...@opponent.rows).flat_map do |row|
        (0...@opponent.columns).map { |col| Vector[row, col] }
      end
    end

    def available_coords
      all_coords - @opponent.shots.to_a
    end

    def candidates
      all_coords.product(Board::DIRECTIONS.keys).shuffle(random: @rng)
    end
  end
end
