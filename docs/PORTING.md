# Project Totengraeber (`BJ3`) — Porting & Verification Log

- **Data staging** (`tools/games.py` `digisounds=True, adlibsfx=True`, `tools/stage.py`): `toten-p2final.zip`, `GAMEMAPS.BJ3` MD5 `3f552e9d`, `Wolf3D.pal`, 138 walls, 436 sprites (`Data/GraphicMaps/BJ3.txt` mapped onto Wolf3D-TC's stock sprite names), **132 VGAGRAPH pictures (`BJ3V0003`..`BJ3V0134`)**, **27 IMF music tracks (`Music/BJ3MUS00.wlf`..`26.wlf`)**, **46 digitized VSWAP PCM WAVs at 7042 Hz (`Sounds/BJ3/digi00.wav`..`digi45.wav`)**, and **87 OPL2-rendered AdLib SFX WAVs (`Sounds/BJ3/adlib000.wav`..`adlib086.wav`)**.
- **Ported & verified against `totengraeber-src.zip:totengraeber.pk3` (`actors/totnazis.txt`, `actors/totstatics.txt`, `actors/totweapons.txt`, `xlat/toten.txt`) and DOS `TOTEN.EXE`**:
  - `SNDINFO.BJ3` & `SndSeq.txt`: per-game `bj3/*` sound definitions verified against `VSWAP.BJ3` PCM waveforms (0.80–0.98 cross-correlation against ECWolf's `DS*` WAVs and Wolf3D 1.4 `WolfDigiMap`), including `bj3/gatlingjam` (`digi14`), 5-entry `$random bj3/ambient` (`digi26/30/36/37/45`), 7-entry `$random bj3/death1` (`digi12/13/34/35/40/41/42`), `BJ3DOOR` (`Door 11`), and `BJ3PUSHWALL` (`Door 12`) via `TotengraeberExtension.DoorSound()`.
  - Custom enemies & bosses (`Scripts/Custom/Totengraeber.zs`, verified by `tools/check_bj3.py` with 0 mismatches): `Bj3SS` (100 HP), `Bj3Hans` (850/950/1050/1200 HP, `TotengraeberElevatorKey`), `Bj3Schabbs` (1550/2000/2500/3200 HP, 3-needle spread, `TotengraeberElevatorKey`), `Bj3MechaHitler` (1000/1440/2000/3000 HP) -> `Bj3Hitler` (500/700/800/900 HP, `YellowKey`), plus per-game stock subclasses (`Bj3Guard`, `Bj3Officer`, `Bj3Dog`, `Bj3Mutant`, `Bj3FakeHitler`, `Bj3Gift`, `Bj3Gretel`, `Bj3FatFace`) using `bj3/*` sounds.
  - Custom statics, pickups & mechanics: `TotengraeberBronzeKey`, `TotengraeberElevatorKey`, `TotengraeberHypo` (+2 HP up to 200), `TotengraeberAdrenaline` (1UP + 25 overheal up to 200), `Bj3ClipBox` (+16, green ammo box `POB3 A` on tiles 63 & 74), `TotengraeberRedLamp` (red ceiling light `POB2 C` on tile 64), `Bj3Knife` / `Bj3Pistol` / `Bj3MachineGun` / `Bj3Chaingun` (max 150 clip, Gatling 2-in-256 jam chance), `Bj3RandGuard` (`RandomSpawner` on tile 124), `Bj3AmbientSound` (spawned on Bunker 1–6), `P+L+E` and `Tab+K` cheats.

## Review 4 fixes (2026-12-02)
- Bunker ambience: tile 265 exists only in the ECWolf maps (one AmbientSound at 0,0 on map34–39), so the emitter is spawned on Bunker 1–6 (slots 33–38): random one of `DSAMBNT1`–`5`, non-positional, full volume, ECWolf timing (87 tics, 48/256); not re-spawned on savegame load.
- Dr. Schabbs fires three `Bj3Needle` at -5/0/+5 degrees from his own Missile state (ECWolf `TotenSchabbs`), replacing the old `WorldThingSpawned` respawn hack.
- `Bj3MechaHitler`'s Death spawns `Bj3Hitler` (ECWolf `TotenHitler`: 500/700/800/900 HP, gold key) using the TC's stock death sequence; the old stock-Hitler swap is gone.
- Tile 74 -> `Bj3ClipBox` (xlat 74 -> ECWolf 92); the player's pistol is `Bj3Pistol` (`bj3/pistol`).

## Side-by-side DOS `TOTEN.EXE` vs `bjrowan-tc` verification (2026-12-02)

Compared live DOSBox Staging (`TOTEN.EXE`) against UZDoom (`bjrowan-tc`) across menus, status bar, weapons, cheats, doors, walls, statics, intermission, audio, and music, and fixed every discrepancy found:

### Fixes applied from the side-by-side audit
1. **Menus, backdrop & intermission**:
   - `FadeColor()` changed from `0x000000` -> `0x007171` (authentic DOS teal menu background).
   - `WindowColors()` calibrated to exact DOS pixels (`0x004141` fill, `0x005959` top/left shadow, `0x00B6B6` bottom/right highlight).
   - `MenuTexture()` mapped `M_MENU` -> `BJ3V0010` (removes stock Wolf3D red border behind `Options`), plus `PSYCH` (`BJ3V0134`), `W_PAUSE` (`BJ3V0133`), `M_SCNTRL` (`BJ3V0018`), `M_SCUSTO` (`BJ3V0027`).
   - Added [Language.txt](../Language.txt) with BJ3's 4 DOS skill names (`It's nap time.`, `Is that gun real?`, `Ready for action.`, `Engage and destroy!`).
   - `DrawBackdrop()` renders DOS VGA `0x1D` dark grey (`#383838`) for the gameplay viewport border and `GetPsyched`/`DeathCamMessage`, and teal (`#007171`) for menus.
   - Removed the `warning` intro hook (`BJ3V0088`) so the Phase 3 ending teaser no longer plays on startup.
   - `IntermissionColor()` set to `0x383838` (DOS dark grey matching `BJ3V0043..0084`), added [FontDefs.txt](../FontDefs.txt) defining `IntermissionFont` from BJ3's own `VGAGRAPH.BJ3` stencil font (`BJ3V0044..BJ3V0083`), and `Intermission.zs` overrides `Start()` to load BJ3's grey-suit BJ frames (`BJ3V0043`, `BJ3V0084`, `BJ3V0085`).
2. **Status bar (`DrawStatusBar`)**:
   - Fixed floor numbers to show full campaign numbers `1`–`41` and secret floors (`63, 71, 77, 80, 92, 81, 0`) instead of `slot % 10 + 1`.
   - Fixed ammo field to 3 digits (`BarNumber(sb, 26, 3, ...)`) so `150` renders cleanly.
   - Added the right-hand Bronze & Elevator key slots (`x=304`) alongside the left-hand Gold & Silver slots (`x=240`).
   - Added god-mode glowing-eyes portrait (`BJ3V0132`) and bottom alignment (`BARTOP = 158`, `y = 198`).
3. **Walls, doors & flats (`Data/TileCodes/BJ3.txt`, `Extension.zs`)**:
   - Removed wrong `0x33 { Flags = DoorFrame; }` and set `Frame = "BJ3/Wall0132", "BJ3/Wall0133";` (silver door tracks) on all door groups.
   - Fixed `0x66`/`0x67` rusty sewer door (`BJ3/Wall0068`/`0069`) and `0x62`/`0x63` locked elevator door (`BJ3/Wall0056`/`0057`).
   - Fixed wall tile `0x55` (46 map uses, e.g. Bunker 1 side walls): added to `Walls.Default` `Tiles = 0x01-0x41, 0x55;` with `BJ3/Wall0040`/`0041` (`Flags = Directional;`).
   - Added `0x40`/`0x41` walls, marked `0x19` `Directional`, and set Secret 4 (`Hollenhammer - Sewers`, slot 44) floor to olive `0x4D`.
4. **Sprites, weapons, pickups & enemies (`Scripts/Custom/Totengraeber.zs`, `Data/TileCodes/BJ3.txt`)**:
   - Fixed `Bj3Pistol` starting ammo bug (`Weapon.AmmoGive 0` + preserved `savedAmmo` in `PlayerEntered`, so Floor 1 starts with 8 bullets instead of 16).
   - Added `Bj3Knife` (plays `bj3/knife`) and fixed `toten_ple` (`P+L+E`) to grant and switch to `Bj3Chaingun` alongside `Bj3MachineGun`.
   - Fixed `TotengraeberTable` sprite (`WHGT B`, was standing guard `WBRN E`) and `Bj3ClipBox` sprite (`POB3 A` green ammo box, mapped to tile `63` [454 uses] and tile `74`).
   - Added `TotengraeberRedLamp` (`POB2 C -1 Bright`, mapped to tile `64` [483 uses], with red spotlight in `Lights.zs`).
   - Fixed `Bj3RandGuard` (tile 124) to drop `TotengraeberDeadGuard`/`SS`/`Officer`/`Mutant`/`Dog` directly (removing 5 broken `Bj3Dead*` classes).
   - Fixed Dog standing skills (`170`–`173` -> skill 3, `206`–`209` -> skill 4).
   - Subclassed stock pickups (`Bj3Clip`, `Bj3DogFood`, `Bj3PlateofFood`, `Bj3FirstAidKit`, `Bj3YellowKey`, `Bj3BlueKey`, `Bj3Cross`, `Bj3Chalice`, `Bj3Chest`, `Bj3Crown`) and `TotengraeberAdrenaline` (`bj3/bonus1up`) to play `bj3/*` sounds.
5. **Audio & Music (`SNDINFO.BJ3`, `MapInfo.txt`, `Extension.zs`, `tools/wolfdata.py`)**:
   - Fixed `tools/wolfdata.py:adlib_chunks()` which previously shifted the AdLib bank by +42 and dropped `adlib045..086` due to a single trailing `!ID!` chunk in `AUDIOT.BJ3` (chunk 259); now detects the exact PC-speaker/AdLib structural boundary and extracts all 87 AdLib SFX (`adlib000.wav`..`adlib086.wav`) cleanly.
   - Fixed `tools/wolfdata.py:_clamp_imf()` to detect Type-0 IMF tracks stored without a 2-byte length header (`BJ3MUS19.wlf` / `PACMAN.IMF`, 41,104 bytes) and wrap them as valid Type-1 `.wlf` trimmed before the MUSE tag footer.
   - Audited all 46 `VSWAP.BJ3` digitized sounds against ECWolf `DS*` waveforms and corrected every misassigned alias (notably MechaHitler/Hitler sight/death, Schabbs/Officer/Mutant deaths, Guard death `$random`, Slurpie, Dog attack, Switch, Machinegun/Gatling pickup).
   - Pointed all 48 maps in `MapInfo.txt` and `TotengraeberExtension.Music()` to `AUDIOT.BJ3`'s own 27 IMF tracks (`Music/BJ3MUS00.wlf`..`26.wlf`), restoring BJ3's 7 custom/replaced tracks (`DUNGEON`, `HEADACHE`, `POW`, `FUNKYOU`, `VICMARCH`, `XTIPTOE`, `XJAZNAZI`).

### Comparison screenshots (DOS left, UZDoom `bjrowan-tc` right)

| Screen / Map | Verification Notes | Comparison |
|---|---|---|
| Main Menu | Teal `#007171` backdrop, `#004141` recessed box, chrome/red `Options` (`BJ3V0010`), pistol cursor, teal controls strip | ![Main Menu](images/cmp_menu.png) |
| Skill Menu | Teal `#007171` backdrop, BJ3 DOS skill names (`It's nap time.`, `Is that gun real?`, `Ready for action.`, `Engage and destroy!`), BJ3 skill faces | ![Skill Menu](images/cmp_skill.png) |
| Get Psyched! | Dark grey `#383838` backdrop, chrome/red `Get Psyched!` (`BJ3V0134`), red loading bar, grey HUD | ![Get Psyched](images/cmp_psyched.png) |
| Paused | Chrome/red `Paused` (`BJ3V0133`) over live Floor 1 combat room | ![Paused](images/cmp_pause.png) |
| Intermission | Dark grey `#383838` backdrop, BJ3 `IntermissionFont` (`BJ3V0044..0083`), grey-suit BJ (`BJ3V0043/0084/0085`) | ![Intermission](images/showcase_intermission.png) |
| Weapons (Knife / MG / Gatling) | Authentic BJ3 weapon viewmodels & HUD icons across all 4 slots | ![Knife](images/cmp_weapons_knife.png) ![MG](images/cmp_weapons_mg.png) ![Gatling](images/cmp_weapons_cg.png) |
| Floor 1 Start (`Sewer Access 1`) | Mossy walls, olive ceiling, dark grey `#383838` border, 8 starting bullets, grey HUD | ![Floor 1 Start](images/cmp_f01_start.png) |
| Floor 1 Rusty Door & Full HUD | Rusty door `0x66` (`Wall0068/0069`), silver track `Wall0132/0133`, `P+L+E` (`200%`, `150` ammo, Gatling), `Tab+K` (4 key slots), god-mode eyes | ![Floor 1 Door & HUD](images/cmp_f01_door_hud.png) |
| Floor 14 (`Daemmerung 2`) | Walls, cyan ceiling, `FLOOR 14` (full floor number), grey HUD | ![Floor 14](images/cmp_f14.png) |
| Floor 34 (`Bunker 1`) | Cyan lamp, elevator `0x64`, pipe walls `0x19`, solid brown handrail side walls `0x55` (`Wall0040/0041`), `FLOOR 34` | ![Floor 34 Bunker 1](images/cmp_f34_bunker.png) |
| Floor 40 (`Schabbs' Office`) | Office walls, props, `FLOOR 40` | ![Floor 40 Schabbs Office](images/cmp_f40_schabbs.png) |
| Enemies & Bosses Showcase | Authentic BJ3 Guard, Officer, Mutant, Dog, Hans, Schabbs, MechaHitler, Hitler, plus custom Table/ClipBox/RedLamp | ![Enemies](images/showcase_enemies.png) ![Bosses](images/showcase_bosses.png) ![Custom Actors](images/showcase_custom_actors.png) |
