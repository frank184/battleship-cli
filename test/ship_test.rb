# frozen_string_literal: true

require_relative 'test_helper'

class ShipTest < Minitest::Test
  def setup
    @type = Battleship::Ship::TYPES[:patrol]
    @ship = Battleship::Ship.new(:patrol)
  end

  class InterfaceTest < ShipTest
    def test_initialization
      assert_instance_of Battleship::Ship, @ship
      assert_equal @type[:name], @ship.name
      assert_equal @type[:length], @ship.length
      assert_instance_of Set, @ship.hits
      assert_empty @ship.hits
      assert_instance_of Array, @ship.coordinates
      assert_empty @ship.coordinates
    end

    def test_assign_with_array
      coordinates = [[0, 0], [0, 1]]
      @ship.assign(coordinates)
      coord_vec = coordinates.map { |c| Vector[*c] }

      assert_equal coord_vec, @ship.coordinates
    end

    def test_assign_with_vector
      coordinates = [Vector[0, 0], Vector[0, 1]]
      @ship.assign(coordinates.dup)

      assert_equal coordinates, @ship.coordinates
    end

    def test_assign_invalid
      err = assert_raises(ArgumentError) { @ship.assign([[0, 0]]) }
      assert_equal 'Incorrect number of coordinates', err.message
    end

    def test_hit_with_array
      @ship.assign([[0, 0], [0, 1]])

      refute_predicate @ship, :hit?
      @ship.hit([0, 0])

      assert_predicate @ship, :hit?
      assert @ship.hit?([0, 0])
      assert_includes @ship.hits, Vector[0, 0]
    end

    def test_hit_with_vector
      @ship.assign([Vector[0, 0], Vector[0, 1]])

      refute_predicate @ship, :hit?
      @ship.hit(Vector[0, 0])

      assert_predicate @ship, :hit?
      assert @ship.hit?(Vector[0, 0])
      assert_includes @ship.hits, Vector[0, 0]
    end

    def test_hit_invalid
      @ship.assign([[0, 0], [0, 1]])
      err = assert_raises(ArgumentError) { @ship.hit([1, 1]) }
      assert_equal 'Invalid ship coordinate', err.message
    end

    def test_hit?
      @ship.assign([[0, 0], [0, 1]])

      refute @ship.hit?([0, 0])
      @ship.hit([0, 0])

      assert_predicate @ship, :hit?
      assert @ship.hit?([0, 0])
    end

    def test_sunk?
      refute_predicate @ship, :sunk?
      @ship.assign([[0, 0], [0, 1]])
      @ship.hit([0, 0])
      @ship.hit([0, 1])

      assert_predicate @ship, :sunk?
    end

    def test_placed?
      refute_predicate @ship, :placed?
      @ship.assign([[0, 0], [0, 1]])

      assert_predicate @ship, :placed?
    end
  end
end
