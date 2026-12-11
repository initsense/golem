# Adding Golem to another game

Golem is the addon in `addons/golem`. The test level is only a place to try the character. The `test/` folder and `reports/` stay in this repo. A game that already has gdUnit4 does not need this repo's copy.

## Install

Copy the `addons/golem` folder into the game's `addons/` folder. Leave `scenes/`, `test/`, `assets/`, and `addons/gdUnit4/` in this repo. The root `assets/` folder is the test level's floor. Enable Golem under Project Settings, Plugins, then instance `res://addons/golem/scenes/player.tscn` in a level.

To update, replace `addons/golem` with the new copy. A preset, or the exports on the instanced player, holds the game's numbers, so replacing the folder leaves those in place.

## Presets

A preset is the whole player configuration, saved as a `.tres` file. `res://addons/golem/presets/default.tres` matches the character as it ships. `res://addons/golem/presets/grounded.tres` is that same set with slide, wall climb, wall run, vault, and ledge hop turned off.

Select the Player node. At the top of the inspector, drop a preset onto the Golem preset row. Godot writes every value onto that instance: the mechanic exports, the exported keybinding strings, the camera mode, and the collision layers. The numbers are copied. Editing the preset file later leaves the instance as it was.

The body starts on physics layer 1 and collides with layer 2. The camera spring arm, the floor ray, the movement checks, and the ragdoll bones also use layer 2. Those are the values in `default.tres`. A preset can set different layers, and the checkboxes use the layer names from the game's Project Settings. `probe_mask` is the mask for the stair, ledge, vault, wall, and ragdoll floor checks, and for the floor ray.

## Actions

The player needs input actions with these names. The keys can be whatever the game wants. The names cannot, unless you change the player too.

When the Golem plugin is enabled, the editor adds any of these names that the project does not already have, using the key listed here. A name that already exists keeps its binding.

Set on the player scene:

- `move_forward` (W), `move_backward` (S), `move_left` (A), `move_right` (D)
- `jump` (Space)
- `run` (Shift)

Written as those exact strings in the state scripts:

- `crouch` (X)
- `ragdoll` (R)

Written as those exact strings in the grab script:

- `interact` (E). Press it to pick up the grabbable object under the crosshair. Press it again to let go. That second press does not pick up another object
- `throw` (left mouse button). With nothing held, this picks an object up, the same as `interact`. While an object is held, this throws it along the view and does not pick it up again on that same click
- `rotate_held` (T). Hold it and move the mouse to turn the held object. Horizontal motion yaws it around the view's up axis, and vertical motion pitches it around the view's right axis. The camera does not turn while this is held
- `hold_nearer` (mouse wheel up) and `hold_farther` (mouse wheel down). Each notch steps the hold distance, and the distance stays inside the minimum and maximum on the Grab node. The wheel does this only while an object is held. Camera zoom stays on O and L

Written as those exact strings in the camera script:

- `first_person` (V), `third_person` (N), `third_aim_left` (M), `third_aim_right` (B)

Defaults on the player script, used when the scene does not override them:

- `zoom_in` (O), `zoom_out` (L)
- `fov_decrease` (I), `fov_increase` (K)
- `toggle_mouse_mode` (Y)

This project's map does define `toggle_mouse_mode` (Y). It also defines a different action named `mouse_mode` (left bracket). The player reads `toggle_mouse_mode`, not `mouse_mode`.

The map also has `pan_up`, `pan_down`, `pan_left`, `pan_right`, `aim_cam`, and `aim_cam_side`. No current player script reads those names. The plugin does not add them.

The Escape menu reads `options_menu` (Escape).

## The level

Instance `res://addons/golem/scenes/player.tscn`. Keep the node name `Player` when the level uses `res://addons/golem/scripts/menu/golem_world.gd`. That script searches the level for that name, adds the options menu, and Escape toggles it. The menu edits the exports on that Player node. The game is not paused while the menu is open.

The debug HUD is part of the scene and starts hidden. The crosshair is a separate layer, so it stays up while that HUD is hidden. It is a hollow circle, it fills without changing size when the ray hits a grabbable object, and a ring appears outside that filled circle while something is held.

The camera captures the mouse in its `_ready`.

The body starts on physics layer 1. The camera spring arm, the floor ray, the movement checks, and the ragdoll bones use physics layer 2 until a preset or the instance sets them. In this project that layer is named Environment. A floor on another layer is a floor the character will fall through. Physics layer 4 is named Grab. The Grab node's ray searches that layer, including areas, and the body mask leaves it off. Dropping a `Grabbable` (`Node3D`) under any `Node3D` automatically finds the project's `Grab` physics layer (when `grab_mask` is `0`), discovers the parent's `RigidBody3D`, `StaticBody3D`, or mesh/CSG shapes, converts or builds a frozen `RigidBody3D` to carry, and creates a runtime `Area3D` pickup volume with the copied shapes. The pickup volume has an empty mask, so walking through it does nothing. The solid body is what the player bumps when it is not held; while it is carried, the Grab node adds collision and probe exceptions between the player and the held body so bringing it close or turning it does not push the player around while it still hits walls and floors, and restores player collision on release (or as soon as they stop overlapping if let go inside the player). Each `Grabbable` also exposes per-object Inspector settings for pickup (`can_be_picked_up`, `reach_override`), carry (`can_move_horizontally`, `can_move_vertically`, `can_adjust_distance`, `max_carry_speed`, `hold_distance_override`), rotation (`can_rotate_horizontally`, `can_rotate_vertically`, `can_rotate_diagonally`, `keep_upright`, `follow_player_yaw`, `rotate_speed_multiplier`, `rotation_snap_degrees`), and release physics (`release_mode`, `can_throw`, `throw_speed_multiplier`, `lock_rotation_on_release`, `body_mass`), with inactive dependent settings shown read-only in the Inspector. Can Climb Ledges, Can Climb Walls, Can Wall Run, Can Vault, Can Slide, Can Speed Fov, Can Turn Lean, Can View Noise, and Can Hear Footsteps can be turned off on the player.

The jump's launch speed and its single gravity, the head bob, the speed-based view, the slide, the side wall run, and the vault are adapted from the [NOSHOT first-person controller](https://github.com/theRealUnd3rdog/Godot_Noshot_Controller) by [theRealUnd3rdog](https://github.com/theRealUnd3rdog). That project is MIT, Copyright (c) 2023 theRealUnd3rdog. Keep this credit with the player when you copy Golem into another game.

The character expects Godot 4.7 with the Forward Plus renderer, which is what `project.godot` asks for.

A jump with a direction held speeds up to the current gait, walk or run, using that gait's ground acceleration. A jump with no direction keeps the horizontal speed you already had. Letting go of jump does not change the rise. Jump Velocity defaults to 4.5 meters per second. The body uses the project gravity, 9.8, on the way up and on the way down, and only while it is off the floor. A tap reaches the same height as holding the key. Coyote time, jump buffering, and extra air jumps stay on the player.

Crouching during a walk ignores the run key. Crouching during a sprint that is already at slide speed starts a slide. Letting go of `run` does not stop that slide. It ends crouched, in the walk. Can Slide turns this off, and a crouch during a run then cancels the run. A jump straight into a wall still does the short climb. Running along a side wall starts a wall run, and `jump` pushes off that wall. Can Wall Run turns the side run off. Running into a block taller than a step and no taller than the vault height carries the body onto the far top. Walking into that block stops. Can Vault turns the vault off. Can Speed Fov, Can Turn Lean, and Can View Noise turn off the speed widen, the mouse-turn roll, and the small speed noise. Can Hear Footsteps turns off footstep and landing sounds. The I and K field-of-view keys stay either way.

## Tests

The player tests live in `test/player/` and use gdUnit4. They are how this repo checks the camera, the landing shake, the ragdoll, and the stairs. They are not part of the addon checkout.
