// The TC opens its game picker at startup and whenever no game is chosen. Project
// Totengraeber is the only game this pack plays, so pick it at once (as if Enter were
// pressed on it): no list of Wolf3D/Spear games, straight to its intro and main menu.
class Bj3GameMenu : GameMenu
{
	bool picked;

	override void Ticker()
	{
		Super.Ticker();
		if (picked) { return; }
		picked = true;
		for (int i = 0; i < mDesc.mItems.Size(); i++)
		{
			if (mDesc.mItems[i] is "ListMenuItemGameSelection") { mDesc.mSelectedItem = i; break; }
		}
		MenuEvent(MKEY_Enter, false);
	}

	// Escape on the picker would drop into the TC's own Wolf3D: it starts Project
	// Totengraeber instead, as Enter does
	override bool MenuEvent(int mkey, bool fromcontroller)
	{
		if (mkey == MKEY_Back)
		{
			for (int i = 0; i < mDesc.mItems.Size(); i++)
			{
				if (mDesc.mItems[i] is "ListMenuItemGameSelection") { mDesc.mSelectedItem = i; break; }
			}
			picked = true;
			return MenuEvent(MKEY_Enter, fromcontroller);
		}
		return Super.MenuEvent(mkey, fromcontroller);
	}

	override void Drawer() { if (picked) { Super.Drawer(); } }
}
