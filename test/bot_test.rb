# frozen_string_literal: true

require_relative 'test_helper'

class BotTest < Minitest::Test
  def setup
    @game = Battleship::Game.new(mode: :single_player)
    @game.place(:cruiser, [0, 0], :horizontal) # player_1 places cruiser
    @game.place(:patrol, [1, 0], :vertical) # player_1 places patrol
    @bot = @game.bot # player_2's bot instance
  end

  def setup_bot_start
    @bot.setup_board # player_2 board setup
    @game.start # start the game
    @game.fire([0, 0]) # player_1 fires
  end

  class InterfaceTest < BotTest
    def test_setup_board
      @bot.setup_board

      assert_predicate @bot.board, :ready?
      assert_equal :player_1, @game.current_player
    end

    def test_setup_board_raises_when_fleet_cannot_fit
      game = Battleship::Game.new(
        mode: :single_player,
        fleet: { cruiser: 9 } # Impossible to fit
      )
      game.current_player = :player_2

      error = assert_raises(Battleship::Bot::PlacementError) do
        game.bot.setup_board
      end

      assert_equal 'No valid placement remains for Cruiser', error.message
      refute_predicate game.bot.board, :ready?
      assert_equal :player_2, game.current_player
    end

    def test_fire
      setup_bot_start
      @bot.fire

      refute_empty @bot.opponent.shots
    end

    def test_fire_with_coord
      setup_bot_start
      hit = @bot.fire([0, 0])

      assert_instance_of Battleship::Ship, hit
      refute_empty @bot.opponent.shots
    end

    def test_ensure_turn!
      @game.current_player = :player_1
      err = assert_raises(Battleship::Bot::TurnError) { @bot.setup_board }
      assert_match(/Current player must be player 2/, err.message)

      @bot.board.place(:cruiser, [0, 0], :horizontal)
      @bot.board.place(:patrol, [1, 0], :vertical)

      @game.start
      err = assert_raises(Battleship::Bot::TurnError) { @bot.fire }
      assert_match(/Current player must be player 2/, err.message)
    end
  end

  class BehaviorTest < BotTest
    def test_bot_setup_returns_control_to_human
      game = Battleship::Game.new(mode: :single_player)

      game.place(:cruiser, [0, 0], :horizontal)
      game.place(:patrol, [1, 0], :vertical)

      assert_equal :player_2, game.current_player

      game.bot.setup_board

      assert_predicate game.boards[:player_2], :ready?
      assert_predicate game, :ready?
      assert_equal :player_1, game.current_player
      assert_predicate game, :setup? # Still awaiting START.
    end
  end
end
