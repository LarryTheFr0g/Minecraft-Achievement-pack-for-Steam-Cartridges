# Minecraft (java) [Achievement pack](https://github.com/gunCannoli/steam-cartridges/blob/main/Achievements.md#achievement-packs) for [Steam Cartridges](https://github.com/gunCannoli/steam-cartridges)

## Contains:
Achievement pack with Icons, ingame descriptions and Achievements Global Unlock % (not exactly accurate as I could not find much data)\
A Wrapper that manages logging of achievements

## Achievement Detection and inner workings:
A PowerShell wrapper `mc-wrapper.ps1` scans games latest.log for chat logs of `"[System] [CHAT] X has made the advancement [Achievement Name]"` and logs just the advancement name to `.minecraft/logs/my-advancements.log` for Steam Cartridges to read and unlock appropriate achievement on Steam 
We point Steams Minecraft Shortcut at it and launch the game with it to maintain tracking of play time
if Steam Cartridges is pointed directly at Minecrafts latest.log file it causes a crash, the PowerShell wrapper handles this by sifting trough the log file in the background, running only while the game is running

## Important:
for logging to work it is required that a gamerule `show_advancement_messages` is set to `true` (it is set to `true by default` so don't worry, if you see advancements in chat it will work)\
\
**there is no way, as far as i looked, to differentiate between what advancements are unlocked on which world**, please keep that in mind\
for example:\
you close your survival world, open a creative one and kill the ender dragon, the advancement will pop up in chat, causing it to be unlocked on Steam\
if you want to prevent this from happening set gamerule show_advancement_messages to false on worlds where you don't want to earn steam achievements on

**tl;dr**\
`mc-wrapper.ps1` handles achievement logging and is unfortunately required, it also handles launching minecraft and should be set as the program in steam \
`/gamerule show_advancement_messages false` = no steam achievements are gained while you play on that world\
`/gamerule show_advancement_messages true` = steam achievements unlock as well, this is the default for all worlds made

## Install

Requires [Millennium](https://steambrew.app), [Steam Cartridges](https://github.com/gunCannoli/steam-cartridges)

 1. Download `packs.zip` and `mc-wrapper.ps1`.

 2. Extract `packs.zip` into `<Steam>/millennium/config/steam-cartridges/packs`, so that the folder `minecraft` and the file `minecraft.json` are both in`/millennium/config/steam-cartridges/packs`.

 3. Put `mc-wrapper.ps1` somewhere where you wont accidentally delete it, I suggest the Minecraft Launcher or .minecraft folder.

 4. Open `mc-wrapper.ps1` in notepad and replace YOUR MINECRAFT USERNAME with your username as it shows in minecraft chat and YOUR MINECRAFT LAUNCHER LOCATION with your minecraft launcher installation folder (NOT .minecraft, usually `C:\Program Files (x86)\Minecraft Launcher\MinecraftLauncher.exe`)

 5. Restart Steam.

 6. Add Minecraft as a nonsteam game

 7. In Steam navigate to `Steam&gt;Millenium&gt;Plugins&gt;Steam Cartridges&gt;Configure&gt;Review Your Games` then on the left select `Minecraft` and hit `Find Matches for 1 game`

 8. scroll down to `Achievements`and select `Achievement pack` and click `Set up` then click `Select` on minecraft and hit confirm, once it confirms as loaded you may go back into your Steam Library.

 9. Right Click on Minecraft in Steam go to Properties... and then Shortcut

10. set TARGET to `"C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe"`

11. set LAUNCH OPTIONS to `-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "C:\Program Files (x86)\Minecraft Launcher\mc-wrapper.ps1"` (everything in quotation marks should match to your wrapper location, where you placed your mc-wrapper.ps1 in step 3.)

12. You are finally done.
## Update:
To update, simply download the latest `packs.zip` and do just step 2. You wont lose your progress or unlocked achievements.
