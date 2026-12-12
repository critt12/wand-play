# Put the light on the tip, not the room

For an iPad 9th gen front camera, **put a small, diffused, battery-powered LED on the wand tip. Do not point lamps at the wand's retroreflective tip.** A retroreflector sends light back only toward its source, in a cone roughly **0.1 to 2 degrees** wide ([Retroreflector, Wikipedia](https://en.wikipedia.org/wiki/Retroreflector); [USPTO 5,171,624](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/5171624)). To help at all, a lamp would have to sit within about 1 to 2 cm of the lens. Lamps around the room return almost nothing to the camera. An active tip LED makes one trip to the camera instead of a round trip, so it falls off as 1/d² rather than roughly 1/d⁴. A rough estimate puts it **10 to 40 times brighter** at 2 m than a reflective tip lit from beside the lens. That is why every mass-market living-room tracker (Wii, PlayStation Move, TrackClip Pro) put the light on the tracked object or at a fixed point.

Your purple-dot test proves that some infrared gets through the iPad's IR-cut filter, and v10's "brightest colour channel" mode will count that purple. But a **visible, coloured, diffused LED** passes the filter at full strength, and it is eye-safe because it triggers the blink reflex. It is the most reliable first build. Use IR only if you want an "invisible magic" tip, and only after measuring 850 nm against 940 nm on your own iPad. Nobody has published that camera's infrared response.

The build is a ~$5-15 job: one LED, one resistor, a switched coin-cell or 2xAAA holder, and a slip-on sleeve that needs no glue or drilling. Online orders cover the IR LEDs, because no shop in the Madison/Ridgeland/Jackson area sells loose LEDs. On the software side, the biggest gains come from adding a colour signature, locking white balance, and coasting through brief losses. Exposure control is not available to a web page on iPad.

## A reflector needs the lamp touching the lens; an LED tip doesn't

The geometry rules out "point several lights at the wand." The observation angle is the angle at the reflector between the light source and the camera. Retroreflective performance drops as that angle grows. Sheeting is designed to work within **0.2 to 2.0 degrees**, and traffic engineering tests at 0.2 degrees ([USPTO 7,188,960](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/7188960); [NIST NBS 3789](https://nvlpubs.nist.gov/nistpubs/Legacy/RPT/nbsreport3789.pdf)).

Working that through (computed, not sourced), the farthest a lamp can sit from the lens is:

- **About 3.5 mm at 1 m and 7 mm at 2 m** to stay within 0.2 degrees.
- **About 17 mm at 2 m** to stay within 0.5 degrees.

A lamp 1 m to the side of a child standing 2 m away sits at about 27 degrees. Its light goes back to the lamp, not to the iPad. Motion-capture rigs ring the lens with IR LEDs for this reason, so that the return is "much brighter than any other light source in the room" ([US 7,633,521](https://www.google.co.uk/patents/US7633521)). Even then they need IR-pass cameras. The iPad front camera has an IR-cut filter, and its only possible "ring" would be LEDs taped to the bezel.

Brightness tells the same story. Take a typical 875 nm LED rated around **20 mW/sr at 100 mA** ([Vishay TSHA4400](https://www.tme.com/Document/ba96746897804ecc222036aeef16bffc/TSHA4400.pdf)), and an optimistic reflective tip about 1 cm across lit by a stronger lamp beside the lens. The estimate (inference) is that the passive return still arrives **10 to 40 times weaker** at 2 m. Doubling the distance costs the passive tip 16x and the active tip only 4x. Real conditions widen the gap: a curved tip, a lamp offset beyond 0.2 degrees, and unknown infrared performance from sheeting that is only rated in visible light.

Field experience agrees. TrackIR users found the reflective clip "far more sensitive to lighting conditions" than the LED clip ([AVSIM forum](https://www.avsim.com/forums/topic/467131-track-ir-with-or-without-the-leds/)). PlayStation Move's lit sphere "can be tracked even in complete darkness," and Sony picks a glow colour the room doesn't contain ([NAP, Marks](https://www.nap.edu/read/18185/chapter/16); [TechRadar](https://www.techradar.com/news/gaming/e3-2010-sony-explains-the-changing-colours-on-the-ps-move-ball-697518)).

The one real advantage of a reflective tip is that it needs no battery. Keep the gen-2 wand's tip as a free fallback, and as the right choice for a later IR-camera rig with a proper light ring. Note that v10's help text suggests taping an 850 nm light beside the camera; treat that as something to test, not the main plan. If you run an active tip, switch off any camera-side IR, because it lights up glasses, eyes and clothing trim and creates false blobs ([US 7,633,521](https://www.google.co.uk/patents/US7633521)).

## Visible beats infrared on this camera; test 850 vs 940 anyway

Infrared looks purple because silicon responds into the near-IR and the Bayer colour filters "may not completely block IR," so whatever leaks past the IR-cut filter lands unevenly across the channels ([USPTO 9,425,227](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/9425227); [USPTO 11,386,281](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/11386281)). Your remote test also matches hobby reports that front cameras usually show a remote's LED while rear cameras often block it ([Carolina Biological](https://knowledge.carolina.com/?p=189)).

Because the dot gets through only by leaking, **an IR tip is always attenuated and a visible tip never is.** Two consequences follow:

- **850 vs 940 nm.** Silicon sensitivity "typically falls off from 850nm to 940nm very quickly," so 850 nm is the usual default ([DigiKey forum](https://forum.digikey.com/t/escaping-the-red-glow-of-ir-infrared-leds/18926)). The iPad's filter passband is unmeasured, so measure it. Remotes also pulse at high peak current, so a steady 20 mA tip LED may look dimmer than your remote test suggested.
- **Beam angle matters as much as wavelength.** Narrow parts such as the **±17° TSAL6200** ([Vishay](https://electro-tech-online.com/custompdfs/2010/12/tsal6200.pdf)) and the **±3° VSLY5850** ([datasheet](https://intranet.ee.ucl.ac.uk/facilities/teaching-lab/vsly5850.pdf)) only look bright when the wand points straight at the iPad. Wiimote IR-pen builders found performance "spotty" when the LED pointed away from the camera ([Hackaday](https://hackaday.com/2007/12/09/wiimote-projector-whiteboard)). During a spell, the tip points up and sideways. A sanded dome or a frosted bead spreads light toward 360°, and it makes the blob round and stable the way the Move sphere is.

Pick the visible colour by what your room lacks. Green or blue usually stands out in a warm-lit living room (inference). Avoid white, because white clothes and lamps are the main false positives.

## Exempt-level LEDs are safe in small hands if diffused and low-current

Vishay states that under IEC 62471 "all Vishay IREDs are inside the exempt conditions," and that care is needed only with arrays ([Vishay eye-safety note](https://www.vishay.com:443/docs/81935/eyesafe.pdf)). ams OSRAM and Opto-e datasheets for 850 nm parts also declare the Exempt group ([SFH 41747B](https://www.mouser.com/catalog/specsheets/ams%20OSRAM_11-12-2025_SFH%2041747B_EN.pdf); [LED1W-IR850](https://opto-e.com/repository/RPLT%20series/Datasheets/LED1W-IR850_EN_v01.pdf)).

Those ratings are measured at stated test currents, often 100 mA. A single LED at **10 to 20 mA behind a diffuser** sits well below that.

The child-specific risk is behavioural. IR triggers **no blink or aversion response**, and children will point wands into each other's eyes at close range ([ams OSRAM](https://look.ams-osram.com/m/1d720a7b18ab3fce/original/Details-on-photobiological-safety-of-LED-light-sources.pdf)). Four rules follow:

- Use one LED only.
- Keep the current at 20 mA or less, and always add a resistor.
- Always use a diffuser, and never a lens.
- Never use a 1 W or "high-power" emitter on the wand.

A visible LED avoids the problem, because a child sees that it is on and squints. An active tip is also safer overall than the passive design, because nothing floods the child's face with IR from the iPad. Numeric 62471 limits were not retrieved, so rely on the datasheet's risk-group declaration.

## Shopping list: zero-solder options locally, LEDs online

Local stores cover batteries, heat-shrink and ready-made light-up wands. No electronics parts shop was found in the Jackson metro, and there is no Micro Center in Mississippi ([Micro Center](https://www.microcenter.com/site/stores/store-list.aspx)). Party City closed every store in 2025 ([NPR](https://npr.org/2025/02/25/nx-s1-5287775/party-city-bankruptcy-amazon-closure)).

One efficient trip covers the local stores:

- **Walmart #875** (815 S Wheatley St, Ridgeland) and **Harbor Freight #508** (826 S Wheatley St, open Mon-Sat 8-8, Sun 11-6) are next door to each other ([Walmart](https://www.walmart.com/store/875); [Harbor Freight](https://go.harborfreight.com/store/harbor-freight-tools-in-ridgeland-ms-39157)).
- **Lowe's** (910 E County Line) ([Lowe's](https://www.lowes.com/store/MS-Ridgeland/2622)) and **Batteries Plus** (1060 E County Line Rd) ([JFP](https://www.jacksonfreepress.com/photos/2014/dec/16/19753)) are on E County Line Rd. Check that Batteries Plus is still open before you go.
- Madison's own **Walmart #2720** is at 127 Grandview Blvd ([Walmart](https://www.walmart.com/store/2720)).

None of the in-store stock below was confirmed. Prices are snapshots.

| Item | Where | Price | Use |
|---|---|---|---|
| Light-up toy wand (spinning or Hermione deluxe) | Walmart (local or .com) | ~$5.97 / ~$15.93 ([Walmart](https://www.walmart.com/c/kp/light-magic-wand)) | Zero-solder visible tip: tape its lit end beside the gen-2 tip, or let the child use it directly |
| CR2032 cells, AAA cells | Walmart, Lowe's, Home Depot, Batteries Plus | not priced | Power |
| Heat-shrink and silicone tubing assortment, small soldering kit | Harbor Freight Ridgeland | not priced | Sleeve and wiring |
| Photon Freedom Micro IR keychain (CR2032 included) | Battery Junction (online) | $15.21 ([Battery Junction](https://www.batteryjunction.com/products/lri-fmifl)) | Zero-solder IR tip; wavelength unconfirmed |
| 940 nm 5 mm IR LED, Adafruit #387 / 25-pack #388 | Adafruit | $0.75 / $7.95 ([Adafruit 387](https://www.adafruit.com/product/387); [388](https://www.adafruit.com/products/388)) | 940 nm test; narrow 20° beam ([DigiKey](https://www.digikey.ca/en/products/detail/adafruit-industries-llc/388/17039167)), so sand it |
| 850 nm Vishay TSHG5410 | DigiKey | ~$1.24 ([DigiKey](https://www.digikey.ca/en/products/detail/vishay-semiconductor-opto-division/TSHG5410/4073557)) | 850 nm test. The often-cited TSHF5410 is 890 nm ([DigiKey](https://www.digikey.co.uk/en/products/detail/vishay-semiconductor-opto-division/TSHF5410/1681346)) |
| 950 nm LED, SparkFun COM-09349 | SparkFun | $1.50 ([SparkFun](https://www.sparkfun.com/products/9349)) | Alternate 940-950 nm part. SparkFun's 850 nm part is unavailable ([SparkFun](https://sparkfun.com/products/9469)) |
| CR2032 holder with on/off switch, Adafruit #1871 | Adafruit | $3.50 ([Adafruit](https://www.adafruit.com/products/1871)) | Tip-sized power, sewable |
| 2xCR2032 (6 V) switched holder, Adafruit #783 | Adafruit | not priced ([Adafruit](https://www.adafruit.com/products/783)) | Brighter white or blue LED, with a resistor |
| Resistor assortment, diffused 5 mm colour LEDs, frosted beads | Amazon (Prime is likely fastest) | not retrieved | Resistors (68-180 Ω) and the visible tip |

A sensible single order is a few TSHG5410s, a few #387s, two #1871 holders, and an Amazon resistor-and-LED assortment. Together that should come to roughly $15-25 plus shipping (estimate).

## Step-by-step tip-light build that leaves the gen-2 wand untouched

Size the resistor with R = (V_supply − V_f) / I ([All About Circuits](https://forum.allaboutcircuits.com/threads/what-resistance-do-i-need-when-powering-a-3v-led-with-a-3v-battery.182684/)). IR LEDs drop about **1.2 to 1.6 V** ([SparkFun](https://www.sparkfun.com/products/9349)), which gives these values:

- **IR LED on 2xAAA (3.0 V):** 82 Ω for 20 mA, or 150-180 Ω for 10 mA.
- **IR LED on a CR2032:** 68-82 Ω, because the cell's own **10-20 Ω internal resistance** also limits the current ([Embedded Computing](https://embeddedcomputing.com/technology/open-source/development-kits/cr2032-maximum-current-capacity-datasheet-reality-and-alternatives)).
- **White or blue LED on a bare CR2032:** this self-limits to a few mA, as in throwie builds. One test measured 11 mA falling to 2.75 mA after an hour, so it is dim, and it fades as the cell drains ([Big Mess o' Wires](https://www.bigmessowires.com/2018/06/01/led-pwm-without-resistors/)).
- **Red, green or other colour LEDs:** always use a resistor. Assuming a typical V_f of about 2 V for red, 3 V needs about 50 Ω for 20 mA.

A CR2032 sags above 10-20 mA. Use 2xAAA strapped to the handle if you want steady brightness.

| Step | Action |
|---|---|
| 1 | Test before you solder. Twist the LED, resistor and holder together, open the game with "Infrared light or light-up tip" and Test mode on, and check that the dot tracks. |
| 2 | Sand a clear LED's dome with fine sandpaper, or push it into a frosted bead, to widen the beam. |
| 3 | Solder in series: battery + → switch (built into the holder) → resistor → LED anode (long leg). LED cathode (flat side) → battery −. Insulate each joint with heat-shrink, shrunk off the wand. |
| 4 | Make a slip-on cap from silicone tube or pre-shrunk heat-shrink that friction-fits over the gen-2 tip with the LED facing outward. Use no adhesive, do not drill, and do not use a heat gun on the wand. |
| 5 | Run thin wire along the shaft under painter's tape or silicone bands to the holder, strapped to the handle with a band or Velcro. |
| 6 | Give a toddler a slide switch. Give an older child a momentary button as a "cast" action that also saves the battery. Turn it off after play. |

The no-wire alternative is a self-contained coin-cell LED bead or keychain light on the tip. A self-flashing LED is a cheap option if you later want a blink signature. No verified source gave those parts' blink rates.

## Five iPad tests that settle 850 vs 940 vs visible

Run every test in the game with Test mode showing blobs. If the build exposes the blob peak and size, log them. Use the same room lighting each time, then repeat with the lamps on.

| # | Test | What to compare | What it decides |
|---|---|---|---|
| 1 | 850, 940 and visible LEDs at 1, 2 and 3 m, aimed at the iPad | Blob peak and size; whether it is purple, white-cored or coloured | Which wavelength the filter passes best |
| 2 | Same LEDs tilted 45° and 90° away from the camera, sanded vs clear | Whether the dot survives off-axis | Whether diffusion is enough, or a wider LED is needed |
| 3 | Gen-2 tip with an 850 nm LED taped against the lens, then 3 cm away, then across the room | Tip brightness compared with a white sleeve | Whether a reflective fallback is worth keeping |
| 4 | Lamps, TV and window in frame, with the active tip still and waving | False blobs and acquisition time | Which tracker fixes come first |
| 5 | Log `track.getCapabilities()` | `whiteBalanceMode`, `zoom`, `frameRate` | Whether a white-balance lock and zoom are available |

Expect visible light to win on brightness, 850 nm to beat 940 nm (inference), and the reflective tip to show only with the LED against the lens. Note that drawing video into a small canvas averages pixels, so a faint IR dot at 3 m may fade at 320x240 even when the full-resolution video shows it.

## Tracker upgrades ranked by payoff

v10 has already removed the biggest blocker the research identified. The old rule demanded a near-white pixel (`min(R,G,B) >= thr-60`), which rejected purple. IR mode now uses the brightest channel and skips that check.

The trade-off is that **IR mode accepts any bright pixel of any colour**: white shirts, lamps, TV highlights. It also feeds that max-channel brightness into the background and silhouette model. The camera cannot be dimmed to help, either. WebKit's capture code implements white balance, zoom, torch and focus distance, but **no exposure or ISO controls**, and that applies to every iPadOS browser ([WebKit RealtimeMediaSourceCapabilities.h](https://github.com/WebKit/WebKit/blob/main/Source/WebCore/platform/mediastream/RealtimeMediaSourceCapabilities.h); [AVVideoCaptureSource.mm](https://github.com/WebKit/WebKit/blob/main/Source/WebCore/platform/mediastream/cocoa/AVVideoCaptureSource.mm)). Contrast therefore has to come from the LED and from the code.

| Priority | Change | Why |
|---|---|---|
| 1 | **Colour signature in IR mode.** Accept a pixel if it is near-saturated (`max >= 240`), or if it is magenta (`(R+B)/2 − G >= ~25`), or if it matches a learned tip hue. Measure this against the local background colour. | Restores rejection of white objects. Indoor whites come out neutral or warm (R>G>B), while IR comes out R,B>G (inference). |
| 2 | **Lock white balance** with `applyConstraints({advanced:[{whiteBalanceMode:'manual'}]})` 1-2 s after start, in try/catch. This maps to AVFoundation's locked mode ([WebKit](https://github.com/WebKit/WebKit/blob/main/Source/WebCore/platform/mediastream/cocoa/AVVideoCaptureSource.mm)). | Stops the purple or colour from drifting when a lamp enters the frame. |
| 3 | **Hysteresis and longer coasting.** Use a lower threshold inside the gate, and coast about 10 frames instead of 5, with a fading cursor. | Toddler hands hide the tip constantly. |
| 4 | **Intensity-weighted centroid** over the background-subtracted blob plus 2 px, instead of `sx/n`. | Gives sub-pixel precision and smoother spells at 320x240. |
| 5 | **Per-pixel variance background and a static-bright mask.** Require `lum − mean > max(22, 3σ)`, and mask pixels that stay bright while untracked. | Suppresses TV flicker, mains beat and lamps. MOG2 uses a similar variance test ([OpenCV](https://docs.opencv.org/4.x/d7/d7b/classcv_1_1BackgroundSubtractorMOG2.html)). |
| 6 | **Adaptive threshold:** the 99.9th luma percentile, or local mean + k·σ from an integral image of lum². | Adapts when auto-exposure shifts. |
| 7 | **Streak check:** a blob's long axis must align with the predicted velocity. Use the streak midpoint. | Rejects window frames and clothing edges while keeping fast flicks. |
| 8 | **1-Euro filter** on the drawn cursor only (min cutoff ~1 Hz, then raise beta) ([Casiez et al.](https://cristal.univ-lille.fr/~casiez/1euro); [npm](https://www.npmjs.com/package/1eurofilter)). | Less jitter without lag. Recognition keeps the raw points. |
| 9 | **$P recognizer**, or $1 with templates in both directions. $P ignores stroke direction and start point ([ACE Lab $P](https://depts.washington.edu/acelab/proj/dollar/pdollar.html)). | Forgives toddlers who circle either way. |
| 10 | **Region-of-interest refine:** crop a native-resolution patch around the prediction. | Keeps faint distant IR dots that downscaling dilutes. |
| 11 | **Optional blink ID:** a tip that is mostly on with a brief dip every 4-8 frames, detected with a Goertzel or DFT test on each track's brightness history. Avoid full on/off blinking. | Separates siblings' wands and rejects TV content. Unsynced cameras need blink periods well above the frame time ([arXiv 2309.12685](https://arxiv.org/pdf/2309.12685); [FibAR](https://arxiv.org/pdf/2002.02159)). |

OpenCV.js is not worth its multi-megabyte download. The hand-rolled pipeline already matches the colour-plus-contour approach that laser-pointer trackers use ([detect-a-laser-pointer](https://github.com/msc0v0/detect-a-laser-pointer_winter-hack)).

## Conclusion

The question changes shape once you accept that the iPad camera is built to *block* infrared. The park's design (passive tip, camera-side IR, IR-pass camera) only works when the camera wants infrared. With a visible-light camera, the winning move is the one the console makers took: make the tracked object glow in a colour the room doesn't have, and let software check that colour. Infrared stays an aesthetic choice that the purple-dot test shows is possible. It is not the robust one.

The open unknowns are all cheap to measure in an evening: how much 850 nm versus 940 nm the iPad 9th gen passes, whether the gen-2 tip retroreflects at all under a lens-hugging LED, and whether Safari on your iPadOS build offers the white-balance lock. Each result points to a specific next step. The tip colour you choose becomes the tracker's signature, and blink codes become the path to telling two siblings' wands apart.
