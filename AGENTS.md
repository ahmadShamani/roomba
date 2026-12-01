# Working on ROOMBA

Use this checkout and the checked-in Rojo project. Build from the repository root. Keep arena geometry and vacuum models procedural.

- Server modules own physics, dash timing, balloon positions, hits, eligibility, rewards and purchases. Clients send stick direction and action intent.
- Keep movement and round tuning in GameConfig and balance visual reach against WeaponConfig. Cosmetic choices must preserve gameplay stats.
- Keep camera, input, menus and transient effects client-side. Support touch steering and dash without requiring another action.
- After changes, build the place with Rojo, compile the Luau files, and run the reward checks. Movement and multiplayer changes also need the Studio checks in README.md.
