# Original Takis Feature Port

Target: `Aquastub/soap-yar-takis`
Source: `Aquastub/The-Original------TakisTheFox-Recontinued`

This port keeps SoapYar's loader, shared character tables, hook/event architecture, and Soap character intact. Original Takis behavior is to be migrated into the existing Takis implementation rather than loading the legacy mod wholesale.

## Compatibility constraints

- The source mod uses `p.takistable`; SoapYar uses `p.soaptable` for shared state.
- The source loader is a root-level `init.lua` with a legacy numbered file tree. SoapYar loads files from `src/init.lua` in dependency order.
- SoapYar's build packages only `src/` into the PK3.
- Source and target asset trees are not path-compatible: source assets live at the archive root, while target assets are under `src/`.
- Both projects define Takis behavior. Do not load the old thinkers alongside the new thinkers, as that would duplicate hooks and conflict over player state.

## Port checklist

- [x] Audit source-only gameplay systems and map each to the current Takis/SoapYar API.
- [x] Stage 1: add guarded original Takis compatibility constants, transformation IDs, hurt-message IDs, and combo-rank progression in `src/Lua/Character/TakisInclude/legacy.lua`; load it before the Takis include modules.
- [x] Stage 2 foundation: restore the original Takis no-ability flags (`WAVEDASH`, `SHOTGUN`, `SHIELD`, `TRANSFO`), the `MOBILETAUNT` alias, and the original `NOABIL_SPIN` / `NOABIL_ALL` composites. Restore original taunt distance and taunt flag constants.
- [x] Stage 2 asset preparation: import the original shotgun character sprites, projectile sprites, monitor sprites, HUD patch, and three shotgun sound effects into the target PK3 source tree.
- [x] Stage 2 object groundwork: register the shotgun weapon/projectile and monitor/icon object types, states, sprite slots, and sound IDs in the target character include modules.
- [x] Stage 2 gameplay (first playable slice): add SoapYAR-native shotgun state, pickup activation, attached weapon model, five-pellet firing, cooldown, and missile projectile spawning.
- [ ] Stage 2 gameplay follow-up: port the original full spread/chaingun behavior, projectile hit effects and boss/player handling, dropped weapon physics, forced/golden monitor mapthing variants, and transformation cleanup/visuals.
- [ ] Port achievements and save/config behavior using SoapYar's client-save conventions.
- [ ] Port taunts and taunt interactions through `SoapTaunt_AddTaunt` and the current taunt wheel.
- [ ] Port HUD, combo, boss title, and menu features using the current HUD/MenuLib interfaces.
- [ ] Import required graphics, sprites, sounds, music, flats, textures, maps, and skins into `src/`, preserving archive-relative paths expected by the Lua code.
- [ ] Audit compatibility integrations (PTSR, ZE2, kart, NiGHTS, and other optional addons) and guard unavailable APIs.
- [ ] Run the PK3 workflow and test character selection, single-player, multiplayer, bosses, maps, save/load, and optional integrations.

## Progress notes

- The target already implements core Takis movement such as clutch and hammer-blast behavior; these systems should be extended rather than duplicated.
- The original shotgun, heart-card, and crate modules depend on legacy helpers and object definitions, so they need dependency-by-dependency migration rather than direct inclusion.
- The target's no-ability enum initially omitted several original Takis flags; these are now restored as additional bits without changing the existing SoapYAR flag positions.

## Initial audit

- Source tree: 1,814 tracked files.
- Destination tree: 1,600 tracked files.
- Destination already has separate Soap and Takis character implementations, shared hook infrastructure, a shared taunt wheel, and a PK3 build workflow.
- The original source has a separate legacy loader and a larger collection of standalone graphics/audio/map assets. A direct file copy is not a safe port.


### Shotgun asset import

Imported from the original project into the target build tree:

- `src/Sprites/Shotgun/` (weapon sprites)
- `src/Sprites/Shotgun/Shot/` (projectile sprites)
- `src/Sprites/Shotgun Monitor/` (monitor sprites)
- `src/Sounds/Shotgun/` (three sound effects)
- `src/Graphics/TA_SHOTGUNSH.lmp` (shotgun HUD patch)

These assets are staged only; the original shotgun Lua implementation is not enabled yet. Its hooks call legacy helpers and object definitions that must be ported or adapted before loading it safely.


### Shotgun object registration

The target now registers the original shotgun sprite slots, weapon and projectile mobjs, the standard shotgun monitor/icon state chain, and the three shotgun sound IDs. The monitor icon action creates a dropped shotgun pickup. These definitions are groundwork, not a complete playable port: the legacy activation/transformation and projectile collision hooks still depend on old Takis state fields and helper functions and remain deliberately unloaded until adapted to SoapYAR's shared `p.soaptable` architecture.


### Shotgun gameplay slice

The target's shared player table now carries shotgun state. Collecting a dropped shotgun as Takis activates the transformation; the weapon model follows the player; pressing the use input fires a five-projectile spread with a short cooldown and recoil. The firing input is gated by the shotgun no-ability flag and suppresses clutch/hammer activation while transformed. Projectiles use the target's missile object type and inherit the player's momentum.

This is an initial playable slice, not feature parity: the original 10/13-pellet spread variants, chaingun mode, enemy/boss gib effects, player-vs-player rules, weapon ragdoll/drop behavior, golden monitor mapthing args, and full transformation exit/visual cleanup remain to be ported and tested. No successful engine build or in-game test has been confirmed yet.


### Shotgun parity follow-up

- Added a target-native projectile impact hook with owner filtering and damage against shootable objects.
- Added the original golden monitor variant, including the two mapthing argument bits (golden and forced).
- Added a detached weapon breakaway/ragdoll state and lifetime handling.

Still outstanding: original enemy/player gib and boss explosion presentation, original hitscan trail/ghost effects, full transformation lifecycle and forced-mode semantics, and runtime verification. The target port deliberately uses simpler impact damage rather than importing the original's helper-heavy combat effects, which are not present in SoapYAR.

- Added an additive, randomly tinted projectile trail using short-lived ghost sprites.


### Shotgun lifecycle hardening

- Added player-death cleanup for the shotgun transformation. The attached weapon is removed directly (without triggering the breakaway ragdoll path), and the shared player-table flags, cooldown, shot timer, and transformation bit are reset.
- CI has passed for the previously pending golden-monitor, ragdoll, projectile-trail, and documentation commits. This confirms the package builds, not that the gameplay has been runtime-tested in SRB2.


### Heart-card foundation

- Imported the original heart-card sprite lumps and added the MT_TAKIS_HEARTCARD collectible with paper-sprite rendering, rotation, floor bobbing, and a lifetime for spawned cards.
- Added a shared heartcards health value to SoapYAR's player table (maximum six) and a target-native TakisHealPlayer helper for one-point, full, and damage operations.
- Takis can collect a heart card after its brief spawn grace period when not already at full heart-card health.
- This is a first gameplay foundation, not full parity: original HUD animations, heart particle effects, combo reward behavior, and mapthing respawn rules still need porting. The imported sprite assets and Lua build have not yet been runtime-verified in-game.


### Heart-card presentation follow-up

- Added the original character-specific visibility behavior: heart cards are hidden for non-Takis display players.
- Added optional pink sparkle particles when the engine provides the original sparkle object.
- Restored the floor-impact bounce and landing sound, with a guard for builds where that sound is unavailable.
- Pickup healing remains limited to the shared heart-card health counter. Original combo rewards and map-item respawn policy still require integration with target-native combo and item-respawn systems.


### Heart-card mapthing initialization

- Preserved mapthing-origin tracking and the original ambush option behavior: ambush cards remain suspended, while ordinary map-placed cards retain gravity.
- Kept the collectible's DoomEd number unset for now. The original number is not declared in the heart-card object module itself, and assigning an unverified number could collide with another map object. A verified map-editor ID and respawn behavior are still pending.


### Crate foundation

- Imported the original heart-crate, small-crate, and big-crate sprite patches.
- Added the original crate family with the verified source map-editor IDs (7003, 7005, and 7006), health, dimensions, and solid/shootable behavior.
- Added a safe crate break state and heart-crate healing for Takis using the target's shared heart-card health helper.
- The original camera-culled 3D crate shell, full gib burst, quake, and multiplayer respawn behavior are not yet ported; those depend on legacy camera/effect helpers and will be adapted separately.


### Crate rendering and break effects

- Added native 3D crate rendering from six paper-sprite planes, covering heart, small, and big crate variants. Plane objects are non-solid and cleaned up when the parent is removed or destroyed.
- Imported the remaining crate top/bottom patches and all eight original crate-gib patches.
- Added an eight-piece paper-sprite burst on crate destruction without depending on the source mod's missing legacy gib helper.
- The source's camera-frustum culling and camera-specific quake remain intentionally omitted; the port uses always-present 3D planes to avoid a hard dependency on its camera subsystem.


### Heart-crate respawn

- Restored the original heart-crate multiplayer/splitscreen respawn option using the engine's `respawnitem` and `respawnitemtime` cvars.
- Respawn timers are tagged on their own thinker path, preserving the crate's location and angle without changing ordinary `MT_THOK` objects.
- Crate death sounds now prefer the original Takis crate-break sound when it is available, with an engine sound fallback.


### Crate impact and sound

- Ported the source crate impact response to the target's shared player state: ends an active dive/hammer sequence, restores the jump flags when the attacker is airborne, and triggers SoapYAR's native quake effect when available.
- Imported and registered the original `DSTAKCBK.ogg` crate-break sound instead of relying on an unrelated fallback sound.


### Achievement compatibility foundation

- Registered the original achievement IDs and metadata (22 entries), including single-player, multiplayer, and secret flags.
- Added a SoapYAR-native `TakisAwardAchievement` entry point and shared per-player achievement bitfield, with mode checks, duplicate prevention, local unlock notification, and sound.
- This is deliberately a foundation rather than full achievement parity: the source's local-file save/load protocol, trophy actor, Steam-style HUD queue, and multiplayer broadcast presentation still need to be adapted to SoapYAR's persistence and HUD systems.


### Achievement persistence

- Added a local achievement save file at `client/summa.dat`, matching the original mod's storage location.
- Loads the local player's bitfield once after the shared player table is initialized.
- Saves immediately after a local achievement unlock; remote players' progress is not written to the local file.
- File I/O is guarded so environments without `io.openlocal` continue to run without persistence rather than failing.
- Full trophy/HUD presentation and online broadcast are still outstanding.


- Added original achievement icon patch identifiers and scale metadata to the registry.
- Added multiplayer achievement announcements and notification sounds when an achievement is awarded.
- The icon patch assets themselves and the full animated achievement HUD/trophy effect are not yet imported.

- Connected the shotgun transformation to the original `ACHIEVEMENT_BOOMSTICK` award.

- Imported 18 original achievement icon patch assets under `src/Graphics/Achievements`.
- Added a compact per-player unlock banner using those icon patches; queued unlocks display sequentially.
- The original 3D trophy/confetti actor remains unported.

- Added the original Takis trophy pop-up effect and confetti burst using the imported `TKFT` sprite frames.

- Imported and registered the original achievement-unlock sound (`DSACHERN.ogg`); unlock notifications now use it.

- Restored the original Clutch Spam achievement trigger: five consecutive badly timed clutch attempts award `ACHIEVEMENT_CLUTCHSPAM`.

### Metal detector

- Imported all nine original metal detector sprite lumps.
- Added the map object with its original DoomEd number (7004), dimensions, alarm sound, and touch behavior.
- Added a 3D ray-sprite frame, warning plate, and flashing alarm assembly.
- The detector cancels the shotgun transformation and reacts to machine/other metal-bearing players; it does not yet reproduce the original camera-based visibility culling.

### Punching dummy

- Imported the original `TMIST1` sprite and restored the map object (DoomEd 7007).
- Added the dummy's knockback/return-to-spawn movement, flash/recovery cycle, unique palette colors, and optional linedef execution on hit.
- The original dummy's separate metal-gib effect is not included yet.


### Afterimage and dummy compatibility follow-up
- Added the original `MT_TAKIS_AFTERIMAGE` non-interactive actor contract for visual helpers that copy player sprite/frame data onto an afterimage.
- Made the punching dummy's recovery flash duration safe when the original global `flashingtics` tuning value is not defined by the target project; it falls back to a short 8-tic base duration before the original quarter-duration scaling.


### Punching dummy hardening
- Reused the guarded dummy recovery duration during spawn initialization as well as on its flash state, avoiding an undefined legacy-global access in projects that do not expose `flashingtics`.


### One-shot gameplay events
- Ported the Takis Fire Flower kill reward: fire-shield kills restore one heart charge when the player is below the cap.
- Restored a lightweight spikeball death burst and death sound. The old dust helper dependency was replaced with standalone particles compatible with the target.
- Other original event hooks (emblem, token, NiGHTS drone, and quit-save behavior) remain under review because their original state/HUD/save APIs differ from the target.


### Afterimages
- Added a short-lived Takis afterimage actor with copied sprite, color, scale, frame, offsets, and pitch/roll presentation.
- Connected it to the existing clutch/afterimage movement flag, spawning at a limited rate with a small per-player cap and fade-out.


### Bumper gimmick
- Added the original Takis bumper object, with four-hit durability, progressive damage colors, player rebound, and wall-bounce response.
- The source's kart-specific and custom slope helper calls were omitted because those systems are not present in the target; the core bumper interaction is retained.


### Broly Ki effect
- Added the original `MT_TAKIS_BROLYKI` object as a short-lived, player-following subtractive aura using the original Takis sprite sheet and color.
- Added `TakisSpawnBrolyKi(p, me)` as the guarded spawn helper. The visual object and lifecycle are ported; the source project's external trigger/ability that requests the effect is not yet connected because it depends on its old player-state flow.


### Bomb / SPB gimmick
- Ported `MT_TAKIS_BOMBLMAO`: Takis kart-style sprite, steering and vertical pursuit, distance-based rubberband acceleration, turn smoothing, rolling, ghost trail, spectator away-view camera, enemy/boss hits, and lethal contact with its selected player target.
- Target selection adapts the original ranked kart scoreboard behavior to SoapYAR: it chooses the living non-owner player with the highest score, and falls back to the owner in single-player. An explicit target can be supplied.
- Added `TakisSpawnSPB(owner, target, x, y, z)` as the spawn entry point.
- The target project does not expose the original kart scoreboard, drift-color helper, wind-line effects, or kart sound IDs. The port substitutes score-based selection and a neutral color/ghost trail; kart-specific speed/physics and audio polish remain approximations.


### Emblem and token event rewards
- Emblem collection by Takis now spawns the original floating-note burst, plays the collection sound, and increments the adapted clutch combo with a short combo grace timer.
- Token collection by Takis broadcasts the happy-face feedback timer to all players, matching the original global status-face reaction.
- SoapYAR does not currently expose the original status-face HUD, so `tokenhappytime` is retained as a timed shared-player signal rather than drawing the old face widget.


### Event and persistence follow-ups
- Added the original NiGHTS egg-capsule display offset fix to avoid z-fighting.
- Added a quit-time local achievement save using the existing `TakisSaveAchievements` helper. This intentionally saves only the ported achievement bitfield; the source mod's broader legacy settings file is not compatible with SoapYAR's player table.


### Event and achievement eligibility hardening
- Emblem collection now removes its attached soda display child before spawning the reward burst, preventing an orphaned visual object.
- Achievement awards now reject tutorial/no-ability players, matching the original award function while guarding the optional legacy tutorial global.

- Restored the **Takis Fest** trigger: each active Takis player is awarded the multiplayer achievement when six or more non-spectating Takis players are present.

- Fire Flower defeat events now also extend an active Takis combo, in addition to the existing Fire Flower shield heart-charge reward.

- Starposts now provide the original Takis heart refill and active-combo extension rewards. Rewards are tracked separately per player and per post; the original Pongler first-touch presentation and item-respawn bookkeeping remain target-specific follow-up work.

- Starpost first-touch feedback now spawns the original-style rotating/scaling Pongler marker, with its sprite and sound assets imported. The legacy HUD menu-text animation is not copied because SoapYAR uses a different HUD system.

- Corrected the SPB's target-hit damage call to pass a damage amount and the instakill damage type in their proper argument positions. This was a code-level compatibility correction; in-game collision behavior still needs runtime validation.


### Boss encounter HUD
- Added `TakisInclude/bosshud.lua` and loaded it from Takis initialization.
- Tracks visible living `MF_BOSS` encounters per Takis player, updates the tracked boss when another visible encounter becomes relevant, and responds to boss damage/death.
- Draws a compact boss name and health bar using the target HUD API; no source boss-card art or original title-card animation has been ported yet.
- This is a functional compatibility implementation, not a byte-for-byte recreation of the original SA-style boss-card presentation. Build/runtime verification remains pending.


### Takis character skin definition
- Restored the original `Skins/Takis/S_SKIN.txt` definition at `src/Skins/Takis/1_SSKIN/S_SKIN`, preserving the original `takisthefox` identity, character flags, colors, movement parameters, double-jump ability, dimensions, and sound assignments.
- The target branch already contains a substantial Takis sprite set under `src/Skins/Takis/2_Sprites`; the remaining source-only frames and supplementary sprites still need to be reconciled before calling the skin asset port complete.


### NiGHTS free-roam compatibility
- Added a SoapYAR-native `Takis_NiGHTSFreeroam(p)` entry point and isolated thinker state under `p.soaptable`.
- Ported the temporary free-flight timer, sparkle trail, transform cooldown, drone exit, and timeout-to-NiGHTS-fall behavior with guards for optional NiGHTS actors.
- Loaded the module from Takis initialization. It does not replace the normal NiGHTS thinker or duplicate the legacy Takis hooks.
- This is a clean adaptation of the optional free-roam behavior credited in the source README to BuggieTheBug; no source Lua file was copied. Runtime validation in SRB2 remains pending.


### Happy Hour controller foundation

- Added a SoapYAR-native shared `HAPPY_HOUR` state table and the `HH_Reset`, `HH_CanDoHappyStuff`, and `GetHappyHourMusic` compatibility entry points.
- Map-header music/no-music settings are read safely, and map changes reset the controller state.
- Added guarded PTSR state mirroring when its optional public globals are available, plus NetVars synchronization for the shared controller fields.
- Loaded the controller from Takis initialization.
- This is only the controller/configuration foundation: the original map trigger and exit objects, checkpoint/exit sequence, music transitions, and HUD/presentation are not ported yet. Build and SRB2 runtime verification remain pending.
