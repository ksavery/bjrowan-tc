// Project Totengraeber (BJ Rowan, 1999-2000) GameExtension hooks.
class TotengraeberGame
{
	const EXT = "BJ3";
	const MAPBASE = 9000;
	const MAPS = 48;

	static clearscope bool IsGame(String ext) { return ext.MakeUpper() == "BJ3"; }

	static clearscope int SlotOf(ParsedMap pm)
	{
		if (!pm || !IsGame(pm.extension)) { return -1; }
		return pm.mapnum - MAPBASE - 1;
	}

	static clearscope int FloorNumber(int slot)
	{
		// Main campaign floors 1..41, followed by the 7 secret floors (totengraeber.pk3 mapinfo.txt).
		static const int secretFloors[] = { 63, 71, 77, 80, 92, 81, 0 };
		if (slot >= 0 && slot < 41) { return slot + 1; }
		if (slot >= 41 && slot < 48) { return secretFloors[slot - 41]; }
		return max(1, slot + 1);
	}

	static clearscope ParsedMap CurrentMap()
	{
		MapHandler h = MapHandler.Get();
		if (!h) { return null; }
		return h.curmap ? h.curmap : h.queuedmap;
	}

	static clearscope bool Playing()
	{
		ParsedMap pm = CurrentMap();
		return pm && IsGame(pm.extension);
	}
}

class TotengraeberExtension : GameExtension
{
	override bool Handles(String ext) { return TotengraeberGame.IsGame(ext); }

	// The weapon cheats give the game's own weapons only, not the stock ones it swaps out
	override bool CheatWeapon(String game, Class<Weapon> cls) { return String.Format("%s", cls.GetClassName()).Left(3) ~== "Bj3"; }
	override void ListGames(in out Array<String> exts) { exts.Push(TotengraeberGame.EXT); }
	override bool IsDefault() { return true; }
	override String DataSet(String ext) { return TotengraeberGame.IsGame(ext) ? TotengraeberGame.EXT : ""; }
	override String Title(String ext) { return TotengraeberGame.IsGame(ext) ? "Project Totengraeber" : ""; }
	override String HighScorePrefix(String game) { return TotengraeberGame.IsGame(game) ? "bj3_highscore_" : ""; }
	override int GameType(String ext) { return 0; }
	override int MapNumber(String ext, int slot) { return TotengraeberGame.IsGame(ext) ? TotengraeberGame.MAPBASE + slot + 1 : -1; }

	// --- Menus, Intro & Authentic DOS Presentation --------------------------

	override bool SkipIntro(String game) { return true; }
	override bool ReadThis(String game) { return true; }
	// Episode 9 is the TC's LEVEL episode (E1L1-E6L1, SOD, SD2, SD3 come first): New Game
	// then starts map "Level" and MapHandler.StartingMap picks BJ3's first floor. (0 was
	// Wolf3D Episode 1: New Game played stock Wolf3D.)
	override int Episode(String game) { return TotengraeberGame.IsGame(game) ? 9 : -1; }

	override String IntroGraphic(String game, String which)
	{
		switch (Name(which))
		{
			case 'startup': return "BJ3START";   // TOTEN.EXE's sign-on (GT logo)
			case 'startup2': return "BJ3STAR2";
			case 'title': return "BJ3V0087";
			case 'credits': return "BJ3V0089";
		}
		return "";
	}

	// Route all Wolf3D/BJ3 song names to AUDIOT.BJ3's own 27 IMF tracks (Music/BJ3MUS00..26.wlf),
	// which include BJ3's 7 custom/replaced tracks (DUNGEON, HEADACHE, POW, FUNKYOU, VICMARCH, XTIPTOE, XJAZNAZI).
	override String Music(String game, String song)
	{
		if (!song.Length() || song.Left(6) ~== "Music/") { return ""; }
		switch (Name(song.MakeUpper()))
		{
			case 'CORNER':    return "Music/BJ3MUS00.wlf";
			case 'DUNGEON':   return "Music/BJ3MUS01.wlf";
			case 'HEADACHE':  return "Music/BJ3MUS02.wlf";
			case 'INTROCW3':  return "Music/BJ3MUS03.wlf";
			case 'NAZI_NOR':  return "Music/BJ3MUS04.wlf";
			case 'NAZI_OMI':  return "Music/BJ3MUS05.wlf";
			case 'POW':       return "Music/BJ3MUS06.wlf";
			case 'SEARCHN':   return "Music/BJ3MUS07.wlf";
			case 'SUSPENSE':
			case 'SUSPEND':   return "Music/BJ3MUS08.wlf";
			case 'VICTORS':
			case 'ENDLEVEL':  return "Music/BJ3MUS09.wlf";
			case 'WONDERIN':  return "Music/BJ3MUS10.wlf";
			case 'FUNKYOU':   return "Music/BJ3MUS11.wlf";
			case 'GOINGAFT':  return "Music/BJ3MUS12.wlf";
			case 'PREGNANT':  return "Music/BJ3MUS13.wlf";
			case 'ULTIMATE':  return "Music/BJ3MUS14.wlf";
			case 'NAZI_RAP':  return "Music/BJ3MUS15.wlf";
			case 'ZEROHOUR':  return "Music/BJ3MUS16.wlf";
			case 'TWELFTH':   return "Music/BJ3MUS17.wlf";
			case 'ROSTER':    return "Music/BJ3MUS18.wlf";
			case 'VICMARCH':
			case 'URAHERO':   return "Music/BJ3MUS19.wlf";
			case 'XFUNKIE':   return "Music/BJ3MUS20.wlf";
			case 'XDEATH':    return "Music/BJ3MUS21.wlf";
			case 'XTIPTOE':   return "Music/BJ3MUS22.wlf";
			case 'XEVIL':     return "Music/BJ3MUS23.wlf";
			case 'XJAZNAZI':  return "Music/BJ3MUS24.wlf";
			case 'XPUTIT':    return "Music/BJ3MUS25.wlf";
			case 'XGETYOU':   return "Music/BJ3MUS26.wlf";
		}
		return "";
	}

	override TextureID MenuTexture(String game, String name, int usetype)
	{
		int pic = 0;
		switch (Name(name))
		{
			case 'M_MENU':
			case 'M_OPTIONS': pic = 10; break;
			case 'M_SEL1': pic = 11; break;
			case 'M_SEL2': pic = 12; break;
			case 'M_SELCT0': pic = 13; break;
			case 'M_SELCT1': pic = 14; break;
			case 'SNDMNU_TITLE': pic = 15; break;
			case 'M_CNTRLS':
			case 'M_SCNTRL':
			case 'M_GCNTRLS': pic = 18; break;
			case 'SKILL1': pic = 19; break;
			case 'SKILL2': pic = 20; break;
			case 'SKILL3': pic = 21; break;
			case 'SKILL4': pic = 22; break;
			case 'OPTMNU_CONTROLS': pic = 26; break;
			case 'M_CUSTOM':
			case 'M_SCUSTO': pic = 27; break;
			case 'M_LOADGM': pic = 28; break;
			case 'M_SAVEGM': pic = 29; break;
			case 'SCORES': pic = 90; break;
			case 'W_PAUSE': pic = 133; break;
			case 'PSYCH': pic = 134; break;
		}
		if (pic > 0)
		{
			TextureID tex = TexMan.CheckForTexture(String.Format("BJ3V%04d", pic), usetype);
			if (tex.IsValid()) { return tex; }
		}
		return Super.MenuTexture(game, name, usetype);
	}

	// Status bar: Project Totengraeber's own VGAGRAPH pictures in DOS TOTEN.EXE's layout
	// (STATUSBARPIC 86, KNIFEPIC..GATLINGGUNPIC 91-94, NOKEYPIC 95, GOLDKEYPIC 96,
	// SILVERKEYPIC 97, N_BLANKPIC 98, N_0PIC..N_9PIC 99-108, FACE1APIC..FACE7CPIC
	// 109-129, FACE8APIC 130, GOTGATLINGPIC 131, MUTANTBJPIC/GOD 132), drawn bottom-aligned
	// at y=198 (top=158) matching ClassicStatusBar's 42px bottom area.
	const BARTOP = 158;

	ui void BarPic(ClassicStatusBar sb, int pic, int x, int y)
	{
		sb.DrawImage(String.Format("BJ3V%04d", pic), (x, BARTOP + y), StatusBarCore.DI_SCREEN_CENTER_BOTTOM | StatusBarCore.DI_ITEM_LEFT_TOP);
	}

	// LatchNumber: right-aligned in a box of `width` digits, blanks on the left
	ui void BarNumber(ClassicStatusBar sb, int col, int width, int value)
	{
		String s = String.Format("%d", max(0, value));
		while (int(s.Length()) > width) { s = s.Mid(1); }
		int c = col;
		for (int k = int(s.Length()); k < width; k++) { BarPic(sb, 98, (c++) * 8, 16); }
		for (int k = 0; k < int(s.Length()); k++) { BarPic(sb, 99 + s.ByteAt(k) - 0x30, (c++) * 8, 16); }
	}

	override bool DrawStatusBar(String game, ClassicStatusBar sb, int points, int lives)
	{
		ParsedMap map = MapHandler.GetCurrentMap();
		if (!map || !TotengraeberGame.IsGame(map.extension)) { return false; }
		PlayerInfo player = sb.CPlayer;
		if (!player || !player.mo) { return false; }
		Actor mo = player.mo;
		if (points < 0) { points = sb.GetAmount("Score"); }
		if (lives < 0)
		{
			lives = LifeHandler.GetLives(mo);
			if (!multiplayer && mo.health <= 0) { lives++; } // DOS takes the life after the fizzle
		}

		sb.DrawImage("BJ3V0086", (160, 198), StatusBarCore.DI_SCREEN_CENTER_BOTTOM | StatusBarCore.DI_ITEM_CENTER_BOTTOM);
		BarNumber(sb, 2, 2, TotengraeberGame.FloorNumber(TotengraeberGame.SlotOf(map))); // full floor 1..41 / secret
		BarNumber(sb, 6, 6, points);                                                     // score
		BarNumber(sb, 14, 1, lives);                                                     // lives
		BarNumber(sb, 21, 3, mo.health);                                                 // health (up to 200%)
		BarNumber(sb, 26, 3, mo.CountInv("WolfClip"));                                   // 3-digit ammo (up to 150)

		// DrawFace: dead (130), god/invulnerable glowing eyes (132), else 7 damage rows x 3 looks
		int face;
		if (mo.health <= 0) { face = 130; }
		else if ((player.cheats & CF_GODMODE) || mo.bInvulnerable) { face = 132; }
		else { face = 109 + 3 * clamp((100 - min(mo.health, 100)) / 16, 0, 6) + (level.maptime / 70) % 3; }
		BarPic(sb, face, 136, 4);

		// 4 key slots: left (x=240) Gold/Silver, right (x=304) Bronze/Elevator
		BarPic(sb, mo.FindInventory("YellowKey", true) ? 96 : 95, 240, 4);
		BarPic(sb, mo.FindInventory("BlueKey", true) ? 97 : 95, 240, 20);
		BarPic(sb, mo.FindInventory("TotengraeberBronzeKey", true) ? 96 : 95, 304, 4);
		BarPic(sb, mo.FindInventory("TotengraeberElevatorKey", true) ? 97 : 95, 304, 20);

		Weapon w = player.ReadyWeapon;
		int pic = w is "WolfKnife" ? 91 : w is "WolfChaingun" ? 94 : w is "WolfMachineGun" ? 93 : 92;
		BarPic(sb, pic, 256, 8);
		return true;
	}

	override int FadeColor(String game) { return 0x007171; }
	override int IntermissionColor(String game) { return 0x383838; }

	override int DoorSound(String game, PolyobjectHandle po, bool pushwall)
	{
		if (TotengraeberGame.IsGame(game)) { return pushwall ? 12 : 11; }
		return -1;
	}

	override bool, Color, Color, Color WindowColors(String game)
	{
		// Project Totengraeber DOS teal/cyan recessed menu window (fill, top/left shadow, bottom/right highlight)
		return true, 0x004141, 0x005959, 0x00B6B6;
	}

	// TOTEN.EXE draws greyed-out entries in DEACTIVE, the windows' top/left edge (0x005959)
	override int DisabledColor(String game) { return Font.FindFontColor("TotengraeberMenuDisable"); }

	override bool DrawBackdrop(String game, int x, int y, int w, int h)
	{
		if (w <= 0 || h <= 0) { return false; }
		// Gameplay viewport border & Get Psyched use DOS VGA 0x1D dark grey (#383838); menus use teal (#007171).
		Menu cur = Menu.GetCurrentMenu();
		bool grey = (!cur || cur is "GetPsyched" || cur is "DeathCamMessage");
		Screen.Dim(grey ? 0x383838 : 0x007171, 1.0, x, y, w, h);
		return true;
	}

	// --- Maps, Flats & Bosses -----------------------------------------------

	// Authentic per-floor Wolf3D VGA palette ceiling colors for all 48 levels (slots 0..47).
	override int, int, String, String, bool LevelFlats(String game, ParsedMap map)
	{
		if (!TotengraeberGame.IsGame(game)) { return -1, -1, "", "", false; }

		static const int ceilings[] = {
			0x4E, 0x4D, 0x1D, 0x1D, 0x9D, 0x6F, 0x97, 0x2D, 0x9D, 0x4C,
			0x4E, 0x4E, 0xDE, 0x6F, 0xDF, 0x1D, 0xD7, 0x1E, 0x4E, 0xD5,
			0x3C, 0xDD, 0xDF, 0x08, 0x4E, 0x4E, 0xAD, 0x1E, 0x9D, 0x2C,
			0x8D, 0x1F, 0x2D, 0x1E, 0x1F, 0x1F, 0x1F, 0x1C, 0xDD, 0xDD,
			0xDD, 0x8D, 0x1D, 0xD7, 0x6F, 0xBF, 0x91, 0x00
		};
		int slot = clamp(TotengraeberGame.SlotOf(map), 0, ceilings.Size() - 1);
		// Secret 4 (Hollenhammer - Sewers, slot 44) has olive floor #716D00 (VGA 0x4D).
		int flr = (slot == 44) ? 0x4D : 0x19;
		return ceilings[slot], flr, "", "", false;
	}

	// A fresh game starts in Sewer Access 1 (slot 0) unless "+totengraeber_startmap <slot_or_name>" is set.
	override ParsedMap StartingMap(MapHandler handler)
	{
		CVar cv = CVar.FindCVar("totengraeber_startmap");
		String target = cv ? cv.GetString() : "";
		if (!target.Length())
		{
			if (g_modgame.Length() && !TotengraeberGame.IsGame(g_modgame)) { return null; }
			for (int m = 0; m < handler.parsedmaps.maps.Size(); m++)
			{
				ParsedMap pm = handler.parsedmaps.maps[m];
				if (TotengraeberGame.IsGame(pm.extension) && pm.mapnum == TotengraeberGame.MAPBASE + 1) { return pm; }
			}
			return null;
		}

		target.Substitute("_", " ");
		int slot = target.ToInt();
		bool isNum = (slot > 0 || target == "0");
		ParsedMap start;
		for (int m = 0; m < handler.parsedmaps.maps.Size(); m++)
		{
			ParsedMap pm = handler.parsedmaps.maps[m];
			if (!TotengraeberGame.IsGame(pm.extension)) { continue; }
			if (isNum && pm.mapnum == TotengraeberGame.MAPBASE + slot + 1) { start = pm; break; }
			if (!isNum && pm.mapname ~== target) { start = pm; break; }
		}
		if (cv) { cv.SetString(""); }
		return start;
	}

	// Authentic Project Totengraeber boss HP tables across the 4 skills.
	override void SetupEnemy(String game, ClassicBase mo)
	{
		if (!TotengraeberGame.IsGame(game) || !mo) { return; }

		String cn = mo.GetClassName();
		if (cn ~== "HansGrosse")
		{
			static const int hp[] = { 850, 950, 1050, 1200 };
			mo.skillhealth0 = hp[0]; mo.skillhealth1 = hp[1]; mo.skillhealth2 = hp[2]; mo.skillhealth3 = hp[3];
		}
		else if (cn ~== "DrSchabbs")
		{
			static const int hp[] = { 1550, 2000, 2500, 3200 };
			mo.skillhealth0 = hp[0]; mo.skillhealth1 = hp[1]; mo.skillhealth2 = hp[2]; mo.skillhealth3 = hp[3];
		}
		else if (cn ~== "HitlerMech")
		{
			static const int hp[] = { 1000, 1440, 2000, 3000 };
			mo.skillhealth0 = hp[0]; mo.skillhealth1 = hp[1]; mo.skillhealth2 = hp[2]; mo.skillhealth3 = hp[3];
		}
		else if (cn ~== "Hitler")
		{
			static const int hp[] = { 500, 700, 800, 900 };
			mo.skillhealth0 = hp[0]; mo.skillhealth1 = hp[1]; mo.skillhealth2 = hp[2]; mo.skillhealth3 = hp[3];
		}
		if (skill > 3) { mo.skillhealth0 = mo.skillhealth3; }
	}
}
