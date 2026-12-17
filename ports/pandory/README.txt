CANNONBALL (OutRun engine) for Pandory DX
=========================================
CannonBall is an enhanced OutRun engine by Chris White (https://github.com/djyt/cannonball).
This is v0.34 built for the Pandory DX. Port source: https://github.com/Poligraf/cannonball (branch pandorydx).

WHAT YOU MUST ADD YOURSELF
--------------------------
The OutRun (Revision B) ROM files, copied by hand into this folder's  roms/  folder:
  <card>/pandory/cannonball/roms/
The game finds them by their contents (CRC32), so the file names may differ. roms/roms.txt lists
the files it looks for. No ROMs are shipped with this package.

START
-----
Start "cannonball" from the front end (roms_pandory/scripts/cannonball.sh).

CONTROLS (cabinet)
------------------
  Arrows         steer; in the menus Up/Down move
  A              accelerate
  B              brake
  C              gear shift (click to change low/high)
  D              coin (the game starts on free play)
  E              change view point
  1 (P1 Start)   start
  I (P1 Select)  open the menu
  2 (P2 Start) or 9 (P2 Select)   also open the menu
  Player 2 keys and F, K-P do nothing in this game.
In the menus: 1 (Start), A or C choose; each submenu has a BACK entry.
The menu key ends the race, as the original F5 does.
Quit: choose EXIT in the menu.

PICTURE
-------
640x480 is the device's screen: the picture is 2x (640x448), centred, with thin black bars above and below.
On a 1280x720 screen it is 3x (960x672), centred. Change PANDORY_SCALE=integer|fit|stretch in the launcher
(remove the # in front of "export PANDORY_SCALE" in cannonball.sh).
The game's own menu still has its video and sound options.

FILES IT CREATES
----------------
cannonball.log   launcher and game log (create an empty file named  nolog  here to stop it)
config.xml       settings (delete it to get the Pandory defaults back from the package)
hiscores*.xml   score files (delete to reset)

VOLUME
------
The volume knob on the cabinet sets the volume. The launcher logs the mixer's level at start.

LICENCE
-------
CannonBall licence: LICENSE.txt. Boost (header-only parts compiled in): licenses/. Built with Linaro GCC 6.3.1 and
the device's SDL 2.0.7.
