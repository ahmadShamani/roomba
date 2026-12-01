# ROOMBA

A multiplayer robotic vacuum driving playground built with Luau and Rojo 7. Each player drives a disc-shaped vacuum around a walled slalom arena.

## Play on your Mac

1. From this directory, run `rojo serve default.project.json`.
2. Open a Baseplate place in Roblox Studio. In the Rojo plugin, connect to localhost on port 34872 and sync.
3. Press **Play**. Steer around the posts, hold Drift through a turn, then dash on the exit.
4. To check replication, launch a Studio **Server & Clients** test with two clients. Each should spawn independently and see the other vacuum move.

| Action | PC | Touch | Gamepad |
| --- | --- | --- | --- |
| Steer and accelerate | WASD or arrows | Virtual thumbstick | Left stick |
| Drift | Hold Left Shift | Hold Drift | Hold LT / L2 |
| Dash | E | Tap Dash | RB / R1 |

Directions are relative to the fixed camera. Stick distance controls target speed. Drift retains more sideways momentum. Dash follows the nose and has a short cooldown.

Build an offline place with `rojo build default.project.json -o ROOMBA.rbxlx`. Movement and camera settings live in `src/shared/GameConfig.luau`.
