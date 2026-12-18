// ARZ Sniper Warfare: loadout handler.
// The mod's Change Primary / Change Secondary menus (ui_mp/scriptmenus/customization.menu)
// send the weapon ref as a menu response; the original arz.gg servers handled it server-side
// and that script was never shipped. This restores it for private matches, and gives bots
// ARZ snipers instead of stock guns.

init()
{
	// register ARZ's weapon pickers as script menus: without this the client never loads
	// ui_mp/scriptmenus/primary.menu / secondary.menu and their clicks never reach the server
	precacheMenu( "primary" );
	precacheMenu( "secondary" );

	// refs from customization.menu (ref + "_mp" is the weapon); dragunov is omitted: no weapon file exists
	level.arz_snipers = [];
	refs = strTok( "aa12 fn2000 rpg ak47 p90 barrett_xmags m16 spas12 model1887 kriss kriss_silencer famas cheytac_xmags cheytac_thermal_xmags m4 m4_silencer scar scar_acog scar_shotgun beretta393 uzi striker ump45 m40a3 mg4_acog sa80 m240_thermal masada glock tavor at4 m21 m21_acog mg4 pp2000 fal rpd ranger m79 aug mp5k_thermal stinger tmp usp_akimbo", " " );
	for ( i = 0; i < refs.size; i++ )
		level.arz_snipers[ refs[ i ] ] = true;

	// what bots roll from (no whitelisted-only Barrett, no pistols)
	level.arz_bot_snipers = strTok( "aa12 fn2000 rpg ak47 p90 m16 spas12 model1887 kriss kriss_silencer famas cheytac_xmags cheytac_thermal_xmags m4 m4_silencer scar scar_acog scar_shotgun beretta393 uzi striker ump45 m40a3 mg4_acog sa80 m240_thermal masada glock tavor at4 m21 m21_acog mg4 pp2000 fal rpd ranger m79 aug mp5k_thermal stinger tmp", " " );

	level.arz_default_primary = "cheytac_xmags";   // Intervention
	level.arz_default_secondary = "usp_akimbo";

	level thread arz_onPlayerConnect();
}

arz_onPlayerConnect()
{
	for ( ;; )
	{
		level waittill( "connected", player );
		player thread arz_onMenuResponse();
		player thread arz_onPlayerSpawned();
	}
}

arz_isBot()
{
	if ( isDefined( self.pers[ "isBot" ] ) && self.pers[ "isBot" ] )
		return true;
	if ( isDefined( self.pers[ "isBotWarfare" ] ) && self.pers[ "isBotWarfare" ] )
		return true;
	return isSubStr( self getGuid() + "", "bot" );
}

// remember a human's picks across maps for this game session
arz_saveKey( slot )
{
	return "arz_" + slot + "_" + self getEntityNumber();
}

arz_getPick( slot, fallback )
{
	if ( isDefined( self.pers[ "arz_" + slot ] ) )
		return self.pers[ "arz_" + slot ];

	saved = getDvar( self arz_saveKey( slot ) );
	if ( saved != "" && isDefined( level.arz_snipers[ saved ] ) )
		return saved;

	return fallback;
}

arz_onMenuResponse()
{
	self endon( "disconnect" );

	for ( ;; )
	{
		self waittill( "menuresponse", menu, response );

		if ( menu != "primary" && menu != "secondary" )
			continue;
		if ( !isDefined( level.arz_snipers[ response ] ) )
			continue;

		self.pers[ "arz_" + menu ] = response;
		setDvar( self arz_saveKey( menu ), response );

		self closepopupMenu();
		self closeInGameMenu();

		if ( isAlive( self ) )
			self arz_giveLoadout();
	}
}

arz_onPlayerSpawned()
{
	self endon( "disconnect" );

	for ( ;; )
	{
		self waittill( "spawned_player" );
		waittillframeend; // let the stock class loadout finish first

		isBot = self arz_isBot();

		if ( isBot )
			self.pers[ "arz_primary" ] = level.arz_bot_snipers[ randomInt( level.arz_bot_snipers.size ) ];

		self arz_giveLoadout();

		if ( isBot )
		{
			// Last Stand would hand them a pistol
			self maps\mp\_utility::_unsetPerk( "specialty_pistoldeath" );
			self thread arz_botAmmo();
		}
	}
}

arz_giveLoadout()
{
	primary = self arz_getPick( "primary", level.arz_default_primary ) + "_mp";

	// bots only ever get the sniper: with a pistol they switch to it and stay on it
	secondary = undefined;
	if ( !self arz_isBot() )
		secondary = self arz_getPick( "secondary", level.arz_default_secondary ) + "_mp";

	// drop the stock class guns, keep perks / lethal / tactical
	current = self getWeaponsListPrimaries();
	for ( i = 0; i < current.size; i++ )
		self takeWeapon( current[ i ] );

	self giveWeapon( primary, 0, isSubStr( primary, "akimbo" ) );
	self giveMaxAmmo( primary );

	if ( isDefined( secondary ) && secondary != primary )
	{
		self giveWeapon( secondary, 0, isSubStr( secondary, "akimbo" ) );
		self giveMaxAmmo( secondary );
	}

	self.primaryWeapon = primary;
	if ( isDefined( secondary ) )
		self.secondaryWeapon = secondary;
	else
		self.secondaryWeapon = "none";
	self.lastDroppableWeapon = primary;

	self setSpawnWeapon( primary );
	self switchToWeapon( primary );
}

// bots have no secondary to fall back on, so keep their sniper topped up
arz_botAmmo()
{
	self endon( "disconnect" );
	self endon( "death" );
	level endon( "game_ended" );

	for ( ;; )
	{
		wait 3;

		weapon = self.primaryWeapon;
		if ( !isDefined( weapon ) || !self hasWeapon( weapon ) )
			continue;

		if ( self getWeaponAmmoStock( weapon ) < weaponClipSize( weapon ) )
			self giveMaxAmmo( weapon );
	}
}
