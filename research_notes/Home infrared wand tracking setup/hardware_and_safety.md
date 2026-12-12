# Home Infrared Wand Tracking: Hardware Menu and IR Eye Safety

Context: track a retroreflective tip (Universal interactive wand) at 1-3 m in a living room for a toddler's game. Research done 2026-12-12. Several primary-source PDFs (Vishay, ams OSRAM, Luminus) could not be fetched because the hosts were blocked in this session's network (www.vishay.com, look.ams-osram.com, luminusdevices.zendesk.com). Safety numbers from those sources are therefore taken from search snippets or flagged as unverified. All prices are US unless noted, change often, and come from single retailer snapshots.

## USB UVC cameras with IR sensitivity (no IR-cut filter, global shutter options)

### Takeaway
The best-documented plug-and-play choice is an OV9281 1MP monochrome global-shutter UVC camera with no IR-cut filter, capable of 120 fps. The Waveshare version is about $26 and the Arducam B0332 is about $60-90. Check the filter spec on every listing: some "global shutter" USB cameras (for example Spinel UC10MPC_ND) ship with a 650 nm IR-cut and will not see 850 nm.

### Cited Findings
- Arducam B0332: 1MP OV9281 1/4" monochrome global shutter, UVC, 70° horizontal low-distortion M12 lens, no IR-cut filter and no IR-pass filter. RobotShop US price $60.49 (one unit in stock at time of search) — [RobotShop](https://robotshop.com/products/arducam-120fps-global-shutter-usb-camera-board-1mp-ov9281-uvc-m12-lens)
- A Newegg third-party listing for the Arducam 120fps global shutter USB camera is $89.99. The listing says it is UVC-compliant and needs no drivers on PC, Android or Raspberry Pi. The 120 fps figure is at 720p. A 1280x800 variant with a 130° lens also exists — [Newegg](https://www.newegg.com/p/3C6-01CY-000J4)
- Arducam global shutter USB in Australia: AU$82.50 incl. GST. A color global-shutter variant (OV9782) is also sold — [Core Electronics mono](https://core-electronics.com.au/120fps-global-shutter-usb-camera.html.md); [Core Electronics color](https://core-electronics.com.au/120fps-global-shutter-color-usb-camera-board.html.md)
- Waveshare OV9281 1MP Mono USB Camera (A): no IR filter, global shutter, 120 fps at 1280x720, 105° FOV, fixed-focus M7 mount, listed around $25.99 — [Waveshare](https://www.waveshare.com/OV9281-1MP-USB-Camera-A.htm)
- A generic OV9281 USB module on Newegg costs about $44.70. Its specs were not verified — [Newegg](https://www.newegg.com/p/3C6-02B5-00025)
- Spinel UC10MPC_ND has a 650 nm IR-cut filter, and its listing states it does not work with 850 nm illumination — search result summary (Spinel page not fetched; treat as indicative)

### Inferences
- For a toddler game at 1-3 m, a 70-105° FOV covers a living-room play area. 105° (Waveshare) gives more coverage but fewer pixels on the wand tip. 70° (Arducam M12) gives better resolution, and its lens is swappable.
- The Arducam's M12 mount makes it easy to add a screw-in 850 nm bandpass or long-pass filter (see the filter section). The Waveshare's M7 mount is less standard, so a gel or cut filter would need to be taped in front.
- A mono sensor with no IR-cut, an 850 nm illuminator and an IR-pass filter is the classic recipe: the retroreflective tip shows up as the brightest blob and simple thresholding works.

### Gaps
- No ELP-branded OV9281 or no-IR-filter listing was confirmed. ELP sells many "night vision / no IR filter" UVC boards, but specific models and prices were not verified in this session.
- Amazon and AliExpress price ranges were not captured. Prices above are single-retailer snapshots.
- UVC compliance for the Waveshare OV9281 was not explicitly confirmed (likely, but unverified).

## Raspberry Pi options (boards and CSI cameras)

### Takeaway
Pi 5 prices rose several times from late 2025 through 2026 because of RAM costs. After the Feb 2026 round, list prices were 1GB $45, 2GB $65, 4GB $85 and 8GB $125. Zero-class boards reportedly did not rise. Camera Module 3 NoIR costs about $27-33 in the US and the Pi Global Shutter Camera (IMX296) about $50-64. For a simple blob tracker, a USB OV9281 on any PC may be simpler than a Pi.

### Cited Findings
- Pi 5 price hikes happened in Oct 2025, Dec 2025, Feb 2026 and April 2026. After Feb 2026 the RRPs were 1GB $45, 2GB $65, 4GB $85, 8GB $125 and 16GB $205. In April 2026 the 16GB rose to $385 — [Tom's Hardware](https://www.tomshardware.com/raspberry-pi/16gb-raspberry-pi-5-hiked-to-usd385-more-than-triple-its-launch-price-makers-are-already-shifting-to-pico-esp32-for-small-projects-mini-pcs-for-more-ambitious-tasks); [Notebookcheck](https://www.notebookcheck.net/Raspberry-Pi-announces-new-price-hikes-for-2-GB-Pi-4-and-Pi-5.1413412.0.html); [Liliputing](https://liliputing.com/raspberry-pi-raises-prices-by-as-much-as-70-in-response-to-ram-price-increases/)
- A cheaper 1GB Pi 5 was launched in Dec 2025 because of memory costs — [The Register](https://www.theregister.com/2025/12/01/raspberry_pi_5_1gb/)
- Zero, Zero 2 W and Pi 3 prices reportedly stayed the same, since Zero-class boards use LPDDR2 that Raspberry Pi has stocked for years — [Notebookcheck](https://www.notebookcheck.net/Raspberry-Pi-confirms-new-pricing-for-popular-single-board-computers.1264226.0.html); [The Register](https://www.theregister.com/2025/10/01/raspberry_pi_price_hikes/)
- A 3GB Pi 4 was announced in April 2026 — [OMG Ubuntu](https://www.omgubuntu.co.uk/2026/04/raspberry-pi-4-3gb-announced/amp)
- Raspberry Pi Global Shutter Camera: Sony IMX296, launched at $50, in production until at least Jan 2032 — [Raspberry Pi](https://www.raspberrypi.com/products/raspberry-pi-global-shutter-camera/); [Raspberry Pi news](https://raspberrypi.com/news/new-raspberry-pi-global-shutter-camera). SparkFun price is $63.75 — [SparkFun](https://www.sparkfun.com/raspberry-pi-global-shutter-camera.html)
- Tom's Hardware's review ran the Global Shutter camera at 30 fps — [Tom's Hardware review](https://www.tomshardware.com/reviews/raspberry-pi-global-shutter-camera-review-high-speed-captures)
- Camera Module 3 NoIR costs $32.95 at SparkFun and $26.95 at Hackster. A NoIR Wide variant exists — [SparkFun](https://www.sparkfun.com/raspberry-pi-camera-module-3-noir.html); [SparkFun Wide](https://www.sparkfun.com/raspberry-pi-camera-module-3-noir-wide-angle.html); [Hackster](https://hackster.io/products/buy/102464)
- PetaPixel and Hackaday covered the $50 GS camera launch (2023) — [PetaPixel](https://petapixel.com/2023/03/09/raspberry-pis-new-global-shutter-camera-costs-just-50/)

### Inferences
- Unverified from prior knowledge: the Pi Global Shutter camera's official spec is 1456x1088 at up to about 60 fps, and higher at cropped modes. It ships with no IR-cut filter? Uncertain. Camera Module 3 (IMX708) runs at roughly 120 fps at 1536x864 in its binned mode. Pi Zero 2 W historically cost $15. Verify all of these before quoting.
- The Pi GS camera needs a C/CS-mount lens (sold separately, about $25-50). That pushes it into a mid or premium tier relative to a $26-60 USB OV9281.
- Arducam also sells OV9281 MIPI global shutter modules for Pi (Pivariety / native driver), but prices were not captured here — [Core Electronics Arducam Pivariety GS listing](https://core-electronics.com.au/arducam-full-hd-color-global-shutter-camera-for-raspberry-pi.html.plain.md)
- Rolling-shutter NoIR is fine for a slow-moving toddler wand. Global shutter mainly helps with fast flicks (less smear and skew).

### Gaps
- No official Pi 4 4GB/8GB current US price or Zero 2 W price was confirmed in this session.
- Achievable fps for each Pi camera on Pi 5 vs Zero 2 W with OpenCV processing was not measured or sourced.

## IR illuminators: 850 nm vs 940 nm, and buyable parts

### Takeaway
850 nm is the better choice for tracking because typical CMOS sensors are much more sensitive there than at 940 nm. The cost is a faint visible red glow, which a toddler may notice and stare at, a safety-relevant point. Buyable parts range from single LEDs ($0.30-$1 each) to small 3.3-5 V LED boards ($15) to 12 V 48-LED CCTV rings ($17+). The CCTV rings are designed to reach 15-20 m and are far stronger than a 1-3 m retroreflector needs.

### Cited Findings
- 850 nm LEDs show a faint red glow, while 940 nm is nearly invisible. 850 nm gives stronger illumination and longer range than 940 nm at equal power — [Reolink support](https://support.reolink.com/hc/en-us/articles/360011452574-What-s-IR-Illumination); [Wyze forum](https://forums.wyze.com/t/cam-pan-and-850nm-ir-illuminators/164814.md) (vendor and anecdotal sources)
- Silicon sensor sensitivity "typically falls off from 850nm to 940nm very quickly" — [DigiKey forum](https://forum.digikey.com/t/escaping-the-red-glow-of-ir-infrared-leds/18926)
- A 48-LED 850 nm panel (48 mm board, 12 V) costs $17 USD and is rated for about 15-20 m working distance. A 940 nm version also exists — [pcboard.ca 850](https://www.pcboard.ca/48-led-ir-led-panel-850nm-led-ir-48-2); [pcboard.ca 940](https://www.pcboard.ca/48-led-ir-led-panel-940nm-led-ir-48-3)
- Newegg 48-LED 850 nm CCTV illuminators need a DC 12 V, 500 mA adapter — [Newegg](https://www.newegg.com/p/0M1-06JD-00001)
- An IO Rodeo 850 nm radial LED board runs on 3.3-5 V input (USB-compatible voltage) for $15 — [reach.dog / IO Rodeo](https://reach.dog/shop/io-rodeo/products/850nm-ir-radial-led-board)
- Adafruit 850 nm IR LED modules (pair, sold by The Pi Hut) are 3.3 V, rated "3W", 90° FOV, £3.50 — [The Pi Hut](https://thepihut.com/collections/adafruit-leds/products/850nm-ir-led-modules)
- Adafruit super-bright 5 mm 940 nm IR LEDs come in a 25-pack for $7.95 — [Adafruit](https://www.adafruit.com/products/388). DigiKey lists this LED as 940 nm, 100 mA max, 7.8 mW/sr at 20 mA, 20° beam — [DigiKey](https://www.digikey.ca/en/products/detail/adafruit-industries-llc/388/17039167)
- Edmund Optics sells machine-vision 850 nm IR ring lights (50 mm dia) at industrial prices — [Edmund Optics](https://www.edmundoptics.com/p/50mm-dia-ir-ring-light-850nm/48779/)

### Inferences
- Retroreflectors send light back toward the source, so the illuminator must sit right next to the camera lens, ideally as a ring around it. A few low-power LEDs mounted coaxially at 1-3 m are usually enough, because the retroreflective tip returns far more light than diffuse surfaces.
- For child safety and power budget, prefer a few 5 mm or SMD 850 nm LEDs at modest current (for example 20-50 mA) over a 12 V CCTV illuminator built for 20 m. The CCTV unit can be dimmed or partially populated if used.
- 940 nm avoids the red glow but costs sensitivity. That may be acceptable at 1-3 m with a retroreflector. Test both if possible.

### Gaps
- No USB-powered 850 nm LED ring designed for webcams was confirmed with a price (these are common on Amazon/AliExpress, but not verified).
- No radiant-intensity specs for the 48-LED CCTV boards were found.

## IR-pass (visible-cut) filters

### Takeaway
M12 850 nm bandpass filters cost about $9 from Commonlands, which is the cheapest and best fit for M12-lens cameras like the Arducam B0332. Precision 12.5 mm 850 nm long-pass filters from Edmund cost about $70-90. 720 nm screw-on photo filters (Kolari) cost about $35. Exposed floppy-disk or film-negative material is a common free DIY alternative (not sourced here).

### Cited Findings
- Commonlands CBP850-070C030 850 nm bandpass for M12 costs $9.00. Dual-bandpass (visible + 850 nm) M12 filters cost $19.00 each, in M12x0.5 thread. Mechanical fit varies by camera — [Commonlands](https://commonlands.com/collections/unmounted-optical-filters); [Commonlands CBP850](https://commonlands.com/products/850nm-bandpass-filter?page=9); [Commonlands CDB850](https://commonlands.com/products/dual-bandpass-filter-850nm-cdb850)
- No M12 720 nm long-pass was listed. Commonlands offers custom long-pass filters (NRE/MOQ may apply) — [Commonlands](https://commonlands.com/collections/unmounted-optical-filters)
- Kolari Vision 720 nm screw-on IR filters (for example 37 mm) cost $34.99. A 72 mm 850 nm filter is also sold — [Adorama](https://www.adorama.com/ko72mmk85001.html)
- Edmund Optics 12.5 mm 850 nm OD 2.0 long-pass costs $90 for one unit ($70 at 50+). Unmounted. Acrylic 850 nm filters also exist — [Edmund Optics](https://www.edmundoptics.com/p/850nm-125mm-dia-od-20-longpass-filter/43520/); [Edmund acrylic](https://www.edmundoptics.com/p/acrylic-filter-850nm-2mm-thick-m27/55042/)
- PS3 Eye users have reported using a 720 nm IR filter in front of the lens — [Low-Cost-Mocap discussion](https://www.github.com/jyjblrd/Low-Cost-Mocap/discussions/37)

### Inferences
- An 850 nm bandpass matched to an 850 nm illuminator rejects visible room light and TV glare best. A 720 nm long-pass passes more ambient IR (sunlight, incandescent bulbs), which can create false blobs.
- With a 940 nm illuminator, an 850 nm bandpass would block the signal. Use a long-pass (for example 850 or 900 nm LP) instead.

### Gaps
- No priced 720/760 nm gel sheets (for example Lee 87-series equivalents) were found in this session.

## Purpose-built and repurposed IR trackers

### Takeaway
Still buyable cheaply: the PS3 Eye (used/new-old-stock, about $7-35, 187 fps at 320x240, filter mod needed) and the DFRobot SEN0158 PixArt-based I2C IR positioning camera (about $21-34, but being discontinued at several distributors). Professional OptiTrack hardware costs $659 per Flex 3 camera and about $2,999 for the Duo 3 (V120 Duo), which is overkill. Open-source low-cost mocap projects (jyjblrd Low-Cost-Mocap) use PS3 Eyes.

### Cited Findings
- PS3 Eye: about $7 historically, 100+ fps, 187 fps at 320x240 — [Philip Zucker](https://www.philipzucker.com/cartpole-camera-system-opencv-ps-eye-ir/). eBay new listing $34.97 (undated) — [eBay](https://www.ebay.com/p/19004549835). Prices were low enough to drive a revival back in 2015 — [Hackaday](https://hackaday.com/2015/05/20/ps3-eye-lives-again-thanks-to-low-prices)
- PS3 Eye IR-filter removal is delicate. Whether the filter can be removed reportedly depends on the lens variant (flat vs domed) — [IL-2 forum](https://forum.il2sturmovik.com/topic/43300-any-tips-on-removing-ir-filter-on-ps3-camera); [Low-Cost-Mocap discussion #10](https://www.github.com/jyjblrd/Low-Cost-Mocap/discussions/10)
- Low-Cost-Mocap notes that any USB webcam works if multi-camera sync is not needed — [GitHub discussion](https://www.github.com/jyjblrd/Low-Cost-Mocap/discussions/10)
- PixArt PAJ7025R3: integrated CMOS sensor and processor tracking up to 16 IR objects, 141° FOV. Distributor lists quantity pricing with no figures — [EPS Global](https://www.epsglobal.com/products/semiconductors/sensing-and-haptics/multi-object-tracking/paj7025r3)
- DFRobot SEN0158 IR positioning camera (Wii-style, I2C): about $21.20 at Dasenic, about $23.55 on Octopart, $34.42 at RobotShop, $33.95 on eBay. Mouser says the factory is not accepting orders, and Core Electronics lists it as retired — [Dasenic](https://www.dasenic.com/product/dfrobot-sen0158-8227022); [Octopart](https://octopart.com/sen0158-dfrobot-81833633); [RobotShop](https://ca.robotshop.com/products/ir-tracking-camera); [Mouser](https://www.mouser.ca/ProductDetail/426-SEN0158); [Core Electronics](https://core-electronics.com.au/positioning-ir-camera.html)
- OptiTrack Flex 3 costs $659 — [OptiTrack](https://optitrack.com/cameras/flex-3/buy). Duo 3 (part V120-DU, formerly V120 Duo) starts at $2,999 — [OptiTrack Duo 3](https://optitrack.com/cameras/duo-3/buy); [V120 Duo mirror](https://optitrack-web.netlify.app/cameras/v120-duo)

### Inferences
- The SEN0158 / PixArt module reports blob coordinates directly over I2C. It is ideal for a microcontroller (Arduino/ESP32), needs no image processing, and is effectively a Wii Remote camera. Its supply looks to be ending, so buy spares if you choose it.
- A secondhand Wii Remote (contains the PixArt sensor, Bluetooth HID) is another option. Pricing was not checked.

### Gaps
- No current TrackIR 5 price was found (historically about $150-170, unverified). NaturalPoint's store was not reached.
- No dedicated "OpenIRTrack" hardware product was found. No ESP32-camera IR mocap project was sourced.

## IR eye safety for young children

### Takeaway
IR LEDs are assessed under IEC/EN 62471 (lamps standard, risk groups RG0 "exempt" to RG3). Most single IREDs pose no acute hazard. Invisible IR does not trigger the blink or aversion response, so limits assume a fully dilated 7 mm pupil and long stares, and higher-power multi-LED illuminators can reach RG1+. A toddler (who stares, gets very close and may hold the device) calls for exempt (RG0) parts, low drive current, a diffuser, mounting at a distance and out of reach, and no direct staring into the emitters.

### Cited Findings
- LEDs and IREDs are assessed under IEC/EN 62471 (Photobiological Safety of Lamps and Lamp Systems), not the laser standard IEC 60825 — [LBNL EHS](https://ehs.lbl.gov/resource/light-emitting-diodes-leds/); [Eye Safety of IREDs app note (Vishay-origin, mirror)](https://www.mikrocontroller.net/attachment/430118/Eye_Safety_of_IREDs_used_in_Lamp_Applications.pdf)
- Risk groups: RG0 "exempt" carries no photobiological risk. Risk increases through RG1, RG2 and RG3. RG2 is defined as no hazard thanks to the aversion response to bright light or thermal discomfort — [ams OSRAM, via search summary](https://look.ams-osram.com/m/1d720a7b18ab3fce/original/Details-on-photobiological-safety-of-LED-light-sources.pdf); [LBNL](https://ehs.lbl.gov/resource/light-emitting-diodes-leds/)
- For IR there is no aversion response, so IRED assessments assume a fully open 7 mm pupil — [ams OSRAM app note (search summary; PDF not fetchable here)](https://look.ams-osram.com/m/1d720a7b18ab3fce/original/Details-on-photobiological-safety-of-LED-light-sources.pdf); [Luminus IR safety article (search summary)](https://luminusdevices.zendesk.com/hc/en-us/articles/360059851112-IR-Safety-Considerations-for-Luminus-LEDs)
- Most visible LEDs and IREDs pose no acute hazard under current limits. Depending on drive current and temperature, a device may still fall into RG1 — [LBNL](https://ehs.lbl.gov/resource/light-emitting-diodes-leds/); [Broadcom app note](https://docs.broadcom.com/doc/AV02-3555EN)
- ICNIRP: the cornea, lens and retina are all vulnerable to IR thermal injury, and limits mainly prevent thermal injury — [ICNIRP infrared](https://www.icnirp.org/en/frequencies/infrared/index.html); [ICNIRP 2013 visible/IR guidelines](https://www.icnirp.org/cms/upload/publications/ICNIRPVisible_Infrared2013.pdf)
- Near-IR (800-3000 nm) can cause thermal damage to the crystalline lens, and chronic high IR exposure is linked to cataract. Special treatment applies to children under 2 and aphakic people — [KAUST HSE guidance 2025](https://hse.kaust.edu.sa/wp-content/uploads/2025/06/Guidance-on-Exposure-to-Broad-Band-Incoherent-Light-Sources-Ver1-2025.pdf)
- Evidence on IR cataract is mainly occupational (glassworkers) — [PubMed 1984](https://pubmed.ncbi.nlm.nih.gov/6091398/); [Eye review 2016](https://pmc.ncbi.nlm.nih.gov/articles/PMC4763141)
- Forum discussion of a SparkFun AS7265x 875 nm emitter also raises the no-aversion point — [SparkFun community](https://community.sparkfun.com/t/eye-safety-assessment-for-as7265x-ir-and-uv-leds/68373)

### Inferences
- Unverified (prior knowledge, not confirmed in this session): IEC 62471 IR-eye (cornea/lens, 780-3000 nm) irradiance limits are about 100 W/m² for exempt (1000 s), 570 W/m² for RG1 and 3200 W/m² for RG2, assessed at 200 mm. Retinal thermal "weak visual stimulus" (IR) radiance limits are in the thousands of W/(m²·sr). A typical 5 mm IRED at 20-100 mA delivers far below 100 W/m² at 20 cm. Confirm against the standard or the Vishay/OSRAM app notes before publishing.
- Why invisible IR is riskier: no blink or aversion reflex, no pupil constriction, and no warning cue, so a child can stare at close range indefinitely. 850 nm's faint red glow may attract a toddler to look at the LEDs, so physical placement matters more than wavelength choice.
- Children under 2 may get special treatment because their crystalline lens transmits more short-wavelength light to the retina, and they cannot follow instructions. Treat them as a sensitive group.
- Practical rules for this build:
  1. Use only a few low-power LEDs, not 12 V CCTV floodlights. Pick parts whose datasheet states IEC 62471 Exempt/RG0 where available.
  2. Run LEDs at modest current and pulse or strobe them synced to the camera when possible, to lower average exposure.
  3. Add a diffuser over the emitters, which lowers radiance (retinal hazard).
  4. Mount the camera and illuminator on a shelf or TV, ideally at 1.5 m or more from where the child stands and out of reach. The illuminator should not be a handheld toy.
  5. Turn the illuminator off when not playing.
  6. Avoid magnifying optics (collimating lenses) in front of the LEDs.
- The wand itself is a passive retroreflector and emits nothing, so the only IR source is the fixed illuminator.

### Gaps
- No primary-source numeric IEC 62471 IR limits were retrievable (vishay.com, ams-osram.com and Luminus hosts were blocked in this session).
- No ICNIRP text setting lower IR limits specifically for children was found.
- No measured irradiance for consumer USB IR rings or 48-LED CCTV boards at 1-3 m was found, so classifying them requires the manufacturer's declaration or a measurement.
