# Wee John's Procedures Pack

A client mod for Standard Procedures. It adds view and graphics settings, tools for hosting your
own lobbies, and menus for the Wee Johns 24/7 server. Nobody else in the lobby needs it.

[Download the installer](https://github.com/ohsafety/weejohns/raw/main/WeeJohns_EasyInstaller.zip) |
[Download for ULM](https://github.com/ohsafety/weejohns/raw/main/WeeJohnsServerPack.zip) |
[Nexus Mods](https://www.nexusmods.com/standardprocedures/mods/117)

## On any server

- Field of view from 85 to 110
- Crosshair shape, colour and size, set for every gun, each hand, or each weapon
- Resolution, shadows, textures and effects, with presets for slower PCs
- Steadier frame rate in big fights
- A list of who's talking near you
- Click a name on the team screen to join that team
- Fixes item names getting stuck in the top left corner

## When you host

- Load any map and mode, and skip or extend rounds
- Leave the lobby running by itself, changing maps as it goes
- Kick, ban, or automatically remove team killers
- Move players, shuffle teams, or bring someone back into the round
- Change the lobby's name, size and password
- Spawn items, bodyguards, turn a player into a monster, or make them explode

## On Wee Johns

There's a join button on the main menu, which waits for a slot if the server is full. In game you
get levels, achievements, titles and name colours, leaderboards, and games to play with coins you
earn. You can also ping spots for teammates who have the mod.

## Keys

| Key | |
|---|---|
| F10 | View, crosshair and graphics |
| F7 | Host tools |
| F6 | Wee Johns menu and mod settings |
| N | Ping (Wee Johns only) |
| F5 | Ready up (Wee Johns only) |
| F9 | Close every menu, if the cursor gets stuck |

The ? on the main menu shows these in game.

## Install

**Installer.** Unzip `WeeJohns_EasyInstaller.zip` and run `install.bat`. It finds the game, asks
whether you use ULM, and does the rest. It also updates or removes a copy you already have. Windows may
warn you that the script is unsigned. Click More info, then Run anyway.

**ULM, by hand.** Put `WeeJohnsServerPack.zip` in your `mods` folder.

**No ULM, by hand.** Unzip the installer and open `Manual install (no scripts)`. Copy `wjloader.gd`,
`override.cfg` and the `WeeJohnsServerPack` folder next to `Standard_Procedures.exe`. If you already
have an `override.cfg`, keep yours and add this line under `[autoload]`:

```
WJLoader="*res://wjloader.gd"
```

Only use one of these. To find the game folder in Steam, right-click the game, then Manage, then
Browse local files.

If you had Wee Johns Tweaks, it's included now. The installer removes the old one. By hand, delete
it yourself. Your settings carry over.

## Updates

The mod checks this repo when the game starts and tells you on the main menu if there's a new
version. You can have it update by itself, or turn the check off, in F6 under Menu settings.
Nothing about you is sent.

## Problems

**F6 does nothing.** The mod isn't loading. Check that the game folder has `wjloader.gd` and
`WeeJohnsServerPack`, without a second `WeeJohnsServerPack` inside it. With ULM, check your `mods`
folder instead.

**It stopped working after a Steam update or file check.** Steam can remove mod files. Install it
again.

**Antivirus blocks the installer.** Install it by hand. That only copies files.

The source is `main.gd`. The view and graphics part is also in `tweaks`, and you can
[download it on its own](https://github.com/ohsafety/weejohns/raw/main/WeeJohnsTweaks.zip) for ULM.
