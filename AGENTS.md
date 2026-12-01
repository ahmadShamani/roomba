# Working on ROOMBA

Use the existing checkout. Build from the repository root with Rojo 7 and the checked-in default.project.json. Write validation builds outside the checkout.

- Put authoritative spawning and arena generation in src/server.
- Put local input, camera, and player-owned driving physics in src/client.
- Keep shared movement tuning in src/shared/GameConfig.luau.
- Generate placeholder geometry from Roblox primitives.
- Keep the foundation focused on driving. Preserve keyboard, thumbstick, touch actions, and gamepad support when changing input.

After movement edits, build the place and playtest acceleration, cornering, drifting, dash cooldown, camera tracking, and collisions in Studio. Use a two-client test to check spawning and replicated movement.
