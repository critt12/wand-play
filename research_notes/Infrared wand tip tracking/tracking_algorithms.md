# Camera-based algorithms for robust bright wand-tip tracking (iPad 9th gen, Safari, JS, ~320x240 @ ~30fps)

Scope note: Research done Dec 2026. webkit.org, arxiv.org and depts.washington.edu were not reachable from the research sandbox (DNS blocked), so some claims rely on search-result summaries rather than full-text reads; WebKit claims were verified directly against WebKit source on GitHub (raw.githubusercontent.com, `main` branch, fetched 2026-12-12).

Current tracker as read (`/home/user/wand-play/index.html` lines 335-388, `camProcess()`):
- Draws video to a w x h canvas, `getImageData`, computes luma `(77R+150G+29B)>>8` and an integral image.
- Pixel is "bright" only if `max(R,G,B) >= thr` AND `min(R,G,B) >= thr-60` (i.e. a near-white pixel is required). Then requires `lum - localMean(15x15 box) >= 30` and `lum - learnedBackground >= 22` (bypassed within 20 px of current track).
- Flood-fill 4-connected blobs; rejects n>400 px, aspect>8, or aspect>2.5 with fill<0.25; requires peak luma minus the brightest of 4 surrounding strips >= 55.
- Unweighted centroid (`sx/n`), alpha-beta tracker (alpha 0.85, beta 0.4), gate = min(160, 24+1.5*speed)*1.5^miss, track dropped after 5 misses; acquisition requires blob persisting 3 frames (2 if hand prior positive), scoring favours ~30 px blobs and motion.
- Background: running average per pixel in `silhouette()` with rate 0.03 (0.004 when the pixel is "on").
- The `min(R,G,B) >= thr-60` rule is the direct reason a purple IR spot (low green) is rejected unless its core is saturated white.

## 1. Blob detection improvements (adaptive threshold, IR chroma signature, saturation, sub-pixel centroid, size vs distance)

### Takeaway
IR shows purple/magenta because silicon is sensitive into near-IR and the Bayer R/G/B dyes do not block it, so whatever IR leaks past the (weak or absent) IR-cut filter lands in the channels unevenly and is then white-balanced; the tracker should accept a "saturated core + magenta halo" signature instead of demanding a white spot, and should use an intensity-weighted centroid over a background-subtracted patch for sub-pixel accuracy.

### Cited Findings
- Bayer R, G, B color filters "may not completely block IR light from reaching the R, G, and B photodiodes"; the IR-cut filter is what normally does that job — [USPTO patent 9425227 (via search summary)](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/9425227)
- Silicon CCD/CMOS sensors have sensitivity extending into the near-infrared — [Infrared cut-off filter, Wikipedia](https://Www.wikipedia.org/wiki/Infrared_filter)
- A colour camera without an IR-cut filter sees "a significant amount of infrared light resulting in strange colors" — [UNC FAQ: Purpose of IR Filter in Color Cameras](https://www.cs.unc.edu/Research/stc/FAQs/Cameras_Lenses/IR%20Filter.htm)
- IR-heavy imagery from a camera appears with a magenta/reddish cast straight from the camera before white balance — [RED: Infrared cinema](https://www.red.com/red-101/infrared-cinema)
- A patent describes a BBQ chimney appearing purple "due to the IR/NIR energy being captured in red and blue sensors of the phone camera"; black objects appear purple when IR is not filtered — [USPTO patent 11386281 (via search summary)](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/11386281)
- Hobby/teaching sources consistently report phone rear cameras block IR while front cameras usually show a TV-remote LED; but filter design varies by model (one user reports an iPhone 6 Plus filtering IR on both cameras) — [Carolina Biological knowledge base](https://knowledge.carolina.com/?p=189); [Loop Insight iPhone camera experiment](https://www.loopinsight.com/2015/08/31/a-quick-iphone-camera-science-experiment/); [Ken's Tech Tips](https://kenstechtips.com/index.php/how-to-see-the-invisible-infrared-world-using-your-mobile-phone-camera?comments=1); [Apple Discussions](https://discussions.apple.com/thread/252917932)
- OpenCV's SimpleBlobDetector pipeline uses multi-threshold binarisation plus filters on area, circularity, convexity and inertia ratio (example params: minThreshold 10, minConvexity 0.87, minInertiaRatio 0.01) — [LearnOpenCV blob detection](https://www.learnopencv.com/blob-detection-using-opencv-python-c/); [OpenCV SimpleBlobDetector_Params](https://docs.opencv.org/5.x/javadoc/org/opencv/features/SimpleBlobDetector_Params.html)
- A laser-pointer tracker filters a specified HSV hue range and then finds contours (colour-signature-first approach that ports directly to canvas pixels) — [msc0v0/detect-a-laser-pointer_winter-hack](https://github.com/msc0v0/detect-a-laser-pointer_winter-hack)

### Inferences
- (Inference) Purple specifically: at 850-940 nm the R and B dyes of typical Bayer CFAs transmit more IR than G, and indoor (warm-light) auto white balance applies extra gain to B, so IR-only light ends up R and B > G. When the LED is strong enough to clip the sensor, all three channels saturate and the core turns white with a purple ring. This matches the observed "purple" on the iPad 9 front camera and explains why the current `min(R,G,B)>=thr-60` check fails for moderately bright IR.
- (Inference) Suggested IR chroma score per pixel: `m = (R+B)/2 - G` (magenta excess) alongside luma. Accept a pixel as tip if either (a) near-saturated (`max>=240`, any hue) or (b) `max(R,B) >= thr` and `m >= ~25`. Then at blob level require the core to be saturated or strongly magenta and the 1-3 px ring to be magenta. Ordinary lamps, windows, white clothes and TV whites are near-neutral or warm (R>G>B) after auto-WB, so `B > G` combined with `R > G` is a cheap discriminator against most living-room false positives. Pink/purple toys, magenta TV content and some LED bulbs will still pass; temporal tests (section 2/3) are needed for those.
- (Inference) Make the chroma test relative to the local background chroma (compute mean R,G,B in the surround strips already sampled via the integral image — needs per-channel integral images or a single integral image of `m`) so that a room lit warm or cool does not shift the threshold.
- (Inference) Adaptive threshold: replace fixed `thr` with `thr = max(floor, localMean + k*localStd)` or a per-frame percentile (e.g. 99.9th percentile of luma) so the detector adapts when the camera's auto-exposure darkens/brightens the scene; a second integral image of `lum^2` gives local std in O(1) per pixel.
- (Inference) Saturation handling: a clipped tip has a flat plateau at 255, so "peak" stops carrying information; use plateau area plus ring gradient instead. Peak-minus-surround (current >=55) is still a good test since a clipped core always passes it.
- (Inference) Sub-pixel centroid: use an intensity-weighted centroid `x = sum((I-b)*x)/sum(I-b)` over a small window (e.g. 7x7 or blob bbox + 2 px) where `b` is the local surround mean; weights clipped at 0. For saturated plateaus the unweighted centroid of the plateau plus weighted ring is near-equivalent. At 320x240 this typically yields ~0.1-0.3 px precision on stationary spots, which matters for drawing smooth spells at low res.
- (Inference) Size vs distance: blob area scales roughly with 1/d^2 for an extended source but a tiny LED is effectively a point source, so its image size is dominated by optical blur and sensor bloom, which grows with brightness rather than shrinking cleanly with distance. Expect 1-6 px at 320x240 in a living room; a diffused tip (frosted ball) gives a more stable, rounder blob. Area gates should therefore be loose (2-150 px) and brightness-dependent, and the 400 px cap is fine.
- (Inference) Processing resolution: 320x240 means ~77k pixels/frame; full-res RGB checks plus flood fill are well within A13 budget in JS. A useful trick is to detect at 160x120 for candidates (cheap) and refine centroid at 320x240 or even the full video resolution by cropping only a small ROI with `drawImage(v, sx,sy,sw,sh, 0,0,sw,sh)` around the predicted position.

### Gaps
- No published spectral response curve for the iPad 9th gen front (FaceTime HD, 12 MP ultra-wide) camera or its IR-cut filter was found; whether 850 nm or 940 nm LEDs show up brighter must be measured on device. (General knowledge, not sourced here: silicon response falls between 850 and 940 nm, so 850 nm usually appears brighter but faintly visible red to the eye.)
- No source quantifies the RGB ratios of an IR LED on iPad cameras.

## 2. Temporal techniques (differencing, background models, hysteresis, motion blur, Kalman vs alpha-beta, re-acquisition, gating)

### Takeaway
Keep the learned background but make it more robust (per-pixel variance, MOG-like), add frame-differencing as a "moving bright thing" cue, use hysteresis on the track state, model motion streaks explicitly, and either keep the alpha-beta tracker (adequate) or move to a constant-velocity Kalman filter for principled, covariance-sized gates; smooth the displayed point with a 1-Euro filter.

### Cited Findings
- OpenCV MOG2 background subtractor defaults: history 500, varThreshold 16 (variance threshold for pixel-model match), detectShadows true; each pixel is modeled by a mixture of Gaussians with per-component variance — [OpenCvSharp BackgroundSubtractorMOG2](https://shimat.github.io/opencvsharp/api/OpenCvSharp.BackgroundSubtractorMOG2.html); [OpenCV 4.x BackgroundSubtractorMOG2](https://docs.opencv.org/4.x/d7/d7b/classcv_1_1BackgroundSubtractorMOG2.html)
- 1-Euro filter (Casiez, Roussel, Vogel, CHI 2012): low-pass filter whose cutoff rises with speed; low speed = low cutoff reduces jitter, high speed = higher cutoff reduces lag; two params (min cutoff, beta); tuning: start beta=0, fcmin ~1 Hz, adjust fcmin with the input still, then raise beta for fast motions; reported less lag than other filters at equal jitter reduction — [1€ filter project page](https://cristal.univ-lille.fr/~casiez/1euro); [HAL paper](https://hal.archives-ouvertes.fr/hal-00670496); npm package [1eurofilter](https://www.npmjs.com/package/1eurofilter)
- The eWand calibration work notes frame cameras need exposure longer than the blink period to avoid brightness inconsistencies of LED markers (i.e. exposure/blink interaction produces frame-to-frame brightness variation) — [eWand, arXiv 2309.12685](https://arxiv.org/pdf/2309.12685)

### Inferences
- (Inference) Background model: the current single running mean with fixed `>=22` difference is vulnerable to flicker (TV, LED lamps) and auto-exposure shifts. Cheaper-than-MOG upgrade: per-pixel running mean and running variance (or mean absolute deviation); require `lum - mean > max(22, 3*sigma)`. Pixels that flicker (TV screens, reflections) acquire high sigma and are automatically down-weighted. Also normalise for global exposure changes by subtracting the frame's median luma delta before comparing to the background.
- (Inference) "Static bright thing" mask: accumulate a per-pixel "was bright for >N seconds while untracked" counter; lamps, windows and static reflections become masked (the code already has `mask[]`). Unmask slowly so the wand resting on a table can still be found when it moves.
- (Inference) Frame differencing: `|lum_t - lum_{t-1}|` gated to bright pixels is a strong cue for a waved wand; use it to boost acquisition scores (the current score already rewards velocity), not as a hard requirement, because a toddler may hold the wand still.
- (Inference) Hysteresis: two thresholds, high to acquire (`thr`), low to maintain (`thr - 40`) inside the gate; keep the track alive while "coasting" up to ~10 frames (330 ms) at 30fps rather than 5, with growing gate, since toddlers occlude the tip with hands constantly. Show the cursor fading during coast rather than vanishing.
- (Inference) Motion blur: at 30fps with indoor auto-exposure (often ~1/30-1/60 s), a fast wand produces a streak along the velocity direction. Validate streaks by checking that the blob's principal axis (from second moments, cheap from the flood fill sums of x^2, y^2, xy) aligns with the predicted velocity; reject elongated blobs not aligned with motion (edges of white clothes, window frames). Use the streak's leading end (in velocity direction) or its midpoint consistently; the midpoint corresponds to mid-exposure time and is the least-biased measurement for the tracker.
- (Inference) Kalman vs alpha-beta: an alpha-beta filter is a steady-state Kalman filter for a constant-velocity model, so accuracy differences are small; a 4-state (x,y,vx,vy) Kalman gives (a) gate size from innovation covariance (Mahalanobis gating) instead of hand-tuned `24+1.5*sp`, and (b) correct handling of variable dt (the code already scales by `kf`). Either is fine; the bigger wins are measurement quality and data association (score candidates by distance + brightness + chroma + size similarity to track history).
- (Inference) Re-acquisition: after loss, first search within an expanded region around the last position for ~0.5 s with relaxed acquisition (1-2 frames of persistence), then fall back to global acquisition requiring 3 frames. Keep a "tip appearance" model (EMA of peak, size, magenta score — `T.tipPk` already exists) and prefer candidates matching it.
- (Inference) Display smoothing: feed tracker output through a 1-Euro filter (fcmin ~1 Hz, beta ~0.01-0.05 in normalised units) for drawing; use raw tracker output for gesture recognition resampling.

### Gaps
- No specific measurements found for iPad front-camera exposure time under indoor light (determines blur length).
- Did not find a published comparison of alpha-beta vs Kalman specifically for LED/IR-pen tracking.

## 3. Active-marker tricks (blinking LED at a known rate, temporal signature at 30fps, sync)

### Takeaway
Blink coding works without synchronisation if the code is slow relative to the frame rate (period of >=4 frames, e.g. ~7.5 Hz or lower at 30fps) and is detected per-track from a brightness history; but fully "off" frames cost tracking continuity, so for a toddler wand a bright/dim modulation or a slow ID pulse used only to confirm/acquire the track is preferable to on/off blinking.

### Cited Findings
- Earlier difference-image blinking-marker methods restrict the blink frequency to half the camera frame rate, making it hard to distinguish multiple transmitters; the Active blinking Marker Tracking approach uses different marker frequencies to tell targets apart and supports optical camera communication — [arXiv 2502.01172 (search summary; full text not reachable)](https://arxiv.org/html/2502.01172v1)
- FibAR avoids a sync circuit between camera and markers by embedding a synchronisation signal in the IR blink pattern, letting the camera recover phase and marker IDs from the blink sequence — [FibAR, arXiv 2002.02159](https://arxiv.org/pdf/2002.02159)
- Frame cameras need exposure longer than the blink period, otherwise brightness of the LED varies frame to frame (exposure/blink aliasing) — [eWand, arXiv 2309.12685](https://arxiv.org/pdf/2309.12685)
- Event-camera systems identify LEDs by known, distinct blink frequencies / PWM codes using frequency-domain analysis — [arXiv 2502.12113](https://arxiv.org/html/2502.12113v1); [arXiv 2611.07630](https://arxiv.org/pdf/2611.07630)

### Inferences
- (Inference) Nyquist: at 30fps the highest detectable blink is 15 Hz (on/off alternating frames), but without sync the camera exposure straddles transitions, yielding half-bright frames and a beat pattern if the LED clock and camera clock differ slightly (they always do). Choose a period of 4-8 frames (7.5-3.75 Hz at 30fps) so each on/off state spans whole frames most of the time; detection via correlation of a per-track brightness history (e.g. last 16-32 frames, 0.5-1 s) with the expected square wave at unknown phase (compute DFT bin magnitude at the blink frequency; phase-independent). Frame timestamps from `requestVideoFrameCallback` metadata (`mediaTime`, `presentedFrames`) should be used to handle dropped frames — the code already uses rVFC.
- (Inference) Actual Safari frame rate may not be exactly 30.00 (or may vary with auto-exposure in low light, often dropping to ~15-24fps), so the detector should tolerate frequency drift (use a few neighbouring DFT bins or a Goertzel bank).
- (Inference) Cost: on/off blinking means the tip is invisible half the time; the tracker must coast through off frames, and drawing latency rises. A safer pattern for this use case: LED always on with a 2-level modulation (100% / 40%), or a brief periodic dip; the tip stays trackable every frame and the modulation is used only to (a) confirm acquisition and (b) reject static/TV false positives. TV content and mains-driven lamp flicker (100/120 Hz, aliased) could accidentally match a single frequency, so a distinctive code (e.g. 4-frame-on, 2-frame-off repeating, or two frequencies) is more robust.
- (Inference) Mains flicker: LED/fluorescent lamps at 100/120 Hz alias into the 30fps stream as slow brightness beats; per-pixel variance background (section 2) helps suppress them.
- (Inference) True synchronisation with the iPad camera is not possible from a web page (no strobe output, no exposure timing API); sync-free approaches are the only option.

### Gaps
- Full text of arXiv 2502.01172 could not be read (arxiv.org blocked from sandbox), so its exact frequency choices, frames-needed and accuracy numbers are not recorded.
- No source found that tests blink-coded markers with iPad/iPhone front cameras in Safari.

## 4. Camera control in Safari/WebKit (exposure, ISO, white balance, focus) as of late 2026

### Takeaway
WebKit (iOS/iPadOS Safari, and every iPadOS browser since they all use WebKit) does NOT expose exposureMode, exposureTime, exposureCompensation or iso; the only camera image controls implemented are whiteBalanceMode (manual=locked, single-shot, continuous), zoom, torch (only on cameras with a torch, i.e. not the iPad front camera), focusDistance (reported as a capability), plus backgroundBlur and powerEfficient. Lowering exposure to make the tip stand out is therefore not possible from the web page; brightness contrast must come from the LED itself and from processing.

### Cited Findings
- WebKit `RealtimeMediaSourceCapabilities.h` (main branch, fetched 2026-12-12) constructor takes: width, height, aspectRatio, frameRate, facingMode, volume, sampleRate, sampleSize, echoCancellation, deviceId, groupId, focusDistance, whiteBalanceModes, zoom, torch, backgroundBlur, powerEfficient. The word "exposure" does not appear in this file or in `RealtimeMediaSourceSupportedConstraints.h` — [WebKit RealtimeMediaSourceCapabilities.h](https://github.com/WebKit/WebKit/blob/main/Source/WebCore/platform/mediastream/RealtimeMediaSourceCapabilities.h); [WebKit RealtimeMediaSourceSupportedConstraints.h](https://github.com/WebKit/WebKit/blob/main/Source/WebCore/platform/mediastream/RealtimeMediaSourceSupportedConstraints.h)
- WebKit `AVVideoCaptureSource.mm` (Cocoa camera backend) maps whiteBalanceMode: `manual` -> `AVCaptureWhiteBalanceModeLocked`, `single-shot` -> `AVCaptureWhiteBalanceModeAutoWhiteBalance`, `continuous` -> `AVCaptureWhiteBalanceModeContinuousAutoWhiteBalance`, advertising only modes the device supports; torch is set with `setTorchModeOnWithLevel:AVCaptureMaxAvailableTorchLevel`; zoom via `setVideoZoomFactor`; focusDistance capability is derived from `minimumFocusDistance`. No exposure, ISO or exposure-duration calls exist in the file — [WebKit AVVideoCaptureSource.mm](https://github.com/WebKit/WebKit/blob/main/Source/WebCore/platform/mediastream/cocoa/AVVideoCaptureSource.mm)
- Safari 18.4 release notes include a fix for getSettings() returning stale values for torch and whiteBalanceMode — [WebKit Features in Safari 18.4 (via search summary)](https://webkit.org/blog/16574/webkit-features-in-safari-18-4/)
- MDN: exposureMode and whiteBalanceMode both take "none" | "manual" | "single-shot" | "continuous" (spec-level; not a statement of Safari support) — [MDN MediaTrackConstraints](https://developer.mozilla.org/en-US/docs/Web/API/MediaTrackConstraints)
- Third-party reports: iOS Safari does not expose focus mode constraints (vendor article); ImageCapture API not supported in iOS Safari including Safari 26 (vendor FAQ) — [Dynamsoft camera focus article](https://www.dynamsoft.com/codepool/camera-focus-control-on-web.html); [TestMu ImageCapture support](https://www.testmuai.com/learning-hub/image-capture-api-browser-support/). Note: WebKit source does contain a `takePhoto` path with fillLightMode/redEyeReduction photo settings in AVVideoCaptureSource.mm, so whether `ImageCapture` is shipped/enabled on iPadOS is uncertain — conflicting signals.
- W3C spec: getCapabilities() returns the source's capabilities; exposure controls exist only if the camera/UA supports them — [W3C Media Capture and Streams](https://www.w3.org/TR/mediacapture-streams/); [WebRTC samples: Control Exposure](https://webrtc.github.io/samples/src/content/getusermedia/exposure/)

### Inferences
- (Inference) Useful actions: after the camera's auto-white-balance converges with the room (1-2 s), apply `track.applyConstraints({advanced:[{whiteBalanceMode:'manual'}]})` to lock WB. This stops auto-WB from shifting the IR spot's colour (and the background model) when a bright lamp or the purple tip itself enters the frame, making the magenta signature stable. Check `getCapabilities().whiteBalanceMode` first; wrap in try/catch.
- (Inference) `zoom` on the iPad front camera (if capabilities show a range >1) can crop the ultra-wide 12 MP front camera, increasing pixel coverage of the tip at distance but narrowing field of view; worth testing in Center-Stage-like wide setups. Torch is not available on the iPad 9 front camera (the code already guards on `caps.torch`).
- (Inference) Since exposure can't be lowered, the camera will auto-expose for the room; maximise tip contrast by: a brighter LED (higher current, multiple LEDs, or wider-angle LED so it is visible off-axis), a diffuser for a larger blob, and keeping bright windows out of frame (a large bright area pulls auto-exposure down, which actually helps the tip; a dark room pushes exposure up and blooms the tip). Requesting higher `frameRate` (already `ideal:60`) may force shorter maximum exposure per frame (less blur) — unverified on iPad 9 front camera.
- (Inference) Requesting a higher capture resolution then downscaling with `drawImage` effectively averages pixels; a small IR LED's peak can be diluted. If the tip is faint at distance, process a cropped ROI at native resolution around the predicted position.
- (Inference) All iPadOS browsers (Chrome, Firefox, Edge) use WebKit, so switching browser will not add exposure control.

### Gaps
- Could not read the webkit.org blog directly (host blocked) to confirm Safari 26.x release notes; source inspection of `main` is the best evidence that exposure controls are absent as of Dec 2026.
- Whether the iPad 9th gen front camera reports `focusDistance`, `zoom` ranges, or `whiteBalanceMode` capabilities, and its actual supported max frame rate via getUserMedia, must be checked on device (log `getCapabilities()`).

## 5. Gesture/spell recognition on the tracked path ($1/$P/$Q, DTW, resampling, toddler tolerance)

### Takeaway
The $-family is the right fit: $1 for simple single strokes (resample to N=64 points, rotate to indicative angle, scale, translate, nearest-template), $P/$Q if stroke direction/start point should not matter (very useful for toddlers who draw circles either way or start anywhere); all are tiny, template-based, and run in microseconds in JS.

### Cited Findings
- $1 Unistroke Recognizer: Wobbrock, Wilson, Li, "Gestures without libraries, toolkits or training: A $1 recognizer for user interface prototypes," UIST '07; a 2-D single-stroke recognizer for rapid prototyping; received the UIST 2024 Lasting Impact Award — [ACE Lab $-family page](https://depts.washington.edu/acelab/proj/dollar/index.html); [UIST '24 retrospective PDF](https://faculty.washington.edu/wobbrock/pubs/uist-24.pdf)
- $P (Vatavu, Anthony, Wobbrock, ICMI '12, "Gestures as point clouds"): represents gestures as unordered point clouds, so it ignores stroke number, order and direction, giving unistroke+multistroke recognition without $N's combinatorics — [$P page](https://depts.washington.edu/acelab/proj/dollar/pdollar.html); [ICMI '12 paper](https://faculty.washington.edu/wobbrock/pubs/icmi-12.pdf)
- $Q (MobileHCI '18): speed-optimised successor to $P, up to 142x faster in the authors' benchmarks, aimed at low-power mobiles/wearables — [$Q page](https://depts.washington.edu/acelab/proj/dollar/qdollar.html); [MobileHCI 2018 paper](https://mintviz.usv.ro/publications/MobileHCI2018_1.pdf)
- JS implementations are available on npm (e.g. OneDollar.js, @2players/dollar1-unistroke-recognizer) — [OneDollar.js](https://www.npmjs.com/package/OneDollar.js); [dollar1-unistroke-recognizer](https://www.npmjs.com/package/@2players/dollar1-unistroke-recognizer)

### Inferences
- (Inference, from general knowledge of $1, not re-verified due to blocked host): $1 resamples to N=64 equidistant points, rotates by the indicative angle (centroid to first point), scales to a reference square, translates centroid to origin, then uses Golden Section Search over +/-45 degrees for best angular alignment; score = 1 - d/(0.5*sqrt(2*size^2)). Known limitations: rotation/scale invariance means it cannot distinguish orientation-dependent gestures (e.g. up vs down arrow) unless rotation invariance is disabled, and non-uniform scaling collapses 1-D gestures (lines). Protractor is a closed-form, faster variant of the rotation search.
- (Inference) For a wand app: the tracked path is continuous (no pen up/down), so segmentation is needed — e.g. a gesture = path between "pauses" (speed below threshold for >300 ms) or a sliding window of the last 1.5-2 s tested continuously, accepting only above a high score.
- (Inference) Toddler tolerance: use few, very distinct templates (circle, zigzag/lightning, line up/down, wave/shake, star optional); multiple templates per class including both directions (or use $P which is direction-agnostic); low acceptance threshold with a confirmation "near miss" reward so every attempt produces something; pre-smooth with the 1-Euro filter; drop gaps from tracking loss by linear interpolation; detect "shake" and "big circle" with simple heuristics (cumulative turning angle ~ +/-360 degrees for circles; velocity sign reversals for shakes) which are more forgiving than template matching.
- (Inference) DTW is an alternative for time-series matching with variable speed, but resampling-based $1/$P already removes speed variation and is cheaper; DTW is not needed here.

### Gaps
- No studies found on gesture-recognition accuracy for toddlers / preschool children specifically with $-family recognizers (search not exhaustive).

## 6. Open-source bright-spot / IR-pen trackers to borrow from

### Takeaway
There is no maintained pure-browser IR-pen tracker of note; the classic reference is Johnny Lee's Wiimote whiteboard (hardware IR blob tracking in the Wiimote camera), with webcam/OpenCV ports and laser-pointer trackers using colour + contour approaches. The current hand-rolled JS pipeline is already comparable to these; OpenCV.js would add size (~8-10 MB wasm, inference) without a decisive algorithmic gain.

### Cited Findings
- Johnny Lee's Wiimote whiteboard (2007) uses the Wii remote's IR camera to track an IR LED pen; pen BOM ~US$5 (IR LED, battery, resistor, switch); Wiimote tracks up to 4 points so up to 4 pens; Lee's software was free to download — [UBC MET wiki: Wiimote Whiteboard](https://wiki.ubc.ca/MET:Wiimote_Whiteboard); [Hackaday](https://hackaday.com/2007/12/09/wiimote-projector-whiteboard); [Instructables multi-touch whiteboard](https://www.instructables.com/Low-Cost-Multi-touch-Whiteboard-using-the-Wii-Remo); [Popular Science profile](https://www.popsci.com/entertainment-gaming/article/2008-04/johnny-lee-wii-genius)
- Kurento's pointerdetector detects a pointer in a WebRTC stream by colour tracking, but runs server-side in Kurento Media Server — [Kurento pointerdetector tutorial](https://doc-kurento.readthedocs.io/en/latest/tutorials/js/module-pointerdetector.html)
- Python/OpenCV laser-pointer detector uses HSV colour range + contours — [msc0v0/detect-a-laser-pointer_winter-hack](https://github.com/msc0v0/detect-a-laser-pointer_winter-hack)
- headtrackr is a JS getUserMedia real-time tracking library (useful pipeline reference, not a spot tracker) — [auduno/headtrackr](https://github.com/auduno/headtrackr)
- 1-Euro filter has a JS implementation on npm — [1eurofilter](https://www.npmjs.com/package/1eurofilter)

### Inferences
- (Inference) The Wiimote's advantage was an IR-pass filter in front of the sensor (only IR light reaches it) plus on-chip blob detection at 100 Hz; the closest web equivalent is physically adding an IR-pass filter (e.g. exposed film negative or a 720-850 nm gel) over the iPad front camera while in wand mode, which would remove almost all lamps/TV/clothes false positives — but it would also break the silhouette/hand-tracking features that need a normal image. Could be an optional "IR-only" mode.
- (Inference) Retroreflector tips need a light source near the camera (the iPad has no front torch; the screen can act as an illuminator but is weak), so an active LED tip is the more practical choice for this device.

### Gaps
- No pure-JS/WebAssembly IR-pen whiteboard project with a clear license was found in searches; GitHub code search was not available without authentication.
