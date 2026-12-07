#!/usr/bin/env python3
"""Parity verifier comparing totengraeber.pk3 (enemies, weapons, ammo, player, statics) against bjrowan-tc."""

import argparse
import io
import re
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

ENEMY_PAIRS = [
    ("TotenSS", "Bj3SS"),
    ("TotenHans", "Bj3Hans"),
    ("TotenSchabbs", "Bj3Schabbs"),
    ("TotenMechaHitler", "Bj3MechaHitler"),
    ("TotenHitler", "Bj3Hitler"),
]

DROP_MAP = {
    "TotenMachineGun": "Bj3MachineGun",
    "ElevatorKey": "TotengraeberElevatorKey",
    "GoldKey": "Bj3YellowKey",
}

STATIC_MAP = {
    "LightBulb": ("TotengraeberLightBulb", 227, False, True),
    "CyanLamp": ("TotengraeberCyanLamp", 67, False, True),
    "BlackDrum": ("TotengraeberBlackDrum", 68, True, False),
    "TotenPotplant": ("TotengraeberPotPlant", 69, True, False),
    "TotenTable": ("TotengraeberTable", 73, True, False),
    "BronzeKey": ("TotengraeberBronzeKey", 59, False, False),
    "ElevatorKey": ("TotengraeberElevatorKey", 60, False, False),
    "Gurney": ("TotengraeberGurney", 224, True, False),
    "GurneySheet": ("TotengraeberGurneySheet", 225, True, False),
    "GurneyBody": ("TotengraeberGurneyBody", 226, True, False),
    "RandGuard": ("Bj3RandGuard", 124, False, False),
    "Toilet": ("TotengraeberToilet", 72, True, False),
    "Hypo": ("TotengraeberHypo", 35, False, False),
    "AdrenalineHealth": ("TotengraeberAdrenaline", None, False, False),
    "Adrenaline": ("TotengraeberAdrenaline", 56, False, False),
    "DeadGuard2": ("TotengraeberDeadGuard", 260, False, False),
    "DeadSS": ("TotengraeberDeadSS", 261, False, False),
    "DeadOfficer": ("TotengraeberDeadOfficer", 262, False, False),
    "DeadMutant": ("TotengraeberDeadMutant", 263, False, False),
    "DeadDog": ("TotengraeberDeadDog", 264, False, False),
    "AmbientSound": ("Bj3AmbientSound", None, False, False),
}


def parse_blocks(text, kw):
    out = {}
    pat = re.compile(rf'(?i)^\s*{kw}\s+(\w+)[^{{]*\{{', re.M)
    for m in pat.finditer(text):
        name = m.group(1)
        depth, i = 1, m.end()
        while i < len(text) and depth > 0:
            if text[i] == '{':
                depth += 1
            elif text[i] == '}':
                depth -= 1
            i += 1
        out[name] = text[m.end() : i - 1]
    return out


def parse_props(body, is_zs=False):
    if is_zs:
        m = re.search(r'(?i)default\s*\{(.*?)\}', body, re.S)
        hdr = m.group(1) if m else ""
    else:
        hdr = re.split(r'(?i)\bstates\b', body, maxsplit=1)[0]
    p = {"flags": set(), "drops": []}
    chunks = re.split(r'[;\n]', hdr) if is_zs else hdr.splitlines()
    for raw in chunks:
        l = re.sub(r'//.*', '', raw).strip().rstrip(';')
        if not l:
            continue
        if l.startswith(('+', '-')):
            fl = l.upper()
            p["flags"].add(fl)
            continue
        mm = re.match(r'^([\w.]+)\s+(.+)$', l)
        if mm:
            k, v = mm.group(1).lower(), mm.group(2).strip()
            if k == "dropitem":
                p["drops"].append(v.split(",")[0].strip().strip('"'))
            else:
                p[k] = v
    return p


def parse_tilecodes(path):
    txt = path.read_text()
    m = re.search(r'\b1\s*\{(.*?)\}', txt, re.S)
    tiles = {}
    if m:
        for num, cls in re.findall(r'(\d+)\s*=\s*"([^"]+)"', m.group(1)):
            tiles[int(num)] = cls
    return tiles


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--source", required=True, help="Totengraeber's source zip (totengraeber-src.zip)")
    args = ap.parse_args()

    with zipfile.ZipFile(args.source) as outer:
        pk3_bytes = outer.read("totengraeber.pk3")
    with zipfile.ZipFile(io.BytesIO(pk3_bytes)) as zf:
        nazis_txt = zf.read("actors/totnazis.txt").decode("latin1", "replace")
        weapons_txt = zf.read("actors/totweapons.txt").decode("latin1", "replace")
        player_txt = zf.read("actors/totenplayer.txt").decode("latin1", "replace")
        statics_txt = zf.read("actors/totstatics.txt").decode("latin1", "replace")

    zs_txt = (ROOT / "Scripts/Custom/Totengraeber.zs").read_text()
    snd_txt = (ROOT / "SNDINFO.BJ3").read_text()
    tiles = parse_tilecodes(ROOT / "Data/TileCodes/BJ3.txt")

    da_nazis = parse_blocks(nazis_txt, "actor")
    da_weapons = parse_blocks(weapons_txt, "actor")
    da_player = parse_blocks(player_txt, "actor")
    da_statics = parse_blocks(statics_txt, "actor")
    zc = parse_blocks(zs_txt, "class")
    problems = []

    # 1. Enemies & Bosses + Needle2
    for dname, zname in ENEMY_PAIRS:
        dp = parse_props(da_nazis[dname], False)
        zp = parse_props(zc[zname], True)
        dh = [int(x.strip()) for x in dp["health"].split(",")]
        if len(dh) == 1:
            dh = dh * 4
        zh = [int(x.strip()) for x in zp.get("classicbase.skillhealth", "0,0,0,0").split(",")]
        if dh != zh:
            problems.append(f"{zname}: health {zh} != {dh}")
        ds = float(dp["speed"].split(",")[-1].strip())
        zs = float(zp.get("speed", -1))
        if abs(ds - zs) > 0.01:
            problems.append(f"{zname}: speed {zs} != {ds}")
        if dp["points"] != zp.get("classicbase.scoreamount"):
            problems.append(f"{zname}: points {zp.get('classicbase.scoreamount')} != {dp['points']}")
        if ({'+AMBUSH'} & dp["flags"]) != ({'+AMBUSH'} & zp["flags"]):
            problems.append(f"{zname}: AMBUSH flag mismatch")
        if dp["drops"]:
            want = DROP_MAP.get(dp["drops"][0], dp["drops"][0])
            got = zp["drops"][0] if zp["drops"] else ""
            if want != got:
                problems.append(f"{zname}: dropitem {got!r} != {want!r}")

    np_d = parse_props(da_nazis["Needle2"], False)
    np_z = parse_props(zc["Bj3Needle"], True)
    if np_d["speed"] != np_z.get("speed") or np_d["radius"] != np_z.get("radius"):
        problems.append("Bj3Needle: speed/radius mismatch vs Needle2")
    if "Random(20, 51)" not in zc["Bj3Needle"]:
        problems.append("Bj3Needle: missing Random(20, 51) damage")

    # 2. Weapons & Ammo (TotenClip, TotenClipBox, TotenPistol, TotenMachineGun, TotenGatlingGun)
    clip_d = parse_props(da_weapons["TotenClip"], False)
    if clip_d["inventory.amount"] != "8" or clip_d["inventory.maxamount"] != "150":
        problems.append("TotenClip unexpected source values")
    if "ammo.MaxAmount = 150" not in zs_txt:
        problems.append("TotengraeberRules: missing WolfClip MaxAmount = 150")

    box_d = parse_props(da_weapons["TotenClipBox"], False)
    box_z = parse_props(zc["Bj3ClipBox"], True)
    if box_d["inventory.amount"] != box_z.get("inventory.amount"):
        problems.append(f"Bj3ClipBox: amount {box_z.get('inventory.amount')} != {box_d['inventory.amount']}")
    if "POB3 A" not in zc["Bj3ClipBox"]:
        problems.append("Bj3ClipBox: expected POB3 A ammo box sprite")
    for t in (63, 74):
        if tiles.get(t) != "Bj3ClipBox":
            problems.append(f"TileCodes/BJ3.txt: tile {t} is {tiles.get(t)!r}, expected 'Bj3ClipBox'")
    if tiles.get(64) != "TotengraeberRedLamp":
        problems.append(f"TileCodes/BJ3.txt: tile 64 is {tiles.get(64)!r}, expected 'TotengraeberRedLamp'")
    if "WHGT B" not in zc["TotengraeberTable"]:
        problems.append("TotengraeberTable: expected WHGT B table sprite (not WBRN E guard)")
    if "Weapon.AmmoGive 0" not in zc["Bj3Pistol"]:
        problems.append("Bj3Pistol: expected Weapon.AmmoGive 0 so swap preserves 8 starting bullets")
    if "Bj3Knife" not in zc or '"bj3/knife"' not in zc["Bj3Knife"]:
        problems.append("Bj3Knife: missing or does not play bj3/knife")
    tc_raw = (ROOT / "Data/TileCodes/BJ3.txt").read_text()
    for req_tc in (
        'Tiles = 0x01-0x41, 0x55;',
        'Frame = "BJ3/Wall0132", "BJ3/Wall0133";',
        'Pattern = "BJ3/Wall0068", "BJ3/Wall0069";',
        'Pattern = "BJ3/Wall0056", "BJ3/Wall0057";',
        '0x55\n\t\t\t{\n\t\t\t\tPattern = "BJ3/Wall0040", "BJ3/Wall0041";\n\t\t\t\tFlags = Directional;\n\t\t\t}',
    ):
        if req_tc not in tc_raw:
            problems.append(f"TileCodes/BJ3.txt missing {req_tc}")
    for req_snd in (
        "$alias bj3/getgatling    bj3/digi43",
        "$alias bj3/getmachine    bj3/digi44",
        "$random bj3/death1",
        "$alias bj3/mechasight    bj3/digi18",
        "$alias bj3/hitlersight   bj3/digi33",
        "$alias bj3/schabbsdeath  bj3/digi24",
    ):
        if req_snd not in snd_txt:
            problems.append(f"SNDINFO.BJ3 missing {req_snd}")

    for dname, zname, slot, atk_snd in [
        ("TotenPistol", "Bj3Pistol", "2", '"bj3/pistol"'),
        ("TotenMachineGun", "Bj3MachineGun", "3", '"bj3/machinegun"'),
        ("TotenGatlingGun", "Bj3Chaingun", "4", '"bj3/gatling"'),
    ]:
        if dname not in da_weapons or zname not in zc:
            problems.append(f"Missing weapon pair {dname} / {zname}")
            continue
        wp = parse_props(zc[zname], True)
        if wp.get("weapon.slotnumber") != slot:
            problems.append(f"{zname}: slot {wp.get('weapon.slotnumber')} != {slot}")
        if wp.get("attacksound") != atk_snd:
            problems.append(f"{zname}: attacksound {wp.get('attacksound')} != {atk_snd}")

    # Verify GatlingGun jam chance & Hold cycle (A_Jump(2,"Jam") per 9-tic Hold cycle)
    jm = re.search(r'A_Jump\s*\(\s*(\d+)\s*,\s*"Jam"\s*\)', da_weapons["TotenGatlingGun"])
    if not jm or int(jm.group(1)) != 2:
        problems.append("TotenGatlingGun source jam chance mismatch")
    if "(level.maptime % 9) != 0" not in zs_txt or "Random[GatlingJam](0, 255) >= 2" not in zs_txt:
        problems.append("TotengraeberRules: GatlingGun jam check (2/256 per 9 tics) mismatch")

    # 3. Player start items & slots
    pl_body = da_player["TotenPlayer"]
    for req in ('"TotenClip", 8', '"TotenPistol"', '"Knife"'):
        if req not in pl_body:
            problems.append(f"TotenPlayer source missing startitem {req}")
    if 'GiveInventory("Bj3Pistol", 1)' not in zs_txt:
        problems.append("TotengraeberRules: PlayerEntered does not equip Bj3Pistol")
    for snum, wname in [(1, '"Knife"'), (2, '"TotenPistol"'), (3, '"TotenMachineGun"'), (4, '"TotenGatlingGun"')]:
        if not re.search(rf'player\.weaponslot\s+{snum}\s*,\s*{re.escape(wname)}', pl_body, re.I):
            problems.append(f"TotenPlayer source missing weaponslot {snum}")

    # 4. All 21 statics in actors/totstatics.txt
    if set(da_statics.keys()) != set(STATIC_MAP.keys()):
        problems.append(f"totstatics.txt actor set changed: diff={set(da_statics) ^ set(STATIC_MAP)}")
    for dname, (zname, tile, expect_solid, expect_bright) in STATIC_MAP.items():
        if zname not in zc:
            problems.append(f"Static {dname} -> {zname}: class missing in Totengraeber.zs")
            continue
        if tile is not None and tiles.get(tile) != zname:
            problems.append(f"Static {dname}: tile {tile} maps to {tiles.get(tile)!r}, expected {zname!r}")
        if expect_solid:
            if "+SOLID" not in zc[zname] and "TotengraeberSolidStatic" not in zs_txt.split(f"class {zname}")[1].splitlines()[0]:
                problems.append(f"Static {zname}: expected +SOLID")
        if expect_bright and "Bright" not in zc[zname]:
            problems.append(f"Static {zname}: expected Bright state")

    # Check Hypo & Adrenaline values
    hp_d = parse_props(da_statics["Hypo"], False)
    hp_z = parse_props(zc["TotengraeberHypo"], True)
    if hp_d["inventory.amount"] != hp_z.get("inventory.amount") or hp_d["inventory.maxamount"] != hp_z.get("inventory.maxamount"):
        problems.append("TotengraeberHypo: amount/maxamount mismatch vs Hypo")
    if "GiveBody(25, 200)" not in zc["TotengraeberAdrenaline"]:
        problems.append("TotengraeberAdrenaline: missing GiveBody(25, 200)")

    # Check RandGuard drops
    rg_d = parse_props(da_statics["RandGuard"], False)
    rg_z = parse_props(zc["Bj3RandGuard"], True)
    if len(rg_d["drops"]) != 5 or len(rg_z["drops"]) != 5:
        problems.append(f"Bj3RandGuard: expected 5 drops, got {len(rg_z['drops'])}")

    # Check AmbientSound (87 tics, A_Jump(48), ATTN_NONE, 5-sound $random, spawned on slots 33..38)
    amb_z = zc["Bj3AmbientSound"]
    if "87" not in amb_z or "A_Jump(48" not in amb_z or "ATTN_NONE" not in amb_z or '"bj3/ambient"' not in amb_z:
        problems.append("Bj3AmbientSound: must wait 87 tics, A_Jump(48), play bj3/ambient with ATTN_NONE")
    if "slot >= 33 && slot <= 38" not in zs_txt:
        problems.append("TotengraeberRules: WorldLoaded must spawn Bj3AmbientSound on slots 33..38")
    if not re.search(r'\$random\s+bj3/ambient\s*\{\s*bj3/ambient1\s+bj3/ambient2\s+bj3/ambient3\s+bj3/ambient4\s+bj3/ambient5\s*\}', snd_txt):
        problems.append("SNDINFO.BJ3: missing 5-entry $random bj3/ambient")

    # 5. DOS UI parity (skill names, intermission font/bg, menu colors) and staged audio/music
    lang_txt = (ROOT / "Language.txt").read_text()
    for sk in ("It's nap time.", "Is that gun real?", "Ready for action.", "Engage and destroy!"):
        if sk not in lang_txt:
            problems.append(f"Language.txt missing DOS skill name {sk!r}")
    fnt_txt = (ROOT / "FontDefs.txt").read_text()
    if "IntermissionFont" not in fnt_txt or "BJ3V0044" not in fnt_txt or "BJ3V0083" not in fnt_txt:
        problems.append("FontDefs.txt missing BJ3 IntermissionFont (BJ3V0044..BJ3V0083)")
    ext_txt = (ROOT / "Scripts/Totengraeber/Extension.zs").read_text()
    for req_ext in (
        "case 'M_MENU':",
        "override int FadeColor(String game) { return 0x007171; }",
        "override int IntermissionColor(String game) { return 0x383838; }",
        "return true, 0x004141, 0x005959, 0x00B6B6;",
    ):
        if req_ext not in ext_txt:
            problems.append(f"Extension.zs missing {req_ext}")
    data_pk3 = ROOT / "run/Totengraeber-data.pk3"
    if data_pk3.is_file():
        with zipfile.ZipFile(data_pk3) as dz:
            dnames = set(dz.namelist())
            for i in range(87):
                if f"Sounds/BJ3/adlib{i:03d}.wav" not in dnames:
                    problems.append(f"Totengraeber-data.pk3 missing Sounds/BJ3/adlib{i:03d}.wav")
                    break
            for i in range(46):
                if f"Sounds/BJ3/digi{i:02d}.wav" not in dnames:
                    problems.append(f"Totengraeber-data.pk3 missing Sounds/BJ3/digi{i:02d}.wav")
                    break
            for i in range(27):
                mname = f"Music/BJ3MUS{i:02d}.wlf"
                if mname not in dnames:
                    problems.append(f"Totengraeber-data.pk3 missing {mname}")
                else:
                    mb = dz.read(mname)
                    if len(mb) < 64 or int.from_bytes(mb[:2], "little") < 1000:
                        problems.append(f"{mname}: invalid Type-1 IMF header size")

    if problems:
        for pr in problems:
            print("MISMATCH:", pr)
        return 1
    print(
        f"check_bj3: {len(ENEMY_PAIRS)} enemies/bosses + Needle2 + 3 weapons + 2 ammo + player + "
        f"{len(STATIC_MAP)} statics match totengraeber.pk3 (0 mismatches)"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
