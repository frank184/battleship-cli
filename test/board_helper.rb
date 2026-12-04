# frozen_string_literal: true

module BoardHelper
  # Setup phase: place ships for both players
  BOARD = {
    empty: [
      [' ', ' 1 ', ' 2 ', ' 3 ', ' 4 ', ' 5 '].freeze,
      ['A', '[ ]', '[ ]', '[ ]', '[ ]', '[ ]'].freeze,
      ['B', '[ ]', '[ ]', '[ ]', '[ ]', '[ ]'].freeze,
      ['C', '[ ]', '[ ]', '[ ]', '[ ]', '[ ]'].freeze,
      ['D', '[ ]', '[ ]', '[ ]', '[ ]', '[ ]'].freeze,
      ['E', '[ ]', '[ ]', '[ ]', '[ ]', '[ ]'].freeze
    ],
    layout: [
      [' ', ' 1 ', ' 2 ', ' 3 ', ' 4 ', ' 5 '].freeze,
      ['A', '[C]', '[C]', '[C]', '[ ]', '[ ]'].freeze,
      ['B', '[P]', '[ ]', '[ ]', '[ ]', '[ ]'].freeze,
      ['C', '[P]', '[ ]', '[ ]', '[ ]', '[ ]'].freeze,
      ['D', '[ ]', '[ ]', '[ ]', '[ ]', '[ ]'].freeze,
      ['E', '[ ]', '[ ]', '[ ]', '[ ]', '[ ]'].freeze
    ]
  }.freeze

  def board_fixture(name)
    BOARD.fetch(name).map(&:dup)
  end
end
