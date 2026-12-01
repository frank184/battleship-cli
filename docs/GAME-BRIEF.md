# Battleship — staged but fully visible learning scope

Untimed. These are proposed practice rules, not an interview prompt or a claim about Shopify. Finish one slice and review before proceeding. All stages are visible so the focus is learning, not surprise.

## 1. Board and placement

5x5 board, coordinates A1–E5. Internally choose a consistent zero-based row/column representation. Fleet: patrol length 2, cruiser length 3. Horizontal extends right; vertical extends downward. Ships may touch but must not overlap or leave the board. Each named ship may be placed once. Invalid placement is atomic: no partial cells or registered ship. Start with direct Board tests, not interactive placement.

Checks: corners, valid horizontal/vertical, overlap, duplicate name, out-of-bounds placement, and unchanged state after rejection.

## 2. Shots and victory

Add firing, hit/miss, sunk, and all ships sunk. Repeating a shot reports already targeted and changes no hit counts. Unknown/out-of-bounds coordinates are rejected. Use deterministic placements in tests. Do not add random opponents yet.

## 3. A complete single-player console

Commands: HELP; PLACE patrol A1 H; PLACE cruiser C2 V; START; FIRE A1; SHOW; QUIT. Commands are case-insensitive with surrounding whitespace ignored. START requires the whole fleet; PLACE is disallowed afterward; FIRE requires a started, unfinished game. SHOW hides unhit ships during play. After victory, HELP/SHOW/QUIT remain valid and FIRE reports that the game is finished. EOF exits cleanly; invalid commands print an explanation and continue. No replay/new-game command required yet.

A solo target board is deliberately simpler than classic two-player Battleship. Define a complete transcript test and launch the executable with that transcript.

## 4. Two-player coordination

Add a second board and alternating turns. Agree on setup/privacy UX before implementation; terminal clearing is not a security guarantee. Recommend one accepted shot per turn, with invalid/duplicate shots retaining the turn. A Game coordinates two boards; neither board knows about terminal input or turn prompts. Test turn transitions and prove that one board cannot accidentally mutate the other.

## 5. Saved games and recovery

Add explicit save/load JSON, including version, phase, turn, placements and shots. Validate the full loaded snapshot before replacing a running game. Round-trip tests, missing/malformed file handling, unsupported version and impossible state. Keep file I/O outside Board/Ship. Avoid unsafe object deserialization. This is a separate learning slice, not a prerequisite for the first playable game.

## Completion standard

A fresh terminal can install locked dependencies, run tests and play. Domain rules do not print; malformed input doesn't terminate a session; failures don't partially mutate state; process smoke passes. You can explain the responsibility of each object and change one rule without rewriting the CLI. Only then consider a timed fresh problem, if you want to.
