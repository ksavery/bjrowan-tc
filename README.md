# BJ Rowan TC (Project Totengräber)

**Project Totengräber** (Phase II / Final, 1999–2000), BJ Rowan's landmark 48-level total conversion of Wolfenstein 3D, playable in UZDoom as a mod for AFADoomer's [Wolf3D TC 3.0](https://github.com/AFADoomer/Wolf3D-TC-3.0).

**Quick links:** [Story & Features](#story--features) · [How it fits together](#how-it-fits-together) · [Setup on Windows](#setup-on-windows) · [Setup on Linux](#setup-on-linux) · [Screenshots](#screenshots) · [Options & Controls](#options-controls--cheats)

<table>
<tr>
<td width="50%"><img src="docs/images/bj3-title.png" alt="Project Totengraeber title screen"></td>
<td width="50%"><img src="docs/images/bj3-credits.png" alt="Project Totengraeber credits screen"></td>
</tr>
<tr>
<td align="center"><sub>Title screen (BJ Rowan, 2000)</sub></td>
<td align="center"><sub>Credits screen</sub></td>
</tr>
<tr>
<td><img src="docs/images/tc-sewer1.png" alt="Floor 1: Sewer Access 1"></td>
<td><img src="docs/images/tc-schabbs.png" alt="Floor 40: Schabbs' Office"></td>
</tr>
<tr>
<td align="center"><sub>Floor 1 — <i>Sewer Access 1</i></sub></td>
<td align="center"><sub>Floor 40 — <i>Schabbs' Office</i></sub></td>
</tr>
</table>

---

## Story & Features

> *Allied intelligence uncovers maps linking six German fortresses — Sturmwind, Shattenspender, Daemmerung, Eisenschwert, Hollenhammer, and Dolchteufel — interconnected by World War I-era tunnels, secret bunkers, and laboratories tied to Dr. Schabbs' sinister "Totengräber" (Gravedigger) project...*

Built on top of AFADoomer's Wolf3D TC `GameExtension` API, **BJ Rowan TC** brings **Project Totengräber** to UZDoom:

- **All 48 levels** — 41 seamless campaign floors (`Sewer Access 1` through `Dolchteufel - Executive Level`) plus 7 secret floors (`Shattenspender - Cellars` through `Contemporary Insanity`) with authentic progression, secret exits, par times, music assignments, and per-floor Wolf3D VGA palette ceiling colors.
- **Custom keys, doors, bosses, cheats & pickups** — Bronze Key and Elevator Key (Hans and Dr. Schabbs drop the Elevator Key instead of the gold key; Hitler drops the gold key, as in Executor's ECWolf Classics port), Adrenaline Hypos (`+2` HP up to 200), Adrenaline 1UPs (`+25` HP overheal up to 200), raised 150-round clip ammo capacity, authentic Gatling Gun jam (2-in-256 per firing cycle; you lose the gun), Dr. Schabbs' 3-needle spread attack, authentic DOS `P+L+E` emergency cheat & `Tab+K` all-keys debug cheat, custom statics/gurneys/corpses using authentic `VSWAP.BJ3` art, and authentic 4-skill boss HP tables.
- **Authentic DOS presentation** — Original `VGAGRAPH.BJ3` title, PG-13 advisory, credits, menu graphics, *Read This!* articles, and teal/cyan DOS menu styling.
- **Its own sounds** — Project Totengraeber's digitized sounds (7042 Hz, from `VSWAP.BJ3`, including the Gatling Gun jam) and OPL2 AdLib effects, in BJ3's own slots (`SNDINFO.BJ3`).
- **Optional modern enhancements** — Dynamic lights on by default (Cyan Ceiling Lamps and Light Bulbs get their own downward light; the TC's ceiling lights, chandeliers and floor lamps keep theirs), plus live **Distance Shading** and **Field of View** sliders in TC Options.

---

## How it fits together

Three pieces make up a working install. This repo is only the second one:

| Piece | Where it comes from | Built into |
|---|---|---|
| **The Wolf3D TC** (the base game) | AFADoomer's repo (with `GameExtension` hooks), cloned next to this one | `run/Wolf3D-TC.ipk3`, loaded as the IWAD |
| **The BJ Rowan mod** (this repo) | this repo | `run/Totengraeber.pk3`, loaded on top of the TC |
| **The game data** | your own free copy of `toten-p2final.zip` (Wolf3D.net) | `VSWAP.BJ3`, `GAMEMAPS.BJ3`, `MAPHEAD.BJ3`, plus `run/Totengraeber-data.pk3` |

No copyrighted game data is stored in this repository.

```
some-folder/
├── Wolf3D-TC-3.0/            ← the TC (branch areyep-dev)
└── bjrowan-tc/               ← this repo
    ├── run/                  ← the game folder (not in git; created during setup)
    │   ├── VSWAP.BJ3  GAMEMAPS.BJ3  MAPHEAD.BJ3  …
    │   ├── Totengraeber-data.pk3  ← VGAGRAPH pictures & articles
    │   ├── Wolf3D-TC.ipk3         ← built from ../Wolf3D-TC-3.0
    │   └── Totengraeber.pk3       ← built from this repo
    ├── Scripts/ Data/ ZScript.zs …
    └── tools/ docs/
```

---

## Setup on Windows

### What you need

| Tool | Used for | Where to get it |
|---|---|---|
| [UZDoom](https://github.com/UZDoom/UZDoom) 5.x | the engine (requires ZScript 5.0) | release zip; put `uzdoom.exe` on `PATH` or set `$env:UZDOOM` |
| Git | cloning the TC and this repo | [Git for Windows](https://git-scm.com/download/win) |
| Python 3 (3.11+) | staging and building | [python.org](https://www.python.org/downloads/); run as `py` |
| Pillow | exporting VGAGRAPH pictures | `py -m pip install pillow` |

### Steps

```powershell
git clone -b areyep-dev https://github.com/ksavery/Wolf3D-TC-3.0.git
git clone https://github.com/ksavery/bjrowan-tc.git
cd bjrowan-tc
```

Put your `toten-p2final.zip` in your Downloads folder, stage it (`tools\stage.py` finds it, copies the `*.BJ3` files into `run\` and builds `run\Totengraeber-data.pk3`), then build and run:

```powershell
py tools\stage.py --source $HOME\Downloads
```


```powershell
py tools\build.py
uzdoom -iwad run\Wolf3D-TC.ipk3 -file run\Totengraeber.pk3 run\Totengraeber-data.pk3 run\VSWAP.BJ3 run\GAMEMAPS.BJ3 run\MAPHEAD.BJ3
```

---

## Setup on Linux

### What you need

| Tool | Used for | Where to get it |
|---|---|---|
| [UZDoom](https://github.com/UZDoom/UZDoom) 5.x | the engine | distro package, AUR `uzdoom-bin`, or `UZDOOM=/path/to/uzdoom` |
| `git`, `bash`, `python3` | cloning, scripts and building | your distro |
| Pillow | exporting VGAGRAPH pictures | `python-pillow` or `pip install pillow` |

### Steps

```bash
git clone -b areyep-dev https://github.com/ksavery/Wolf3D-TC-3.0.git
git clone https://github.com/ksavery/bjrowan-tc.git
cd bjrowan-tc

# Stage your toten-p2final.zip (exports all 91 VGAGRAPH PNGs + articles)
python3 -I tools/stage.py --source ~/Downloads

# Build and play
python3 -I tools/build.py
tools/play.sh
```

Headless smoke test (jump to any floor 0–47 with `+totengraeber_startmap`):

```bash
tools/headless.sh 15 +totengraeber_startmap 0 +map Level +wolfmod_test smoke
```

---

## Screenshots

### Dynamic Lights & Distance Shading, before and after

Toggle live from **Options → Wolf3D TC Options**:

<table>
<tr><th width="50%">Dynamic Lights On (default)</th><th width="50%">Dynamic Lights Off (classic)</th></tr>
<tr>
<td><img src="docs/images/set-lights-on.png" alt="Dynamic Lights On"></td>
<td><img src="docs/images/set-lights-off.png" alt="Dynamic Lights Off"></td>
</tr>
</table>

<sub>Floor 1 — Sewer Access 1. With dynamic lights on, the lamps light the floor and walls around them and the rest of the room is shaded a little darker; off is the classic look, with the light pools painted into the lamp art.</sub>

---

## Options, Controls & Cheats

- **TC Options** (*Options → Wolf3D TC Options*):
  - **Use Dynamic Lights** (`g_dynamiclights`) — toggles dynamic point lights on lamps & bulbs and sector dimming.
  - **Distance Shading** (`totengraeber_shadestrength`, `0.0` brightest – `2.0` darkest).
  - **Field of View** (`fov`, `75`–`120`).
  - Full HUD, border, fizzle-fade, and compatibility options.
- **Useful keys**:
  - `F1` — in-game *Read This!* manual
  - `Use` (`E` / `Space`) — open doors, locked doors, and secret pushwalls
  - Classic Wolf3D cheats (when *Wolf3D-style cheats* is enabled in TC Options)

---

## What's in this repo

- **Mod source** (packed into `Totengraeber.pk3`): `ZScript.zs`, `Scripts/Totengraeber/` (`Extension.zs`, `Lights.zs`), `Scripts/Custom/Totengraeber.zs`, `Scripts/WolfModBase/`, `Data/TileCodes/BJ3.txt`, `Data/GraphicMaps/BJ3.txt`, `AnimDefs.BJ3.txt`, `MapInfo.txt`, `LockDefs.txt`, `MenuDef.txt`, `CVarInfo.txt`.
- **`tools/`**: building (`build.py`), launching (`play.sh`), and offscreen verification (`headless.sh`).
- **`docs/images/`**: title, credits, and in-game UZDoom screenshots.

---

## License

The mod and its tools (everything in this repo) are licensed under the [GNU General Public License v3.0](LICENSE).

That covers this repo only. The Wolf3D TC it plugs into is AFADoomer's under the MIT license, and the original *Project Totengräber* game data belongs to BJ Rowan (not included in this repo; you supply your own copy of `toten-p2final.zip`).

## Credits

- **Project Totengräber** (1999–2000) — BJ Rowan.
- **Wolf3D TC 3.0** — AFADoomer; see `Credits.txt` in the TC.
- **UZDoom** — the UZDoom team ([github.com/UZDoom/UZDoom](https://github.com/UZDoom/UZDoom)).
- **Wolfenstein 3D** — id Software.
