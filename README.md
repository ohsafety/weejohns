# Wee John's Procedures Pack

A free client mod for **Standard Procedures**, made for the **[24/7] Wee John's Procedures**
server, with tools for lobbies you host yourself.

**On the main menu:** a **Join Wee Johns** button that shows how many are on and what's being
played. If the server is full, it waits for a slot and joins for you. The **?** in the corner lists every key.

**On Wee Johns:** +25% XP, 800 coins the first time you join with it and a free daily spin.
Press **F6** for levels and rewards, 71 achievements with titles to wear, name colours and titles, nine games to play between
rounds, bets on the round itself, a stock market, challenges against other players, the leaderboards (gambling and hall of
shame included) and one-click reports. Open bets keep their countdown on screen with the menu closed.

You can also ping a spot for teammates who have the mod (**N** or the first mouse thumb button,
twice for danger), press **F5** between rounds to start sooner, and see a helmet on an armoured VIP.

**On any server:** a list of who's speaking, for voices you can hear. Press **F10** for field of view,
crosshair, resolution and graphics settings, and a steadier frame rate in big fights.

**In lobbies you host:** press **F7**. Nobody else needs the mod.

- Load any map and mode, start, skip or extend rounds, or let the lobby run itself.
- Kick, kick for a while, ban, warn, and remove people after too many team kills.
- Move players, mix or swap the teams, bring someone back into the round.
- Set the lobby's name, size, password and who can join, and give out any item.
- Let loose a monster, give players bodyguards, or fire rockets.
- Read back a log of what happened. Kills stay hidden while you're alive in the round.

**F9** closes every menu and hides the cursor, if it ever gets stuck.

Players without it aren't affected. It runs no other programs, and links open in your browser
only when you press them. Settings are kept in `user://wjsp_prefs.cfg`. The whole mod is one readable
GDScript file (`main.gd`).

---

## Updates

From version 2.6 the mod checks for a new version when the game starts, and shows a notice on the
main menu. Press **Update now** and it swaps the new one in for the next time you play, whether you
used the installer or ULM. Tick **Always update by itself** if you'd rather not be asked. Both are
switches under **F6 → Menu settings**.

It reads [`version.json`](version.json) from this repo and sends nothing about you. A download is
only used if it matches the SHA-256 fingerprint listed there and compiles in your copy of the game.

**On an older version?** Update once by hand: download the installer again and run `install.bat`
(it replaces the copy you have and keeps your settings), or put the new zip in your `mods` folder.

---

## Install

Pick **one** method. If you get stuck on step with a "config file", skip straight to
**Method 2** — it needs no file to be created.

### Method 1 — One-click installer (easiest)

1. Download **[`WeeJohns_EasyInstaller.zip`](WeeJohns_EasyInstaller.zip)** and unzip it anywhere.
2. Double-click **`install.bat`**.
3. Windows SmartScreen may show *"Windows protected your PC"* — that's normal for an
   unsigned script. Click **More info → Run anyway**.
4. It finds the game and sets everything up. Launch Standard Procedures, press **Join
   Wee Johns** on the main menu, then **F6** for your menu.

Remove it any time with **`uninstall.bat`**.

> If your antivirus blocks or deletes `install.bat`, don't fight it — use Method 2.

### Method 2 — Manual, no scripts (nothing to create)

This is the one to use if **"Windows won't let me make a config file"**. You don't
make one — it's already made for you; you just copy files in.

1. Download **[`WeeJohns_EasyInstaller.zip`](WeeJohns_EasyInstaller.zip)** and unzip it.
2. Open the **`Manual install (no scripts)`** folder inside it.
3. Find your game folder: in Steam, right-click **Standard Procedures → Manage →
   Browse local files** (the folder with `Standard_Procedures.exe`).
4. Copy these three items into that game folder:
   - `wjloader.gd`
   - `override.cfg`
   - the whole `WeeJohnsServerPack` folder

   Choose **Replace** if Windows asks.
5. Launch the game, join a server, press **F6** / **F7**.

Full walkthrough is in `READ ME FIRST.txt` next to those files.

### Method 3 — ULM mod loader (if you already use it)

Download **[`WeeJohnsServerPack.zip`](WeeJohnsServerPack.zip)** and drop it into your
Standard Procedures **`mods`** folder. ULM loads it automatically. The installer from Method 1
also works: it notices ULM, puts the mod in the `mods` folder and clears out older copies.

> Don't combine methods — if you have ULM, use Method 3 only. Running the Method 1/2
> loader *and* ULM for the same pack at once can double-load it.

---

## Wee Johns Tweaks

This is part of the Server Pack now, from version 2.14: press **F10**. If you have the separate mod
as well, delete it from your `mods` folder. Your settings carry over.

It gives you field of view, crosshair styles and graphics settings: resolution (lower for speed, or
higher than the game's own 720p), texture size, shadows, and presets down to **Potato** for really
weak PCs. It also makes joining a team easier in big lobbies: clicking a name joins that team, and
right-clicking it opens that player's options. To go without it, turn it off under
**F6 → Menu settings**.

Want only this part? Download **[`WeeJohnsTweaks.zip`](WeeJohnsTweaks.zip)** instead of the pack and
drop it into your Standard Procedures **`mods`** folder. The source is in [`tweaks`](tweaks).

---

## Troubleshooting

- **No F6 menu after installing.** Make sure you're actually **in a server**, not on
  the main menu. Then check your game folder really has `wjloader.gd` and a
  `WeeJohnsServerPack` folder — and that it isn't nested as
  `WeeJohnsServerPack\WeeJohnsServerPack` (delete the inner one if so).
- **It worked, then disappeared.** Steam's **Verify integrity of game files** deletes
  loose mod files. Re-run `install.bat`, or re-copy the files (Method 2).
- **Antivirus/SmartScreen won't let the installer run.** Use Method 2 — it's only
  copying files, no scripts.
- **You already have `override.cfg` (e.g. from ULM) and don't want to lose it.**
  Don't overwrite it. Open it in Notepad and add this one line under the
  `[autoload]` line, then save:

  ```
  WJLoader="*res://wjloader.gd"
  ```

- **"Windows keeps naming my file `override.cfg.txt`."** You don't need to make the
  file at all — use the ready-made `override.cfg` from Method 2. (If you ever do need
  to see real extensions: File Explorer → **View → Show → File name extensions**.)

---

## Links

- Nexus Mods: https://www.nexusmods.com/standardprocedures/mods/117

## Build

There's nothing to build — Standard Procedures runs this GDScript directly through
its mod loader. The contents of this repo are the mod.
