module Battleship
  # Transport shell only. Game rules are the next exercise.
  class CLI
    HELP = "Commands: HELP, QUIT (game commands are not implemented yet).".freeze

    def initialize(input: $stdin, output: $stdout, interactive: false)
      @input = input
      @output = output
      @interactive = interactive
    end

    def run
      @output.puts "Battleship practice shell"
      loop do
        if @interactive
          @output.print "> "
          @output.flush
        end
        line = @input.gets
        break if line.nil?

        case line.strip.upcase
        when "HELP", "?"
          @output.puts HELP
        when "QUIT", "Q"
          break
        when ""
          next
        else
          @output.puts "Unknown command. Type HELP."
        end
      end
      @output.puts "Goodbye."
    end
  end
end
