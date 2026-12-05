# frozen_string_literal: true

require 'bundler/setup'

require 'simplecov'
SimpleCov.start { skip '/test/' }

require 'stringio'
require_relative '../lib/battleship'

require 'minitest/autorun'
require 'minitest/reporters'
Minitest::Reporters.use!(
  Minitest::Reporters::DefaultReporter.new(color: true)
)

def expected_output(*messages)
  "#{messages.map(&:chomp).join("\n")}\n"
end

def setup_player_board(player)
  next_player = @game.next_player

  assert_equal player, @game.current_player
  coord1 = @game.place(:cruiser, [0, 0], :horizontal)
  coord2 = @game.place(:patrol, [1, 0], :vertical)

  assert_predicate @game.boards[player], :ready?
  assert_equal @game.current_player, next_player
  [coord1, coord2]
end
