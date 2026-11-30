# AGENTS.md

This file is the first context to read when starting a new Codex conversation in this project.

## Project Summary

- This is a Godot 4.6 2D single-player tomb exploration / looting prototype.
- The real implementation is the Godot project. Root `index.html`, `styles.css`, and `app.js` are old web prototypes and are not the main implementation.
- Main scene entry: `project.godot` -> `res://scenes/start_menu.tscn`.
- Key scenes: `scenes/start_menu.tscn`, `scenes/main_hub.tscn`, `scenes/run_prep.tscn`, `scenes/raid_map.tscn`.
- Key scripts: `scripts/main_hub.gd`, `scripts/raid_map.gd`, `scripts/warehouse_grid.gd`, `scripts/ui_art.gd`.

## Read These First

- `docs/steam_release_roadmap.md`: Steam PC release target, milestones, and required quality gate.
- `docs/art_progress_handoff.md`: current art and animation handoff.
- `docs/main_hub_parse_error_prevention.md`: required reading before touching `scripts/main_hub.gd`.

## Current Art Status

- Huanghe underground tomb map is implemented through `assets/maps/huanghe_tomb_base_v2_1280.png`.
- Huanghe underground tomb is also the first mixed exploration template: room/corridor walkable bounds, blockers, code occluders, patrol enemies, and chase enemies are data-driven through `data/map_layouts.json`, `data/map_events.json`, `scripts/player.gd`, `scripts/raid_map.gd`, and `scripts/raid_enemy.gd`.
- The first modular art slice for the lower-left muddy corridor is implemented under `assets/maps/huanghe_modular/` and wired through `data/map_layouts.json` `art_layers`.
- Modular art layers are visual-only `Sprite2D` nodes created by `scripts/raid_map.gd`; movement blockers and locked doors must remain data-driven through map layout rects/polygons.
- The current lower-left presentation slice uses v22 roomkit-based `art_layers` generated from `assets/maps/huanghe_roomkit/` source plates and module crops. v22 keeps the v21 dark substrate/sealed-edge slice boundary and strengthens structural corridor depth with thicker, darker side walls and clearer long-edge wall trims. v15 front-pier `depth_sprites` are disabled because the in-game result read as translucent UI-like boxes. Earlier v12 room-wide `depth_sprites` were disabled because they produced broad translucent bands over gameplay, v13 wall caps were too bright and strip-like, and v14 lips were only an interim subtle edge pass. Future depth sprites must stay small, dark/subtle, opaque/purpose-built occluders, not room-width overlays, decorative bars, or translucent blocky pillars.
- The current playable raid slice is intentionally constrained to the lower-left room chain and the short core-entry threshold through `camera_bounds`, explicit `walkable_rects`, and `active_room_ids` in `data/map_layouts.json`. Do not let fallback full-map `paths`/`rooms` become playable again until the corresponding art exists, or the camera will expose unfinished black voids at the slice edges.
- Raid player, enemies, event containers, and password doors use Y-derived z ordering / local contact shadows for 2.5D readability. Map enemies also use short flash/fade disappearance on defeat; do not revert enemy defeat to an instant `queue_free()` unless a replacement animation exists. Keep this in sync when adding new raid entities that need to stand in front of or behind map depth pieces.
- Raid event icons are implemented: `event_loot_v2.png`, `event_enemy_v2.png`, `event_extract_v2.png`.
- Run prep background is implemented: `assets/backgrounds/run_prep_hero.png`.
- Item category icon atlas exists: `assets/items/item_category_icons_atlas.png`.
- A batch of rare collectible item icons exists under `assets/items/`.
- Player raid sprite exists: `assets/characters/raid_player_scout.png`.
- Raid player and enemy visuals have been reduced for map readability. Keep collision sizing in sync with `scenes/raid_map.tscn`, `scripts/player.gd`, `scripts/raid_map.gd`, and `scripts/raid_enemy.gd`.
- Container, enemy, and collection showcase icons have partial coverage.
- Scene atmosphere scripts are implemented: `scripts/raid_atmosphere.gd` and `scripts/scene_atmosphere.gd`.

## Art Quality Gate

- The visual target is a Steam-shippable indie PC game, not a disposable prototype. Art that is wired into playable scenes must be treated as production-facing unless the user explicitly approves it as temporary blockout.
- Do not ship or wire crude procedural decorations into `data/map_layouts.json` `art_layers`. Avoid simple generated ellipses, lines, triangles, fake footprints, fake puddles, fake scratches, fake shards, or UI-like marks as tomb detail.
- Procedural scripts may be used for previews, masks, compositing, cropping, tile repetition, or technical layout helpers. They must not invent final-looking environmental detail unless the result is visually reviewed and reaches the same quality bar as the character, equipment, container, and item art.
- AI-generated or reference-based material is acceptable only as a source plate. Final map art must be scale-correct, cohesive, and integrated with lighting, contact shadows, room purpose, and tomb theme. Stone size, brick scale, corridor texture frequency, and prop scale must make the player feel human-sized.
- Corridors should use repeatable, non-stretched material tiles. Rooms may use different floor/wall material tiles by zone or room type. Do not stretch a single large texture across long corridors.
- Password doors, containers, enemies, extraction markers, and other interactives must remain separate readable objects. Do not paint them permanently into the base floor art.
- Before adding or changing a playable `art_layers` entry, inspect the generated preview and an in-game Godot view. If it looks fake, noisy, flat, UI-like, blurry, or mismatched with the character/equipment style, do not wire it.
- Rejected art attempt: `assets/maps/huanghe_modular/huanghe_muddy_corridor_decals_v1.png` and `assets/maps/huanghe_modular/huanghe_muddy_corridor_preview_v10_details_v1.png` were rejected as low-quality procedural effects. Do not use or rewire them. `tools/generate_lower_left_decals_v1.ps1` is a rejected approach, not a template for future production art.
- The v10 lower-left floor also contained generated oval mud/water spots, teal streaks, extraction/core markers, and floating scratch lines that looked like strange halos in-game. v11 removed them. Do not restore that spot/streak/marker generation logic in later map-art scripts.

## Shop Item Images

- Shop item cards now use `scripts/shop_item_card.gd`.
- `scripts/main_hub.gd` only wires shop cards through `SHOP_ITEM_CARD_SCRIPT`.
- Shop cards currently display category icons from `assets/items/item_category_icons_atlas.png`.
- Warehouse grid and item drag preview still use `scripts/item_icon_registry.gd` for specific rare item icons first, then category fallback.
- Do not move complex shop card UI back into `main_hub.gd`. Keep it in `shop_item_card.gd` or another isolated script.

## MainHub Safety Rule

`scripts/main_hub.gd` has had repeated parse-error bugs because parts of the file contain mojibake Chinese strings. When it fails to compile, the main hub falls back to default `.tscn` content, often showing the placeholder stickman and text like "current character: base stickman model".

Before editing `scripts/main_hub.gd`:

- Read `docs/main_hub_parse_error_prevention.md`.
- Avoid broad text replacement.
- Avoid editing existing mojibake Chinese strings unless absolutely required.
- Prefer adding isolated scripts and minimal wiring in `main_hub.gd`.
- After changes, run a Godot headless check.

Recommended command on this machine:

```powershell
& 'D:\Desktop\Godot_v4.6.2-stable_win64.exe' --headless --path 'D:\Desktop\loot-extract-mini' 'res://scenes/main_hub.tscn' --quit
```

Warnings about image loading/import may appear. Treat `Parse Error`, `Compilation failed`, or `Failed to load script` as blockers.

## Current Next Steps

- For `raid_map.tscn`, keep permanent HUD minimal. Do not add large always-visible panels over the map; show only small map/mode text at upper-left, small remaining time at top-center, and a small return button at upper-right.
- Put raid stats and carry info in the Tab inventory/search page: HP, armor, speed, attack, backpack capacity, insurance capacity, and current run value.
- In Godot, visually verify the shop page cards after the category-icon implementation.
- If stable, upgrade `scripts/shop_item_card.gd` to show specific rare item icons first and category icons as fallback.
- Continue art expansion for large coffin artifacts, higher-tier lamps/ritual items, remaining textile variants, additional search container icons, collection showcases, and enemy icons.
- Separately plan a proper encoding/text cleanup task for UI copy and data files.
