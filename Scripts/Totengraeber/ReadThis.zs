// Read This! (main menu and F1): Project Totengraeber's own 30-page article,
// HELPART.BJ3 (staged as Data/BJ3/HELPART.BJ3), drawn the DOS way by the TC's
// classic help screen: ^G pictures are BJ3's VGAGRAPH pictures (BJ3V####), and the
// page edges are H_TOPWINDOWPIC 6, H_LEFTWINDOWPIC 7, H_RIGHTWINDOWPIC 8 and
// H_BOTTOMINFOPIC 9 (with its "pg x of y" box) at the WL_TEXT.C spots.
class Bj3ReadThis : OldHelpMenu
{
	TextureID edges[4];

	override void Init(Menu parent)
	{
		InitCommon(parent);
		allowexit = true;
		graphicprefix = "BJ3V";
		ParseFile("Data/BJ3/HELPART.BJ3");
		for (int i = 0; i < 4; i++) { edges[i] = TexMan.CheckForTexture(String.Format("BJ3V%04d", 6 + i), TexMan.Type_Any); }
		GameHandler.ChangeMusic("CORNER");
	}

	// DOS turns pages with the arrows and Page Up/Down too
	override bool MenuEvent(int mkey, bool fromcontroller)
	{
		if (mkey == MKEY_PageDown || mkey == MKEY_Down) { mkey = MKEY_Right; }
		else if (mkey == MKEY_PageUp || mkey == MKEY_Up) { mkey = MKEY_Left; }
		return Super.MenuEvent(mkey, fromcontroller);
	}

	// Page layout as WL_TEXT.C does it (the TC's DrawText only checks whether the *next*
	// word fits, so text ran past pictures, e.g. page 26's link): each word goes on the
	// first row from here where it fits between that row's margins; a ^G picture moves
	// the left or right margin of the rows it covers; the space after a ^C colour code
	// isn't drawn; a line break starts a new row.
	void LayoutPage(String input)
	{
		Array<String> lines;
		input.Split(lines, "\n");
		for (int i = 0; i < margins.Size(); i++) { margins[i][0] = 16; margins[i][1] = 16; }
		currentline = 0;
		for (int l = 1; l < lines.Size(); l++) // the first line is the rest of the ^P line
		{
			if (currentline >= margins.Size()) { break; }
			currentline += LayoutLine(lines[l]);
		}
	}

	// Returns how many rows the line used (0 for a picture line)
	int LayoutLine(String input)
	{
		input.Replace("\r", "");
		String clr = "\c[Palette00]";
		int row = currentline;
		if (row >= margins.Size()) { return 0; }
		int px = margins[row][0];
		bool started = false;
		uint i = 0;
		while (i < input.Length())
		{
			int ch = input.ByteAt(i);
			if (ch == 0x5E) // ^
			{
				int cmd = input.ByteAt(i + 1) | 0x20;
				if (cmd == 0x63) // ^Cxx
				{
					clr = "\c[Palette" .. input.Mid(i + 2, 2) .. "]";
					i += 4;
					if (i < input.Length() && input.ByteAt(i) == 0x20) { i++; }
					continue;
				}
				if (cmd == 0x67) // ^Gy,x,pic
				{
					Array<String> f;
					input.Mid(i + 2).Split(f, ",");
					if (f.Size() >= 3) { Picture(f[0].ToInt(), f[1].ToInt(), f[2].ToInt()); }
					return 0;
				}
				i += 2;
				continue;
			}
			if (ch == 0x20 || ch == 0x09)
			{
				if (ch == 0x09) { px = (px + 8) & ~7; } else { px += 7; }
				i++;
				continue;
			}
			// a word: up to the next space or command
			uint e = i;
			while (e < input.Length() && input.ByteAt(e) != 0x20 && input.ByteAt(e) != 0x09 && input.ByteAt(e) != 0x5E) { e++; }
			String word = input.Mid(i, e - i);
			int w = SmallFont.StringWidth(word);
			while (px + w > 320 - margins[row][1])
			{
				row++;
				if (row >= margins.Size()) { return row - currentline; }
				px = margins[row][0];
			}
			PrintText(clr .. word, px, 16 + row * fontheight);
			px += w;
			started = true;
			i = e;
		}
		return row - currentline + 1;
	}

	void Picture(int y, int x, int pic)
	{
		TextureID tex = TexMan.CheckForTexture(String.Format("%s%04i", graphicprefix, pic), TexMan.Type_Any);
		if (!tex.IsValid()) { return; }
		screen.DrawTexture(tex, false, x, y, DTA_320x200, true);
		Vector2 size = TexMan.GetScaledSize(tex);
		bool right = x + size.x / 2 > 160;
		int top = clamp((y - 16) / fontheight, 0, margins.Size() - 1);
		int bottom = clamp((y + int(size.y) - 16) / fontheight, 0, margins.Size() - 1);
		for (int r = top; r <= bottom; r++)
		{
			if (right) { margins[r][1] = 320 - x + 8; } else { margins[r][0] = x + int(size.x) + 8; }
		}
	}

	override void Drawer()
	{
		screen.Dim(0, 1.0, 0, 0, screen.GetWidth(), screen.GetHeight());
		screen.Dim(0xDCDCDC, 1.0, int(dimcoords.x), int(dimcoords.y), int(dimsize.x), int(dimsize.y));
		if (mScreen < pages.Size()) { LayoutPage(pages[mScreen]); }

		static const int edgeX[] = { 0, 0, 312, 8 };
		static const int edgeY[] = { 0, 8, 8, 176 };
		for (int i = 0; i < 4; i++)
		{
			if (edges[i].IsValid()) { screen.DrawTexture(edges[i], false, edgeX[i], edgeY[i], DTA_320x200, true); }
		}
		// DOS: "pg %d of %d" in the bottom picture's yellow box, black text
		screen.DrawText(SmallFont, Font.CR_UNTRANSLATED, 213, 183, String.Format("pg %d of %d", mScreen, pages.Size() - 1), DTA_320x200, true, DTA_FillColor, 0x000000);
		Menu.Drawer();
	}
}

// The TC's Read This! entry and F1 open "HelpMenu" (its own help text); hand over
// to BJ3's article instead.
class Bj3HelpMenu : HelpMenu
{
	override void Init(Menu parent, OptionMenuDescriptor desc)
	{
		InitCommon(parent, desc);
	}

	override void Ticker()
	{
		Close();
		Menu.SetMenu("Bj3ReadThis");
	}

	override void Drawer() {}
}
