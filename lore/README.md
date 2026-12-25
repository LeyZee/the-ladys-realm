# The catalogue of places

[`places.csv`](places.csv) holds 715 places, from Norsca to Khemri. Not all of them will be on the first map. **The places to discover in the game are not in the list.**

| Column | Meaning |
|---|---|
| `name`, `name_fr` | The name in English and in French |
| `dukedom_or_realm` | Where it is, in French spelling |
| `kind` | Ruin, castle, landmark, lair and so on |
| `role_on_the_map` | `town`: a town of the map. `play`: something to do there. `terrain`: part of the landscape. `story`, `event`: met during the campaign. `start`: an army or a band there from the first turn. `in a town`: shown inside a town. `merged`: the same place as another line. `later`, `reserve`: not in the first version |
| `certainty` | How sure we are that the place exists in the lore. See below |
| `evidence` | What kind of source names it. `ours` means that we invented it |
| `evidence_for_the_position` | Where its position comes from. **For many places, the position is our choice** |
| `source` | The book, the map or the wiki. *Reference manquante* means that the reference is missing |
| `what_the_lore_says_fr` | A short note, in French |
| `note` | Our own remark: why it is there, what is invented |
| `column`, `row` | Its hex. See [coordinates](../docs/coordinates.md). Empty for places without a position yet, and for a few that you must find |
| `atlas_x`, `atlas_y` | Its position in our atlas |
| `zone` | Which part of the world |

## How sure are we?

| `certainty` | Meaning |
|---|---|
| `official` | Read in a book, on a map or in a game |
| `reported` | An official book, quoted by a wiki. We have not read the page ourselves |
| `to check` | Weak: deduced, or taken from a fan map |
| `fans` | Made by fans, not official |
| `high`, `medium`, `low` | Older entries, graded another way |
| *empty* | Not graded yet |

**Do you own one of these books?** Checking a `reported` place on the page is one of the most useful things you can do here.
