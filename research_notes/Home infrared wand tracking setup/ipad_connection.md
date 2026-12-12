# Connecting an external IR camera or separate tracker to an iPad web game (Safari/Chrome, GitHub Pages https)

Research date: 2026-12-12. Note: several primary hosts (bugs.webkit.org, caniuse.com, local-ip.sh, forums.macrumors.com) could not be fetched directly from this research environment. Claims about them come from search-result snippets and are marked as such.

## 1. External USB-C UVC camera on iPadOS 17+ (Safari/WebKit getUserMedia)

### Takeaway
iPadOS 17+ supports external UVC cameras only on USB-C iPads, and Apple says WebKit can use them. No source confirms in detail how Safari's `enumerateDevices`/`getUserMedia` lists and selects a UVC webcam, how well it works, or what its resolution limits are. Treat this as "probably works, must test with the specific camera." Chrome on iPad uses the same WebKit engine (outside the EU), so it should behave the same.

### Cited Findings
- iPadOS 17 introduced external camera access via AVCapture. Cameras must conform to the USB Video Class (UVC) spec. Non-camera UVC devices such as HDMI switchers also work. — [WWDC23 session 10106 "Support external cameras in your iPadOS app"](https://developer.apple.com/videos/play/wwdc2023/10106)
- "iPads with USB-C connectors support external cameras." Lightning iPads are not covered. — [WWDC23 10106](https://developer.apple.com/videos/play/wwdc2023/10106); an Apple forum answer says "External UVC devices are only supported on iPads with USB C connectors," and iOS (iPhone) has no UVC support. — [Apple Developer Forums 780200](https://developer.apple.com/forums/thread/780200)
- WebKit is named alongside FaceTime and Code Scanner as a system feature that uses external cameras. "WebKit allows switching to any camera and returns the system preferred camera first in its list." A newly connected camera becomes the system-preferred camera. — [WWDC23 10106](https://developer.apple.com/videos/play/wwdc2023/10106)
  - Inference: the external camera should appear in `enumerateDevices()` and may even be the default with no `deviceId` given. Not independently verified.
- Formats: external cameras may expose only a few formats (Apple's example: just 640x480 and 1280x720). Uncompressed `yuvs`/`2vuy` (YUY2/UYVY) are converted to `420v`. MJPEG and H.264 are converted to `420f`. Apps can set resolution, frame rate and zoom, but iPadOS supports only a "limited subset of UVC controls." — [WWDC23 10106](https://developer.apple.com/videos/play/wwdc2023/10106)
- A developer reports that on iPadOS, non-Apple UVC cameras show "none/0.0" for exposure, focus, white balance and zoom capabilities. The thread has no answer. — [Apple Developer Forums 824627](https://developer.apple.com/forums/thread/824627); see also [IPadOS 17 external camera exposure thread](https://developer.apple.com/forums/thread/740341)
  - Inference: you probably can't lock exposure or gain on an IR UVC camera from the iPad. That matters for retroreflector thresholding, so pick a camera whose default auto-exposure suits the scene, or one with on-board settings.
- Beta-era press coverage (June 2023) said external cameras "only seem to work on FaceTime" because apps need to adopt the new API. That was an early observation. — [Tom's Guide](https://www.tomsguide.com/news/ipados-17-is-getting-support-for-external-webcams-heres-what-you-need-to-know); also [MacRumors 2023-06-06](https://www.macrumors.com/2023/06/06/ipados-17-external-usb-camera-support/)
- Web-based video apps: guides only confirm native apps (FaceTime, Zoom, Teams, Webex). One source says Google Meet didn't support external webcams as of March 2025, and others disagree. None tested the Safari web versions. — [iDownloadBlog 2025-03](https://www.idownloadblog.com/2025/03/26/how-to-use-external-webcam-ipad-mac/); [Webex help](https://help.webex.com/en-us/article/ni087rbb/Webex-App-%7C-Use-an-external-camera-for-calls-or-meetings-on-your-iPad)
- Known WebKit getUserMedia issues on iPad (from search snippets, could not open bugs.webkit.org):
  - Bug 299591: on iPadOS 26, getUserMedia video in a home-screen web app is rotated 90 degrees, a regression from earlier versions. — [WebKit bug 299591](https://bugs.webkit.org/show_bug.cgi?id=299591)
  - Bug 221752 (iOS 14): `enumerateDevices()` returns only front and back cameras, with no individual lenses. — [WebKit bug 221752](https://bugs.webkit.org/show_bug.cgi?id=221752)
  - Bug 174833: devices aren't fully listed until getUserMedia permission is granted. — [WebKit bug 174833](https://bugs.webkit.org/show_bug.cgi?id=174833)
  - Repeated camera-permission prompts in web apps on iOS 17.4.1. — [Apple Community 256081579](https://discussions.apple.com/thread/256081579)
- Chrome (and every other browser) on iPad must use WebKit under App Store guideline 2.5.6. Alternative engines are allowed only in the EU (iPadOS 18+). — [Apple: alternative browser engines in the EU](https://developer.apple.com/support/alternative-browser-engines); as of Nov 2026, Google and Mozilla say Apple's conditions have stopped anyone from shipping a non-WebKit engine to EU users. — [MacRumors 2026-11-24](https://macrumors.com/2026/11/24/google-ios-eu-browser-rules)

### Inferences
- Call `getUserMedia` once, then `enumerateDevices()`, and choose the device whose label isn't "Front Camera"/"Back Camera". Request modest constraints (for example 640x480 at 30 or 60 fps) because external cameras often offer few modes.
- IR/NoIR cameras: iPadOS converts YUY2 and MJPEG streams, so a standard-UVC IR camera (a "night vision" USB webcam, or an 850 nm board camera with its IR-cut filter removed) should work if it is plain UVC. A Y8/GREY (monochrome-only) UVC format is not in Apple's list. Avoid cameras that only offer GREY/Y16 (some machine-vision and thermal cameras), because iPadOS may not accept them.
- The single USB-C port is taken by the camera, so the iPad can't charge at the same time without a powered USB-C hub. Hub and camera power behaviour wasn't researched.
- Raspberry Pi CSI cameras are not UVC. A Pi can be made to act as a UVC gadget (for example the "uvc-gadget"/showmewebcam style projects), but that wasn't researched here.

### Gaps
- No primary source (WebKit blog, release notes or bug) documents Safari `enumerateDevices` behaviour with UVC cameras, or its resolution and frame-rate caps. Hands-on testing is required.
- No reports found of a monochrome or IR UVC camera specifically working in iPad Safari.
- Couldn't confirm whether 60 fps is honoured in Safari for external cameras.

## 2. Separate tracker (Pi/laptop running OpenCV) sending coordinates over Wi-Fi; the mixed-content problem

### Takeaway
An https page on GitHub Pages can't open `ws://192.168.x.x`. Safari blocks it as mixed content, as do Chrome, Firefox and Edge. Practical fixes, from easiest to hardest:
1. Serve the game from the Pi over plain http, so `ws://` is same-security.
2. Run `wss://` on the Pi with a certificate the iPad trusts. Options are a mkcert root CA installed and fully trusted on the iPad, or a real public certificate for a hostname that resolves to the LAN IP (via a DNS-01 challenge or a service like local-ip.sh or sslip.io).
3. Use WebRTC, which needs signaling, for example through a public relay.

Expect a few milliseconds of network latency. Wi-Fi jitter and spikes matter more than the average.

### Cited Findings
- Safari blocks `ws://` from an `https://` page with "[blocked] The page at https:// was not allowed to run insecure content." — [Apple Discussions 254087609](https://discussions.apple.com/thread/254087609). Chrome, Firefox and Edge also block it by default. — [WebKit bug 140624 (snippet)](https://bugs.webkit.org/show_bug.cgi?id=140624)
- Loopback (localhost/127.0.0.1) is a special case. WebKit has been inconsistent, and a Safari 18 regression blocked localhost loads from HTTPS pages on macOS 15 (not iOS 18) before being fixed. Private LAN IPs don't get the exemption. — [WebKit bug 279249 (snippet)](https://bugs.webkit.org/show_bug.cgi?id=279249); [WebKit bug 171934](https://bugs.webkit.org/show_bug.cgi?id=171934)
- WebKit is moving to the W3C "upgrade passive, block active" model, meaning http images get auto-upgraded to https. — [WebKit bug 268823 "Enable upgrading mixed content"](https://bugs.webkit.org/show_bug.cgi?id=268823); [MDN Mixed content](https://developer.mozilla.org/Security/MixedContent)
  - Inference: an `<img src="http://pi.local:8080/stream.mjpg">` on the GitHub Pages site will be upgraded to https and fail, or be blocked, so MJPEG preview from the Pi also needs https.
- Self-signed `wss://` without device trust fails with an invalid certificate chain error. — [Apple Developer Forums 120869](https://developer.apple.com/forums/thread/120869)
- mkcert route on iPad: install the root CA profile, then enable it under Settings > General > About > Certificate Trust Settings. Older mkcert roots hit an iOS bug where the root doesn't appear in that list, so update mkcert and regenerate the root. Some iOS 18 users saw the toggle missing (reportedly fixed by 18.2 or by reinstalling). Devices under MDM may have this disabled. — [mkcert README](https://github.com/FiloSottile/mkcert/blob/5f8e78d/README.md); [Apple support 102390](https://support.apple.com/102390); [Apple Developer Forums 764673](https://developer.apple.com/forums/thread/764673); [Apple deployment guide](https://support.apple.com/guide/deployment/depb5eff8914)
- Public-certificate options for LAN IPs:
  - local-ip.sh provides wildcard DNS plus a downloadable Let's Encrypt wildcard certificate, so `192-168-1-10.local-ip.sh` resolves to 192.168.1.10. — [local-ip.sh GitHub](https://github.com/m5r/local-ip.sh)
  - Similar services are [local-ip.co](https://local-ip.co/) and [sslip.io](https://github.com/cunnie/sslip.io/blob/master/docs/wildcard.md). sslip.io's own wildcard certificate setup via DNS-01 is more involved.
  - Hostnames on public certificates appear in Certificate Transparency logs, and depending on a third party's shared key and certificate carries risk. — [search summary of local-ip.sh / nginx-local-ip docs](https://github.com/medic/nginx-local-ip); background in [Corollarium "Secure context for webservers on LANs"](https://medium.com/corollarium/secure-context-for-webservers-on-lans-a-hack-306af30f74c2); [Let's Encrypt community "completely local"](https://community.letsencrypt.org/t/completely-local/190294)
  - Inference: if you own a domain, `pi.home.example.com` with an A record pointing to 192.168.x.x, plus a certbot DNS-01 certificate, is the cleanest permanent `wss://` setup. Watch out for routers with DNS-rebinding protection that drop answers containing private IPs.
- iPadOS 26 LAN WebSocket reliability issues:
  - A PWA served over local http with `ws://` has its socket torn down about 1 s after connecting on iPadOS 26.2 (worked through iPadOS 18). It's filed as FB21416603 and assigned to WebKit, still open. An unconfirmed workaround is setting Wi-Fi HTTP Proxy to "Auto" with an empty URL. — [Apple Developer Forums 811063](https://developer.apple.com/forums/thread/811063)
  - In Safari 26.3, `ws://` hangs after returning from the background, and reloading is the only workaround. — [WebKit bug 308073 (snippet)](https://bugs.webkit.org/show_bug.cgi?id=308073)
  - A secure-WebSocket failure in an iOS 26 beta was fixed in a later beta. — [Apple Developer Forums 792842](https://developer.apple.com/forums/thread/792842)
- Latency:
  - A measurement study found Wi-Fi at 4 m had a minimum RTT of 0.8 ms but 2.7 ms jitter, and at 20 m jitter rose to 317.9 ms. Gigabit Ethernet had 0.1 ms RTT. — [Politecnico di Torino paper (iris.polito.it)](https://iris.polito.it/retrieve/handle/11583/2930134/524659)
  - A vendor figure gives LAN latency as under 5 ms. — [PubNub](https://www.pubnub.com/blog/what-is-latency-and-why-does-it-matter/amp/)
  - Apple notes that peer-to-peer Wi-Fi (AWDL) is a common cause of Wi-Fi latency spikes. — [Apple Developer Forums 45210](https://developer.apple.com/forums/thread/45210)
- MQTT over WebSocket is still a WebSocket from the browser's point of view, so the same `wss://` requirement applies (inference from the mixed-content rules above).

### Inferences
- The simplest workable architecture: the Pi serves the game's static files over `http://raspberrypi.local:8000` (or by IP) and runs a `ws://` server on the same host. The iPad opens that URL. No mixed content. The catch is that getUserMedia (the on-device camera fallback) needs a secure context, so it won't work from an http LAN page. Losing the on-device camera may be fine if the Pi does the tracking.
- `.local` mDNS names resolve in Safari on the LAN, but a public CA can't issue certificates for `.local`, so they only help with http or with mkcert.
- Recommended for a GitHub Pages-hosted game: keep the game on GitHub Pages and add an optional "external tracker" mode that connects to `wss://<pi-hostname>`. This requires either the mkcert root on the iPad (a one-time setup) or a domain-based certificate. Have the page auto-reconnect, given the iPadOS 26 WebSocket drop and backgrounding bugs.
- WebRTC data channel option: browser-side WebRTC needs no certificate setup (DTLS is built in), and an https page may make WebRTC connections to LAN peers. However, it needs a signaling path. The Pi would have to be reachable from the https page some other way, such as a public relay, a cloud function or copy-paste SDP. Python `aiortc` can serve as the Pi peer. More complex, but it avoids certificates. In unreliable mode it has no head-of-line blocking (unordered, maxRetransmits=0), which suits position updates.
- Send small messages (`{x,y,t}` JSON or binary) at camera frame rate. Expected end-to-end latency is roughly camera exposure plus processing (about 17 to 33 ms at 30 to 60 fps) plus Wi-Fi (about 1 to 10 ms typical, with occasional spikes). On-device tracking skips the Wi-Fi hop but uses the iPad's CPU.

### Gaps
- Couldn't verify on a current iPadOS whether WebRTC host ICE candidates to a LAN Pi work smoothly from Safari (mDNS candidate obfuscation may require the Pi to supply its own IP candidate). Needs testing.
- Couldn't find whether Safari on iPadOS asks for a "Local Network" permission for web pages. The iPadOS 26 thread doesn't mention it.
- No browser-specific Wi-Fi WebSocket latency benchmark was found.

## 3. Streaming the IR video to the iPad vs sending only coordinates

### Takeaway
Send coordinates for gameplay. Video streaming adds about 200 ms or more and the same https/certificate problem. It's only worth doing for a debug or "what the camera sees" preview.

### Cited Findings
- MediaMTX with WebRTC from a Pi camera measured about 0.2 s glass-to-glass on a Pi 5 with Camera Module V3 (RTSP about 1.3 s). — [Hackster: comparing Pi 5 stream latencies](https://www.hackster.io/eugene-tkachenko/comparing-video-stream-latencies-raspberry-pi-5-camera-v3-6c0ee4); [Instructables version](https://instructables.com/Comparing-Raspberry-Pi-5-Camera-Module-V3-Video-St)
- aiortc with H.264 passthrough reported under 200 ms, against about 300 ms for mjpg-streamer (older OctoPrint work). — [OctoPrint community thread](https://community.octoprint.org/t/low-latency-h264-streaming-support-w-webrtc/36996/37)
- MediaMTX supports `source: rpiCamera` and serves a browser WebRTC player. Users report "almost zero delay" on a Pi Zero 2 W and Pi 4. — [CPS Cornell WebRTC tutorial](https://cps-cornell.github.io/course/tutorials/webrtc_tutorial); [MediaMTX issue 5093](https://github.com/bluenviron/mediamtx/issues/5093)
- Other Pi WebRTC streamers: [tzuhuantai/raspberrypi-webrtc (Hackster)](https://www.hackster.io/news/tzu-huan-tai-s-webrtc-camera-stack-turns-a-raspberry-pi-zero-2-w-into-a-low-latency-streamer-30a49006f181); [kclyu/rpi-webrtc-streamer](https://github.com/kclyu/rpi-webrtc-streamer)

### Inferences
- If you stream video and track on the iPad, you add encode/decode latency and compression artifacts to a tiny bright blob, which is worse than tracking on the Pi.
- A hybrid works well: the Pi tracks and sends coordinates over WebSocket or a data channel. Optionally, a low-fps MJPEG or WebRTC preview helps with aiming and calibrating the camera.
- The MJPEG `<img>` from http on an https page will likely be auto-upgraded or blocked (see section 2), so it needs the same certificate solution.

### Gaps
- No measurements of MJPEG-in-Safari latency on iPad were found.

## 4. Web Bluetooth / Web NFC on iPad, and alternatives (Bluefy)

### Takeaway
Neither Web Bluetooth nor Web NFC is supported in Safari or any iPad browser (all use WebKit). WebKit explicitly opposes Web NFC and is "Not Considering" Web Bluetooth. Bluefy, a third-party iOS browser, does implement Web Bluetooth. So does a newer Safari extension, WebBLE (iOS 26+).

### Cited Findings
- WebKit on Web NFC: "We oppose this feature and will not implement it." (Maciej Stachowiak, Jan 2020). — [webkit-dev mailing list](https://lists.webkit.org/pipermail/webkit-dev/2020-January/031007.html)
- caniuse lists Web NFC and Web Bluetooth as not supported in Safari on iOS through 26.5 (per search snippet, page not directly fetchable). — [caniuse Web NFC](https://caniuse.com/webnfc); [caniuse Web Bluetooth](https://caniuse.com/web-bluetooth)
- WHATWG Web Bluetooth implementation status: Safari has no plans. It mentions an iOS polyfill extension that bridges to CoreBluetooth. — [whatwg/bluetooth implementation-status.md](https://raw.githubusercontent.com/whatwg/bluetooth/main/implementation-status.md); WebKit status "Not Considering" per a [2020 W3C list post](https://lists.w3.org/Archives/Public/public-web-bluetooth-log/2020May/0024.html)
- Bluefy (PNN Soft) is a free iOS browser that supports Web Bluetooth (GATT over BLE 4.0+). It requires iOS 12+ and an HTTPS site, has a 4.8 rating from about 1.3K ratings, and a user reports it working with an Arduino and an HM-10. Another review says 192.168.x.x local addresses wouldn't open in it. — [Bluefy App Store](https://apps.apple.com/app/id1492822055); [German listing reviews](https://apps.apple.com/de/app/bluefy-web-ble-browser/id1492822055?l=en)
- WebBLE / iOSWebBLE is a Safari Web Extension plus companion app that adds Web Bluetooth. It requires iOS 26.0+. — [App Store: iOSWebBLE](https://apps.apple.com/ba/app/ioswebble/id6761301368)

### Inferences
- A BLE path is possible: the Pi or an ESP32 acts as a BLE GATT peripheral that notifies coordinates, and the GitHub Pages site is opened in Bluefy (or Safari with WebBLE on iPadOS 26+). This avoids mixed content entirely, because BLE has no http/https distinction and the page stays on https. The drawbacks are typical BLE connection-interval latency (about 7.5 to 30 ms or more, from general BLE knowledge, not sourced here), throughput limits, and dependence on a niche third-party browser.
- Web Serial and WebHID are likewise unavailable in iPad WebKit (general knowledge, not verified here).

### Gaps
- Couldn't confirm Bluefy's 2026 maintenance status or BLE notification latency in practice.

## 5. Existing open-source projects (Pi camera tracking to browser over WebSocket)

### Takeaway
No single project does all of "Pi IR wand tracking, WebSocket, browser game on iPad." Several projects cover parts of it and can be combined.

### Cited Findings
- Raspberry Pi magazine "Magic Wand with Computer Vision": a retroreflector-tipped wand appears as a bright blob to a Pi NoIR camera under IR light, and OpenCV traces its path. — [Raspberry Pi magazine](https://magazine.raspberrypi.com/articles/magic-wand-with-computer-vision)
- LearnOpenCV tutorial using a Harry Potter interactive wand with OpenCV. — [LearnOpenCV](https://learnopencv.com/using-harry-potter-interactive-wand-with-opencv-to-create-magic)
- raspberry-potter (Pi 3 IR wand tracker) — [jsuereth/raspberry-potter](https://awesome.ecosyste.ms/projects/github.com%2Fjsuereth%2Fraspberry-potter); gloworm72/interactive-wand-gesture-recognition (OpenCV plus ML spell recognition) — [listing](https://awesome.ecosyste.ms/projects/github.com%2Fgloworm72%2Finteractive-wand-gesture-recognition); Cornell ECE5725 Pi magic-wand game — [Cornell project page](https://courses.ece.cornell.edu/ece5990/ECE5725_Spring2017_Projects/yz995_sd784/yz995_sd784.html)
- Pinopticam: Pi camera with blob, contour and brightest-pixel streams, with WebSockets as an output option. — [n1ckfg/Pinopticam](https://github.com/n1ckfg/Pinopticam)
- Marker tracking via WebSockets with a Raspberry Pi — [DZone](https://dzone.com/articles/marker-tracking-via-websockets-with-raspberry-pi)
- Python OpenCV sending object coordinates to a Three.js browser client over WebSockets (not Pi-specific). — [Smashing Magazine 2016](https://www.smashingmagazine.com/2016/02/simple-augmented-reality-with-opencv-a-three-js/)
- OpenCV, Node.js, WebSockets and Phaser browser game — [benhegarty/OpenCV-Physics-Sorting-Game](https://github.com/benhegarty/OpenCV-Physics-Sorting-Game)
- Pi 4 IR-camera light-gun tracking for MAME — [Hackster](https://www.hackster.io/YomamaGaming/raspberry-arcade-light-gun-tracking-for-mame-33363a)
- rpikinect: OpenCV blob tracking broadcast over OSC — [jfenwick/rpikinect](https://github.com/jfenwick/rpikinect)

### Inferences
- Pinopticam, or the Raspberry Pi magazine wand script plus a small Python `websockets` server, would need only minor glue to feed the existing JS game.

### Gaps
- None of the projects found address the https/GitHub Pages mixed-content issue or iPad specifically.
