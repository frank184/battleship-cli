# frozen_string_literal: true

require_relative 'test_helper'
require_relative 'board_helper'

class GameTest < Minitest::Test
  include BoardHelper

  def setup
    @game = Battleship::Game.new(
      mode: :single_player,
      fleet: { cruiser: 1, patrol: 1 }
    )
  end

  def firing_sequence
    [[0, 0], [1, 0], [2, 0], [0, 1], [0, 2]]
  end

  class InterfaceTest < GameTest
    def test_initialization
      assert_instance_of Battleship::Game, @game
      assert_equal :player_1, @game.current_player
      assert_equal :setup, @game.state
      assert_nil @game.winner
    end

    def test_place
      cruiser, patrol = setup_player_board(:player_1)

      assert_equal [Vector[0, 0], Vector[0, 1], Vector[0, 2]], cruiser.coordinates
      assert_equal [Vector[1, 0], Vector[2, 0]], patrol.coordinates
      cruiser, patrol = setup_player_board(:player_2)

      assert_equal [Vector[0, 0], Vector[0, 1], Vector[0, 2]], cruiser.coordinates
      assert_equal [Vector[1, 0], Vector[2, 0]], patrol.coordinates
    end

    def test_start
      refute_predicate @game, :ready?
      err = assert_raises(Battleship::Game::StateError) { @game.start }
      assert_equal 'Cannot start the game while boards are not ready', err.message
      setup_player_board(:player_1)
      setup_player_board(:player_2)

      assert_predicate @game, :ready?
      assert @game.start
    end

    def test_fire
      setup_player_board(:player_1)
      setup_player_board(:player_2)

      assert @game.start
      assert_equal :player_1, @game.current_player
      ship = @game.fire([0, 0])

      assert_instance_of Battleship::Ship, ship
      assert ship.hit?([0, 0])
      assert_equal :player_2, @game.current_player
    end

    def test_show
      setup_player_board(:player_1)
      setup_player_board(:player_2)

      assert @game.start
      assert_equal board_fixture(:layout), @game.show(:player_1)
      assert_equal board_fixture(:empty), @game.show(nil)
      @game.current_player = :player_2

      assert_equal board_fixture(:layout), @game.show(:player_2)
      err = assert_raises(ArgumentError) { @game.show(:invalid) }
      assert_match(/Invalid player/, err.message)
    end

    def test_player_board
      assert_equal :player_1, @game.current_player
      assert_equal @game.boards[:player_1], @game.player_board
    end

    def test_opponent_board
      assert_equal :player_1, @game.current_player
      assert_equal @game.boards[:player_2], @game.opponent_board
    end

    def test_next_player
      @game.current_player = :player_1

      assert_equal :player_2, @game.next_player

      @game.current_player = :player_2

      assert_equal :player_1, @game.next_player
    end

    def test_ready?
      refute_predicate @game, :ready?
      setup_player_board(:player_1)

      refute_predicate @game, :ready?
      setup_player_board(:player_2)

      assert_predicate @game, :ready?
    end

    def test_bot_turn
      setup_player_board(:player_1)

      assert_equal :player_2, @game.current_player
      patrol, cruiser = @game.bot_turn

      assert_instance_of Battleship::Ship, patrol
      assert_instance_of Battleship::Ship, cruiser
    end
  end

  class SetupPhaseTest < GameTest
    def test_game_state_is_setup
      assert_predicate @game, :setup?
    end

    def test_current_player_is_player_1_after_setup
      assert_equal :player_1, @game.current_player
    end

    def test_empty_boards
      assert_equal board_fixture(:empty), @game.show(:player_1)
      assert_equal board_fixture(:empty), @game.show(:player_2)
    end

    def test_current_player_is_player_2_after_player_1_places_ships
      setup_player_board(:player_1)

      assert_equal :player_2, @game.current_player
    end

    def test_game_state_is_not_ready_after_player_1_places_ships
      setup_player_board(:player_1)

      refute_predicate @game, :ready?
      err = assert_raises(Battleship::Game::StateError) { @game.start }
      assert_match(/Cannot start/, err.message)
    end

    def test_bot_turn_places_ships_during_setup
      setup_player_board(:player_1)

      ships = @game.bot_turn
      patrol, cruiser = ships

      assert_instance_of Array, ships
      assert_instance_of Battleship::Ship, patrol
      assert_instance_of Battleship::Ship, cruiser
      assert_predicate patrol, :placed?
      assert_predicate cruiser, :placed?
    end

    def test_current_player_is_player_1_after_player_2_places_ships
      setup_player_board(:player_1)
      setup_player_board(:player_2)

      assert_equal :player_1, @game.current_player
    end

    def test_game_state_is_ready_after_both_players_place_ships
      setup_player_board(:player_1)
      setup_player_board(:player_2)

      assert_predicate @game, :ready?
    end

    def test_game_start_after_setup
      setup_player_board(:player_1)
      setup_player_board(:player_2)

      assert @game.start
    end
  end

  class StartPhaseTest < GameTest
    def setup
      super
      setup_player_board(:player_1)
      setup_player_board(:player_2)

      @game.start
    end

    def test_game_state_is_start
      assert_predicate @game, :start?
    end

    def test_current_player_is_player_1_after_start
      assert_equal :player_1, @game.current_player
    end

    def test_current_player_remains_after_invalid_fire
      current_player = @game.current_player
      err = assert_raises(ArgumentError) { @game.fire([9, 9]) } # Assuming [9, 9] is invalid
      assert_match(/Coordinate out of bounds/, err.message)
      assert_equal current_player, @game.current_player
    end

    def test_current_player_changes_after_valid_fire
      current_player = @game.current_player
      next_player = @game.next_player
      @game.fire([0, 0])

      assert_equal next_player, @game.current_player
      assert_equal current_player, @game.next_player
    end

    def test_player_layouts
      assert_equal board_fixture(:layout), @game.show(:player_1)
      @game.current_player = :player_2

      assert_equal board_fixture(:layout), @game.show(:player_2)
    end

    def test_firing_hits_a_ship
      coord = [0, 0]
      ship = @game.fire(coord)

      assert_predicate ship, :hit?
      assert ship.hit?(coord)
    end

    def test_bot_turn_fires_once_at_opponent_then_changes_turn
      @game.current_player = :player_2
      target = @game.boards.fetch(:player_1)
      shots_before = target.shots.dup
      @game.bot_turn
      new_shots = target.shots - shots_before

      assert_equal 1, new_shots.size
      assert_equal shots_before.size + 1, target.shots.size
      assert_equal :player_1, @game.current_player
      refute_predicate @game, :over?
    end
  end

  class OverPhaseTest < GameTest
    def setup
      super
      setup_player_board(:player_1)
      setup_player_board(:player_2)

      @game.start
      firing_sequence.each do |coord|
        @game.fire(coord) if @game.current_player == :player_1 # player 1 fires
        @game.fire(coord) if @game.current_player == :player_2 # player 2 fires
      end
    end

    def test_game_state_is_over
      assert_predicate @game, :over?
    end

    def test_selected_winner
      assert_equal :player_1, @game.winner
    end

    def test_prevents_firing_after_game_over
      assert_raises(Battleship::Game::StateError) do
        @game.fire([0, 0])
      end
    end

    def test_prevent_place_after_game_over
      assert_raises(Battleship::Game::StateError) do
        @game.place(:cruiser, [0, 0], :horizontal)
      end
    end
  end
end
