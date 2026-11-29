# CA261 Assignment - Checkers in MIPS Assembly

English checkers (8x8) for two players, written in MIPS Assembly for the
MARS simulator.

## Status

Both versions are playable.

- `asm/version1/` - the bare minimum product of the assignment.
- `asm/version2/` - version 1 plus the extra features listed below.

## How to run

1. Open `asm/version2/main.asm` (or `asm/version1/main.asm`) in MARS.
2. Assemble (F3) and run (F5).
3. Type the answers in the Run I/O panel.

`main.asm` includes `macros.asm` and `functions.asm`, so the three files
must stay in the same folder.

From a terminal:

```
java -jar Mars4_5.jar nc asm/version2/main.asm
```

## Game summary

- Two players, Black and Red, take turns on the same terminal. Black moves first.
- The board is printed every turn. Players enter moves as square numbers
  (1-32, standard checkers notation): first the starting square, then the
  landing square.
- On the board, `b` and `r` are pawns, `B` and `R` are kings, `0` is an
  empty dark square and `-` is a light square.
- Pawns move and capture diagonally forward. Kings move and capture in
  both directions.
- A pawn that reaches the far row becomes a king. If this happens in the
  middle of a chain, it goes on capturing as a king.
- Chain captures are mandatory once a capture has been made.
- A player wins when the opponent has no pieces left.

## Extra features in version 2

- Square numbers are printed next to the board, and the piece counts under it.
- Capturing is mandatory: if the side to move can capture, a plain move is
  refused, and the program lists the pieces that can capture.
- After a piece is chosen, the program lists the squares it can move to.
  The same list is shown at every step of a chain.
- Each kind of input mistake has its own message (square out of range,
  not your piece, piece cannot capture, piece has no move, piece cannot
  move there).
- A side that still has pieces but no valid move loses.
- Entering 0 at the starting square opens a menu to offer a draw or resign.

The start of a game in version 2 (the player typed 21, then 17):

```
- r - r - r - r      -  1  -  2  -  3  -  4
r - r - r - r -      5  -  6  -  7  -  8  -
- r - r - r - r      -  9  - 10  - 11  - 12
0 - 0 - 0 - 0 -     13  - 14  - 15  - 16  -
- 0 - 0 - 0 - 0      - 17  - 18  - 19  - 20
b - b - b - b -     21  - 22  - 23  - 24  -
- b - b - b - b      - 25  - 26  - 27  - 28
b - b - b - b -     29  - 30  - 31  - 32  -
Black: 12  Red: 12
Enter 0 at the starting square for options.
Black's turn.
Enter starting square: 21
Possible moves: 17
Enter landing square: 17
```

## Known limitation

Every answer must be an integer. Letters, an empty line or a decimal
number make MARS stop the program with `invalid integer input (syscall 5)`.

## Design documents

Written in Vietnamese.

- `RULES_BASIC.md` - rules of the bare minimum product.
- `DATA_DESIGN.md` - memory layout: the board, the direction table, the counters.
- `LOGIC_DESIGN.md` - the functions of version 1 and how a turn runs.
- `FEATURES_QOL.md` - the extra features of version 2 and the functions they add or change.

## Requirements

- [MARS](https://dpetersanderson.github.io/) MIPS simulator (requires Java).
  Developed with MARS 4.5.

## Author

Nguyen To Quoc Viet
