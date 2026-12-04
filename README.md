# Rugged Terrain to Parts

A Roblox Studio Command Bar prototype that turns a selected patch of smooth Terrain into editable slate slabs. It merges neighboring solid cells, adds occasional angled rock breaks, and can add thin grass caps on flatter tops.

## Try it in Studio

1. Open a copy of your place in **Edit** mode.
2. In **Terrain Editor → Select**, box in a small patch of Terrain and note the selection’s **Position** and **Size**.
3. Open `rugged-terrain-to-parts.luau` and replace the example `CENTER` and `SIZE` with those values in X/Y/Z order.
4. Paste the whole script into Studio’s **Command Bar** and run it. Look for an anchored `RuggedTerrain_Preview` model beside the source.

Original Terrain is never changed. Delete the preview model when you’re done comparing. Rerunning creates a new preview model.

## Controls

- `ADD_GRASS`: enable or disable grass caps.
- `CHIP_CHANCE`: change how often exposed edges get angled wedges.
- `OCCUPANCY`: choose how full a voxel must be to become solid rock. If a correctly positioned patch is too thin to register, try `0.15`.

## Limitations

This is a prototype, not an installed plugin. Conversion approximates the silhouette at a four-stud voxel resolution, uses slate and grass rather than preserving the source materials, and ignores water. Work in small patches; the script has region and part-count limits. Preview models are ordinary Studio models, so remove unwanted previews before saving or publishing your place.

The package contains the standalone script and this README, not any game assets.
