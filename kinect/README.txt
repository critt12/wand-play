WAND PLAY WITH AN XBOX 360 KINECT (Windows PC)
================================================
Full guide with pictures: https://critt12.github.io/wand-play/kinect/

The Kinect lights the room with its own invisible infrared light, so the wand's
reflective tip shines for it in any room light, even in the dark. Its depth
camera knows who is a person and how far away, and its body tracking finds the
arm holding the wand. This helper passes all of it to the game, live. Nothing
from the Kinect is ever saved.

WHAT YOU NEED
- Xbox 360 Kinect (model 1414 or 1473)
- Xbox 360 Kinect power adapter: 12V 1.08A, with a USB plug and a wall plug
- A Windows 10 or 11 PC with a free USB port on the back
- Edge or Chrome (Edge comes with Windows)
- Best: the PC connected to the TV by HDMI, the Kinect on top of or under the TV

NO KINECT YET? TRY EVERYTHING ELSE NOW
Double-click "Try without Kinect (demo).bat". A pretend Kinect shows a pretend
player waving a wand, jumping, raising both hands and squatting. The game opens
full screen and says DEMO. If that works, everything except the sensor itself
is ready. (Nothing needs installing for the demo.)

ONE-TIME SETUP
1. Leave the Kinect UNPLUGGED for now.
2. Install "Kinect for Windows SDK v1.8" (KinectSDK-v1.8-Setup.exe):
   https://www.microsoft.com/en-us/download/details.aspx?id=40278
   Restart the PC.
3. Plug the adapter's power brick into the wall, the Kinect into the adapter,
   and the adapter's USB plug into a USB port on the BACK of the PC (not a hub).
   Wait a minute while Windows sets up the drivers.
4. Unzip this folder somewhere easy (for example the Desktop).
5. Double-click check-kinect.bat. It checks everything and says what to fix.
   It also offers to turn off USB power saving (which can drop the Kinect
   mid-game) and to put a "Wand Play (Kinect)" button on the desktop.
   It changes nothing unless you answer Y.
   (On Windows 11, see "IF THE KINECT IS NOT FOUND" below.)

PLAY
1. Double-click "Play Wand Play.bat". A helper window opens (keep it open) and
   the game opens full screen. If Windows asks about the firewall, click Allow.
2. Tap the star to start. The Kinect aims itself at the player in the first
   few seconds (you will hear the motor).
3. Alt+F4 closes the game. Close the helper window to stop the Kinect.
   On the iPad instead: right-click start-kinect-ipad.bat > Run as administrator,
   then open the address it shows in Safari (same Wi-Fi).

WHERE TO PUT IT
- Kinect centred on the TV, 0.6 to 1.8 m (2 to 6 ft) off the floor, level.
- Player stands 1.5 to 3 m (5 to 10 ft) away: a child at about 2 m (6-7 ft).
- Clear floor between them. Nothing shiny (mirrors, glass doors) behind the player.
- Sunlight blinds the Kinect's infrared: close curtains on sunny windows in view.
  Old-style hot bulbs and halogens do too; LED bulbs are fine.

MAGIC SHADOW (a Kinect-only game)
His own glowing outline is on the screen. Stars fall and bubbles float up:
any part of him catches them (hands, head, feet), and so does the wand.
It is in the game rotation and in the settings' game list. Outline only:
never a picture.

IF THE KINECT DROPS OUT
A bumped cable, the power plug, or Windows resetting the USB port: the helper
picks the Kinect up again by itself as soon as it is back, and the game says
what happened and when it is back. If the helper window itself is closed,
the game says so too, and reconnects once you start it again.

THE WAND TIP LEARNS ITS OWN BRIGHTNESS
The helper learns how bright your wand tip is (from the brightest small spot
near the player's hand), so a duller tip or a farther player still works.
The Kinect check screen shows what it learned.

BODY MOVES (all games except letters and goodnight)
- Jump: the scene's big wave spell
- Both hands up over the head: a circle spell and a star shower
- Squat down low: a falling spell and bubbles
Turn off with "Body moves" in the grown-up settings (hold the gear).

GROWN-UP SETTINGS (hold the gear) in Kinect mode
- Body moves on/off
- Switch wand player: when the Kinect follows the wrong person
- Aim the Kinect: re-aims the motor at the player
- Kinect check: what the Kinect sees and decides, live: the player's outline,
  the skeleton, the wand tip, ignored lamps, distance, and meters for each
  body move. If something looks wrong, take a photo of it and send it.
- Hands play: a raised free hand (or a second player's hands) also plays
- Mirror: if moving right moves the magic left

IF THE KINECT IS NOT FOUND (mostly Windows 11)
Run check-kinect.bat and follow it. In short, in this order:
  a) Unplug USB and power for 10 s; power first, then USB into a back port.
  b) Windows Security > Device security > Core isolation > Memory integrity:
     Off, restart. (A security feature: turn it back on if you stop using it.)
  c) Device Manager > View > Show hidden devices: uninstall all Kinect entries
     (delete driver), uninstall the SDK, restart, reinstall the SDK, restart.
Green light on the Kinect blinking but never steady = no driver yet.

OPTIONS (add after the .bat name in a command window, or edit the .bat)
  -Port 8090     use another port if 8080 is taken
  -Flip          mirror left/right
  -Gain 0.3      fixed infrared brightness instead of automatic
  -Tilt 10       set the motor angle (-27 to 27) and leave it there
  -NoAutoTilt    never move the motor
  -NoLock        let the Kinect choose who to track by itself

The helper keeps a copy of the game files on this PC
(%LOCALAPPDATA%\WandPlayKinect) so the game still starts without internet.
