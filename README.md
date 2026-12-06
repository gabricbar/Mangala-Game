# Mangala Game

A console-based implementation of an academic variant of the Mangala board game in Haskell, developed for Principles of Programming Languages at Marmara University during an Erasmus+ exchange.

## Features

- Two local players and a choice of starting player.
- A board with six holes per player, four stones per hole and two stores.
- Move validation for hole selection and non-empty holes.
- Recursive stone distribution, capture logic and extra turns.
- End-of-game detection and winner determination.
- Text-based board display and predefined example board states.

## Technologies and concepts

Haskell, functional programming, recursion, pattern matching, immutable data structures, lists and tuples, and console I/O. The program uses `Data.List` from the standard library.

## Run locally

Install GHC (for example via GHCup), then run from the repository directory:

```bash
runhaskell Main.hs
```

Alternatively, compile and run:

```bash
ghc Main.hs -o mangala
./mangala
```

On Windows, run `mangala.exe` after compilation. Select player `1` or `2`, then enter an integer from `1` to `6` to choose a hole on each turn.

## Example gameplay

The following screenshots come from the original academic work.

| Initial board and moves | End of game |
| --- | --- |
| ![Initial board and an extra turn](Screenshots/SS1.png) | ![Final scores and winner](Screenshots/SS4.png) |

Additional examples: [mid-game state 1](Screenshots/SS2.png) and [mid-game state 2](Screenshots/SS3.png).

## Repository structure

- `Main.hs` — game logic and console interface.
- `Screenshots/` — original execution screenshots.
- `README.md` — project documentation.

## Status and limitations

The original academic code is preserved. Non-numeric input may cause a runtime exception, and some game-rule edge cases may differ from the assignment specification. Example board states are included, but there is no automated test suite. The screenshots document earlier executions; the current source has not been independently compiled or run for this documentation review.

## Academic context and credits

Marmara University — Principles of Programming Languages. This is a collaborative coursework project; this repository does not claim sole authorship.
