# Wand Play

Personal, non-commercial wand and letters game for my son. Open https://critt12.github.io/wand-play/ in Safari or Chrome on iPad.

- Tracks a retroreflective wand tip with the camera (all on the device).
- `ai/` holds Google MediaPipe Tasks Vision (Apache 2.0, see `ai/LICENSE`) and its hand landmarker model, used in a background worker to see hands, help find the wand, and let a bare hand play.
