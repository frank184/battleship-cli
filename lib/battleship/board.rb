# frozen_string_literal: true

require 'matrix'

module Battleship
  class Board
    CHARS = { hit: '[X]', miss: '[O]', hide: '[ ]', show: '[%.1s]' }.freeze
    DIRECTIONS = { horizontal: Vector[0, 1], vertical: Vector[1, 0] }.freeze

    attr_reader :rows, :columns, :coordinates, :ships, :shots

    def initialize(fleet, rows: 5)
      @rows = rows      # Number of rows on the board
      @columns = rows   # Number of columns on the board (assuming square board)
      @coordinates = {} # Map of { Vector[row, col] => Ship }
      @shots = Set.new  # Set of all Vector coordinates fired upon
      @ships = []       # List of all Ship instances on the board
      fleet.each do |type, count|
        count.times { add_ship(type) }
      end
    end

    # Place a ship on the board at  and direction (e.g., :horizontal)
    def place(type, coord, dir)
      raise ArgumentError, "Invalid ship type: #{type}" unless Ship::TYPES.key?(type)
      raise ArgumentError, "Invalid direction: #{dir}" unless DIRECTIONS.key?(dir)

      ship = @ships.find { |s| s.type == type && !s.placed? }
      raise ArgumentError, 'Ship already placed' unless ship

      # Calculate all Vector coordinates the ship spans
      coord = Vector[*coord] unless coord.is_a?(Vector)
      coords = (0...ship.length).map { |step| coord + (DIRECTIONS[dir] * step) }
      raise ArgumentError, 'Ship placement out of bounds' if out_of_bounds?(coords)
      raise ArgumentError, 'Ship overlaps another' if overlaps?(coords)

      # Store bidirectional links
      coords.each { |v| @coordinates[v] = ship }
      ship.assign(coords)
      coords
    end

    # Fire at a coordinate (e.g., `"B3"`)
    def fire(coord)
      coord = Vector[*coord] unless coord.is_a?(Vector)
      raise ArgumentError, 'Invalid coordinate' unless coord.size == 2
      raise ArgumentError, 'Coordinate out of bounds' if out_of_bounds?([coord])
      raise ArgumentError, 'Already fired at this coordinate' if @shots.include?(coord)

      @shots << coord
      ship = @coordinates[coord]
      ship&.hit(coord)
      ship
    end

    # Find which ship sits at a coordinate (e.g., `"B3"`).
    def ship_at(coord)
      coord = Vector[*coord] unless coord.is_a?(Vector)
      @coordinates[coord]
    end

    def ready?
      @ships.all?(&:placed?)
    end

    def defeat?
      @ships.all?(&:sunk?)
    end

    def show(hide: true)
      #    1   2   3   4   5
      # A [ ] [ ] [ ] [ ] [ ]
      # B [ ] [ ] [ ] [ ] [ ]
      # C [ ] [ ] [ ] [ ] [ ]
      # D [ ] [ ] [ ] [ ] [ ]
      # E [ ] [ ] [ ] [ ] [ ]
      outer = []
      outer << ([' '] + (1..@columns).to_a.map { |n| " #{n} " }) #     1   2   3   4   5
      (0...@rows).each do |row|
        inner = [] # Collect each row separately
        inner << ('A'.ord + row).chr # Add row label (A, B, C, etc.) at the beginning of each row
        (0...@columns).each do |col|
          coord = Vector[row, col]
          ship = ship_at(coord)
          inner << if @shots.include?(coord)
                     (ship ? CHARS[:hit] : CHARS[:miss])
                   else
                     (if hide
                        CHARS[:hide]
                      else
                        (ship ? CHARS[:show] % ship.name : CHARS[:hide])
                      end)
                   end
        end
        outer << inner
      end
      outer
    end

    private

    def out_of_bounds?(coords)
      coords.any? { |v| v[0].negative? || v[0] >= @rows || v[1].negative? || v[1] >= @columns }
    end

    def overlaps?(coords)
      coords.any? { |v| @coordinates.key?(v) }
    end

    def add_ship(type)
      ship = Ship.new(type)
      raise ArgumentError, 'Ship already added' if @ships.include?(ship)

      @ships << ship
      ship
    end
  end
end
