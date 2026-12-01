module Battleship
  class CLI
    HEADER = "Battleship practice shell".freeze
    HELP = "Commands: HELP, QUIT (game commands are not implemented yet).".freeze
    UNKNOWN  = "Unknown command. Type HELP.".freeze
    BYE = "Goodbye.".freeze

    def initialize(input: $stdin, output: $stdout, interactive: false)
      @input = input
      @output = output
      @interactive = interactive
    end

    def run
      @output.puts HEADER
      loop do
        if @interactive
          @output.print "> "
          @output.flush
        end
        command = @input.gets
        break if command.nil?
        break if execute(command) == :quit
      end
      @output.puts BYE
    end

    def execute(command)
      case command.strip.upcase
      when "HELP", "?"
        @output.puts HELP
      when "QUIT", "Q"
        return :quit
      else
        @output.puts UNKNOWN
      end
    end
  end
end
