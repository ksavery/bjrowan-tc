// ClassicStats subclass that prevents boss and secret completion screens
// (which start at sp_state == 10) from auto-advancing on lingering fire/use input,
// and loads Project Totengraeber's own BJ intermission sprites (BJ3V0043/84/85).
class WolfModStats : ClassicStats
{
	override void Start(wbstartstruct wbstartstruct)
	{
		Super.Start(wbstartstruct);
		TextureID b0 = TexMan.CheckForTexture("BJ3V0043", TexMan.Type_Any);
		TextureID b1 = TexMan.CheckForTexture("BJ3V0084", TexMan.Type_Any);
		TextureID bf = TexMan.CheckForTexture("BJ3V0085", TexMan.Type_Any);
		if (b0.IsValid()) { Breathe[0] = b0; }
		if (b1.IsValid()) { Breathe[1] = b1; }
		if (bf.IsValid()) { BJFinal = bf; }
	}

	override void updateStats()
	{
		if (sp_state == 10 || sp_state == 11)
		{
			acceleratestage = 0;
		}
		Super.updateStats();
	}
}
