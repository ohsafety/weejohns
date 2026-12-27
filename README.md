# Wee John's Procedures Pack

A client-side cosmetic / UI mod for **Standard Procedures**, used by the
**[24/7] Wee John's Procedures** server. It adds name colours, titles, a levelling
battle pass, an inventory, and a one-click "Join Wee Johns" button to the main menu,
plus an **F6** control panel and **F7** admin window.

It is **purely client-side and cosmetic**. It makes no network requests and runs no
external processes; its only file access is a small local settings file
(`user://wjsp_prefs.cfg`) that remembers your dark-mode choice. The whole mod is a
single readable GDScript file (`main.gd`) — nothing is compiled or hidden. The pack
is optional: the server plays fine without it, you just won't see the cosmetics or
the F6/F7 windows.

---

## Install

Pick **one** method. If you get stuck on step with a "config file", skip straight to
**Method 2** — it needs no file to be created.

### Method 1 — One-click installer (easiest)

1. Download **[`WeeJohns_EasyInstaller.zip`](WeeJohns_EasyInstaller.zip)** and unzip it anywhere.
2. Double-click **`install.bat`**.
3. Windows SmartScreen may show *"Windows protected your PC"* — that's normal for an
   unsigned script. Click **More info → Run anyway**.
4. It finds the game and sets everything up. Launch Standard Procedures, join a
   server, and press **F6** (menu) or **F7** (admin).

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
Standard Procedures **`mods`** folder. ULM loads it automatically.

> Don't combine methods — if you have ULM, use Method 3 only. Running the Method 1/2
> loader *and* ULM for the same pack at once can double-load it.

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
