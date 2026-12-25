# Wee John's Procedures Pack

A client-side cosmetic / UI mod for **Standard Procedures**, used by the
**[24/7] Wee John's Procedures** server. It adds name colours, titles, a levelling
battle pass, an inventory, and a one-click "Join Wee Johns" button to the main menu.

It is **purely client-side and cosmetic**. It does not make any network requests
and runs no external processes; its only file access is a small local settings
file (`user://wjsp_prefs.cfg`) that remembers your dark-mode choice. The whole
mod is a single readable GDScript file (`main.gd`) — nothing is compiled or hidden.

## Features

- Name colours (static + animated) with adjustable animation speed
- Titles, including achievement, level and seasonal titles
- F6 menu: stats, a battle-pass style level-reward track, leaderboard,
  colours, titles, a full **Inventory** tab for equipping/unequipping, wallet,
  info and reporting
- Dark/light theme toggle
- "Join Wee Johns" button on the main menu that finds and joins the server

## Install

**With the ULM mod loader (recommended):**
Drop `WeeJohnsServerPack.zip` (from the [Releases](../../releases) page or Nexus)
into your Standard Procedures `mods` folder. ULM loads it automatically.

**Without ULM:**
Use the easy installer (`WeeJohns_EasyInstaller.zip` on the Releases page) and run
`install.bat`. It sets up a minimal loader for you. `uninstall.bat` removes it.

## Links

- Nexus Mods: https://www.nexusmods.com/standardprocedures/mods/117

## Build

There's nothing to build — Standard Procedures runs this GDScript directly through
its mod loader. The contents of this repo are the mod.
