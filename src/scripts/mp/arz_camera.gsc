// ARZ Sniper Warfare: third / first person toggle.
// Bound key sends the client command "arz_togglecam" (bound to H from the main menu,
// see ui_mp/main_text.menu). Scoping in drops back to first person so sniper scopes
// still work, and third person comes back when you stop aiming.

init()
{
	level thread arz_cam_onPlayerConnect();
}

arz_cam_onPlayerConnect()
{
	for ( ;; )
	{
		level waittill( "connected", player );

		if ( !isDefined( player.pers[ "arz_tpp" ] ) )
			player.pers[ "arz_tpp" ] = false;

		player thread arz_cam_onToggle();
		player thread arz_cam_onPlayerSpawned();
	}
}

arz_cam_onToggle()
{
	self endon( "disconnect" );

	self notifyOnPlayerCommand( "arz_togglecam", "arz_togglecam" );

	for ( ;; )
	{
		self waittill( "arz_togglecam" );

		self.pers[ "arz_tpp" ] = !self.pers[ "arz_tpp" ];
		self arz_cam_apply( self.pers[ "arz_tpp" ] );

		if ( self.pers[ "arz_tpp" ] )
			self iPrintln( "Third person ^2ON" );
		else
			self iPrintln( "Third person ^1OFF" );

		self notify( "arz_cam_changed" );
		if ( self.pers[ "arz_tpp" ] && isAlive( self ) )
			self thread arz_cam_adsWatch();
	}
}

arz_cam_onPlayerSpawned()
{
	self endon( "disconnect" );

	for ( ;; )
	{
		self waittill( "spawned_player" );

		self arz_cam_apply( self.pers[ "arz_tpp" ] );
		if ( self.pers[ "arz_tpp" ] )
			self thread arz_cam_adsWatch();
	}
}

arz_cam_apply( on )
{
	if ( on )
		self setClientDvar( "cg_thirdPerson", 1 );
	else
		self setClientDvar( "cg_thirdPerson", 0 );
}

// while third person is on, switch to first person whenever the player scopes in
arz_cam_adsWatch()
{
	self endon( "disconnect" );
	self endon( "death" );
	self endon( "arz_cam_changed" );

	scoped = false;

	for ( ;; )
	{
		wait 0.05;

		ads = self playerADS() > 0.3;
		if ( ads == scoped )
			continue;

		scoped = ads;
		self arz_cam_apply( !scoped );
	}
}
