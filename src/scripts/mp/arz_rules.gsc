// ARZ Sniper Warfare: match rules.
//
// No deathstreaks: the stock class code (maps/mp/gametypes/_class.gsc) only hands out a
// deathstreak when self.pers["cur_death_streak"] > 0 at spawn, so the counter is kept at
// 0 for everyone. The player's best-deathstreak stat is still recorded by _damage.gsc
// before we clear it.

init()
{
	level thread arz_rules_onPlayerConnect();
}

arz_rules_onPlayerConnect()
{
	for ( ;; )
	{
		level waittill( "connected", player );
		player thread arz_noDeathstreaks();
	}
}

arz_noDeathstreaks()
{
	self endon( "disconnect" );

	deathstreaks = strTok( "specialty_copycat specialty_combathigh specialty_grenadepulldeath specialty_finalstand", " " );

	for ( ;; )
	{
		self.pers[ "cur_death_streak" ] = 0;

		self waittill( "death" );
		waittillframeend; // _damage.gsc bumps the counter during the kill callback
		self.pers[ "cur_death_streak" ] = 0;

		self waittill( "spawned_player" );
		waittillframeend;

		// belt and braces: strip any deathstreak perk that still got through
		for ( i = 0; i < deathstreaks.size; i++ )
		{
			if ( self maps\mp\_utility::_hasPerk( deathstreaks[ i ] ) )
				self maps\mp\_utility::_unsetPerk( deathstreaks[ i ] );
		}
	}
}
