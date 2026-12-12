# Park wand-tracking system, hobbyist replications, and single vs multi-camera setups

Research note on method (read first): this session's network blocked direct fetches of patents.google.com, image-ppubs.uspto.gov, patents.justia.com, uspto.report, learnopencv.com, hackaday.com and williamosman.com. Only GitHub pages could be fetched in full. Most patent and article content below therefore comes from search-engine summaries of those pages, not from reading the full text. Treat specific wording attributed to patents as "reported by search summary" unless marked as read on GitHub. Specific numbers (wavelength, frame rate, range) for the park system were **not found** in any reachable source.

## 1. How the Universal park system detects and tracks wands

### Takeaway
The original (1st-generation, 2014-era) Universal design is a passive retroreflective wand tip lit by an IR emitter, with a camera beside the emitter that sees the tip as a bright dot. The controller turns successive dot positions into a path and compares it with stored gesture paths, with a matching tolerance that can be loosened (for example for young guests). No reachable source gave the wavelength, frame rate, range, field of view or filter specs. The patent family describes one sensing device per effect location; nothing found shows a ring of cameras per spot.

### Cited Findings
**Patent family (Universal City Studios LLC; inventors Sameer Kawash, Justin Michael Schwartz)**
- US 10,134,267, "System and method for tracking a passive wand and actuating an effect based on a detected wand path": filed Feb 19, 2014 and granted Nov 20, 2018 to Universal City Studios LLC. Continuations include US 10,380,884, US 10,699,557 (granted June 30, 2020), US 11,373,516 (June 28, 2022) and US 12,100,292. Publications include US 2014/0240102 A1 and US 2019/0073897. — [Justia](https://patents.justia.com/patent/10134267); [USPTO.report 10,699,557](https://uspto.report/patent/grant/10,699,557); [USPTO.report 11,373,516](https://uspto.report/patent/grant/11,373,516); [Google Patents US20140240102A1](https://patents.google.com/patent/US20140240102A1/en); [FreePatentsOnline US2019/0073897](https://www.freepatentsonline.com/y2019/0073897.html); [USPTO PDF 12100292](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/12100292)
- Architecture as summarized: an emitter floods the play area with infrared/electromagnetic radiation, the retroreflective wand tip sends it back, and an infrared camera or sensing device detects the return. A controller records successive tip positions into a path and matches it against stored gesture patterns to trigger an effect. The patent's example effect is a prop pulling a fake rabbit out of a hat. — [USPTO PDF 10134267](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/10134267)
- The claims describe an emitter that runs continuously into the playing area, plus a sensing device that detects light reflected from retroreflective material on the article. — [FreePatentsOnline US2019/0073897](https://www.freepatentsonline.com/y2019/0073897.html)
- The emitter and sensor may sit together or apart. One variant places the sensing device away from the emitter but still aimed to catch light reflected from the tip. — [USPTO PDF 10134267](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/10134267)
- The wand is passive. It has no gyroscope, light emitter, radio or other powered component, so the retroreflective tip is the only thing tracked. — [USPTO PDF 10134267](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/10134267)
- The emit, sense and locate cycle repeats "numerous times over a short period" to produce a series of locations, which form the path. — [USPTO PDF 10134267](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/10134267)
- A "gesture recognition module" compares the detected path with stored wand paths to decide whether a known gesture was made. — [Google Patents US20140240102A1](https://patents.google.com/patent/US20140240102A1/en)
- The patent describes pre-processing of sensor data so the system works in varied lighting, "such as broad daylight", where conventional gesture systems struggle with sunlight. It also describes tolerance levels tied to different retroreflective materials, so younger guests can get an easier match. — [USPTO PDF 10134267](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/10134267). A separate search summary said it found no daylight language in the patent text ([Justia](https://patents.justia.com/patent/10134267)). The two summaries conflict; this needs checking against the full text.

**Field observations (hobbyist and forum, not confirmed by Universal)**
- A hacker's teardown-style account describes a near-infrared camera hidden inside the animatronic display, with a ring of IR LEDs pointing toward the guest. — [William Osman, "Hacking Harry Potter Wands" (2017)](http://www.williamosman.com/2017/12/hacking-harry-potter-wands.html) (via search summary)
- A forum poster who looked at park units reported 4 dim red LEDs around the sensor camera, which he took to be IR illuminators. — [TheRPF forum thread](https://www.therpf.com/forums/threads/wizarding-world-of-harry-potter-interactive-wands-universal-orlando-hacks.295670/) (via search summary)
- Commentary on the patent says the camera is ringed by IR LEDs, so the retroreflective tip shows up as a bright dot. — [Hackaday 2020](https://hackaday.com/2020/04/05/harry-potter-wand-hack-makes-magic-real/) (via search summary)
- A 1st-generation wand description says the wand has "a small reflective dome at the tip used to cast spells." — [Undercover Tourist](https://www.undercovertourist.com/blog/second-generation-interactive-wands-universal-orlando/) (via search summary)

**2nd-generation wands (current, 2025 onward)**
- Second-generation interactive wands went on sale at Universal Orlando on March 1, 2025, in four designs. Wands bought before then are 1st-generation. The new wands add spell-specific light-up effects and haptic vibration, and pair with the Universal Orlando app (Universal Play section). — [TouringPlans](https://touringplans.com/blog/universal-debuts-second-generation-interactive-wands/); [WDWNT review](https://wdwnt.com/2025/03/review-second-gen-interactive-wands-at-universal-orlando-resort); [Discover Universal blog](https://blog.discoveruniversal.com/news/master-the-magic-with-second-generation-interactive-wands-in-the-wizarding-world-of-harry-potter-at-universal-orlando-resort/)
- Epic Universe's Ministry of Magic land opened May 22, 2025. Reports put its spell locations at about 12 to 14. — [WDWNT](https://wdwnt.com/2025/03/first-look-at-all-the-harry-potter-interactive-wand-spell-spots-at-epic-universe/); [Attractions Magazine](https://attractionsmagazine.com/interactive-wand-map-universal-epic-universe-wizarding-world-harry-potter-ministry-magic/)
- No source found describes the 2nd-gen sensing hardware: whether the tip is still a passive retroreflector, or whether the wand now also uses radio or IR communication. — [search results above]

### Inferences
- The "dim red" glow seen around park cameras points to roughly 850 nm illuminators. 850 nm LEDs show a faint red glow to the eye, while 940 nm LEDs are nearly invisible. This is an **inference**, not confirmed.
- Because a powered 2nd-gen wand can light up and vibrate per spell, the park must somehow tell the wand which spell was cast. That suggests some wireless link (radio, or IR from the spot to the wand). Optical tip tracking may still do the gesture detection. This is **speculation**; no source confirms it.
- Every patent summary and field account describes one camera plus an illuminator ring at each spot. Nothing suggests stereo or a ring of cameras per spot. A spot is designed for one guest standing on a marked floor spot, facing one window or display.
- The patent's daylight claim (if accurate) plus hobbyist reports that home builds work best at dusk suggest the park adds sunlight rejection that simple builds lack. Likely methods are an IR-pass filter, strong illumination with short exposure, background subtraction, and blob shape and size checks. The specific techniques are **not confirmed** from the text.

### Gaps
- Exact IR wavelength (850 vs 940 nm), camera model, resolution, frame rate, filter, range and field of view: not found in any reachable source. Full patent text could not be fetched; the detailed description may contain some of this.
- The exact matching algorithm (template distance, tolerance metric): only "compare with stored paths, with adjustable tolerance" is confirmed.
- 2nd-gen wand sensing and communication hardware: no teardown or credible engineering account found.

## 2. Hobbyist home replications

### Takeaway
Almost all home builds copy the park recipe with one camera: a Raspberry Pi NoIR camera (or a Kinect) plus a few IR LEDs, with a park wand or DIY retroreflective tip. They threshold or detect the bright blob, track it frame to frame, and classify the path. Classifiers range from crude direction-token rules (rpotter) and SVMs (Jasmeet Singh) to trained "spell shape" image classifiers. Common problems are weak 940 nm illumination on NoIR sensors, short range, sunlight and daylight washout, and spurious reflections. Builders consistently report better results at dusk or at night.

### Cited Findings
- **Raspberry Potter / rpotter (Sean O'Brien)**: needs a Raspberry Pi, NoIR camera, "IR LED array", Python plus OpenCV, and an IR-reflective wand (for example a Universal replica wand). The README gives no wavelength or range. — [GitHub sean-obrien/rpotter](https://github.com/sean-obrien/rpotter) (read directly); write-up at [Make:](https://makezine.com/projects/raspberry-pi-potter-wand/)
- rpotter code (read directly):
  - Capture: picamera at 640x480, 24 fps, mirrored and converted to grayscale.
  - Detection: cv2.HoughCircles (minRadius 4, maxRadius 15) finds the tip.
  - Tracking: Lucas-Kanade optical flow (winSize 15x15, maxLevel 2), with a movement gate of 80 px.
  - Recognition: rule-based. Each frame's displacement becomes a token (left, right, up or down), and the token string is searched for substrings, for example "rightup" means Lumos, "rightdown" means Nox, "leftdown" means Colovaria.
  - The code has evident bugs (Python 2, NameErrors), so it is a weak base to build on.
  — [rpotter.py](https://raw.githubusercontent.com/sean-obrien/rpotter/master/rpotter.py)
- **Jasmeet Singh, "Real Harry Potter Wand with Computer Vision"**: Pi NoIR camera plus IR source. The retroreflector shows up as a bright circular blob, OpenCV traces its path, and he trained his own SVM for handwritten-character (letter) recognition of the traced shapes. — [Hackster](https://www.hackster.io/jasmeet-singh/real-harry-potter-wand-with-computer-vision-520e3b); [Raspberry Pi Magazine](https://magazine.raspberrypi.com/articles/magic-wand-with-computer-vision); [DFRobot makelog](https://community.dfrobot.com/makelog-312881.html)
- **LearnOpenCV, "Using Harry Potter interactive wand with OpenCV to create magic"**: the wand tip carries a glass-like material that reflects IR efficiently, behaving like a mocap marker. The author used an **Xbox One Kinect** as the IR emitter and camera, OpenCV's blob detector for the tip, and noted that "spurious blobs (noise) jump in and out of frame" whereas the real wand moves smoothly. That temporal-consistency cue is used to reject noise. — [LearnOpenCV](https://learnopencv.com/using-harry-potter-interactive-wand-with-opencv-to-create-magic/) (via search summary; full text blocked)
- **Potter Pi (drejkim)**: Raspberry Pi Zero, NoIR camera and "a couple IR LEDs". The wands are 3D-printed with only a reflective tip and no electronics. — [Hackster Potter Pi](https://www.hackster.io/drejkim/potter-pi-59307f)
- **jsuereth/raspberry-potter**: Pi 3 plus a **DFRobot IR positioning camera** (a Wii-remote-style IR blob tracker). Its plan is to classify an image of each source's last N positions against trained "spell shapes" and fire above a confidence threshold. Model training is unfinished. — [GitHub jsuereth/raspberry-potter](https://github.com/jsuereth/raspberry-potter) (read directly)
- **gloworm72/interactive-wand-gesture-recognition**: Raspberry Pi 5, OpenCV plus machine learning, with real-time motion tracking driving servos, LEDs and sound. — [ecosyste.ms entry](https://awesome.ecosyste.ms/projects/github.com%2Fgloworm72%2Finteractive-wand-gesture-recognition)
- Other builds: Horcrux box (Pi 3, NoIR, IR LEDs, OpenCV) — [maker.pro](https://maker.pro/raspberry-pi/projects/wand-controlled-horcrux-box); Lumos Christmas tree (its notes say spell recognition works best in low light) — [Instructables](https://instructables.com/Lumos-the-Christmas-Tree); Cornell ECE5725 class projects — [2017](https://courses.ece.cornell.edu/ece5990/ECE5725_Spring2017_Projects/yz995_sd784/yz995_sd784.html), [2022](https://courses.ece.cornell.edu/ece5990/ECE5725_Fall2022_Projects/3%20Monday%20December%2012/8_Raspberry_Potter/Wednesday_hy468_hc795-3/Wednesday_hy468_hc795_website/index.html)
- **Daylight problem**: one home builder said his replica works, but not as well as the real wands, and that you get "much better results once the sun starts setting". He also had trouble with bright reflective surfaces. — [William Osman](http://www.williamosman.com/2017/12/hacking-harry-potter-wands.html) (via search summary; this is an anecdote)
- **Wavelength choice for NoIR**: a guide says the Pi NoIR v2's Sony IMX219 is most sensitive around 700–850 nm and less so at 940 nm, and recommends 850 nm LEDs. A typical 940 nm 5 mm LED has a 10° beam, 20 mA and about 15 mW. A Pi Hut reviewer said 940 nm LEDs looked bright when aimed at the lens but lit the area in front of the camera poorly. — [Raspberry Pi Spy](https://raspberrypi-spy.co.uk/?p=2545); [Pi Hut 940nm LED](https://thepihut.com/collections/new-products-maker/products/super-bright-5mm-ir-led-940nm); [Pi Hut reviews](https://www.reviews.co.uk/product-reviews/store/the-pi-hut/MMP-0535)
- **Range**: one NoIR user lit a room to about 1.5–2 m with small IR LEDs and a limited field of view. That was a general NoIR test, not a wand build. — [element14](https://community.element14.com/products/raspberry-pi/raspberrypi_projects/b/blog/posts/testing-pi-noir-with-ir-leds)

### Inferences
- Retroreflector return falls off steeply with distance. Small 5 mm LED arrays explain the short ranges hobbyists report. More LED power at 850 nm, set as close to the lens axis as possible (retroreflectors send light straight back to its source), is the most effective upgrade for range.
- For a kids' game, the $1 Unistroke Recognizer or DTW on a resampled, normalized path is a simpler and more robust middle ground than rpotter's token rules (brittle) or a trained SVM/CNN (needs data). No source found shows a wand project using $1 specifically; this is a design suggestion, not a citation.
- Noise rejection that hobbyists actually use or imply:
  - IR-only imaging (NoIR camera plus an IR-pass filter).
  - Brightness threshold.
  - Blob size and circularity limits (rpotter's Hough radius 4–15).
  - Motion gating, which rejects jumps over a set number of pixels.
  - Temporal persistence, which drops blobs that flicker (LearnOpenCV).

### Gaps
- No reliable source gave hobbyist detection ranges in metres for wand builds specifically.
- The LearnOpenCV article's blob parameters and recognition method could not be read (site blocked).
- No GitHub project named "ollivander" was checked because of the tool budget.

## 3. One camera vs a ring of several (e.g. 5) cameras

### Takeaway
For a 2D screen game where the child faces the screen or camera, **one IR camera with a strong on-axis IR illuminator is enough**, and it matches what the park appears to use per spot. Five cameras in a circle do not help this use case. They point in different directions, so a facing child would mostly be seen by one of them anyway. They add calibration, sync and compute work, and each extra illuminator adds stray IR that creates false blobs in the other cameras. Two cameras (stereo) are only worth it if the game needs true 3D, such as depth or push/thrust spells, or position in a room. Even then, two cameras side by side facing the player is the right layout, not a ring.

### Cited Findings
- Triangulating a 3D point needs at least two calibrated cameras that see the same marker **at the same instant**. A single camera gives only 2D, so depth cannot be determined. — [OptiTrack FAQ](https://optitrack.com/support/faq/general.html); [OptiTrack camera placement](https://docs.optitrack.com/hardware/camera-placement)
- When too few cameras see a marker, its 3D position is missing from the data, the trajectory has gaps and accuracy drops. More, widely spaced vantage points improve triangulation angles and resist occlusion. — [OptiTrack camera placement v2.3](https://docs.optitrack.com/v2.3/hardware/camera-placement)
- In two-camera trackers, if either camera is occluded, no 3D position can be computed. — [core.ac.uk surgical tracking paper](https://core.ac.uk/download/429686508.pdf) (via search summary)
- OpenCV's multi-camera pipeline:
  - Calibrate each camera's intrinsics (cv::calibrateCamera).
  - Run stereo calibration on camera pairs (cv2.stereoCalibrate for two cameras).
  - Run a global optimization of the extrinsics.
  - The resulting projection matrices enable triangulation.
  — [OpenCV multiview calibration tutorial](https://docs.opencv.org/5.x/d6/d36/tutorial_multiview_camera_calibration.html); [Multicamera calibration blog (2025)](https://nikolasent.github.io/computervision/opencv/calibration/deeplearning/2025/01/27/Multicamera-Calibration.html)
- Synchronization is "particularly challenging" when cameras lack hardware trigger sync, and research on IR-tracker sync is still active (RocSync, 2025). — [Multicamera calibration blog](https://nikolasent.github.io/computervision/opencv/calibration/deeplearning/2025/01/27/Multicamera-Calibration.html); [RocSync arXiv 2511.14948](https://arxiv.org/pdf/2511.14948)
- The park and nearly all hobby builds use a single camera with a co-located IR illuminator per spell location. — see sources in sections 1 and 2.

### Inferences
- **What extra cameras buy**:
  - Coverage: a wider total field of view, or 360° around a room.
  - Occlusion handling: if a body or hand blocks one view, another camera can still see the tip.
  - 3D position by stereo triangulation, which requires overlapping views.
  - Some redundancy against a false blob in one view.
- **What extra cameras cost**:
  - Intrinsic and extrinsic calibration of every camera.
  - Time sync, which cheap USB or Pi cameras lack in hardware, so the tip moves between unsynced frames and 3D estimates jitter.
  - Correspondence: matching which blob in camera A is the tip in camera B.
  - Several streams to decode on the device, and a browser web app can usually only open one or two cameras easily.
  - Mounting and cabling, and IR cross-illumination between facing camera-plus-LED units.
- **Why a 5-camera ring is a poor fit**: a ring faces inward (around a play spot) or outward. Inward-facing units shine IR straight into each other's lenses, creating bright false blobs, and the child's body blocks some views. Outward-facing units have mostly non-overlapping views, so no stereo is possible. Either way, a 2D screen game only needs the tip's path projected onto one plane, which one camera provides directly.
- **When 2 cameras (stereo) are worth it**: the game needs depth, such as push or thrust spells or aiming at objects at different depths. Or the player moves around a large area and the game needs room-scale position. Or heavy occlusion is expected. Then use two identical cameras, side by side and about 10–30 cm apart, facing the player, ideally hardware-synced. A cheap alternative for occlusion is a second camera used only as a 2D fallback, with no stereo.
- **Better uses of the budget than 5 cameras**:
  - One good camera that is sensitive at 850 nm (or a NoIR or global-shutter camera at 60+ fps to reduce motion blur).
  - An 850 nm IR-pass filter.
  - A brighter 850 nm LED ring tightly around the lens.
  - A short exposure with a fixed gain.
  - Software rejection: background subtraction, blob size and circularity checks, temporal persistence, and motion gating.
- **Relevance to the user's iPad build**: the current iPad setup tracks a retroreflective tip with a visible-light camera. Moving to one dedicated IR camera plus illuminator, especially with an IR-pass filter, is what addresses lighting and false-positive problems. Adding camera count does not.

### Gaps
- No source directly benchmarks one vs several cameras for wand or gesture recognition accuracy.
- No reliable range or fps numbers were found for particular small IR camera modules the user might buy. The user's specific 5-camera product is unknown.
