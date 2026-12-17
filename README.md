# Menus 2D

![Menus 2D](https://raw.githubusercontent.com/blazium-games/template_2d_menus/master/docs/media/header.png)

![Menus 2D screenshot](https://raw.githubusercontent.com/blazium-games/template_2d_menus/master/docs/media/screenshot.png)

[Watch the preview (MP4)](https://github.com/blazium-games/template_2d_menus/blob/master/docs/media/preview.mp4)

Main, pause, settings, credits, save, and load as separate Control scenes you can copy. Three slots reject a bad index, a bad version, and an overwrite without confirm.

Follow-on scene: `scenes/play_stage.tscn`.

## Open

Download the editor from [blazium.app/download](https://blazium.app/download), or install it with:

```text
blazium-cli install latest-release
```

Open this folder and press Play. The main scene is `scenes/menus/front_sheet.tscn`.

## What you get

- Seven menu sheets, each one scene plus one script: main, pause, settings, credits, save, load, and a yes/no confirm.
- A small play scene with a seconds counter, so pause, save, and load have something to hold.
- Three save slots in `user://menu_slots/slot_1.json` to `slot_3.json`, and settings in `user://menu_prefs.cfg`. On Windows that is `%APPDATA%\Blazium\app_userdata\Menus 2D\`.
- One Theme for every sheet, `ui/menu_theme.tres`: the m5x7 pixel font, Ninja Adventure titles, and pixel buttons and panels recoloured to the Blazium purples.
- A moving backdrop behind each menu (grass, trees, ninjas walking past). Over the play scene the menus turn into a see-through veil so the paused game stays visible.
- Feedback for every row: a bobbing cursor and a lit row for the selection, a soft click on move, confirm and back sounds, a red shake and an error sound when a rule says no, and a green line when a slot is kept. A quiet music loop plays under the menus.
- Rules that say no out loud: Continue with nothing saved shows "No slot to continue.", a slot from an old version is grey on the load menu and a click on it shows "That slot cannot load.", saving over a full slot asks "Overwrite slot N?" first, Quit asks "Quit this starter?", and loudness stops at 0 and 1.

## How to play

| Action | Keyboard | Mouse | Gamepad |
| --- | --- | --- | --- |
| Move the selection | W / S | hover a row | d-pad up / down |
| Confirm | F | left click a row | X (west face button) |
| Back, pause, resume | Esc | | Start |

Pick Play, wait a few seconds, press Esc, and choose Save. Save the same slot twice to see the overwrite check.

## Where to start editing

- `scenes/menus/front_sheet.tscn` and `scripts/front_sheet.gd`: the main menu and where each row goes.
- `scripts/slot_rules.gd`: slot paths, the save body, and the index, version, and overwrite rules.
- `scripts/prefs_rules.gd`: loudness and fullscreen, and where they are stored.
- `scripts/play_stage.gd`: swap this for your game. Keep `open_overlay`, `close_overlay`, and `played_seconds` so pause and save still work.
- `ui/menu_theme.tres`: colours, fonts, and button looks for every sheet. Change it once and every menu follows.
- `scripts/sheet_flair.gd`: the selected-row look, cursor, tweens, and sounds. `scripts/backdrop.gd`: the moving background.
- `tools/capture/capture.tscn`: runs the menus by itself for the preview video and prints a CHECK line per rule. It puts back any slots and settings you already had.

## Controls

Stride north and stride south move the selection. Primary confirms. Halt goes back. On the main menu, halt asks you to quit. On the play scene, halt opens the pause menu.

## Tests

From this folder, with `blazium` on your PATH:

```text
blazium --headless --path . -s res://run_tests.gd
python tools/check_names.py
```

Exit code 0 on both is the pass. Crash reporting is in [docs/crash-reporting.md](docs/crash-reporting.md). How to extend this starter is in [docs/engineer.md](docs/engineer.md).

Game MCP tools: `read_menus, reset_menus, set_halt, exercise_menus`. `exercise_*` calls one public rule method. Pass `action` and an `args` array. It is not eval. Headless Autowork does not start MCP unless you also pass `--enable-mcp`.

## Copy one menu

Copy one scene and its matching script. Save, load, pause, and confirm also need `scripts/slot_rules.gd`. Settings also needs `scripts/prefs_rules.gd`.

For the same look, also copy `ui/menu_theme.tres`, `scenes/menus/backdrop.tscn`, `scripts/backdrop.gd`, `scripts/sheet_flair.gd`, and the `assets/` files they load. For a plain menu, delete the `Backdrop` and `Flair` nodes and clear the sheet's theme. The menu still works.


## Blazium Engine

[Blazium Engine](https://blazium.app) is the free MIT game engine. The editor belongs to it. `blazium-cli` installs editors, manages projects, remote-controls a running editor, and deploys to Steam and itch.io. Two lines ship: `blazium-dev` is the Godot 4.3+ line, and `blazium_4.8` is the Godot 4.8+ line. Hub, the crash reporter, skills, and subagents track `blazium_4.8`.

## Publish on Blazium Games

Games made from this starter can be published on [Blazium Games](https://blazium.games). Read the docs at [docs.blazium.games](https://docs.blazium.games), and upload builds with `chauffeur`, from the `@blazium-games/cli` package. The Blazium engine and the Blazium Games store are independent: a game on the store does not have to use the engine, and the engine does not require the store.

## Blazium Games

[Blazium Games](https://blazium.games) is a separate store, operated by Divine Games, Inc. It is the platform for playing and publishing games, applications, mods, and assets. A game on that store does not have to be made with the Blazium engine, and the engine does not require that store. `chauffeur` is the only upload tool for Blazium Games. Docs are at [docs.blazium.games](https://docs.blazium.games).

## Community

- Official website: [https://blazium.app/](https://blazium.app/)
- IndieDB blog: [https://www.indiedb.com/engines/blazium-engine](https://www.indiedb.com/engines/blazium-engine)
- Official community: [Discord](https://blazium.app/chat)
- Docs: [docs.blazium.app](https://docs.blazium.app)

## Platform

- Docs: [docs.blazium.app](https://docs.blazium.app) and [docs.blazium.games](https://docs.blazium.games)
- Skills: `npm install @blazium-engine/skills`
- Editor MCP: http://127.0.0.1:6506/mcp for scenes, scripts, and Autowork tools
- Game MCP: http://127.0.0.1:6507/mcp for this starter only
- CLI: [blazium-cli](https://github.com/blazium-games/blazium-cli) installs the editor. It is not the Games uploader.
- Hub: [BlaziumHub](https://github.com/blazium-games/blazium-hub) opens projects in the editor
- Launcher: [BlaziumLauncher](https://github.com/blazium-games/games_launcher) plays store games. It does not open this starter.
- Support: [blazium-games/support](https://github.com/blazium-games/support/issues). Status: [status.blazium.games](https://status.blazium.games)

Run one starter at a time. Every starter uses ports 6506 and 6507.

## Support

- Bugs in this starter: open an issue on this repository.
- Engine bugs: [blazium-games/blazium](https://github.com/blazium-games/blazium/issues).
- Store, account, or payment issues: [blazium-games/support](https://github.com/blazium-games/support/issues) or [blazium.games/support](https://blazium.games/support). Email [support@blazium.games](mailto:support@blazium.games) for account and payment problems. Do not post passwords, login codes, API keys, or payment details.
- Security reports: use the private advisory on [blazium-games/support](https://github.com/blazium-games/support/security/advisories/new). Do not open a public issue.
- Status: [status.blazium.games](https://status.blazium.games).

## Credits

Art, title font, and music: Ninja Adventure by pixel-boy. Menu font: m5x7 by managore. Menu sounds: Interface SFX Pack 1 by obsydianx. All CC0. Every file is listed in [assets/CREDITS.md](assets/CREDITS.md).

## License

Licensed under the MIT License. See [LICENSE](LICENSE).
