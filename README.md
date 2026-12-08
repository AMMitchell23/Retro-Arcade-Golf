# Retro Arcade Golf

A fast 2D party golf game with a neon, ASCII-inspired look. SE 353 Software Engineering, Trine University.
Built with **Godot 4.7** (GDScript).

## Open it

1. Unzip `Godot_v4.7.2-stable_win64.exe.zip` and run the Godot exe.
2. In the Project Manager click **Import**, pick this folder's `project.godot`, then **Import & Edit**.
3. Press **F5** to play.

## Controls (shown on screen too, NFR-04)

| Action | Keyboard | Mouse |
| --- | --- | --- |
| Aim (angle) | A / D or Left / Right | move the mouse |
| Power | W / S or Up / Down | scroll wheel |
| Shoot | Space or Enter | left click |
| Roulette wheel on/off | R | |
| Back to menu | Esc | |

## What's in this slice (Sprint 2 goal)

| Backlog | What | Where |
| --- | --- | --- |
| PB-01 | Godot project and repo layout | `project.godot`, folders below |
| PB-02 | Main Menu and Play Menu (Local Singleplayer / Local Multiplayer 2 to 4 players) | `scenes/main_menu.tscn`, `scripts/main_menu.gd` |
| PB-03 | Angle and power controls, aim line, power meter | `scripts/level.gd`, `scripts/hud.gd` |
| PB-04 | 2D ball physics and hole detection | `scenes/ball.tscn`, `Cup` node in the level |
| PB-05 | Level 1 with stroke counter | `scenes/levels/level_1.tscn` |
| PB-06 | Neon/ASCII style (start) | `assets/neon_theme.tres`, drawing code in `level.gd` / `ball.gd` |

Local multiplayer is hot-seat and turn-based (FR-16): players share the keyboard and take turns, the others' balls are dimmed.
A shot clock (FR-22, FR-23) gives each player 20 seconds to shoot; if it runs out the turn is skipped. Change `shot_clock_seconds` and `skip_penalty` on a level's root node to tune it.
The roulette wheel (FR-18, FR-19) spins before each shot and is on by default. Turn it off or on with the `[ ROULETTE WHEEL ]` button in the Play Menu, or press R during a hole; the change applies from the next shot and lasts until the game is closed.
A results screen (FR-26) ranks players by strokes at the end of the hole.

After a shot is confirmed, a roulette wheel (FR-18, FR-19) spins and lands on one of eight modifiers that change the launch velocity: POWER BOOST (x1.3), WEAK SWING (x0.6), TAILWIND / HEADWIND (+/-300 horizontal speed), STEADY (no change), REVERSE (flips left/right), MOON SHOT (25 degrees steeper, x1.15) and WOBBLE (random tilt up to 15 degrees). Press Space or click to skip the spin. Modifiers live in `MODIFIERS` in `scripts/roulette_wheel.gd`.

## Holes

The match plays the holes in `LEVELS` (`scripts/game.gd`) in order. After each hole the results panel ranks that hole
and shows running totals, with **NEXT HOLE** to move on. After the last hole it shows a scorecard with every hole,
the totals and the score to par, and **PLAY AGAIN** restarts the match from Hole 1.

| Hole | Par | Width | Color | What's on it |
| --- | --- | --- | --- | --- |
| 1 | 3 | 2000 | green | a small hump, a raised ledge, then a flat green |
| 2 | 4 | 2600 | cyan | a valley, a tall mesa to clear, and a backstop behind the cup |
| 3 | 5 | 3200 | purple | a staircase, a deep ravine, a big hill, and a bump guarding the cup |

## Project layout

```
project.godot          project settings (main scene, Game autoload, theme)
assets/neon_theme.tres buttons, panels, monospace font
scenes/main_menu.tscn  Main Menu + Play Menu
scenes/ball.tscn       RigidBody2D golf ball
scenes/hud.tscn        in-game HUD and results panel
scenes/shot_clock.tscn turn timer node
scenes/roulette_wheel.tscn  roulette wheel overlay
scenes/levels/         one scene per hole (level_1 to level_3)
scripts/game.gd        global state: players, colors, level list, scores per hole (autoload "Game")
scripts/level.gd       builds the course and runs the turns
scripts/ball.gd        ball drawing, launch and stop
scripts/hud.gd         HUD text, messages, shot clock readout, results and scorecard
scripts/shot_clock.gd  20-second turn timer (FR-22, FR-23)
scripts/roulette_wheel.gd  roulette wheel and the eight shot modifiers (FR-18, FR-19)
```

## Making a new level

1. Duplicate `scenes/levels/level_3.tscn` as `level_4.tscn`.
2. Select the root node and edit **Ground Points** (the top edge of the ground, left to right),
   **Tee Position**, **Cup Position** (put a 40 px wide dip in the ground there) and **Par**.
3. Add the path to `LEVELS` in `scripts/game.gd`.

## Next up (from the SRS)

- Holes 4 to 10 (FR-13).
- Player names and colors picked in a lobby (FR-05, FR-06).
