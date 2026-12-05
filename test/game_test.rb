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

  def setup_player_board(player)
    next_player = @game.next_player
    assert_equal player, @game.current_player
    coord1 = @game.place(:cruiser, [0, 0], :horizontal)
    coord2 = @game.place(:patrol, [1, 0], :vertical)
    assert @game.boards[player].ready?
    assert_equal @game.current_player, next_player
    [coord1, coord2]
  end

  class InterfaceTest < GameTest
    def test_initialization
      assert_instance_of Battleship::Game, @game
      assert_equal :player_1, @game.current_player
      assert_equal 'setup', @game.state
      assert_nil @game.winner
    end

    def test_place
      cruiser, patrol = setup_player_board(:player_1)
      assert_equal [Vector[0, 0], Vector[0, 1], Vector[0, 2]], cruiser
      assert_equal [Vector[1, 0], Vector[2, 0]], patrol
      cruiser, patrol = setup_player_board(:player_2)
      assert_equal [Vector[0, 0], Vector[0, 1], Vector[0, 2]], cruiser
      assert_equal [Vector[1, 0], Vector[2, 0]], patrol
    end

    def test_start
      refute @game.ready?
      err = assert_raises(Battleship::Game::StateError) { @game.start }
      assert_equal 'Cannot start the game while boards are not ready', err.message
      setup_player_board(:player_1)
      setup_player_board(:player_2)
      assert @game.ready?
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
      @game.current_player = :player_2
      assert_equal board_fixture(:layout), @game.show(:player_2)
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
      assert_equal :player_1, @game.current_player
      assert_equal :player_2, @game.next_player
      @game.current_player = :player_2
      assert_equal :player_1, @game.next_player
    end

    def test_ready?
      refute @game.ready?
      setup_player_board(:player_1)
      refute @game.ready?
      setup_player_board(:player_2)
      assert @game.ready?
    end
  end

  class SetupPhaseTest < GameTest
    def test_game_state_is_setup
      assert @game.setup?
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
      refute @game.ready?
      err = assert_raises(Battleship::Game::StateError) { @game.start }
      assert_match(/Cannot start/, err.message)
    end

    def test_current_player_is_player_1_after_player_2_places_ships
      setup_player_board(:player_1)
      setup_player_board(:player_2)
      assert_equal :player_1, @game.current_player
    end

    def test_game_state_is_ready_after_both_players_place_ships
      setup_player_board(:player_1)
      setup_player_board(:player_2)
      assert @game.ready?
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
      assert @game.start
    end

    def test_game_state_is_start
      assert @game.start?
    end

    def test_current_player_is_player_1_after_start
      assert_equal :player_1, @game.current_player
    end

    def test_player_layouts
      assert_equal board_fixture(:layout), @game.show(:player_1)
      @game.current_player = :player_2
      assert_equal board_fixture(:layout), @game.show(:player_2)
    end

    def test_firing_hits_a_ship
      coord = [0, 0]
      ship = @game.fire(coord)
      assert ship.hit?
      assert ship.hit?(coord)
    end

    def test_current_player_changes_after_fire
      next_player = @game.next_player
      @game.fire([0, 0])
      assert_equal next_player, @game.current_player
    end
  end

  class OverPhaseTest < GameTest
    def setup
      super
      setup_player_board(:player_1)
      setup_player_board(:player_2)
      assert @game.start
      firing_sequence.each do |coord|
        @game.fire(coord) if @game.current_player == :player_1 # player 1 fires
        @game.fire(coord) if @game.current_player == :player_2 # player 2 fires
      end
    end

    def test_game_state_is_over
      assert @game.over?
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
