# How a campaign map is made

This is the road from an idea to a campaign that starts, as we took it for the Montfort area. It is written for WARHAMMER III, version 9.0.

## What you need

| Tool | What it does | Where |
|---|---|---|
| **The Assembly Kit** | The official modding tools: **Dave** edits the tables, **Terry** shapes the land, **BOB** compiles | Free, in the *Tools* of your Steam library |
| **CAIME** | Paints the hexes: regions, ground, climate, towns, roads, rivers | [Its repository](https://github.com/TW-Campaign-Map-Modding-Team/CampaignMapToolkit) |
| **RPFM** | Opens and builds packs, the files that hold a mod | [Its repository](https://github.com/Frodo45127/rpfm) |

A campaign map has two halves. The **data** half says where armies walk and who owns what. The **visual** half is the land you see. They meet only at the end, so they must
share the same grid from the first day.

## The eight steps

### 1. Declare the map in the tables

Choose the size and a name made of letters, digits and underscores. **The name is case-sensitive**, and it must be the same everywhere.

Then fill these tables: `campaign_maps`, `campaigns`, `regions`, `campaign_map_regions`, `provinces`, `region_to_province_junctions`, `campaign_map_roads` and
`campaign_map_playable_areas`.

- Give every region **its own colour**: the tools use it to recognise the region.
- Leave `mask` empty in `campaigns`. A filled value crashes the generation of the start position.
- Your row must not be the last one of `campaign_map_playable_areas`.

### 2. Paint the hexes, in CAIME

Create the project under the exact name of the map, in `raw_data\EmpireDesignData\campaign_maps` of the kit.

**Every hex needs a region, a ground type and a climate.** Then come towns, roads, rivers and closed ground.

### 3. Generate the region borders

Do it again after any change to the regions, and before the pathfinding. No export does it for you.

### 4. Validate

Read the errors **and** the warnings about towns. CAIME lets you export a map that will crash.

### 5. Export

Pathfinding, borders, lookup, dynamic resources and **Map Data**. Close Terry and Tweak, the main window of the Assembly Kit, first. Map Data also needs four support files in the project folder: `trees.png`,
`tree_database.xml`, `dynamic_resources.png` and `dynamic_resources_database.xml`. A missing one is the most common failure.

### 6. Shape the land, in Terry, then compile with BOB

Relief, ground, trees and objects. **Map Data must exist first**: without `map_data.esf`, BOB sees a map of 0 × 0 and drops every object.

### 7. Generate the start position

The game itself writes `startpos.esf` and the two files the computer players need, `hlp_data.esf` and `spd_data.esf`.

### 8. Pack, and test

Build the pack with RPFM, and start the game. **Change one thing at a time.** After a new table, start the game before you add another.

> Changing a single hex means running the exports again.

<a id="pitfalls-we-already-know"></a>
<h2><img src="../images/title-pitfalls.svg" alt="Pitfalls we already know" width="100%"></h2>

| Trap | What to do |
|---|---|
| **Open map edges** | Close the edges with sea or impassable hexes. Nothing may point off the map. |
| **Town footprint** | A main settlement is a full disc of 19 land hexes. |
| **Port footprint** | 16 land hexes and 3 consecutive port hexes: two at sea, one on the beach. The validator accepts other shapes that crash the game on loading. |
| **Road mesh** | Draw roads as threads with few junctions. A tangled network kept one pathfinding export busy for 22 minutes without a result; redrawn, it took 4 seconds. |
| **Broken regions** | A land region is one single piece with a settlement, or it is fully impassable. |
| **Map size** | An even width, and never more than 2,048 hexes on a side. |
| **Startpos without AI data** | Create the empty folder `data\campaign_maps\<map>` in the game before generating. Without it, the AI files are silently missing and the campaign crashes. |
| **DLC ownership tables** | Leave the rows of these tables out of your pack. If one of them points to your own key, the game closes without a message. |
| **MIXER**, a mod that unlocks many factions | It provides start positions for the official campaigns only, so a new map needs its own. Factions are switched on by the number of their leader, which is almost always different from one campaign to another. |
| **Official campaign folders** | Never write into `wh3_main_combi` or `wh3_main_chaos`. |

The MIXER notes come from reading the mods. They have not been tried on our map yet.
