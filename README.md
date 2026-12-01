# ROOMBA · The Playroom

Drive a pocket-sized vacuum with three balloons on its tail. Brush another player's balloons with your front attachment to pop them. The last vacuum with a balloon wins.

## Open the game

With Rojo 7 installed, run `rojo serve` in this directory. Open an empty Baseplate place in Roblox Studio, connect the Rojo plugin to localhost on port 34872, sync, and press Play. Alternatively run `rojo build -o ROOMBA.rbxlx` and open the generated place in Studio. The server builds both maps and all characters. Keep Roblox's standard PlayerModule enabled.

A solo player can drive immediately, try all four tools, and pop the regenerating lobby targets. Use **Test → Server & Clients** with at least two clients for a match. For publication, set the experience's server size to **12**. The round controller also caps each match at 12 and prioritizes players who sat out.

## Driving

| Action | Keyboard | Phone or tablet | Gamepad |
| --- | --- | --- | --- |
| Drive and steer | WASD | Thumbstick | Left stick |
| Brake | Release movement | Release stick | Release stick |
| Dash | E | Dash button | RB / R1 |
| Extend a drift | Hold Left Shift | Steer through a fast turn | Hold LT / L2 |
| Open clubhouse menu | M or click | Tap Clubhouse | Y / Triangle |

Stick distance controls throttle. Tap dash to surge along the current heading, then watch the charge bar refill over four seconds. The camera tracks nearby rivals. Reduced motion disables tilt, victory spins and dash zoom, and limits particles.

## Balloon battle

Drive onto a lobby station or open Clubhouse to change gear. The Needle is balanced, the Fork covers a wider front, the Glove knocks opponents away, and the Swordfish trades recovery time for reach. Contact attacks are automatic. A pop gives the target one second of immunity.

Two ready players start a ten-second intermission. The server locks equipment, places contenders around the mat and counts down. A match lasts up to 90 seconds. At timeout, remaining balloons rank first, then pops. Exact ties share the victory and bonus. Eliminated players can practice or select a surviving player to spectate. Late joiners enter the next queue.

Finish a round connected to earn eight coins, three per pop, and twenty more for winning. Practice targets award no coins. The price shown beside a locked cosmetic buys and equips it in one action. Coins unlock paint, balloon colors, weapon finishes, trail colors and victory moves. Lobby standings show the current server's players ranked by lifetime wins.

## Configuration and saves

- Tune physics, camera, timers, player counts and coin rewards in `src/shared/GameConfig.luau`.
- Edit tool reach, width, recovery and impulse in `WeaponConfig.luau`. Free options and coin prices live in `CosmeticConfig.luau`.
- `AudioConfig.luau` accepts permitted SoundId strings. The default feedback uses a bundled Roblox cue at different pitches. The engine loop is silent by default. Add licensed audio there for custom engine sounds, impacts, dash, buttons and victory music.
- Profiles use DataStoreService with schema version 1, session leases, retries, 55-second autosaves and leave/shutdown saves. If storage is unavailable or another server holds the profile, play continues with session-only progression. The clubhouse menu indicates unsaved progress.
- For persistence testing use a **separate published test experience**, enable Studio Access to API Services in its security settings, earn and spend coins, then leave and rejoin.

## Validation

Build with `rojo build -o ROOMBA.rbxlx` and inspect sync mappings with `rojo sourcemap`. With the Luau CLI installed, run `luau tests/rewards.luau` to exercise rewards, survivor ranking and shared wins.

In Studio, drive each tool into both practice and live balloons. Verify exactly one pop during immunity, no hits through pegs, dash recovery, and camera tracking under simulated latency. Test a knockout, timeout tie, reset, disconnect during countdown, late join, spectator return and a second consecutive round. Use the device and controller emulators to check touch layout, analog steering, focus navigation and reduced motion. Check Studio Output on both client and server.
