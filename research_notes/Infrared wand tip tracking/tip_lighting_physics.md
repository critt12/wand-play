# Wand tip lighting: active LED tip vs retroreflective tip lit by lamps

Context: kids' game, iPad 9th gen FRONT camera, tracking in JavaScript. User confirmed the front camera shows a TV remote's IR LED as a purple dot. Earlier report (/home/user/wand-play/reports/Home infrared wand tracking setup.md) already covered park systems, camera hardware, 850 vs 940 CMOS falloff (DigiKey forum), and general IEC 62471 risk groups. These notes go deeper on tip lighting only.

Research limits: in this session WebFetch was blocked for every host tried (docs.optitrack.com, reflectives.averydennison.com, en.wikipedia.org). Everything below comes from search-result snippets and summaries, not full-page reads. Exact numbers should be checked against the primary PDFs where noted. Those hosts must be allowed in the session's network settings to fetch the full pages.

## 1. Retroreflector physics: how close to the lens must the light be?

### Takeaway
A retroreflector sends light back toward its source in a narrow cone, roughly 0.1 to 2 degrees wide. The illuminator must sit within a few millimetres to a few centimetres of the iPad's front camera lens. Lamps placed around the room, or aimed at the wand from the side, return almost nothing to the camera. Option (b) "point several lights at the wand" works only if "several" means several LEDs clustered tightly around the camera.

### Cited Findings
- The observation angle is the angle at the reflector between the light source and the observer. It depends on the source-to-observer separation and the distance to the reflector. — [NIST NBS report 3789](https://nvlpubs.nist.gov/nistpubs/Legacy/RPT/nbsreport3789.pdf); [Retroreflector (Wikipedia)](https://en.wikipedia.org/wiki/Retroreflector)
- Most retroreflector applications operate at very small observation angles, about 0.1 to 1.0 degrees. Traffic engineering uses 0.2 degrees to simulate a car's headlights and driver viewing a sign about 800 ft away. — [US patent 7,188,960 / related sheeting patents (USPTO)](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/7188960); [Retroreflector (Wikipedia)](https://en.wikipedia.org/wiki/Retroreflector)
- Worked geometry from the same source: a truck driver about 40 m from a sign sees an observation angle near 3 degrees. A car's left headlight and driver about 600 m from a sign see about 0.05 degrees. — [Retroreflector (Wikipedia)](https://en.wikipedia.org/wiki/Retroreflector)
- "As the observation angle increases, the reflector performance decreases." — [Retroreflector (Wikipedia)](https://en.wikipedia.org/wiki/Retroreflector)
- Sheeting designers deliberately control divergence "within a narrow cone of 0.2 degree to 2.0 degree" for highway use. They set divergence to just exceed the maximum expected observation angle. — [USPTO sheeting patents, e.g. 5,171,624](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/5171624); [USPTO 6,120,280](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/6120280)
- ASTM D4956 classifies sheeting types mainly by the coefficient of retroreflection R_A (cd/lx/m²), specified at given observation and entrance angles. Patents cite measurements at 0.2 degree and 1.0 degree observation, and at -4, 5 and 30 degree entrance angles (ASTM E810 / FTMS 370). A 3M low-observation-angle sheeting patent targets at least 625 to 700 cd/lx/m² at 0.2 degree observation. These are vendor design goals, not D4956 minimums. — [USPTO 7,188,960](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/7188960); [USPTO 7,261,424](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/7261424); [Avery Dennison Learn Sheeting ch. 6](https://reflectives.averydennison.com/en/home/learn/learn-sheeting/6-specifications.html)
- An SAE study found DOT-C2 retroreflective tape performed worse at higher entrance angles and/or higher observation angles. — [SAE 2015-01-1432](https://saemobilus.sae.org/content/2015-01-1432)
- Motion capture puts the IR LEDs around the camera lens because markers are "retro-reflective material, i.e., a material which reflects light back in the direction from which it came." The LED return is "ideally much brighter than any other light source in the room," and cameras threshold away everything dimmer. — [US 7,633,521 (Google Patents)](https://www.google.co.uk/patents/US7633521)
- Side effect of ring lights: light from one camera's ring that enters another lens directly appears "as bright or even brighter than the light retro-reflected from markers." — [US 7,633,521](https://www.google.co.uk/patents/US7633521)
- The Universal patent family describes the emitter and the sensing device as co-located. That detail was covered in the earlier report. — [USPTO 10,134,267](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/10134267)

### Inferences
- Small-angle geometry: maximum lamp-to-lens offset ≈ tip distance × tan(observation angle). (Computed here, not sourced.)
  - Within 0.2 degrees (peak sheeting performance): about 3.5 mm at 1 m, 7 mm at 2 m, 10.5 mm at 3 m.
  - Within 0.5 degrees: about 9 mm at 1 m, 17 mm at 2 m, 26 mm at 3 m.
  - Within 2 degrees (the wide edge of designed divergence; return already much weaker): about 35 mm at 1 m, 70 mm at 2 m.
  - A lamp 1 m to the side of a child standing 2 m away is at about 27 degrees, more than ten times outside any retroreflective cone. Its light returns to the lamp, not to the iPad.
- Practical rule: the LEDs must touch, or nearly touch, the iPad bezel around the front camera. On the 9th gen in portrait, that camera is in the top bezel. A ring of small LEDs within about 1 to 2 cm of the lens is the only placement that helps. At 1 m the child is close enough that even 1 to 2 cm of offset already reaches about 0.5 to 1 degree.
- Room lighting does still light the tip diffusely, the way any white object is lit. This is ordinary scattering, not retroreflection, and gives no brightness advantage over the child's shirt or face.
- Entrance angle matters for a wand. As the child tilts and gestures, the tip surface faces the camera at varying angles. A sphere or cylinder of tape always presents some facets at a low entrance angle. A flat disc of tape fades when tilted. The gen-2 wand tip's real geometry and material are unknown, so test it.
- Glass-bead tapes, the cheap "reflective tape" kind, tend to have wider return cones than microprismatic sheeting. That makes them slightly more forgiving of lamp offset but dimmer on-axis. This is general industry knowledge, not verified in a fetched source here.

### Gaps
- The full ASTM D4956 R_A tables were not retrieved (paywalled, and the Avery page was blocked).
- No source gave R_A values in the near IR (850/940 nm). Sheeting specs are photometric, measured in visible light.
- No vendor document giving the motion-capture ring-light offset (mm) relative to the lens was reached. The OptiTrack docs were blocked.

## 2. Signal strength: retroreflected return vs active LED at 1 to 3 m

### Takeaway
An active LED's light reaches the camera after one trip, falling off as 1/d². A retroreflected return needs a trip out and back, so for a small tip it falls off roughly as 1/d⁴, and it is further cut by observation and entrance angle losses. An order-of-magnitude estimate (inference) puts a modest active tip LED at about 10 to 100 times brighter at the iPad than a reflective tip lit by a similar LED beside the camera. The real gap is probably larger because the iPad's IR-cut filter weakens both equally, and the active option only needs to get through once. Every widely shipped consumer tracker that used a camera chose active light sources (Wii sensor bar, PS Move, TrackClip Pro). Reflective markers mainly survive in pro mocap rigs with powerful IR rings and filtered IR cameras.

### Cited Findings
- Light from a source "diminishes with the square of the distance." — [FHWA retroreflectivity research](https://www.fhwa.dot.gov/publications/research/safety/03082/06.cfm)
- An arXiv imaging paper models diffuse (Lambertian) surfaces with Z⁴ falloff and an ideal retroreflective surface with Z² falloff. That is a relay-wall geometry, and it shows retroreflection beats diffuse scattering. It does not show retroreflection beats an active source. — [Keyhole Imaging, arXiv 1912.06727](https://arxiv.org/pdf/1912.06727)
- Patent literature on active markers says active LEDs are "self-illuminating," so they "eliminate the need for external infrared lamps." Active markers can be detected farther away (up to 50 m in one system) with "increased sensitivity and reduced energy requirements" compared with passive systems. — [US 11,403,775, Active marker enhancements for performance capture](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/11403775)
- OptiTrack markets active tracking as battery-powered LEDs that flash a coded pattern, so each marker is uniquely labeled. It targets hard environments such as bright LED stages. OptiTrack says its active markers should be 850 nm, and that third-party LEDs should be 850 nm too. — [OptiTrack Motive Markers docs (v3.0)](https://docs.optitrack.com/v3.0/motive/markers); [OptiTrack VR page](https://www.optitrack.com/applications/virtual-reality)
- OptiTrack positions passive markers for cost and light weight. Passive markers "need to have well-maintained retroreflective surfaces." — [OptiTrack Motive Markers docs (v3.4)](https://docs.optitrack.com/v3.4/motive/markers); [OptiTrack VR page](https://www.optitrack.com/applications/virtual-reality)
- In one small aerial-robot test, data from passive markers were "substantially noisier" than from active markers. This is a single case. — [USPTO 12,293,721](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/12293721)
- Wii Remote: the camera is in the handheld, and the "Sensor Bar" is only an emitter, about 20 cm long with five IR LEDs at each end. The camera is 128x96 monochrome behind an IR-pass filter. Subpixel processing reports coordinates at 1024x768, and it tracks up to 4 blobs. A hobbyist found the camera responds to 940 nm sources at about twice the intensity of 850 nm. Note this is the Wii's IR-pass-filtered camera, not an IR-cut phone camera. — [UC Davis, Kreylos Wiimote Technology](https://www.cs.ucdavis.edu/~okreylos/ResDev/Wiimote/Technology.html); [IR Tracking Beacon](https://www.cs.ucdavis.edu/~okreylos/ResDev/Wiimote/IRBeacon.html); [WiiBrew Sensor Bar](https://wiibrew.org/wiki/Sensor_Bar); [Nintendo support](https://en-americas-support.nintendo.com/app/answers/detail/a_id/2954/p/604/c/286)
- PlayStation Move: the sphere is internally lit, so "it can be tracked even in complete darkness." Tracking uses color segmentation and sphere fitting. During calibration the Eye images the room with the sphere off, then picks a glow color that won't conflict with the room ("there is no default color"). Inertial sensors cover gaps when camera tracking fails. — [NAP, Moving Innovative Game Technology (Marks)](https://www.nap.edu/read/18185/chapter/16); [PlayStation Blog Move FAQ](https://blog.playstation.com/2010/09/07/playstation-move-the-ultimate-faq/); [TechRadar E3 2010](https://www.techradar.com/news/gaming/e3-2010-sony-explains-the-changing-colours-on-the-ps-move-ball-697518)
- TrackIR (NaturalPoint) offers both a passive reflective clip or cap and the active-LED TrackClip Pro. Flight-sim users say the reflective clip is "far more sensitive to lighting conditions" and fails sooner as background light rises. One user's sunlight reflections off glasses stopped after switching to the LED clip. A vendor listing notes reflected light must "travel twice the distance." Downsides of the active clip: fragile, needs USB power. These are anecdotal forum posts from 2009 to 2017. — [AVSIM forum 467131](https://www.avsim.com/forums/topic/467131-track-ir-with-or-without-the-leds/); [DCS forum 134789](https://forum.dcs.world/topic/134789-track-ir-track-clip-pro/); [DCS forum 149931](https://forum.dcs.world/topic/149931-trackclip-pro-go-or-no-go); [desertcart listing](https://www.desertcart.nl/products/10352013-track-clip-pro-led-head-tracker-for-trackir-units)

### Inferences
- Back-of-envelope comparison at 2 m (all inference; illustrative numbers):
  - Active: tip LED with radiant intensity I = 20 mW/sr (TSHA4400 typical at 100 mA; scale down about 5x at 20 mA). Irradiance at the lens is I/d² = 0.02/4 = 5 mW/m² at 100 mA, or about 1 mW/m² at 20 mA.
  - Passive: an illuminator beside the lens at 50 mW/sr gives 12.5 mW/m² at the tip. Assume a 1 cm diameter tip (about 0.8 cm²) and an optimistic microprismatic R_A of about 500 sr⁻¹-equivalent at 0.2 degrees. Returned intensity is R_A × E × A ≈ 0.5 mW/sr, so irradiance at the lens is about 0.12 mW/m².
  - Even with a 2.5x stronger lamp than the tip LED and optimistic R_A, the passive return is about 10 to 40 times weaker. Doubling the distance costs the passive tip 16x and the active tip only 4x.
  - Real-world passive is worse still. A curved or tilted small tip, an observation angle above 0.2 degrees from a lens-side lamp, IR R_A unknown, and a wand-tip material that may not be high-grade sheeting each cut the return further.
- The user's purple-dot test shows that some 940-ish nm light gets through the iPad's IR-cut filter. TV remotes typically use about 940 nm LEDs pulsed at high peak current, an inference not sourced here. A continuously driven 20 mA LED may look dimmer than a remote's pulses, so test the actual tip LED, not the remote.
- Lesson from the consumer products: game companies that needed reliable living-room tracking chose to put light sources on the tracked object or at a fixed known point (Wii, Move, TrackClip Pro). Passive retroreflection wins mainly when many markers must be cheap and light (mocap suits). It also wins when the object must be battery-free (park wands bought by the thousands), and both cases come with powerful co-located IR rings and IR-pass cameras.

### Gaps
- No source measured iPad (or any iPhone/iPad front camera) spectral transmission at 850 vs 940 nm.
- No direct measured comparison of retroreflective vs active markers at 1 to 3 m on a consumer camera was found.
- A 100 Hz Wiimote camera rate is widely quoted but was not confirmed in reachable sources.

## 3. Active tip design: wavelength, beam angle, diffuser, circuit, mounting, products

### Takeaway
Use one low-current LED behind a diffuser (frosted LED or ping-pong-ball-style shell). Power it from 2xAAA or a CR2032 through a resistor, with a momentary or slide switch. For the iPad's IR-cut front camera, a visible LED (white or a saturated color the room lacks, PS Move style) will almost certainly give a stronger, more reliable blob than any IR LED, and it is inherently eye-safe and child-legible. If IR is preferred, so the tip looks "magic" and dark, test 850 vs 940 nm on the actual iPad. 850 nm is the usual default for CMOS, but the iPad's filter passband is unmeasured.

### Cited Findings
- Wavelength:
  - CMOS sensitivity "typically falls off from 850 nm to 940 nm very quickly." This was covered in the earlier report. — [DigiKey forum](https://forum.digikey.com/t/escaping-the-red-glow-of-ir-infrared-leds/18926)
  - SparkFun's 950 nm listing notes most IR cameras are most sensitive around 850 nm (a user comment). — [SparkFun 9349](https://sparkfun.com/products/9349)
  - 940 nm emitters reduce visible red glow compared with 850 nm, but test real emitters. — [Reolink 850 vs 940](https://reolink.com/blog/infrarot-led-850nm-und-940nm-im-vergleich/)
  - Phone IR-cut filters still let some NIR through. Results vary by camera app and pipeline, and one guide advises the rear camera rather than the front. One Fairphone user reports no IR-cut on any of that phone's cameras (anecdote). — [androidexperto](https://androidexperto.com/?p=126132); [Fairphone forum](https://forum.fairphone.com/t/missing-ir-filter-in-camera-and-tof-sensor/94585)
- Example LEDs:
  - Vishay TSAL6200: 940 nm, ±17 degree half angle, about 60 to 72 mW/sr. Radiant power is 35 mW at 100 mA. Sources disagree on intensity; one listing says 15 mW/sr. — [Vishay TSAL6200 datasheet (electro-tech-online mirror)](https://electro-tech-online.com/custompdfs/2010/12/tsal6200.pdf); [Vishay selection guide](https://www.vishay.com:443/docs/49495/sg2123_emitters_detectors_sensors.pdf); [Farnell](https://uk.farnell.com/vishay/tsal6200/ir-emitter-940nm-5mm-17deg/dp/1779662)
  - Vishay TSHA4400: 875 nm, ±20 degree half angle, 12 min / 20 typ / 60 max mW/sr at 100 mA (tp 20 ms). — [TSHA4400 datasheet (TME)](https://www.tme.com/Document/ba96746897804ecc222036aeef16bffc/TSHA4400.pdf); [Vishay product page](https://www.vishay.com/en/product/81017)
  - Vishay VSLY5850: 850 nm, very narrow ±3 degrees. Unsuitable for a wand, because it is only visible when aimed straight at the camera. — [VSLY5850 datasheet (UCL)](https://intranet.ee.ucl.ac.uk/facilities/teaching-lab/vsly5850.pdf)
  - Wide-angle 850 nm options exist mainly as SMD parts. For example, Epitex SMT850N has about ±62 degrees. — search summary of [Epitex/related datasheets](https://www.mouser.com/datasheet/2/245/Luminus_SST-05-IR_Datasheet-1650603.pdf). No 5 mm ±60 degree 850 nm lamp was confirmed.
  - SparkFun 850 nm 5 mm LED: Vf 1.5 V, 50 mA max. — [SparkFun 9469](https://sparkfun.com/products/9469)
  - IR LED forward voltage is typically about 1.2 to 1.6 V (950 nm SparkFun part 1.4 to 1.6 V). — [SparkFun 9349](https://www.sparkfun.com/products/9349); [Vetco 940 nm 1 W](https://vetco.net/products/940nm-1-watt-infrared-led-chip)
- Beam direction lesson from IR-pen builders: "performance is spotty" when the LED points out the end of the pen rather than at the Wiimote camera. One builder moved the LED to the back of the pen, and an IR-flashlight builder notes "you will need to tilt the flashlight toward where the wiimote is." — [Hackaday Wiimote whiteboard](https://hackaday.com/2007/12/09/wiimote-projector-whiteboard); [Instructables IR flashlight marker](https://www.instructables.com/Infrared-flashlight-marker)
- Classic IR pen circuit: "a flashlight with a momentary pushbutton and a high-power IR LED like you find in TV remote controls." Parts are an IR LED, a small momentary switch and an AAA battery, all inside an empty marker, for about $5. One variant wires an IR LED plus resistor through a switch to 3 V. Make's "IR saber" turned a toy light sword into an IR pen for about $10 to $15. — [Make: Wiimote whiteboard IR saber](https://makezine.com/projects/wiimote-whiteboard-ir-saber); [UBC MET wiki](https://wiki.ubc.ca/MET:Wiimote_Whiteboard); [Parallax forum](https://forums.parallax.com/discussion/130126/parallax-propeller-wiimote-white-board); [Instructables Wiimote IR pen](https://www.instructables.com/Wiimote-Whiteboard-IR-Pen); [Pong Hero IR pens](https://ozlabs.org/~rusty/ponghero/irpen)
- CR2032 behaviour: internal resistance is about 10 to 20 Ω when new and rises with age. Coin-cell toys with no resistor rely on it. A white LED on a fresh cell measured 11 mA at first, falling to 2.75 mA after an hour. Behaviour depends on LED Vf, and lower-Vf LEDs can draw more. Resistor sizing is R = (Vsupply − Vf)/I. — [Big Mess o' Wires](https://www.bigmessowires.com/2018/06/01/led-pwm-without-resistors/); [All About Circuits](https://forum.allaboutcircuits.com/threads/what-resistance-do-i-need-when-powering-a-3v-led-with-a-3v-battery.182684/); [Physics Forums](https://www.physicsforums.com/threads/led-current-drawing-question.249946/post-1836683); [Embedded Computing, CR2032 max current](https://embeddedcomputing.com/technology/open-source/development-kits/cr2032-maximum-current-capacity-datasheet-reality-and-alternatives)
- Off-the-shelf: Hackaday suggested gutting a keychain LED light and swapping in an IR LED. No current retail 850 nm keychain or IR pen was found; a Wiimote IR pen eBay listing was sold out. — [Hackaday 2007](https://hackaday.com/2007/12/09/wiimote-projector-whiteboard); [eBay](https://www.ebay.com/p/1139181339)

### Inferences
- Resistor values (computed from the cited formula and the Vf figures above):
  - IR LED (Vf ≈ 1.4 V) on 2xAAA (3.0 V): 20 mA needs (3.0 − 1.4)/0.02 = 80 Ω, so use 82 Ω. 10 mA needs 160 Ω, so use 150 or 180 Ω.
  - IR LED on CR2032 (3.0 V, about 15 Ω internal): for 20 mA use 68 to 82 Ω external. Unlike a white LED, an IR LED with no resistor on a coin cell would be current-limited only by the cell and could draw tens of mA. Always use a resistor with IR or red LEDs.
  - White or blue LED (Vf ≈ 2.9 to 3.2 V) on a CR2032: the cell's internal resistance self-limits it to a few mA (the throwie pattern), adequate for a visible tip. On 3xAAA (4.5 V) use about 68 to 100 Ω for about 15 to 20 mA.
  - A CR2032 sags badly above about 10 to 20 mA. 2xAAA in a small holder is the more robust choice if the wand handle can carry it.
- Beam angle: a ±17 to 20 degree LED (TSAL6200/TSHA4400) only appears bright when the wand points roughly at the iPad. During spell gestures the wand tip often points up or sideways. Prefer a wide-angle LED (±60 degrees) or diffuse any LED.
- Diffuser: sanding a clear 5 mm LED, or putting it inside a ping-pong ball or frosted bead, spreads light into nearly 360 degrees. It also grows the blob to a stable, round, trackable size, like the PS Move sphere. It costs on-axis peak intensity, but the camera only needs to beat threshold. A diffused emitter is also safer to look into.
- Visible vs IR for this camera: the iPad front camera is built for visible light, so a visible tip passes at nearly full strength while IR is attenuated by the IR-cut filter. A white or strongly colored diffused LED will be easy to segment in a dimmed room. Colored is better, so you can threshold on hue as PS Move does. The cost is that it competes with lamps, TV and windows, which a hue check plus blob-size, persistence and motion gating handle. IR's advantage, near-invisibility to the eye, mostly matters for the park's illusion, not for a home game where a glowing tip is itself fun.
- Switching: a momentary button gives the child a natural "cast" action and saves the battery. A slide switch is easier for toddlers. Auto-off needs a tiny microcontroller (for example ATtiny) or a 555 one-shot, probably overkill. A slide switch plus a reminder to turn it off is simpler.
- Mounting without damage: put the LED and diffuser on a small cap or sleeve that slips over the tip, held with silicone tube or heat-shrink without adhesive. Run thin wire along the shaft under removable tape or a silicone band to a battery pack strapped to the handle. Alternatively, use a self-contained coin-cell LED "bead" or cap that slips over the tip with no wires. Do not drill the gen-2 wand.

### Gaps
- No off-the-shelf "IR tag" or IR keychain product currently for sale was confirmed. Light-up toy wands with visible tip LEDs exist commercially, but no specific product was verified in this session.
- No 5 mm ±60 degree 850 nm lamp datasheet was retrieved, and the SFH 4545 datasheet was not found.
- No measured iPad 9th gen IR-cut transmission data.

## 4. Hybrid (retroreflective tip + illuminator at camera) vs active-only

### Takeaway
A hybrid adds little for the iPad front camera. The camera-side illuminator must be crammed into the bezel within about 1 to 2 cm of the lens. Its IR is attenuated by the IR-cut filter twice (going out it is fine, but the return is weak). It also shines IR at the child's face, and it competes with room light. Active-only is simpler and brighter. Keep the retro tip only as a free fallback, or for a later upgrade to a no-IR-cut camera with a proper co-located ring.

### Cited Findings
- Passive markers need co-located lighting, and ring-light glare between units creates false blobs. — [US 7,633,521](https://www.google.co.uk/patents/US7633521)
- TrackIR users found the reflective option more sensitive to ambient light than the active LED clip, though the reflective clip is cheaper, sturdier and needs no power. — [AVSIM forum 467131](https://www.avsim.com/forums/topic/467131-track-ir-with-or-without-the-leds/); [DCS forum 135318](https://forum.dcs.world/topic/135318-track-ir-clip-preference)
- Vishay notes care is needed with LED arrays to stay within cornea and lens limits, unlike single IREDs. — [Vishay eye safety note](https://www.vishay.com:443/docs/81935/eyesafe.pdf)

### Inferences
- A hybrid's real benefit is the battery-free wand. If the child forgets to switch it on, it still works (dimly). It also keeps compatibility with the park wand and with a future IR-camera rig, where passive works well.
- If a hybrid is tried, mount a few wide-angle, diffused LEDs right at the iPad bezel around the camera. Use the same "few, low-power, diffused" rules as in the earlier report. Do not mount lamps around the room.
- With an active tip, the camera-side illuminator is unnecessary and should be turned off. Otherwise it may light up other reflective things in the room (clothing trim, eyes, glasses), adding false blobs.

### Gaps
- No measurement exists of gen-2 wand tip return under a bezel-mounted LED on an iPad front camera. This must be tested.

## 5. Eye safety of a low-power LED in a child's hand

### Takeaway
A single low-current (≤20 mA) IR LED is in the IEC 62471 Exempt group by manufacturer declarations, and a diffused visible LED is even less of a concern. Visible light triggers the blink and aversion reflex; IR does not. Children will point wands at each other's faces at close range, so a visible, diffused, low-current LED is the most defensible choice. If IR is used, keep one LED, ≤20 mA continuous, diffused, with no focusing lens.

### Cited Findings
- Vishay: under IEC 62471 and EU Directive 2006/25/EC "all Vishay IREDs are inside the exempt conditions." "Only with arrays care must be taken not to violate the cornea/lens limits." IEC 62471 applies to an LED or to products with one or more LEDs. — [Vishay eye safety application note](https://www.vishay.com:443/docs/81935/eyesafe.pdf)
- The OSRAM SFH 41747B (850 nm) datasheet declares the Exempt risk group, as does the Opto-e LED1W-IR850 (EN 62471:2010). — [ams OSRAM SFH 41747B datasheet (Mouser)](https://www.mouser.com/catalog/specsheets/ams%20OSRAM_11-12-2025_SFH%2041747B_EN.pdf); [Opto-e LED1W-IR850](https://opto-e.com/repository/RPLT%20series/Datasheets/LED1W-IR850_EN_v01.pdf)
- OSRAM AN090: IEC 62471 gives three IR-A exposure limits (cornea, skin, retina). It notes the safety standards "do not cover general exposure scenarios and are not legally binding." — [OSRAM, Eye Safety of IREDs used in Lamp Applications (mirror)](https://www.mikrocontroller.net/attachment/430118/Eye_Safety_of_IREDs_used_in_Lamp_Applications.pdf)
- The earlier report covered IR's lack of a blink or aversion reflex and the 7 mm pupil assumption. — [ams OSRAM photobiological safety](https://look.ams-osram.com/m/1d720a7b18ab3fce/original/Details-on-photobiological-safety-of-LED-light-sources.pdf)

### Inferences
- Datasheet Exempt ratings are measured at stated test currents (often 100 mA, or pulsed). A tip LED at 10 to 20 mA continuous, behind a diffuser, sits well below that condition. A single such LED in a child's hand should be comfortably Exempt. Avoid "high-power" 1 W IR emitters and lensed narrow-beam parts on the wand.
- An IR LED gives no visible cue that it is on. A child may hold it against an eye. Diffusion (larger apparent source, lower radiance) is the key mitigation. A visible LED avoids the issue entirely.
- An active tip means no camera-side IR flood is pointed at the child, a net safety improvement over the passive design.

### Gaps
- Numeric IEC 62471 limits and the actual risk-group test conditions of specific cheap 850/940 nm 5 mm LEDs were not retrieved.

## 6. Can blinking or modulation help reject lamps at 30 to 60 fps?

### Takeaway
Yes, with limits. Blinking at frame rate gives a temporal signature lamps lack. Mains-powered lamps flicker at 100 or 120 Hz, far above the camera rate, and appear steady or as banding. A free-running tip blinking at a few Hz, which the JS tracker checks as an on/off rhythm, can confirm the wand blob. Exact on/off frame differencing needs camera sync, which a browser on an iPad can't provide. Use slow blinking (or simply persistence and size gating) rather than frame-alternation.

### Cited Findings
- Frame differencing (LED-on frame minus LED-off frame) removes steady ambient illumination. It requires camera exposure synchronized with the pulses, and it needs more dynamic range to avoid saturation. — [USPTO 6,810,135](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/6810135); [USPTO 6,904,347](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/6904347)
- Difference images limit the blink frequency to half the camera frame rate. Tracking several identical blinking sources close together is hard for classical trackers. — [arXiv 2502.01172](https://arxiv.org/html/2502.01172v2)
- One marker-tracking patent confirms a detection only after it is extracted continuously twice, to reject spurious noise. — [USPTO 6,079,862](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/6079862)
- OptiTrack active markers flash coded patterns to give each marker an ID. That relies on sync with OptiTrack cameras via a base station. — [OptiTrack VR page](https://www.optitrack.com/applications/virtual-reality)

### Inferences
- With an unsynced 30 fps iPad stream and a tip blinking at, say, 5 Hz (about 3 frames on, 3 off), the tracker can verify that a candidate blob toggles at the expected rate. A lamp or window won't toggle. Faster blinking aliases unpredictably against the frame rate and rolling shutter.
- The blinking costs tracking continuity: the dot disappears half the time, which breaks gesture paths. A better pattern is mostly-on with brief dropouts (for example 200 ms on, 30 to 60 ms off). Interpolate across the gaps.
- Siblings could get different blink rates (for example 2 Hz vs 4 Hz) or different colors (visible LEDs) to identify wands. Color is far easier in JS.
- Blinking needs a small microcontroller or a self-flashing LED. Self-blinking LEDs (about 1.5 to 3 Hz) exist in visible colors, which is a cheap no-code option. No source for these was verified here.
- For a first build, the earlier report's software gates (brightness, size and circularity, persistence, motion) plus a distinct tip color likely suffice. Add blinking only if lamps or windows still cause false locks.

### Gaps
- No source on how iPad Safari's getUserMedia auto-exposure handles a blinking point source. Auto-exposure "hunting" on a toggling bright dot is a plausible risk, untested.
- No verified source for off-the-shelf self-flashing LED blink rates.
