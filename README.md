# shavit-globalcp
A plugin for bhoptimer that provides features that can teleport to other player's checkpoints.
- note: If your server sets `shavit_checkpoints_enabled` to `0`, do not use this plugin.
# Dependencies
- [bhoptimer](https://github.com/shavitush/bhoptimer) >= 3.2.0 (temporarily not avaliable)
- multicolors (for compiling)
# Installation
Clone the repository and drag & drop `./addons` dictionary to `/foo/bar/cstrike/`.
# Commands
```
!gcp - Show a menu that lists checkpoints that all players saved.
!getcp <global cp num> - Copy a checkpoint to your menu from global cps menu.
!saveloc [posX|posY|posZ|angleX|angleY|angleZ|velX|velY|velZ] - Make a checkpoint.
```