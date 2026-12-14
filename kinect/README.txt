WAND PLAY WITH AN XBOX 360 KINECT (Windows PC)
================================================

The Kinect lights the room with its own invisible infrared light, so the wand's
reflective tip shines for it without any lamp. Its body tracking finds the arm
holding the wand. This helper passes both to the game.

ONE-TIME SETUP
1. Leave the Kinect UNPLUGGED for now.
2. Install "Kinect for Windows SDK v1.8" from Microsoft's website
   (the SDK, not only the "Runtime": the Xbox 360 Kinect needs the full SDK).
3. Restart the PC.
4. Plug the Kinect into its adapter, the adapter's power plug into the wall,
   and the adapter's USB plug into the PC. Windows installs the drivers
   (the Kinect's green light comes on when it is ready).
5. Put this folder somewhere handy (for example the Desktop).

PLAYING ON THE PC (TV or monitor)
1. Double-click start-kinect.bat. A black window opens and says "Kinect helper running".
   If Windows warns about the file, choose "More info" then "Run anyway" (or "Run").
2. Open Chrome or Edge at:   http://localhost:8080/?kinect=1
3. Tap the star to start. Keep the black window open while playing.

PLAYING ON THE IPAD (game on the iPad, Kinect on the PC, same Wi-Fi)
1. Right-click start-kinect-ipad.bat and choose "Run as administrator".
2. The window shows an address like  http://192.168.1.20:8080/?kinect=1
   Open exactly that in Safari on the iPad.
   (If Windows asks whether to allow access on networks, allow private networks.)

WHERE TO PUT THE KINECT
- Below or above the screen, facing the player, about 0.6 to 1.8 m (2 to 6 ft) off the floor.
- The player stands 1.2 to 3.5 m (4 to 11 ft) away, whole body in view.
- Sunlight through a window floods infrared: close the curtains on that side if tracking is poor.

IF SOMETHING IS OFF
- Moving the wand right moves the star left: open the game's settings (round button,
  hold it) and switch "Mirror".
- The settings panel shows "Kinect: 30 fps, body tracked" when everything is working.
- "No working Kinect found ... NotPowered": the adapter's power plug is not in the wall.
- Picture too dark or too bright: start with a fixed brightness, for example
  start-kinect.bat -Gain 0.3   (bigger number = brighter).
- Tilt the Kinect's motor: start-kinect.bat -Tilt 10   (-27 to 27 degrees).

Nothing is saved and no picture leaves the PC. The helper only fetches the game's
page from the website and serves it on this PC.
