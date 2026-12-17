# ARZ Sniper Warfare: Resurrected

Fixes for the ARZ Sniper Warfare (arz_rereleased) mod for IW4x so it can be played
in private matches with bots, now that the original arz.gg servers are gone.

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
- Meant to be used with the current Bot Warfare in `userraw`; the old copy bundled in
  the mod is dropped.

## Layout

- `src/data/` - contents of `data.iwd` (menus, weapon files)
- `src/scripts/` - GSC loaded by IW4x from the mod folder
- `build.sh` - packs `data.iwd`, optionally installs

The large asset files from the original release (`images.iwd`, `mod.ff`) are not
included. You need an existing `mods/arz_rereleased` install.

## Build and install

```sh
./build.sh install "/path/to/Call of Duty Modern Warfare 2"
```

Then in IW4x: Mods, load arz_rereleased, Create Game.

## Credits

ARZ Sniper Warfare by its original authors. Bot Warfare by ineedbots.
