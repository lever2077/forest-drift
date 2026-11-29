# Forest Drift (Godot 4.3, PC + VR)

A solo drifting game on four maps, with a detailed black Nismo-style Nissan 350Z. The handling is a grippy
tarmac drift setup: weight transfer, throttle control and the handbrake all matter.

## Download and play (Windows)
1. Open the **Releases** page of this repo and download `ForestDrift-windows.zip` from the latest release.
2. Unzip it anywhere.
3. Double-click `play.bat`.

**Updates:** the start screen checks for a new release by itself. When there is one, the button under the menu
says **Update to vX.Y.Z**. Click it, and the game downloads the update, installs it and restarts. Your settings,
points and inventory are kept.

## Points, Caches, skins and Inventory
At the end of every lap, the score you earned in that lap (drifts and jumps) is multiplied by a **time bonus**
and added to your **points**. The bonus is par time ÷ your lap time, between ×0.25 and ×3. Par is the lap length
driven at 75 km/h (`PAR_SPEED` in `car.gd`). Freeplay pays at ×1 (Endless Road every kilometre). Spend points in
**Caches** on the start screen. The **Basic Cache** costs 100 points and gives one random solid-colour car skin
(10 colours, equal odds; duplicates stack). Skins go into your **Inventory**, where **Equip** puts one on your car.
The stock gloss black is always there. Skins and caches are defined in `SKINS` and `CACHES` in
`game/scripts/profile.gd`.

The Caches screen has two tabs: **Cars** and **Wraps** (the paint caches: Basic and Neon).
The **Poly Cache** (Cars tab, 10,000 points) gives one of 7 original cars, by tier:

| Tier | Chance | Cars (each half of the tier's chance) |
|---|---|---|
| S | 2% | Bane (muscle car with a bonnet scoop), Pique (late-70s wedge coupe with pop-up headlamps that flip up when the lights are on) |
| A | 8% | Razorback (long-tail endurance racer with racing stripes and louvred rear glass), Fenrir (supercar with twin fins) |
| B | 30% | Kestrel (boxy late-80s hot hatch with fog lamps, black flares and white mesh wheels), Stiletto (curvy little mid-engine classic with flying-buttress sails and spinner wheels) |
| D | 60% | Boxius (boxy off-roader) |

A car you win shows up in Inventory > Cars (with its tier colour) and can be driven from there; duplicates
stack. Each car has three stats, shown as bars in Inventory > Cars: **Power** (engine pull in every gear, so top
speed too), **Grip** (tyres) and **Acceleration** (extra pull in 1st to 3rd gear),
each 1-10 where 5 is the stock 350Z (about ±10% either way). Higher tiers are better: Boxius
(D) 5/6/4, Kestrel 6/7/5 and Stiletto 6/6/7 (B), Razorback 8/7/9 and Fenrir 8/8/8 (A), Bane 10/8/9 and Pique 9/9/10
(S). Graded times depend on the car you drive. Every car takes any skin, and dents and breaks the same way.
The odds are `POLY_TIERS` in `profile.gd`; the designs are `SPECS` in `car_model_proc.gd`. Dev aids:
`--carlineup` pictures all 8 (`--lineup-lights` with the lights on, `--topdown=<n>` adds top, side, rear, wheel and window close-up shots of car n), and with `--profile=<test file>`, `--cachepanel`, `--polyroll` and `--invcars`
(plus `--menushot=<png>`) picture the screens.

## Freeplay and Graded
The start screen has two tabs above the map list. **Freeplay** lists every map: Endless Road, plus the three lap
maps (Greenwood Circuit, Switchback Ridge and Compass Raceway) to practise on. **Graded** lists the three lap maps
as races. The tab you were last on is saved (picking Endless Road always means Freeplay), and the HUD shows which
mode you're in. Online, each player drives the host's map in their own saved mode. (`ENDLESS_MAP` in `main.gd`.)
- **Graded:** each map is a **3-lap race**. The car starts 8 m behind the start/finish line (crossing it at the start
  doesn't count as a lap) and waits there until you press **Space** (gamepad A, VR A),
  then a **3-2-1-GO** countdown starts the clock (you can rev the engine on the line). After each lap the HUD shows
  the lap time and your gap to your best race at that point: **-1.23 in green** if you are ahead, **+1.23 in red** if behind (nothing on your first race on a map, when there is no ghost yet). After lap 3
  the screen blurs and the results come up: grade, race time, record or gap to your best, each lap (best one
  highlighted), drift score, best combo, top speed and points earned. Then it goes back to the main menu after
  12 seconds (Space / Enter goes sooner). Backspace during a race puts you back on the line for a new start.
  The whole race gets one grade from **S** to **F**, from your time alone (as an average speed, so every map
  grades the same way): 45 km/h or less is 0 out of 100 and 105 km/h or more is 100. S is 85+ (96 km/h), A 70+
  (87 km/h), B 55+ (78 km/h), C 40+ (69 km/h), D 25+ (60 km/h), and anything less is F. Each map remembers its best
  grade and best race time, shown on the start screen as a colour-coded badge next to the map (gold S, green A,
  blue B, grey C, orange D, red F; an S badge glows). Points still pay out each lap with the time bonus described
  above. The code is `race.gd`; the thresholds are `GRADE_SLOW_KMH`, `GRADE_FAST_KMH` and
  `GRADES` in `car.gd`. `--racetest` runs a scripted race (add `--keepghost` on a second run to race the first).
- **Freeplay** (every map): no grades, no time bonus and no ghost, and you can rewind. Each lap (or kilometre on
  Endless Road) pays its drift score as it is (×1).

**Ghost car (Graded only):** your fastest 3-lap race on each map is replayed as a see-through pale blue car
that leaves the line with you at GO and drives all three laps. You drive straight through it. It fades out when
it's right next to the camera, so it doesn't fill your view in cockpit view or VR. When you finish a race faster
than the ghost, that race becomes the new ghost. Its lap times are what the ahead / behind gaps compare against.
Ghosts are saved per map in `user://ghosts/`, so they're still there next time. A ghost recorded before a map's
road shape changed, or a one-lap ghost from before races were 3 laps, is thrown away. The code is `ghost.gd`
(the race test uses `user://ghosts_test/`).

**Deer (Endless Road):** every 7-16 seconds a deer may walk out of the trees and across the road ahead, and
some stop in the middle of the road for a moment. Hit one and it's thrown forward and up into the air, harder
the faster you were going (at 90 km/h it flies about 130 m). The hit takes a little speed off, shakes the car and unsettles the steering for about 1.6 seconds: the wheel kicks and shimmies (more the faster you hit it, up to about 17 degrees) and your steering only half gets through at first, easing back to normal.
With Car damage on, it dents the nose and knocks the engine (more the faster you hit it: half-wrecked and
running hot at 110+ km/h); Backspace repairs. The code is `deer.gd`, and `--deertest [--speed=90]` drives into
one.

## Rewind
In Freeplay, hold **X** (keyboard X, gamepad X / Square, or X on the left VR controller) to rewind
(there is no rewind in a Graded race: the time has to be driven for real). The car goes back along
where it's been, at twice the speed, for up to 10 seconds. Let go and you drive on from there. The lap timer keeps
running while you rewind, so rewinding costs the time you spend on it. Your score is rewound, though, so drifts
banked after that moment are taken back. Body damage isn't undone (Backspace repairs). You can't rewind past
the end of a lap or km, or past a reset. `--rewindtest` checks it.

**Saves:** points, skins, the equipped colour and your best grades are saved in `user://profile.cfg` (on Windows
`%APPDATA%\Godot\app_userdata\Forest Drift`), next to `settings.cfg`. That folder is on each person's own
computer and is never in the download or the updates, so everyone who plays starts fresh with their own save
and updating keeps it. (v1.2-1.3 had named players; the last one played is moved back into the single save.)

## Tumbling, rollovers and roof landings
When all four wheels leave the ground, or the car tips past about 45°, it becomes a free rigid body
(`_step_rigid` in `car.gd`). It spins about its centre of mass with its own inertia (Euler's equations), so a
tumble keeps its angular momentum in the air instead of twisting. Its shell is a set of contact points: the
bumpers, wings, door sides, pillars and roof. Every point that touches the ground pushes back like crumpling
metal, which is stiff going in and barely springs back, and drags along the ground with friction. So a roof or
side landing slows, turns and settles the car by itself, and it stays on its side or roof until you press **R**.
Once three wheels are back down and it's upright, the normal driving model takes over again.
`--fliptest` runs the side, roof, slide, rollover and mid-air spin checks.

## Releasing an update (for the developer)
1. Bump `VERSION` in `game/scripts/updater.gd` (for example `1.0.0` to `1.0.1`).
2. Run `powershell -ExecutionPolicy Bypass -File tools\release.ps1`. It commits and pushes, then publishes
   GitHub release `v<VERSION>` with two files:
   - `ForestDrift-windows.zip`: the full game for new players.
   - `game-update.zip`: just the `game` folder, which the in-game updater downloads.

The updater only adds and overwrites files. A file you delete from the project stays in players' copies.

## Start screen: pick a map
The game opens on the map select screen, with a slowly turning, blurred forest behind it. No map is loaded
until you choose one. Click a map to build it and drop straight in, or press **Enter** to drive the one you
played last (marked "last played"). Press **Esc** while driving (Start on a gamepad) to come back here and
pick another map.
- **Endless Road:** a never-ending country road through the forest, generated ahead of you as you drive. It
  drives like a real road: long, slight bends (500–1400 m radius), the odd straight, and long gradual hills
  (about ±18 m over a kilometre, a few percent grade). Very occasionally, about one bend in thirty, there's a
  sharp one (60–110 m radius). The HUD shows the distance you've covered.
- **Greenwood Circuit:** a 2.5 km single-lane (10.5 m) winding forest loop with laps and three jump crests.
- **Switchback Ridge:** a 3.7 km mountain-pass circuit cut into a big open grassy hillside (`hill_track.gd`).
  Four tiers of switchback hairpins climb the slope, a ridge run crosses the top, and a long fast descent
  runs down the far side.
- **Compass Raceway:** a 2.9 km race circuit traced from a track drawing (`circuit_track.gd`). The
  start/finish is on the long bottom straight. The lap then runs round the tall left-hand loop, through the
  U-turn and the esses in the middle, up the long diagonal to the top and round the right-hand lobe. It comes
  down through the hairpin and the lower-right sweepers and back onto the straight, on gently rolling
  parkland. To change the shape, edit the `LINE` list (points in drawing pixels).

Switchback Ridge and Compass Raceway have metal guardrails along the drops and the outside of corners, and you
can hit them: the car glances off with a scrape. Street lamps line the road and switch on at night. Trees grow
in loose clumps on the open grass, with forest around the edges.

## Biomes (looks only)
Under the map list on the start screen is a **Biome** row. Every map can be dressed in any biome. The road,
the corners and the handling stay exactly the same; only the scenery around them changes. Your choice is saved.
- **Forest:** the original woodland.
- **Desert dunes:** sand ground with wind ripples, rolling dunes away from the road, a few dry scrub tufts and
  low sandstone ranges on the horizon. No trees.
- **Grasslands:** wide open plains of tall green grass with no trees at all, and low hills far off.
- **Tundra:** frozen, always-snowy ground with rocky lumps, dark stunted trees, and big snow-capped mountains
  close by.
- **Savannah:** golden grass on red earth with wide flat-topped trees.
- **Stadium:** striped, mown lawn. Grandstands full of a colourful crowd, floodlight towers and a line of
  advert boards run along both sides of the track. The boards, stands and light towers are solid, so you can
  crash into them. This biome is only for the three race tracks: Endless Road stays in the forest when it's
  picked.

Biome definitions are in `game/scripts/biome.gd`, and the stadium buildings are in `stadium.gd`. For testing,
`--biome=Desert_dunes` (spaces written as `_`) starts in a biome.

## Grass
Every map has grass (`grass.gd`): tufts of thin blades that cover the land around you and sway in the wind.
It's built to be cheap. It only appears within 50 m (34 m on Low) and thins out with distance, and it streams
in small chunks around the camera within a fixed time budget each frame. In testing it made no measurable
difference to the frame rate. Each tuft sits on the ground exactly as it's drawn, never on the road or its
gravel shoulder. The hill maps have the densest, tallest grass. Snow frosts the tips. You can set
**Grass: Off / Low / High** under Graphics in the Settings panel (F2).

## Baked lighting
**Baked lighting: Off / Low / High** (Settings > Graphics) bakes the map into a lighting field around the
camera (Godot's SDFGI) so sunlight and skylight bounce off the ground, road and trees: shade under the
canopy, green light on the car in the forest. The maps are generated when they load, so this is baked at
runtime rather than in the editor. The car and grass are lit by it but not baked into it. High adds
screen-space indirect light and costs more FPS. It's always off in VR.

## Frame rate display
The top-left of the HUD shows the frame rate and frame time: green at 60+ fps, yellow at 30–60, red below 30.
The game is single-player and offline, so there's no server to ping; the readout says so.

Tree shadows in daylight come from an invisible copy of the light tree model (about 350 triangles instead of
6,500), so the sun's shadow map no longer makes daytime much slower than night. The sound is muted whenever the
game window is in the background. `--bottest --fps` runs a timed autopilot lap with vsync off and prints the
frame rate.

## Mountains
A continuous range of snow-capped mountains lines the horizon on every map (`mountains.gd`). It sits
1.4–2.4 km out at roughly the same height all the way round, rolling gently up and down, and stays on the
horizon as you drive. The haze follows the weather: clearer on sunny days, faded in fog or snowfall. The snow
line creeps down when it snows.

## Car damage (optional)
Turn on **Car damage** under Car in the Settings panel (F2); it's saved. Under it, **Effects** decides whether
damage can also break the car mechanically (engine, wheels, suspension, axles). Turn Effects off for
looks-only damage, and the car always drives normally. Effects has its own sub-settings:
- **Engine damage:** the engine can overheat, go into limp mode and die.
- **Wheel damage:** bent wheels pull the car, axles break and steering lock is lost.
  - **Wheels fall off:** a wheel broken to 0% tears off. The tyre and rim fly away, roll along the ground and
    topple over. The bare hub drops onto the road and grinds, which slows the car and drags it round towards
    that corner. A rear wheel coming off also cuts its drive. The HUD shows that wheel as TORN OFF.

**Backspace** restarts at the start line and repairs everything, wheels included. It's a simplified take on soft-body crash physics (`car_damage.gd`):

- **Crumple frame:** a frame of 4 x 3 x 12 points runs through the car, joined by about 1,000 springy links.
  A hit pushes the shape of what you hit into it over a few frames: a tree trunk, a guardrail beam or a patch
  of ground. The links carry the push through the structure and bend for good when pushed too far. The cabin
  is stiffer than the crumple zones front and back. The body follows the frame, so the nose folds back, the
  bonnet buckles and the roof crushes in a rollover. On top of that, the metal crumples like scrunched foil,
  with sharp folds that catch the light and scuffed, scraped paint.
- **Loose parts:** the front and rear bumpers, bonnet, both doors, both mirrors and the rear wing are separate
  pieces. Hits near them, or the structure bending under them, first make them hang loose: doors swing open
  in corners, the bonnet flutters in the wind, bumpers and the wing droop off one end. Then they tear off and
  tumble along the ground. A loose bonnet rips off at high speed.
- **Mechanical damage** (only with Effects on; this one changes the handling):
  - Bent front wheels pull the car to one side, and bent rear wheels drag it round.
  - Damaged corners lose grip, and a badly bent wheel visibly leans, wobbles and shakes the car.
  - A broken suspension sags that corner.
  - A wrecked rear corner breaks that driveshaft, so you lose half the drive, or all of it with both gone.
  - A crushed front loses engine power. With a damaged radiator the engine overheats under load, goes into
    limp mode and steams; a wrecked engine dies.
  - The HUD shows engine health and temperature, each wheel and the axles.
- **Glass:** each window cracks in a spider-web from where it was hit and shatters into falling shards when hit
  hard or when its frame bends. A big frontal crash cracks the windscreen.

- **The front and engine break like the sides:** both headlights, both front wings, the radiator, the battery,
  the air box and the intake with its valve covers can all break loose. The wings hang off their back edge
  and flap open in the wind before tearing off; the rest pops out of a crushed nose and wrecked engine bay
  and tumbles along the road. What's lost matters if Effects is on:
  - no radiator: the engine overheats
  - no intake: the engine loses power
  - no battery: the engine dies
  - a knocked-out headlight goes dark
  - a wrecked front corner bends the steering arm, so you lose much of the steering lock on that side

  The engine bay isn't solid either: the engine, radiator and the rest bend and crumple with the frame.
- **Inside parts:** there's a full engine bay and running gear under the panels, and they bend with the frame.
  When the bonnet or bumpers come off you see a V6 with red valve covers, the intake plenum, an air box, a
  battery, strut towers and a radiator with fans. Underneath are the frame rails, control arms, driveshaft,
  exhaust, fuel tank and diff. With a door gone you see the seats and cabin.
- **The underside bends too:** only the floor's centre spine is held, softly, so the sills and floor fold with
  the rest of the body.

The bending is done on the graphics card (the body's own vertices are moved), so it doesn't cost frame rate.

## Smoke
Smoke comes from billowing, lit cloud puffs (`smoke_fx.gd`):
- **Tyre smoke** pours from the rear contact patches when you drift or spin the wheels. It swirls, swells to
  several metres, lingers in the air behind you, and takes the sun's light (brighter in sunlight, darker in
  shadow).
- **A damaged engine** gives off white steam from a hit radiator or a hot engine, and thick dark smoke once the
  engine itself is wrecked or overheating.

It's tuned to cost almost nothing: full tyre smoke for a whole lap measured 79 fps against 81 without.

## Crash feel and sounds
Crashes soak up energy instead of bouncing:
- A hard hit is almost entirely plastic, so a head-on into a tree at 90 km/h stops the car dead, while light
  taps still rebound a little.
- Glancing hits scrape speed off, and offset hits spin the car round the tree.
- The body lurches with the impact: the nose dives on a frontal hit and the body rolls on a side hit.
- Nose and roof landings are heavily damped.
- The camera shakes in proportion to the hit.

Crashes use real recorded sounds (all CC0, credited in `game/sounds/CREDITS.md`): car crash recordings for
big and medium hits, metal hits and sheet-metal bangs for light hits and guardrails, metal slams on top of big
impacts, wood splintering when you hit a tree, breaking glass, falling metal for parts hitting the road, and a
real metal-scrape loop. The files load straight from `game/sounds/`, and the synthesised versions
(`crash_audio.gd`, `--dumpsounds=dir`) are only used if a file is missing. The radiator steam hiss is
synthesised.

`--crashtest [--side] [--speed=N] [--repair]` with `--shot=dir` is a test that drives into a tree, prints what
broke and takes screenshots.

## Body physics and air time
The car body is a sprung rigid body. Four spring/damper wheels push it up wherever they touch the ground,
gravity pulls it down, and its height, pitch and roll are simulated, not copied from the road. It squats,
dives and leans with weight transfer, rides over bumps and the gravel shoulders, and can tip onto three
wheels. A wheel that goes light loses its grip. The chassis and roof can scrape the ground too, and the car
resets itself if it ends up stuck on its side or roof.

It leaves the ground whenever the road drops away faster than gravity pulls it down. Greenwood Circuit has three
jump crests on its straightest stretches. Hit them at 90+ km/h, and fast hilltops will launch you too. In the air the tires do nothing, the car keeps whatever spin and pitch it
took off with, and it lands on its suspension. Every jump longer than 0.3 s scores points.
`--edgetest --speed=N` is a headless test that drives off and back onto the road edge.

## Settings (F2)
The panel has five tabs: **World** (time and weather), **Graphics** (grass and baked lighting), **Car** (damage and effects),
**Display** and **Audio** (Master, Engine, Tyre squeal, Crashes / impacts and Music volume). Display switches each on-screen readout on or off: frame rate, ping, engine status, tyre and
wheel status (one line per wheel with its condition in %), and the minimap.

If the car ends up on its roof or side, it stays there. A hint tells you to press **R** to put it back on the
road. Hard landings from big jumps hit with a solid thud instead of bouncing.

Time of day (slider plus Dawn / Morning / Noon / Sunset / Night buttons) and weather (Clear, Hazy, Cloudy,
Foggy, Rain, Snow). Both can **cycle** automatically: a full day can take 2–40 minutes, and the weather can change
every 1–10 minutes with smooth transitions. Headlights switch on by themselves when it gets dark. Rain is
overcast but easy to see through: fine, faint streaks, with a darker, shinier wet road. Snow covers the ground
and the grass, but the road stays clear and the car drives as normal. Settings are saved.

Press **F1** (or the menu's Controls button) for the **Controls** screen, with Keyboard, Gamepad, VR and
Drifting tips tabs.

## Play

- **Easiest:** double-click `play.bat`.
- **In the editor:** run `tools\godot\Godot_v4.3-stable_win64.exe`, import `game\project.godot`, then press F5.

### VR
Plug in your headset with SteamVR (or Quest Link / Air Link) running, with SteamVR set as the
OpenXR runtime, then launch the game. It detects the headset and starts in VR automatically (no
setting needed); without a headset it runs on the desktop as usual.

In VR you start standing in the forest in front of the full menu on a floating screen: maps, biome,
Settings, Caches, Inventory and updates. Point either controller at it (an orange laser) and pull the
trigger to click; the thumbstick scrolls. Picking a map puts you in the driver's seat with the HUD
(speed, score, points, lap, minimap) floating above the dash. The menu button takes you back to the menu.
Your view is put exactly at the driver's eyes (your real head height is cancelled out; Y recenters).
You have gloved hands (`vr_hand.gd`); squeeze grip with a hand on the steering wheel rim to take hold of
it, then turn it like a real wheel (18:1 to the front wheels, less at speed; hand over hand works). Letting go hands the
steering back to the thumbstick.

**Gear lever and handbrake** (`cockpit_levers.gd`): both are moving parts in the centre console, in every car.
Squeeze grip with your hand on the gear knob to take it. It's a sequential shifter: pull it back to shift up
and push it forward to shift down. It springs back to the middle after each shift, and you get a solid click
in the controller as it goes into gear. Squeeze grip on the handbrake handle and pull it up. How far it's up is
how hard the handbrake pulls, and it ratchets (small ticks) on the way up. Let go of grip and it drops back down.
On the desktop the same levers move by themselves: the handbrake rises while it's held, and the gear lever kicks
on each shift. `--vrsim --levertest [--grabshot=png]` checks both.

**Vibration:** crashes thump both controllers, harder for bigger hits. Big landings thump too. Sliding the rear
(drifting, wheelspin) and driving on the grass give a steady rumble that grows with the slide. Grabbing the wheel
or a lever gives a light tap. Tune it in `_vr_haptics_tick` in `main.gd`.

**Cars:** Inventory > Cars picks what you drive: the original procedural 350Z, or the CC96 by IceMaan
(CC0, `game/models/cars/cc96/`, FBX loaded at runtime) as the CC96 Sport (body kit 2, rims 2, wing). `car_model_ext.gd` builds a downloaded car and
gives it the same wheels, steering wheel, VR hands, lights, brake lights, skins, dents and dash readout as
the 350Z; all cars share the same physics, scaled by their `"stats"` (power, grip, acceleration). The Poly Cache cars are built in code by `car_model_proc.gd`; all seven are hand-shaped further in their own `car_model_<id>.gd`. To add another car, add an entry to `CARS` in `profile.gd`.
The VR hands are the CC0 glove model and animations from Godot XR Tools (`game/models/hands/`).

**Mirrors:** both door mirrors and the rear-view mirror really work: each one renders what's behind
from the mirror (flipped like a mirror). They only render from the driver's seat (cockpit view and VR),
since each mirror draws the world again.
(`vr_panel.gd` draws the normal 2D menu into a SubViewport on a quad and turns the laser into mouse
events. Dev aid: `--vrsim` runs the VR menu on the desktop and `--vrclick=Caches,Close` clicks through it.)

| VR control | Action |
|---|---|
| Right trigger | Throttle |
| Left trigger | Brake / reverse |
| Left thumbstick | Steer |
| Grip with a hand on the steering wheel rim | Grab the wheel and steer with your hands (one or both) |
| A | Handbrake |
| Grip on the gear knob, pull back / push forward | Shift up / down |
| Grip on the handbrake handle, pull up | Handbrake (as hard as you pull) |
| B | Reset car onto the road |
| Hold X (left) | Rewind (Freeplay only) |
| Left stick click | Restart from the start line |
| Y / right stick click | Recenter view |
| Menu button (left) | Back to the menu |
| Trigger (on the menu) | Click where the laser points |
| Thumbstick up/down (on the menu) | Scroll |

### Keyboard / gamepad
| Key | Pad | Action |
|---|---|---|
| Enter | Start | Drive the last played map (start screen) |
| Esc | Start | Back to the map select screen (while driving) |
| W / Up | RT | Throttle |
| S / Down | LT | Brake (hold when stopped = reverse) |
| A D / Left Right | Left stick | Steer |
| Space | A | Handbrake; in a Graded race, starts the countdown on the line and skips the results |
| C | B | Camera: chase / hood / cockpit |
| R | Y | Reset onto the road, about 10 m back from where you are (at the start you stay on the start spot) |
| Backspace | Back/View | Restart from the start line (in a race: back on the line for a new start; keeps best lap) |
| Hold X | X | Rewind (Freeplay only, up to 10 seconds) |
| Q / E | LB / RB | Manual shift (M returns to auto) |
| H | | Headlights |
| Right-mouse drag | | Orbit the chase camera |
| F1 / F2 / F11 | | Controls / Settings / fullscreen |

**Drifting:** turn in, tap the handbrake (or stab the throttle in 2nd), then balance the angle with
throttle. Countersteer assist helps on keyboard. Points build while you slide on the road at more
than 10° of angle. The multiplier rises the longer you hold it. Leaving the road or hitting a tree
or a guardrail hard loses the combo.

## Project layout
```
game/
  project.godot        settings (OpenXR on, Forward+)
  main.tscn            single scene; everything is built from scripts
  scripts/
    main.gd            world setup, sky/fog/sun, input map, VR rig, map choice
    track.gd           closed-loop spline road, elevation, terrain, height/distance queries
    hill_track.gd      Switchback Ridge map: hill shape, switchbacks, guardrails (+ collision), street lamps
    circuit_track.gd   Compass Raceway map: race circuit traced from a drawing (builds on hill_track.gd)
    endless_track.gd   streamed never-ending road
    forest.gd          procedural trees (branch skeleton + compound-leaf cards), LOD chunks, collisions
    grass.gd           streamed grass tufts with wind
    mountains.gd       horizon mountain ring with weather haze
    env_controller.gd  time of day, weather, rain / snow particles
    car_model.gd       the 350Z: lofted body, wheel arches, glasshouse, lights, wheels, interior
    car.gd             drift physics (tyre model, RWD drivetrain, sprung body, assists), scoring, grades, rewind, smoke, skids
    cockpit_levers.gd  gear lever + handbrake as moving parts (VR hands can grab them)
    race.gd            Graded mode: the 3-lap race (waiting on the line, 3-2-1 countdown, ghost gaps, results)
    ghost.gd           Graded mode: records races, saves and replays the best one as a ghost car
    deer.gd            Endless Road: deer that cross the road and fly when you hit them
    car_model_proc.gd  the 8 Poly Cache cars, built in code from a short spec each
    car_model_<id>.gd  each Poly Cache car's own hand-shaping on top of that (bane, fenrir, kestrel, mark1, pique, razorback, stiletto)
    car_icon.gd        side-view picture of a Poly Cache car (cache cards, Inventory)
    camera_rig.gd      chase / hood / cockpit cameras
    hud.gd             speed, gear, tach, drift combo, laps, minimap, menus
    engine_audio.gd    synthesised V6 + tyre squeal
    mb.gd              mesh-building helpers
```
Tweak points: the road shape is the `ctrl` list in `track.gd` (and in `hill_track.gd` / `circuit_track.gd` (its `LINE`) for the other maps),
the car colour is `paint_color` in `car_model.gd`, and the handling numbers are the constants at the top of
`car.gd`.
