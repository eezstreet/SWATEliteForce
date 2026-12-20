# SWAT: Elite Force — Suspect Mode

A multiplayer-focused spinoff of **[SWAT: Elite Force (SEF) v7.2](https://github.com/eezstreet/SWATEliteForce)** that adds playable **Suspect Mode** in CO-OP, introduces a **First Aid Kit** for reviving and healing SWAT officers, adds **GameSpy-free LAN server discovery**, and fixes several longstanding SWAT 4 and SEF bugs.

> **Base Mod:** This project builds directly on **SWAT: Elite Force v7.2**. For full documentation of base SEF gameplay features, campaigns, equipment, compatibility, and general installation, see the [official SWAT: Elite Force repository](https://github.com/eezstreet/SWATEliteForce) (and the included `ALLCHANGES.md`, `CHANGELOG.md`, `FAQ.md`, and `MULTIPLAYER.md`).

---

## What's New

### Playable Suspect Mode (CO-OP)
Players can join the **Suspects** side in CO-OP multiplayer (both server hosts and connecting clients) and take direct control of AI suspects on the map:

* **Suspect Selection & Takeover:** Choose from available AI suspects in a third-person preview camera showing their weapon/equipment info and on-screen key hints. Taking control seamlessly preserves the suspect's current health, position, and loadout.
* **Respawn & Camera Flow:** After a controlled suspect is killed, incapacitated, arrested, or surrendered, the camera holds on them for 10 seconds before returning to suspect selection. A 30-second respawn cooldown applies, and as long as any suspect remains alive, suspect players stay on suspect cameras rather than seeing SWAT helmet cams.
* **Suspect Actions (rebindable in Controls):**
  * **Lock / Unlock Doors** (default `B` / Check Lock): Lock or unlock doors directly while controlling a suspect.
  * **Surrender** (default `K`): Drop your weapon, kneel with your hands up, and hand the suspect back to AI control—**halving your respawn timer**. Once arrested by SWAT, the arrest feed credits the player who surrendered.
* **Tactical Authenticity & Rules of Engagement:**
  * Controlled suspects react to non-lethal tools (flashbangs, stingers, CS gas, pepper spray, tasers), can be cuffed/arrested when stunned, and still require reporting to TOC when neutralized or arrested.
  * TOC and Sierra 1/2 (sniper/highground) radio chatter and subtitles are disabled for suspect players, while highground snipers correctly identify player-controlled suspects as suspects rather than officers.
  * Officers do not enter low-ready when aiming at player-controlled suspects.
  * AI suspects do not open fire on doors opened by player-controlled suspects.
  * Kill/arrest messages attribute player-controlled suspects without duplicate entries, and mid-mission objective completion popups are hidden while objectives remain tracked normally.

---

### New Equipment: First Aid Kit
A single-use tactical aid for SWAT officers, selectable in the loadout menu (shares key `6` with Pepper Spray—pressing `6` swaps between the two when both are carried):

* **Revive Downed Officers (10 s hold):** Bring a downed, incapacitated, or killed teammate back into the fight near their location (with safe same-room fallback positioning).
  * Revived officers return with whatever remaining ammo and tactical gear they had when downed—not a fresh full loadout.
  * Reviving an officer waives the unreported-downed-officer TOC penalty, while applying a **-10 point** mission score penalty per completed revive.
* **Heal Injured Officers (10 s hold):** Treat living, injured teammates to restore bodily health and clear limb injuries (arm recoil penalties, leg limp, aim error, and HUD damage indicators) **without** restoring body armor or helmet integrity.
  * The HUD reticle and heal prompt only appear when aiming at an actually injured officer.
  * Applies a **-5 point** mission score penalty per completed heal.
* **Custom Assets & Feedback:** Includes custom loadout preview and HUD reticle textures (`FirstAidKitTex.utx`), separate revive-loop, heal-complete, and revive-complete sound effects (`FirstAidKitSnd.uax`), additive 3rd-person multitool use animations, and kill-message toggle support for revive/heal chat announcements.

---

### Server & Multiplayer Improvements
* **GameSpy-Free LAN Server Browser:** Added a direct UDP LAN beacon (`SwatLANBeacon` on port `10487+`) and browser query client (`SwatLANQuery`), allowing hosted LAN servers to appear under **Join Game → LAN** without GameSpy initialization, patched DLLs, or internet access.
* **Expanded Admin Equipment Restrictions:** Heavy Kevlar armor, Heavy Ceramic armor, Door Wedges, and the Triple Wedge Pack can now be disabled in the server setup admin menu.

---

### Bug Fixes (SWAT 4 & SEF)
* **Collision Avoidance Crash:** Fixed `PawnCollisionHandler::IsCollisionRisk` Access Violation crashes (such as when moving over captured suspects or hostages).
* **Post-Revive AI `LineOfSightTo` Crash:** Guarded `HostageCommanderAction`, `HostageReactionToOfficersAction`, and `EnemyCommanderAction` against destroyed/unconscious pawns after a downed officer is revived.
* **Explosive Booby Traps Remaining Visible:** Fixed explosive door/world booby traps (and linked door trigger attachments) staying visible after being detonated by a grenade (e.g., flashbang) due to re-entrant damage handling and missing cleanup.
* **MP Loadout Empty Magazine Count (SEF):** Fixed the magazine/shell spinner occasionally showing blank when switching weapons in the multiplayer lobby (which caused players to spawn with only 1 magazine).
* **MP Lobby "Team Status" Alignment:** Fixed the Team Status panel shifting to the right and truncating player names in the multiplayer lobby.
* **Sniper Viewport Exit Bug:** Fixed officers losing their HUD reticle and world interaction after releasing control of Sierra 1/2.
* **Floating / Orphaned Weapons & Equipment:** Fixed killed suspects' weapons hovering in midair for suspect players and revived officers' equipment remaining visible on the ground where they fell.
* **Miscellaneous Polish:** Fixed door lock check phrasing (`unlocked` instead of `not locked`), red damage overlay lingering after suspect death, revived officer camera occasionally sticking to a spectated teammate, and initial suspect selection instructions disappearing after the mission intro.

---

## Installation & Building from Source

1. **Base SEF Setup:** Follow the [SWAT: Elite Force installation & source build instructions](https://github.com/eezstreet/SWATEliteForce#building-from-source) to place this mod folder inside your SWAT 4 directory alongside `Content` and `ContentExpansion`, and install the base SEF content assets into `Content/`.
2. **Mod Assets:** The custom First Aid Kit assets (`Content/Textures/FirstAidKitTex.utx` and `Content/Sounds/FirstAidKitSnd.uax`) are already included in this repository.
3. **Compile & Run:**
   * Run `CompileSource.bat` to compile the UnrealScript packages into `System/*.u`.
   * Run `GenerateMD5.bat` before distributing or hosting multiplayer sessions so package checksums match across clients.
   * Launch the game via `LaunchSEF.bat`.
   * For GameSpy-free LAN discovery, allow UDP port `10487` through Windows Firewall on the host if prompted.

---

## License & Credits

* Built on **SWAT: Elite Force v7.2** by eezstreet and contributors (see [CREDITS.md](CREDITS.md)).
* Licensed under the **GNU General Public License v2** (see [LICENSE.md](LICENSE.md)).
