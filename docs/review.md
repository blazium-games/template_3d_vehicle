# Review: Vehicle starter (phase 2)

## What was missing or weak

- Art: the whole opener was primitives. A blue capsule walker, a red box car, a grey slab road, and a flat colour background. Nothing read as a street or a car.
- Readability: no HUD at all. Fuel, travel, and seated state were only visible through MCP or the demo log. The 6-meter goal had no marker on the road.
- Feedback: entering, stepping out, spending fuel, and reaching the end had no sound or visual response. The one reject (second enter while seated) was only reachable by calling `rules.try_enter()` directly; nothing on screen said it was rejected. Running out of fuel was silent.
- World: the road bed was the only collision. Walking off its 4 m width dropped the walker into the void forever.
- Camera: fixed. The car drove off towards the horizon and got small.
- Lighting: flat background colour, no sky, no shadows, no fog. The car floated 0.2 m above the road.
- Lane marks: the seeded yellow marks were 10 cm boxes floating above the road.
- Stretch scene: a green slab and a red cube, no sign that the loop had finished.
- Audio: none.
- Docs: README images were relative paths that break in the release zip (docs/media is excluded).

## What changed

- Art (CC0, about 2.8 MB): KayKit City Builder road tiles (straight, and a crossing at the 6 m mark), sidewalks, three building types, streetlights, bench, hydrant, and a taxi for the car. KayKit Forest trees, rocks, and bushes on the roadside and horizon. The walker is a KayKit Adventurers rogue with Idle, Walking, and Jump clips from the shared Rig_Medium files. It turns to face its stride.
- The seeded lane marks stay (same `road_marks(3)`) as flat yellow centre paint on the asphalt.
- HUD (`scripts/hud.gd`): m5x7 font, panel in the Hub colours #231C37 and #AD41DE, an on-foot/in-the-car line, an 8-cell fuel gauge (turns amber at 2 fuel or less), a road meter `road n / 6 m`, a notice line, the hint row, "Made with Blazium", a pause veil, and a fade.
- Feedback: notices for start, enter, step out, rejected second enter, out of fuel, end of road, and falling off. `board()` in the presenter is the enter call and shows the reject. The demo now uses it. Door, leap, fuel tick, reject, and arrival sounds, plus a quiet road music loop at -20 dB. Exhaust puffs while driving, a "-1 fuel" pop per meter, a squash on the car's springs, spinning wheels, a follow camera, and a light shake on enter and reject.
- World: a large grass `Verge` collision under the street. A walker that still falls below y = -4 is put back beside the taxi.
- Environment: procedural sky, filmic tonemap, SSAO, light glow, light depth fog, and sun shadows (Forward+).
- Stretch scene: a parking lot, the taxi, buildings and trees, and an "End of the road" banner that points at where the next rule goes.
- Capture driver: captions at the bottom so they do not cover the HUD, `DEMO_NO_CAPTIONS=1` and `DEMO_NO_HUD=1` switches for clean frames.
- README: absolute media URLs, header image, new file list, "Publish on Blazium Games", and Credits.

Rules, tests, and README facts are unchanged: 8 fuel, one fuel per meter, the stretch after 6 meters, and a rejected second enter.

## Still left

- F enters the car from anywhere on the map. There is no reach check. Adding one belongs in `rules.gd` with a test, so it was left out to keep the rules as they are.
- In normal play the reject is not reachable from the keyboard, because F while seated means "step out". The reject shows when `board()` is called while seated (demo, MCP `exercise_vehicle` with `try_enter` does not show it, since that bypasses the presenter).
- Driving is a straight roll on W. No steering, brakes, or car physics. That matches the starter's scope.
- There is no engine sound. No CC0 engine loop was found in the library.
- Importer noise: the first headless import prints `ERROR: Parameter "t" is null.` once per KayKit model at the save step. A second import is clean, and the models render.
