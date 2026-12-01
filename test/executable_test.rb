require_relative "test_helper"
require "open3"
require "rbconfig"
require "tmpdir"

class ExecutableTest < Minitest::Test
  def test_entrypoint_runs_from_another_directory
    root = File.expand_path("..", __dir__)
    executable = File.join(root, "bin", "battleship")
    Dir.mktmpdir do |directory|
      stdout, stderr, status = Open3.capture3(
        { "BUNDLE_GEMFILE" => File.join(root, "Gemfile") },
        RbConfig.ruby, executable,
        stdin_data: "HELP\nQUIT\n", chdir: directory
      )
      assert status.success?, stderr
      assert_equal "", stderr
      assert_includes stdout, Battleship::CLI::HELP
      assert stdout.end_with?("Goodbye.\n")
    end
  end
end
