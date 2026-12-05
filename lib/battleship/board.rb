# frozen_string_literal: true

require 'matrix'

module Battleship
  # Represents the game board for Battleship, managing ship placement, firing, and board state.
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
      ship = fetch_available_ship!(type)
      coords = build_coordinates(ship, coord, dir)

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
      [header_row] + Array.new(@rows) { |row| build_row(row, hide:) }
    end

    private

    def header_row
      [' '] + (1..@columns).to_a.map { |n| " #{n} " }
    end

    def build_row(row, hide:)
      label = ('A'.ord + row).chr
      cells = Array.new(@columns) do |col|
        cell_display(Vector[row, col], hide:)
      end
      [label, *cells]
    end

    def cell_display(coord, hide:)
      ship = ship_at(coord)
      return ship ? CHARS[:hit] : CHARS[:miss] if @shots.include?(coord)
      return CHARS[:show] % ship.name if ship && !hide

      CHARS[:hide]
    end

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

    def fetch_available_ship!(type)
      raise ArgumentError, "Invalid ship type: #{type}" unless Ship::TYPES.key?(type)

      ship = @ships.find { |s| s.type == type && !s.placed? }
      raise ArgumentError, 'Ship already placed' unless ship

      ship
    end

    def build_coordinates(ship, coord, dir)
      raise ArgumentError, "Invalid direction: #{dir}" unless DIRECTIONS.key?(dir)

      coord = Vector[*coord] unless coord.is_a?(Vector)
      # Calculate all Vector coordinates the ship spans
      coords = (0...ship.length).map { |step| coord + (DIRECTIONS[dir] * step) }
      raise ArgumentError, 'Ship placement out of bounds' if out_of_bounds?(coords)
      raise ArgumentError, 'Ship overlaps another' if overlaps?(coords)

      coords
    end
  end
end
