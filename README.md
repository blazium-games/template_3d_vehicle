# Vehicle

![Vehicle](https://raw.githubusercontent.com/blazium-games/template_3d_vehicle/master/docs/media/header.png)

![Vehicle screenshot](https://raw.githubusercontent.com/blazium-games/template_3d_vehicle/master/docs/media/screenshot.png)

[Watch the preview (MP4)](https://github.com/blazium-games/template_3d_vehicle/blob/master/docs/media/preview.mp4)

Walk a short seeded road and enter one car. A second enter while seated is rejected.

## What you get

- A walker (a KayKit rogue with idle, walk, and jump clips) on a short KayKit city street with seeded yellow lane marks, and one taxi.
- Enter the taxi, drive six meters on its fuel, and the game moves on to `scenes/stretch.tscn`. The crossing on the road marks the end.
- A Hub-styled HUD: on foot or in the car, a fuel gauge, a road meter, and a notice line for every rule (enter, step out, rejected second enter, out of fuel, end of the road).
- Sound for the car door, leaps, fuel spent, rejects, and arrival, plus a quiet music loop. Exhaust puffs, a "-1 fuel" pop per meter, spring squash on the car, a follow camera, and a light shake on rejects.
- The rules live in one small script with Autowork tests, so you can change them without a window.

## How to play

- WASD or the d-pad walks. Space or the south gamepad button leaps.
- F, left click, or the west gamepad button enters the car. Press it again to step out.
- While seated, hold W (or d-pad up) to drive. Each meter costs one fuel. After six meters the stretch scene loads.
- Escape or Start pauses.

## Where to start editing

- `scripts/rules.gd`: entering, fuel, travel, and the reject.
- `scripts/presenter.gd`: input, walking, leaping, the drive, sounds, and feedback. `board()` is the enter call with its reject notice.
- `scripts/hud.gd`: the fuel gauge, road meter, notices, pause veil, and fade.
- `scripts/street_art.gd`: road tiles, sidewalks, buildings, streetlights, and trees. Decoration only.
- `scripts/walker_art.gd`: the rogue model and its animation clips.
- `scenes/opener.tscn`: the road collision, taxi, walker, camera, sky, and light.
- `scenes/stretch.tscn` and `scripts/stretch_view.gd`: the follow-on scene.
- `tools/capture/capture.tscn`: a scripted demo that plays the loop, prints each rule it checks, and was used to record the preview. `DEMO_NO_CAPTIONS=1` hides the captions; `DEMO_NO_HUD=1` also hides the HUD.

Follow-on scene: `scenes/stretch.tscn`.

## Open

Download the editor from [blazium.app/download](https://blazium.app/download), or install it with:

```text
blazium-cli install latest-release
```

Open this folder and press Play. The main scene is `scenes/opener.tscn`.

## Controls

WASD or the d-pad moves. Space or the south gamepad button leaps. Escape or Start pauses. F, left click, or the west gamepad button is the primary action.

## Tests

From this folder, with `blazium` on your PATH:

```text
blazium --headless --path . -s res://run_tests.gd
python tools/check_names.py
```

Exit code 0 on both is the pass. Crash reporting is in [docs/crash-reporting.md](docs/crash-reporting.md). How to extend this starter is in [docs/engineer.md](docs/engineer.md).

Game MCP tools: `read_vehicle, reset_vehicle, set_halt, exercise_vehicle`. `exercise_*` calls one public rule method. Pass `action` and an `args` array. It is not eval. Headless Autowork does not start MCP unless you also pass `--enable-mcp`.

## Blazium Engine

[Blazium Engine](https://blazium.app) is the free MIT game engine. The editor belongs to it. `blazium-cli` installs editors, manages projects, remote-controls a running editor, and deploys to Steam and itch.io. Two lines ship: `blazium-dev` is the Godot 4.3+ line, and `blazium_4.8` is the Godot 4.8+ line. Hub, the crash reporter, skills, and subagents track `blazium_4.8`.

## Publish on Blazium Games

Games made from this starter can be published on [Blazium Games](https://blazium.games). Docs are at [docs.blazium.games](https://docs.blazium.games). Upload builds with `chauffeur`, from the `@blazium-games/cli` package.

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

Art, sound, and the font are CC0 packs from itch.io: KayKit City Builder Bits, KayKit Forest Nature Pack, KayKit Adventurers, m5x7, Ninja Adventure, and Interface SFX Pack 1. The list of files and authors is in [assets/CREDITS.md](assets/CREDITS.md).

## License

Licensed under the MIT License. See [LICENSE](LICENSE).
