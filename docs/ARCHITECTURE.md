# Small structure, clear responsibilities

Existing:

```text
Gemfile / Gemfile.lock       isolated development dependencies
Rakefile                    one fast correctness-test command
bin/battleship              composition and process startup
lib/battleship.rb           library requires; no execution
lib/battleship/cli.rb       read, parse/dispatch, format, print
 test/                     domain, CLI and executable tests
```

Add `board.rb` first. Add `ship.rb` when tracking individual ship hits/sinking becomes useful. Add `game.rb` to own setup/playing/finished transitions and coordinate boards when multiple players arrive. Do not create empty abstractions in advance.

## Boundaries

- Board: size, placement, occupancy, shot history. Never reads stdin or prints.
- Ship, if extracted: its cells/hits and sunk state. Board still enforces overlap/bounds.
- Game: phases, fleet completeness, victory; later turns and two boards. Not a text parser.
- CLI: maps text to operations and results to messages. Inject input/output and eventually a game object. Keep command parsing inline until it becomes awkward; extract a Parser or Renderer only for a clear reason.
- Executable: creates dependencies, invokes CLI. Process-level exit codes belong here; do not call `exit` inside game objects or the command loop.

Choose a small result contract before implementation. For example, `fire` can return `{ status: :hit, coordinate: [0, 0] }`, with `:miss`, `:sunk`, `:already_targeted` alternatives. For this learning project use ArgumentError for invalid placement/coordinates and rescue it at the CLI boundary. Expected shot outcomes are data. Document if you prefer another convention, then use it consistently.

Validate the whole operation before mutation: rejected placement must leave every cell unchanged. Duplicate shots must not increment hits or consume a later two-player turn. This directly trains the missing rover creation invariant.

## Testing layers

1. Domain tests: direct calls, assert state/results and unchanged state after rejection. No output capture.
2. CLI tests: StringIO input/output, real small game where practical. Check a command transcript, invalid command followed by valid command, EOF and QUIT.
3. Process smoke: launch bin/battleship from another working directory; assert status/output. This catches broken requires and startup wiring that unit tests miss.

`gets` returns a line or nil at EOF; check nil before string methods. `chomp` removes the trailing record separator; `strip` also removes surrounding whitespace. Here command whitespace is intentionally ignored. Use `require_relative` for project files. Separate requiring a library from running a session.

Treat Rake as a repeatable command, not evidence of seniority. The stronger signal is being able to run, test, explain and change the program reliably.
