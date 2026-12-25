# Wee John's Procedures Pack

A client-side cosmetic / UI mod for **Standard Procedures**, used by the
**[24/7] Wee John's Procedures** server. It adds name colours, titles, a levelling
battle pass, an inventory, and a one-click "Join Wee Johns" button to the main menu.

It is **purely client-side and cosmetic**. It does not make any network requests
and runs no external processes; its only file access is a small local settings
file (`user://wjsp_prefs.cfg`) that remembers your dark-mode choice. The whole
mod is a single readable GDScript file (`main.gd`) — nothing is compiled or hidden.

## Install

**Easy installer (recommended):**
Download [`WeeJohns_EasyInstaller.zip`](WeeJohns_EasyInstaller.zip) from this repo and run
`install.bat`. It sets up a minimal loader for you — no other mods needed.
`uninstall.bat` removes it.

**With the ULM mod loader:**
Download [`WeeJohnsServerPack.zip`](WeeJohnsServerPack.zip) from this repo and drop it
into your Standard Procedures `mods` folder. ULM loads it automatically.

## Links

- Nexus Mods: https://www.nexusmods.com/standardprocedures/mods/117

## Build

There's nothing to build — Standard Procedures runs this GDScript directly through
its mod loader. The contents of this repo are the mod.
