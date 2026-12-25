# The first turn

| File | What it holds |
|---|---|
| [`towns.csv`](towns.csv) | 152 towns, castles and ruins: province, owner, harbour, hex |
| [`provinces.csv`](provinces.csv) | 56 provinces: capital, towns, and a resource and a bonus we propose |
| [`factions.csv`](factions.csv) | Who holds what, and who is at war. Two factions without a town, Aislinn and Clan Pestilens, are only in `map.json` |
| [`vassal-houses.csv`](vassal-houses.csv) | 83 houses sworn to the dukes, with their seat. *Place chosen by us* means that the lore gives the name, not the place |
| [`map.json`](map.json) | Towns, provinces, factions and wars, and the regions, the sea and the closed ground, hex by hex. Also the armies without a town on the first turn, and the names of those who come later |

**`map.json` is the reference.** The tables are made from it, except the vassal houses.

## Reading the hexes

`rows_regions`, `rows_sea` and `rows_closed` have one line for each row of the map, from north to south. A line is a list of `[value, length]`: `[9, 5]` means
that the next five hexes belong to town number 9.

- In `rows_sea`, anything but 0 is sea or navigable river. Read it first.
- In `rows_regions`, the value is the `id` of the town. 0 is no region.
- In `rows_closed`, 1 is land kept out of play.
