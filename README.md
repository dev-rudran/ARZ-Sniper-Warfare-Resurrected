# ARZ Sniper Warfare: Resurrected

The ARZ Sniper Warfare mod for IW4x (Modern Warfare 2), fixed so it can be played
in private matches with bots now that the original arz.gg servers are gone.

## Install

1. Download `ARZ-Sniper-Warfare-Resurrected.zip` from the
   [latest release](../../releases/latest).
2. Extract it into your game's `mods` folder, so you end up with
   `Call of Duty Modern Warfare 2/mods/ARZ-Sniper-Warfare-Resurrected/`.
3. For bots, install [Bot Warfare](https://github.com/ineedbots/iw4_bot_warfare)
   into `userraw` as its readme describes.
   Then copy `userraw/scriptdata/waypoints` to
   `mods/ARZ-Sniper-Warfare-Resurrected/scriptdata/waypoints`: with a mod loaded, Bot
   Warfare only looks there, and without waypoints the bots walk into walls.
4. In IW4x: Mods, load ARZ-Sniper-Warfare-Resurrected, then Create Game.

In game, open the menu and use Change Primary / Change Secondary to pick a sniper
(E / R to switch pages).

Press H (or Third Person in the in-game menu) to switch between third and first
person. Scoping in goes back to first person so the scope works. The H bind is set
once from the main menu; rebind it with `bind <key> arz_togglecam`.

## What's changed from the original

- Main menu has Create Game again (private match lobby), plus Join Game and Mods.
- Dead arz.gg server buttons and links removed.
- The mod no longer overrides IW4x's own `createserver` menu.
- In-game score bar and weapon bar load again: macro parameters named `string` and
  `weaponName` clashed with menu expression keywords in current IW4x.
- `scripts/mp/arz_loadout.gsc` brings back the server side of the weapon picker that
  only ever ran on the arz.gg servers:
  - registers the `primary` / `secondary` script menus
  - gives the picked sniper right away and on every respawn
  - remembers picks across maps for the session
  - gives bots a random ARZ sniper each spawn
- Bots carry only their sniper (no pistol, no Last Stand) and get their ammo topped up.
- Deathstreaks are off for everyone (no Copycat, Painkiller, Martyrdom, Final Stand).
- Fixes a mid-match freeze on the x64 client when an ARZ sniper is stowed on a player's back (`arz_stowfix`, on by default).
- Fixes a crash on the x64 client when the Locus is drawn: four gun materials lacked a texture their shader needs (`tools/fix_modff.py`).
- The old Bot Warfare copy bundled with the mod is dropped; use the current one.

## Development

- `src/data/` - contents of `data.iwd` (menus, weapon files)
- `src/scripts/` - GSC loaded by IW4x from the mod folder
- `build.sh` - packs `data.iwd`, installs into a game folder, or builds the release zip

`images.iwd` and `mod.ff` are too big for git and only ship in the release zip.

```sh
./build.sh install "/path/to/Call of Duty Modern Warfare 2"
```

## Credits

ARZ Sniper Warfare by its original authors. Bot Warfare by ineedbots.
