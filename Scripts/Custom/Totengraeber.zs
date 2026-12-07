// Project Totengraeber (BJ Rowan, 1999-2000) custom actors, pickups, keys, weapons, and rules.
// All sprites reference authentic VSWAP.BJ3 frames (GraphicMaps/BJ3.txt uses TC Wolf3D names).

// --- Custom Keys (LockDefs 62 & 63) -----------------------------------------

class TotengraeberBronzeKey : RedKey
{
	Default
	{
		Radius 20;
		Height 64;
		Inventory.PickupMessage "Picked up the Bronze Key.";
		Inventory.PickupSound "bj3/getkey";
	}
	States
	{
		Spawn:
			WEL1 A -1;
			Stop;
	}
}

class TotengraeberElevatorKey : GreenKey
{
	Default
	{
		Radius 20;
		Height 64;
		Inventory.PickupMessage "Picked up the Elevator Key.";
		Inventory.PickupSound "bj3/getkey";
	}
	States
	{
		Spawn:
			WEL2 A -1;
			Stop;
	}
}

// --- Custom & Per-Game Pickups ----------------------------------------------

// Adrenaline Hypo (code 35): +2 health, overheals up to 200 HP.
class TotengraeberHypo : Health
{
	Default
	{
		Radius 20;
		Height 64;
		Inventory.Amount 2;
		Inventory.MaxAmount 200;
		Inventory.PickupMessage "Picked up an Adrenaline Hypo.";
		Inventory.PickupSound "bj3/bonus1";
	}
	States
	{
		Spawn:
			VASE C -1;
			Stop;
	}
}

// Adrenaline 1UP (code 56): extra life + full heal + 25 HP overheal up to 200 HP.
class TotengraeberAdrenaline : Life
{
	Default
	{
		Inventory.PickupSound "bj3/bonus1up";
	}

	override bool TryPickup(in out Actor toucher)
	{
		bool ok = Super.TryPickup(toucher);
		if (ok && toucher && toucher.Health < 200)
		{
			toucher.GiveBody(25, 200);
		}
		return ok;
	}
}

// Stock pickups subclassed to play BJ3's own AUDIOT.BJ3 / VSWAP.BJ3 sounds.
class Bj3Clip : WolfClip
{
	Default { Inventory.PickupSound "bj3/getammo"; }
}

class Bj3ClipBox : WolfClip
{
	Default { Inventory.Amount 16; Inventory.PickupSound "bj3/getammo"; }
	States { Spawn: POB3 A -1; Stop; }
}

class Bj3DogFood : DogFood
{
	Default { Inventory.PickupSound "bj3/health1"; }
}

class Bj3PlateofFood : PlateofFood
{
	Default { Inventory.PickupSound "bj3/health1"; }
}

class Bj3FirstAidKit : FirstAidKit
{
	Default { Inventory.PickupSound "bj3/health2"; }
}

// Locks match a key by exact class or species, not by parent class: the species
// makes every lock that takes the TC's YellowKey/BlueKey take these too.
class Bj3YellowKey : YellowKey
{
	Default { Inventory.PickupSound "bj3/getkey"; Species "YellowKey"; }
}

class Bj3BlueKey : BlueKey
{
	Default { Inventory.PickupSound "bj3/getkey"; Species "BlueKey"; }
}

class Bj3Cross : JeweledCross
{
	Default { Inventory.PickupSound "bj3/bonus1"; }
}

class Bj3Chalice : Chalice
{
	Default { Inventory.PickupSound "bj3/bonus2"; }
}

class Bj3Chest : Chest
{
	Default { Inventory.PickupSound "bj3/bonus3"; }
}

class Bj3Crown : Crown
{
	Default { Inventory.PickupSound "bj3/bonus4"; }
}

// --- Custom Lights & Statics ------------------------------------------------

class TotengraeberRedLamp : Actor
{
	Default
	{
		Radius 16;
		Height 64;
		+NOGRAVITY;
		+SPAWNCEILING;
	}
	States
	{
		Spawn:
			POB2 C -1 Bright;
			Stop;
	}
}

class TotengraeberCyanLamp : Actor
{
	Default
	{
		Radius 16;
		Height 64;
		+NOGRAVITY;
		+SPAWNCEILING;
	}
	States
	{
		Spawn:
			POT2 A -1 Bright;
			Stop;
	}
}

class TotengraeberLightBulb : Actor
{
	Default
	{
		Radius 16;
		Height 64;
		+NOGRAVITY;
		+SPAWNCEILING;
	}
	States
	{
		Spawn:
			GHO0 B -1 Bright;
			Stop;
	}
}

class TotengraeberSolidStatic : Actor
{
	Default
	{
		Radius 24;
		Height 64;
		+SOLID;
	}
}

class TotengraeberBlackDrum : TotengraeberSolidStatic
{
	States { Spawn: STOV A -1; Stop; }
}

class TotengraeberPotPlant : TotengraeberSolidStatic
{
	States { Spawn: SPEC A -1; Stop; }
}

class TotengraeberToilet : TotengraeberSolidStatic
{
	States { Spawn: WHGT A -1; Stop; }
}

class TotengraeberTable : TotengraeberSolidStatic
{
	States { Spawn: WHGT B -1; Stop; }
}

class TotengraeberGurney : TotengraeberSolidStatic
{
	States { Spawn: GHO1 B -1; Stop; }
}

class TotengraeberGurneySheet : TotengraeberSolidStatic
{
	States { Spawn: GHO3 B -1; Stop; }
}

class TotengraeberGurneyBody : TotengraeberSolidStatic
{
	States { Spawn: GHO2 B -1; Stop; }
}

// --- Placed Enemy Corpses (codes 260-264 and tile 124 RandGuard) ------------

class TotengraeberCorpse : Actor
{
	Default
	{
		+NOINTERACTION;
	}
}

class TotengraeberDeadGuard : TotengraeberCorpse
{
	States { Spawn: WBRN N -1; Stop; }
}

class TotengraeberDeadSS : TotengraeberCorpse
{
	States { Spawn: WBLU N -1; Stop; }
}

class TotengraeberDeadOfficer : TotengraeberCorpse
{
	States { Spawn: WWHT O -1; Stop; }
}

class TotengraeberDeadMutant : TotengraeberCorpse
{
	States { Spawn: WMUT O -1; Stop; }
}

class TotengraeberDeadDog : TotengraeberCorpse
{
	States { Spawn: WDOG K -1; Stop; }
}

// Random corpse spawner (totstatics.txt RandGuard replaces DeadGuard tile 124)
class Bj3RandGuard : RandomSpawner
{
	Default
	{
		DropItem "TotengraeberDeadGuard";
		DropItem "TotengraeberDeadSS";
		DropItem "TotengraeberDeadOfficer";
		DropItem "TotengraeberDeadMutant";
		DropItem "TotengraeberDeadDog";
	}
}

// --- Gameplay Rules Handler -------------------------------------------------

class TotengraeberRules : EventHandler
{
	ui bool pDown, lDown, eDown, tabDown;

	// Authentic Project Totengraeber DOS cheats:
	// - P+L+E: 200% health + 150 bullets + Machine Gun + Gatling Gun, no keys, score zeroed
	// - Tab+K (when goobers enabled): all 4 keys (Gold, Silver, Bronze, Elevator)
	override bool InputProcess(InputEvent e)
	{
		if (!TotengraeberGame.Playing() || gamestate != GS_LEVEL) { return false; }
		if (e.Type == InputEvent.Type_KeyDown)
		{
			if (e.KeyChar == 112 || e.KeyChar == 80) { pDown = true; }
			else if (e.KeyChar == 108 || e.KeyChar == 76) { lDown = true; }
			else if (e.KeyChar == 101 || e.KeyChar == 69) { eDown = true; }
			else if (e.KeyScan == InputEvent.Key_Tab) { tabDown = true; }

			if (pDown && lDown && eDown)
			{
				pDown = lDown = eDown = false;
				EventHandler.SendNetworkEvent("toten_ple");
				return true;
			}
			if (tabDown && (e.KeyChar == 107 || e.KeyChar == 75))
			{
				CVar g = CVar.FindCVar("goobers");
				if (g && g.GetBool())
				{
					EventHandler.SendNetworkEvent("toten_tabk");
					return true;
				}
			}
		}
		else if (e.Type == InputEvent.Type_KeyUp)
		{
			if (e.KeyChar == 112 || e.KeyChar == 80) { pDown = false; }
			else if (e.KeyChar == 108 || e.KeyChar == 76) { lDown = false; }
			else if (e.KeyChar == 101 || e.KeyChar == 69) { eDown = false; }
			else if (e.KeyScan == InputEvent.Key_Tab) { tabDown = false; }
		}
		return false;
	}

	override void NetworkProcess(ConsoleEvent e)
	{
		if (!TotengraeberGame.Playing()) { return; }
		let p = players[e.Player].mo;
		if (!p) { return; }

		if (e.Name == "toten_ple")
		{
			p.GiveBody(200, 200);
			let ammo = p.FindInventory("WolfClip");
			if (ammo && ammo.MaxAmount < 150) { ammo.MaxAmount = 150; }
			p.GiveInventory("Bj3MachineGun", 1);
			p.GiveInventory("Bj3Chaingun", 1);
			p.GiveInventory("WolfClip", 150);
			if (p.player)
			{
				let cg = Weapon(p.FindInventory("Bj3Chaingun"));
				if (cg) { p.player.PendingWeapon = cg; }
			}
			let sc = p.FindInventory("Score");
			if (sc) { sc.Amount = 0; }
			p.A_StartSound("bj3/bonus1up", CHAN_ITEM);
			console.printf("Ple has bestowed you with a gift! 200%% health, 150 bullets, all guns, score zeroed.");
		}
		else if (e.Name == "toten_tabk")
		{
			p.GiveInventory("YellowKey", 1);
			p.GiveInventory("BlueKey", 1);
			p.GiveInventory("TotengraeberBronzeKey", 1);
			p.GiveInventory("TotengraeberElevatorKey", 1);
			p.A_StartSound("bj3/getkey", CHAN_ITEM);
			console.printf("All keys acquired!");
		}
	}

	override void WorldLoaded(WorldEvent e)
	{
		// (a loaded save already has its emitter)
		if (!TotengraeberGame.Playing() || e.IsSaveGame) { return; }
		// Bunker 1-6 (BJ3L34-BJ3L39, slots 33-38): ECWolf places one AmbientSound per bunker map.
		int slot = TotengraeberGame.SlotOf(TotengraeberGame.CurrentMap());
		if (slot >= 33 && slot <= 38)
		{
			Actor.Spawn("Bj3AmbientSound", (0, 0, 0));
		}
	}

	override void PlayerEntered(PlayerEvent e)
	{
		if (!TotengraeberGame.Playing()) { return; }
		let p = players[e.PlayerNumber].mo;
		if (!p) { return; }

		// Project Totengraeber raises max clip ammo capacity to 150.
		let ammo = p.FindInventory("WolfClip");
		if (ammo && ammo.MaxAmount < 150) { ammo.MaxAmount = 150; }
		int savedAmmo = ammo ? ammo.Amount : 0;

		// Swap stock WolfKnife -> Bj3Knife so knife swings play bj3/knife.
		let oldKnife = p.FindInventory("WolfKnife");
		if (oldKnife && !p.FindInventory("Bj3Knife"))
		{
			bool wasReady = p.player && p.player.ReadyWeapon == oldKnife;
			p.GiveInventory("Bj3Knife", 1);
			p.RemoveInventory(oldKnife);
			oldKnife.Destroy();
			if (wasReady && p.player)
			{
				let bk = Weapon(p.FindInventory("Bj3Knife"));
				if (bk) { p.player.ReadyWeapon = bk; p.player.PendingWeapon = WP_NOCHANGE; }
			}
		}

		// Swap stock WolfPistol -> Bj3Pistol (AmmoGive 0) so pistol fires bj3/pistol without doubling starting ammo.
		let oldPistol = p.FindInventory("WolfPistol");
		if (oldPistol && !p.FindInventory("Bj3Pistol"))
		{
			bool wasReady = p.player && p.player.ReadyWeapon == oldPistol;
			p.GiveInventory("Bj3Pistol", 1);
			p.RemoveInventory(oldPistol);
			oldPistol.Destroy();
			if (wasReady && p.player)
			{
				let bp = Weapon(p.FindInventory("Bj3Pistol"));
				if (bp) { p.player.ReadyWeapon = bp; p.player.PendingWeapon = WP_NOCHANGE; }
			}
		}

		// Preserve exact starting ammo (8 bullets on a fresh game).
		ammo = p.FindInventory("WolfClip");
		if (ammo && savedAmmo > 0) { ammo.Amount = savedAmmo; }
	}

	override void WorldTick()
	{
		if (!TotengraeberGame.Playing() || (level.maptime % 9) != 0) { return; }

		// Project Totengraeber's Gatling Gun jams: each firing cycle (9 tics) has a
		// 2-in-256 chance to jam, which plays the jam sound and takes the gun away
		// (ECWolf Classics port: A_Jump(2, "Jam") -> A_TakeInventory).
		for (int pn = 0; pn < MAXPLAYERS; pn++)
		{
			if (!playeringame[pn]) { continue; }
			let p = players[pn].mo;
			if (!p || !p.player || !p.player.ReadyWeapon) { continue; }
			if (!(p.player.cmd.buttons & BT_ATTACK) || !(p.player.ReadyWeapon is "WolfChaingun")) { continue; }
			if (Random[GatlingJam](0, 255) >= 2) { continue; }

			p.A_StartSound("bj3/gatlingjam", CHAN_WEAPON);
			let inv = p.FindInventory(p.player.ReadyWeapon.GetClass());
			if (inv) { p.RemoveInventory(inv); inv.Destroy(); }
			if (pn == consoleplayer) { console.printf("Your Gatling Gun jammed!"); }
		}
	}
}

// --- Per-game weapons, projectiles, ambience & enemies (totengraeber.pk3) ---

class Bj3Knife : WolfKnife
{
	Default { Weapon.SlotNumber 1; Inventory.PickupSound "bj3/getammo"; }
	States
	{
		Fire:
			"####" B 3;
			"####" C 3;
			"####" D 3 A_WolfPunch(GameHandler.WolfRandom() >> (invoker.adrenaline ? 1 : 4), true, CPF_NOTURN, "WolfPuff", 64, meleesound:"bj3/knife", misssound:"bj3/knife");
			"####" E 3;
			"####" A 0 A_Refire();
			"####" "#" 0 A_Jump(256, "Ready");
	}
}

class Bj3Pistol : WolfPistol
{
	Default { AttackSound "bj3/pistol"; Weapon.AmmoGive 0; Weapon.SlotNumber 2; }
}

class Bj3MachineGun : WolfMachineGun
{
	Default { AttackSound "bj3/machinegun"; Inventory.PickupSound "bj3/getmachine"; Weapon.SlotNumber 3; }
}

class Bj3Chaingun : WolfChaingun
{
	Default { AttackSound "bj3/gatling"; Inventory.PickupSound "bj3/getgatling"; Weapon.SlotNumber 4; }
}

class Bj3Needle : Syringe
{
	Default
	{
		Radius 11;
		Height 8;
		Speed 25;
		DamageFunction (Random(20, 51));
		SeeSound "bj3/schabbsthrow";
	}
}

// Ambient bunker sound emitter (spawned on Bunker 1-6: BJ3L34-BJ3L39, slots 33-38)
class Bj3AmbientSound : Actor
{
	Default { +NOINTERACTION; +NOBLOCKMAP; +NOGRAVITY; }
	States
	{
		Spawn:
			TNT1 A 87;
			TNT1 A 0 A_Jump(48, "PlayAmb");
			Loop;
		PlayAmb:
			TNT1 A 0 A_StartSound("bj3/ambient", CHAN_AUTO, CHANF_DEFAULT, 1.0, ATTN_NONE);
			Goto Spawn;
	}
}

// Stock-type enemies using BJ3's own sounds (SNDINFO.BJ3)
class Bj3Guard : Guard
{
	Default
	{
		ClassicBase.SkillHealth 25, 25, 25, 25;
		SeeSound "bj3/halt";
		AttackSound "bj3/nazifire";
		DeathSound "bj3/death1";
		DropItem "Bj3Clip";
	}
}
class Bj3Officer : Officer
{
	Default
	{
		ClassicBase.SkillHealth 50, 50, 50, 50;
		SeeSound "bj3/spion";
		AttackSound "bj3/nazifire";
		DeathSound "bj3/officerdeath";
		DropItem "Bj3Clip";
	}
}
class Bj3Dog : Dog
{
	Default
	{
		ClassicBase.SkillHealth 1, 1, 1, 1;
		SeeSound "bj3/dogbark";
		AttackSound "bj3/dogattack";
		DeathSound "bj3/dogdeath";
	}
}
class Bj3Mutant : Mutant
{
	Default
	{
		ClassicBase.SkillHealth 45, 55, 55, 65;
		AttackSound "bj3/nazifire";
		DeathSound "bj3/mutantdeath";
		DropItem "Bj3Clip";
	}
}
class Bj3FakeHitler : FakeHitler
{
	Default
	{
		ClassicBase.SkillHealth 200, 300, 400, 500;
		SeeSound "bj3/fakesight";
		AttackSound "bj3/flamethrower";
		DeathSound "bj3/death1";
	}
}
class Bj3Gift : Giftmacher
{
	Default
	{
		ClassicBase.SkillHealth 850, 950, 1050, 1200;
		SeeSound "bj3/giftsight";
		AttackSound "bj3/missilefire";
		DeathSound "bj3/schabbsdeath";
	}
}
class Bj3Gretel : GretelGrosse
{
	Default
	{
		ClassicBase.SkillHealth 850, 950, 1050, 1200;
		SeeSound "bj3/gretelsight";
		AttackSound "bj3/bossfire";
		DeathSound "bj3/mutti";
	}
}
class Bj3FatFace : Fettgesicht
{
	Default
	{
		ClassicBase.SkillHealth 850, 950, 1050, 1200;
		SeeSound "bj3/fatsight";
		AttackSound "bj3/bossfire";
		DeathSound "bj3/mutti";
	}
}

// ECWolf TotenSS (actors/totnazis.txt)
// SS (not the TC's BlackSS: that is the Lost Episodes SS, WBLA sprites BJ3 lacks,
// so it was invisible). BJ3's SS art is in the stock SS slots (WBLU).
class Bj3SS : SS
{
	Default
	{
		ClassicBase.SkillHealth 100, 100, 100, 100;
		ClassicBase.ScoreAmount 500;
		Speed 4;
		SeeSound "bj3/schutzad";
		AttackSound "bj3/ssfire";
		DeathSound "bj3/leben";
		DropItem "Bj3MachineGun";
	}
}

// ECWolf TotenHans (actors/totnazis.txt)
class Bj3Hans : HansGrosse
{
	Default
	{
		ClassicBase.SkillHealth 850, 950, 1050, 1200;
		ClassicBase.ScoreAmount 5000;
		Speed 3;
		SeeSound "bj3/gutentag";
		AttackSound "bj3/bossfire";
		DeathSound "bj3/mutti";
		DropItem "TotengraeberElevatorKey";
		+AMBUSH
	}
}

// ECWolf TotenSchabbs (actors/totnazis.txt: 1550/2000/2500/3200 HP, 3-needle spread, ElevatorKey)
class Bj3Schabbs : DrSchabbs
{
	Default
	{
		ClassicBase.SkillHealth 1550, 2000, 2500, 3200;
		ClassicBase.ScoreAmount 5000;
		Speed 3;
		SeeSound "bj3/schabbssight";
		AttackSound "bj3/schabbsthrow";
		DeathSound "bj3/schabbsdeath";
		DropItem "TotengraeberElevatorKey";
		ClassicBoss.Projectile "Bj3Needle";
		+AMBUSH
	}

	// BJ3's boss drops its key (ECWolf TotenSchabbs/TotenHitler: ElevatorKey/GoldKey).
	// The TC's version of this boss ends the game in Wolf3D, so its death never calls
	// A_DeathDrop (Hans's does); with a drop item A_WolfBossDeath doesn't end the level.
	override void A_WolfBossDeath()
	{
		A_DeathDrop();
		Super.A_WolfBossDeath();
	}

	States
	{
		// ECWolf TotenSchabbs Missile: SHAB E 15, F 5 face, then three Needle2 at -5, 0, +5
		Missile:
			"####" E 15 A_FaceTarget();
		Attack:
			"####" F 5 A_FaceTarget();
			"####" F 0 A_SpawnProjectile("Bj3Needle", 30, 18, -5);
			"####" F 0 A_SpawnProjectile("Bj3Needle", 30, 18, 0);
			"####" F 0 A_SpawnProjectile("Bj3Needle", 30, 18, 5);
			Goto Chase;
	}
}

// ECWolf TotenMechaHitler & TotenHitler (actors/totnazis.txt: 1000/1440/2000/3000 -> 500/700/800/900 HP)
class Bj3Hitler : Hitler
{
	Default
	{
		ClassicBase.SkillHealth 500, 700, 800, 900;
		ClassicBase.ScoreAmount 5000;
		Speed 5;
		SeeSound "bj3/hitlersight";
		AttackSound "bj3/bossfire";
		PainSound "bj3/slurpie";
		DeathSound "bj3/hitlerdeath";
		DropItem "Bj3YellowKey";
		+AMBUSH
	}

	// BJ3's boss drops its key (ECWolf TotenSchabbs/TotenHitler: ElevatorKey/GoldKey).
	// The TC's version of this boss ends the game in Wolf3D, so its death never calls
	// A_DeathDrop (Hans's does); with a drop item A_WolfBossDeath doesn't end the level.
	override void A_WolfBossDeath()
	{
		A_DeathDrop();
		Super.A_WolfBossDeath();
	}
}

class Bj3MechaHitler : HitlerMech
{
	Default
	{
		ClassicBase.SkillHealth 1000, 1440, 2000, 3000;
		ClassicBase.ScoreAmount 5000;
		Speed 3;
		SeeSound "bj3/mechasight";
		AttackSound "bj3/bossfire";
		DeathSound "bj3/mechadeath";
		+AMBUSH
	}

	States
	{
		Death:
			"####" H 5 A_Scream();
			"####" IJ 5;
			"####" K 0 A_SpawnItemEx("Bj3Hitler");
			"####" K 1 A_WolfBossDeath();
			"####" K -1;
			Stop;
	}
}
