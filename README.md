# Battleship CLI — untimed learning project

This starter contains only a tested input/output shell, dependency setup and executable. It does not implement Battleship. You own the game design and implementation. No timers or interview scorecards for this phase.

## Start in WSL

```sh
cd ~/dev/interviews/battleship-cli
bundle install --local
bundle exec rake
bundle exec ruby bin/battleship
```

Type HELP, then QUIT. Also try redirected input:

```sh
printf 'HELP\nQUIT\n' | bundle exec ruby bin/battleship
bundle exec ruby -Itest test/cli_test.rb
bundle exec ruby -Itest test/cli_test.rb -n /eof/
```

`bundle exec rake` runs correctness tests only. Benchmarks, if added later, get an explicit separate task. The lockfile records the locally resolved gems; Bundler avoids loading unrelated installed Rails test plugins.

Read [the game brief](docs/GAME-BRIEF.md), then [the architecture guide](docs/ARCHITECTURE.md). First implement a Board's placement rules and tests, without CLI output. Keep the shell runnable after each slice. The shell is a reference to understand and adapt, not boilerplate to memorize blindly.

Review and broader learning roadmap: `../shopify-pairing-prep/docs/cli-practice/`.
