# frozen_string_literal: true

module Battleship
  class Ship
    TYPES = {
      patrol: { name: 'Patrol', length: 2 },
      cruiser: { name: 'Cruiser', length: 3 }
    }.freeze

    attr_reader :name, :length, :coordinates, :hits

    def initialize(type)
      raise ArgumentError, "Invalid ship type: #{type}" unless TYPES.key?(type)

      @type = TYPES[type]
      @name = @type[:name]
      @length = @type[:length]
      @coordinates = [] # Stores the Vector positions this ship occupies
      @hits = Set.new   # Stores the Vector positions where this ship was hit
    end

    def assign(coordinates)
      raise ArgumentError, 'Incorrect number of coordinates' unless coordinates.size == @length

      @coordinates = coordinates[0].is_a?(Array) ? coordinates.map { |c| Vector[*c] } : coordinates
    end

    def hit(coord)
      coord = Vector[*coord] if coord.is_a?(Array)
      raise ArgumentError, 'Invalid hit coordinate' unless @coordinates.include?(coord)

      @hits.add(coord)
    end

    def hit?(coord = nil)
      if coord
        coord = Vector[*coord] if coord.is_a?(Array)
        @hits.include?(coord)
      else
        !@hits.empty?
      end
    end

    def sunk?
      @hits.size == @length
    end

    def placed?
      !@coordinates.empty?
    end
  end
end
