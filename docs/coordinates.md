# Coordinates

A place is written **[column, row]**. **Hex [0, 0] is the north-west corner of our first drawing**: columns grow to the east, and rows grow to the south. Lyonesse, for example, is at [640, 288].

| Grid | Size | Used for |
|---|---|---|
| **The first version** | 1,030 × 880 hexes, from column 570 and row 80 | [`campaign/map.json`](../campaign/map.json), and the tables of `campaign/`. The catalogue of places uses the same numbers and goes beyond this frame. |
| **The largest size we plan** | 1,600 × 2,040 hexes, from column 0 and row -80 | Later, with Norsca and the south. This is 3.3 million hexes, against 1.4 million for Immortal Empires |

The numbers are the same in both. So in `map.json`, the first hex of the first row is [570, 80].

- **A negative row** is north of the first drawing, in Norsca. Beyond row -80, the place is outside even the largest map.
- **The game counts rows from the south.** On a map of *H* rows, the game's row is *H* - 1 - row, counted inside that map.
- **Odd columns** stand half a hex further north than even ones in the game.

## From the atlas to the grid

The catalogue of places also gives positions in the units of our atlas, where y grows to the **north**:

```text
column = (atlas_x + 28.8) × 43.05
row    = (61.3 - atlas_y) × 43.05
```

Some places have been moved by hand since. When the two disagree, trust the column and the row.
