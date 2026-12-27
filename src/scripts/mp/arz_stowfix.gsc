// ARZ Sniper Warfare: stowed weapon fix (stops the mid-match freeze).
//
// The x64 client keeps weapons built from raw files (weapons/mp/*) outside its asset
// pools, so the engine's asset cleanup frees their hide tag strings while the weapons are
// still in use. The stock stow_on_back() asks for those strings with GetWeaponHideTags()
// whenever a gun goes on a player's back; releasing an already freed string sends the
// server into an endless loop.
//
// This is the stock stow_on_back() with the tags of ARZ's weapons listed here instead of
// read from the weapon. Keep the lists in step with hideTags in src/data/weapons/mp.
//
// set arz_stowfix 0 (before the map loads) goes back to the stock function.

init()
{
	if ( getDvar( "arz_stowfix" ) == "" )
		setDvar( "arz_stowfix", "1" );

	if ( getDvarInt( "arz_stowfix" ) == 0 )
		return;

	level.arz_rawWeapon = [];
	arz_addRaw( "aa12_mp ak47_mp at4_mp aug_mp beretta393_mp fal_mp famas_mp fn2000_mp glock_mp kriss_mp" );
	arz_addRaw( "kriss_silencer_mp m16_mp m21_acog_mp m21_mp m240_thermal_mp m40a3_mp m4_mp m4_silencer_mp m79_mp masada_mp" );
	arz_addRaw( "mg4_acog_mp mg4_mp model1887_mp mp5k_thermal_mp p90_mp pp2000_mp ranger_mp rpd_mp rpg_mp sa80_mp" );
	arz_addRaw( "scar_acog_mp scar_mp scar_shotgun_mp spas12_mp stinger_mp striker_mp tavor_mp tmp_mp ump45_mp uzi_mp" );

	level.arz_stowHide = [];
	level.arz_stowHide[ "fal_mp" ] = strTok( "tag_scope_ads_on", " " );
	level.arz_stowHide[ "fn2000_mp" ] = strTok( "tag_acog_2 tag_heartbeat tag_silencer tag_thermal_scope", " " );
	level.arz_stowHide[ "kriss_mp" ] = strTok( "tag_sight_on tag_silencer", " " );
	level.arz_stowHide[ "kriss_silencer_mp" ] = strTok( "tag_cheytac_scope tag_silencer", " " );
	level.arz_stowHide[ "m21_acog_mp" ] = strTok( "tag_rem700_scope", " " );
	level.arz_stowHide[ "m21_mp" ] = strTok( "tag_acog", " " );
	level.arz_stowHide[ "m40a3_mp" ] = strTok( "tag_acog", " " );
	level.arz_stowHide[ "m4_mp" ] = strTok( "tag_laser_show tag_optic_hide tag_rail", " " );
	level.arz_stowHide[ "m4_silencer_mp" ] = strTok( "tag_scope tag_rail tag_laser_show tag_lense_hide", " " );
	level.arz_stowHide[ "masada_mp" ] = strTok( "tag_acog", " " );
	level.arz_stowHide[ "mg4_acog_mp" ] = strTok( "tag_cheytac_scope", " " );
	level.arz_stowHide[ "ranger_mp" ] = strTok( "tag_sight_on", " " );
	level.arz_stowHide[ "scar_acog_mp" ] = strTok( "tag_silencer tag_scope_st tag_scope_vz", " " );
	level.arz_stowHide[ "scar_mp" ] = strTok( "tag_susat tag_scope_vz tag_silencer", " " );
	level.arz_stowHide[ "scar_shotgun_mp" ] = strTok( "tag_susat tag_scope_st tag_silencer", " " );
	level.arz_stowHide[ "stinger_mp" ] = strTok( "tag_scope_ads_on tag_bullet_extmag1 tag_bullet_extmag tag_sight_on", " " );
	level.arz_stowHide[ "uzi_mp" ] = strTok( "tag_acog_2 tag_silencer tag_thermal_scope tag_heartbeat", " " );

	replaceFunc( maps\mp\gametypes\_weapons::stow_on_back, ::arz_stowOnBack );
}

arz_addRaw( list )
{
	names = strTok( list, " " );
	for ( i = 0; i < names.size; i++ )
		level.arz_rawWeapon[ names[ i ] ] = true;
}

arz_stowOnBack()
{
	currentWeapon = self getCurrentWeapon();
	currentIsAlt = maps\mp\gametypes\_weapons::isAltModeWeapon( currentWeapon );

	stowWeapon = undefined;
	stowCamo = 0;
	stowOffsetModel = undefined;
	large_projectile = self maps\mp\gametypes\_weapons::stowPriorityWeapon();

	if ( large_projectile != "" )
	{
		stowWeapon = large_projectile;
	}
	else
	{
		weaponsList = self getWeaponsListPrimaries();
		for ( i = 0; i < weaponsList.size; i++ )
		{
			weaponName = weaponsList[ i ];

			if ( weaponName == currentWeapon )
				continue;

			invType = weaponInventoryType( weaponName );
			if ( invType != "primary" )
			{
				if ( invType == "altmode" )
					continue;

				if ( weaponClass( weaponName ) == "pistol" )
					continue;
			}

			if ( weaponType( weaponName ) == "riotshield" )
				continue;

			if ( currentIsAlt && weaponAltWeaponName( weaponName ) == currentWeapon )
				continue;

			stowWeapon = weaponName;
			stowOffsetModel = maps\mp\gametypes\_weapons::getStowOffsetModel( stowWeapon );

			if ( stowWeapon == self.primaryWeapon )
				stowCamo = self.loadoutPrimaryCamo;
			else if ( stowWeapon == self.secondaryWeapon )
				stowCamo = self.loadoutSecondaryCamo;
			else
				stowCamo = 0;
		}
	}

	if ( !isDefined( stowWeapon ) )
		return;

	if ( large_projectile != "" )
		self.tag_stowed_back = level.stow_priority_model_array[ large_projectile ];
	else
		self.tag_stowed_back = getWeaponModel( stowWeapon, stowCamo );

	attachTag = "tag_stowed_back";
	if ( isDefined( stowOffsetModel ) )
	{
		self attach( stowOffsetModel, "tag_stowed_back", true );
		attachTag = "tag_stow_back_mid_attach";
	}

	self attach( self.tag_stowed_back, attachTag, true );

	if ( isDefined( level.arz_rawWeapon[ stowWeapon ] ) )
	{
		// a launcher slot shows the stock launcher model, which has none of these parts
		if ( large_projectile != "" )
			return;

		hideTagList = level.arz_stowHide[ stowWeapon ];
	}
	else
	{
		// weapons from the fastfiles keep their strings, so these are safe to ask for
		hideTagList = getWeaponHideTags( stowWeapon );
	}

	if ( !isDefined( hideTagList ) )
		return;

	for ( i = 0; i < hideTagList.size; i++ )
		self hidePart( hideTagList[ i ], self.tag_stowed_back );
}
