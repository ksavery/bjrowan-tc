// Dynamic lighting & sector shading for Project Totengraeber. The TC's own lamps
// are handled by WolfModLighting (their light stays, plus a soft boost); these
// are Totengraeber's own lamps.
class TotengraeberLights : WolfModLighting
{
	// BJ3's ceiling lamps (chandelier, green, red and cyan lamps, light bulb) have the pool
	// of light they cast drawn on the floor in the bottom rows of the sprite (59-63).
	// A dynamic light lights the real floor, so with lights on those rows are cleared
	// (as areyep-tc does for SR/EoD); turned off, the art is redrawn. Checked each
	// second: the TC redraws a game's art whenever it activates its graphics.
	static const String pools[] = { "LIT3A0", "LIT5A0", "POB2C0", "POT2A0", "GHO0B0" };
	const POOLTOP = 40;
	bool poolsgone;

	override void WorldLoaded(WorldEvent e)
	{
		Super.WorldLoaded(e);
		poolsgone = false;
	}

	override void WorldTick()
	{
		Super.WorldTick();
		if (level.maptime % GameTicRate || !Active()) { return; }

		bool want = GameExtension.LightsOn();
		if (!want && !poolsgone) { return; }
		poolsgone = want;
		if (want)
		{
			for (int i = 0; i < pools.Size(); i++)
			{
				Canvas cv = TexMan.GetCanvas(pools[i], TexMan.Type_Any);
				if (cv) { cv.Dim(0x0, 0.0, 0, POOLTOP, 64, 64 - POOLTOP, overwritealpha:true); }
			}
			return;
		}
		GraphicsHandler graphics = GraphicsHandler.Get();
		if (graphics) { graphics.ParseGraphics(TotengraeberGame.EXT); }
	}

	override bool Active() { return TotengraeberGame.Playing(); }
	override String ShadeCVarName() { return "totengraeber_shadestrength"; }

	override bool IsEmitter(Actor mo)
	{
		return mo is "TotengraeberCyanLamp" || mo is "TotengraeberLightBulb" || mo is "TotengraeberRedLamp";
	}

	override void ApplyLight(Actor mo)
	{
		if (!GameExtension.LightsOn()) { Dark(mo); return; }

		// Ceiling fixtures: a downward spot like the TC's lamps, a little wider
		if (mo is "TotengraeberCyanLamp")
		{
			Game.AttachLight(mo, 64, 0x90F0FF, (0, 0, 56), DynamicLight.LF_SPOT, 20, 55, 90);
			Boost(mo, 48, 0x90F0FF, 48);
		}
		else if (mo is "TotengraeberLightBulb")
		{
			Game.AttachLight(mo, 64, 0xFFF0C0, (0, 0, 56), DynamicLight.LF_SPOT, 20, 55, 90);
			Boost(mo, 48, 0xFFF0C0, 48);
		}
		else if (mo is "TotengraeberRedLamp")
		{
			Game.AttachLight(mo, 64, 0xFF5040, (0, 0, 56), DynamicLight.LF_SPOT, 20, 55, 90);
			Boost(mo, 48, 0xFF5040, 48);
		}
	}
}
