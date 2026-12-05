# frozen_string_literal: true

require_relative 'test_helper'
require_relative 'board_helper'

class BoardTest < Minitest::Test
  include BoardHelper

  def setup
    @board = Battleship::Board.new({ patrol: 1, cruiser: 1 })
  end

  class InterfaceTest < BoardTest
    def test_initialization
      assert_instance_of Battleship::Board, @board
      assert_equal 5, @board.rows
      assert_equal 5, @board.columns
    end

    def test_place
      assert_equal 2, @board.ships.size
      refute_predicate @board.ships[0], :placed?
      refute_predicate @board.ships[1], :placed?

      err = assert_raises(ArgumentError) { @board.place(:wrong, [0, 0], :diagonal) }
      assert_equal 'Invalid ship type: wrong', err.message
      err = assert_raises(ArgumentError) { @board.place(:cruiser, [0, 0], :diagonal) }
      assert_equal 'Invalid direction: diagonal', err.message
      err = assert_raises(ArgumentError) { @board.place(:patrol, [-1, 0], :horizontal) }
      assert_equal 'Ship placement out of bounds', err.message

      assert_equal [Vector[0, 0], Vector[0, 1], Vector[0, 2]],
                   @board.place(:cruiser, [0, 0], :horizontal)
      err = assert_raises(ArgumentError) { @board.place(:patrol, [0, 0], :horizontal) }
      assert_equal 'Ship overlaps another', err.message
      assert_equal [Vector[1, 0], Vector[2, 0]],
                   @board.place(:patrol, [1, 0], :vertical)

      err = assert_raises(ArgumentError) { @board.place(:cruiser, [0, 0], :horizontal) }
      assert_equal 'Ship already placed', err.message

      assert_predicate @board.ships[0], :placed?
      assert_predicate @board.ships[1], :placed?
    end

    def test_fire
      err = assert_raises(ArgumentError) { @board.fire([0]) }
      assert_equal 'Invalid coordinate', err.message

      err = assert_raises(ArgumentError) { @board.fire([0, 0, 0]) }
      assert_equal 'Invalid coordinate', err.message

      err = assert_raises(ArgumentError) { @board.fire([@board.rows, @board.columns]) }
      assert_equal 'Coordinate out of bounds', err.message

      assert_nil @board.fire([0, 0])
      err = assert_raises(ArgumentError) { @board.fire([0, 0]) }
      assert_equal 'Already fired at this coordinate', err.message

      @board.shots.clear
      @board.place(:cruiser, [0, 0], :horizontal)
      ship = @board.fire([0, 0])

      assert_instance_of Battleship::Ship, ship
      assert ship.hit?([0, 0])
    end

    def test_show
      board_output = @board.show

      assert_instance_of Array, board_output
      assert_instance_of Array, board_output.first
      assert_equal @board.rows + 1, board_output.size
      assert_equal @board.columns + 1, board_output.first.size
      assert_equal BOARD[:empty], board_output
    end

    def test_ready?
      refute_predicate @board, :ready?
      @board.place(:cruiser, [0, 0], :horizontal)

      refute_predicate @board, :ready?
      @board.place(:patrol, [1, 0], :vertical)

      assert_predicate @board, :ready?
    end

    def test_defeat?
      refute_predicate @board, :defeat?
      @board.place(:cruiser, [0, 0], :horizontal)
      @board.place(:patrol, [1, 0], :vertical)

      refute_predicate @board, :defeat?
      @board.fire([0, 0])
      @board.fire([0, 1])
      @board.fire([0, 2])
      @board.fire([1, 0])
      @board.fire([2, 0])

      assert_predicate @board, :defeat?
    end

    def test_ship_at
      @board.place(:cruiser, [0, 0], :horizontal)
      ship = @board.ship_at([0, 0])

      assert_instance_of Battleship::Ship, ship
      assert_nil @board.ship_at([4, 4])
    end
  end

  class DisplayQATest < BoardTest
    def test_display_empty_board
      board_output = @board.show

      assert_equal board_fixture(:empty), board_output
      #    1   2   3   4   5
      # A [ ] [ ] [ ] [ ] [ ]
      # B [ ] [ ] [ ] [ ] [ ]
      # C [ ] [ ] [ ] [ ] [ ]
      # D [ ] [ ] [ ] [ ] [ ]
      # E [ ] [ ] [ ] [ ] [ ]
    end

    def test_display_board_with_ships
      assert_equal [Vector[0, 0], Vector[0, 1], Vector[0, 2]],
                   @board.place(:cruiser, [0, 0], :horizontal)
      assert_equal [Vector[1, 0], Vector[2, 0]],
                   @board.place(:patrol, [1, 0], :vertical)
      board_output = @board.show(hide: false)

      assert_equal board_fixture(:layout), board_output
      #    1   2   3   4   5
      # A [C] [C] [C] [ ] [ ]
      # B [P] [ ] [ ] [ ] [ ]
      # C [P] [ ] [ ] [ ] [ ]
      # D [ ] [ ] [ ] [ ] [ ]
      # E [ ] [ ] [ ] [ ] [ ]
    end

    def test_display_board_with_hits_and_misses
      @board.place(:cruiser, [0, 0], :horizontal)
      @board.fire([0, 0])
      @board.fire([1, 1])
      board_output = @board.show
      expected_output = board_fixture(:empty)
      expected_output[1][1] = Battleship::Board::CHARS[:hit]
      expected_output[2][2] = Battleship::Board::CHARS[:miss]

      assert_equal expected_output, board_output
      #    1   2   3   4   5
      # A [X] [ ] [ ] [ ] [ ]
      # B [ ] [O] [ ] [ ] [ ]
      # C [ ] [ ] [ ] [ ] [ ]
      # D [ ] [ ] [ ] [ ] [ ]
      # E [ ] [ ] [ ] [ ] [ ]
    end

    def test_display_board_with_ships_hits_and_misses
      @board.place(:cruiser, [0, 0], :horizontal)
      @board.place(:patrol, [1, 0], :vertical)
      @board.fire([0, 0])
      @board.fire([0, 1])
      @board.fire([1, 1])
      board_output = @board.show(hide: false)
      expected_output = board_fixture(:layout)
      expected_output[1][1] = Battleship::Board::CHARS[:hit]
      expected_output[1][2] = Battleship::Board::CHARS[:hit]
      expected_output[2][2] = Battleship::Board::CHARS[:miss]

      assert_equal expected_output, board_output
      #    1   2   3   4   5
      # A [X] [X] [C] [ ] [ ]
      # B [P] [O] [ ] [ ] [ ]
      # C [P] [ ] [ ] [ ] [ ]
      # D [ ] [ ] [ ] [ ] [ ]
      # E [ ] [ ] [ ] [ ] [ ]
    end
  end
end
