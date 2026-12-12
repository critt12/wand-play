# Gen-2 Universal Interactive Wand Internals: What Triggers the Vibration

Research note (as of Dec 2026). **Method limits:** this session could not open any web page directly. fccid.io, patents.google.com, touringplans.com, wdwnt.com and reports.exodus-privacy.eu.org all failed DNS resolution because they are outside the session's network allowlist. Everything below therefore rests on search-engine summaries and snippets of the cited pages, not full-text reads. For a firmer answer, re-run with fccid.io, fcc.report, patents.google.com and exodus-privacy allowed, and check the FCC exhibit photos and the patent full text directly.

## Q1: Is there an FCC filing for the gen-2 wand, and what radio and internals does it show?

### Takeaway
I found no FCC ID that is identifiable as the gen-2 wand. Universal's Orlando entity has its own grantee code, 2BCG5. The two filings found under it are park-side "edge computing and interface devices," not wands. One of them (2BCG5-ITP-15) operates at 902.75–927.75 MHz, and the other handles RFID taps.

### Cited Findings
- Grantee code 2BCG5 = Universal City Development Partners, LTD (United States). — [fccid.io 2BCG5-ITP-15 label page](https://fccid.io/2BCG5-ITP-15/Label/Label-Sample-8664515)
- FCC ID 2BCG5-ITP-15: "Themed entertainment Edge Computing and Interface Device." Frequency range 902.75–927.75 MHz; application date 2025-09-12. — [fccid.io 2BCG5-ITP-15](https://fccid.io/2BCG5-ITP-15)
- FCC ID 2BCG5-RV-TP: a device "designed for edge computing and interactions" that lets guests tap an RFID tag and sends the tag data to a computer over USB. Grant date 11/17/2025. — [fccid.io 2BCG5-RV-TP](https://fccid.io/2BCG5-RV-TP)
- No search returned a wand-specific FCC ID under 2BCG5 or under any "Universal City Studios" grantee. I also found no published internal photos that show the wand's chips.

### Inferences
- The 902–928 MHz band of ITP-15 is the US ISM band used by UHF RFID (EPC Gen2) readers and by some proprietary sub-GHz radios. A "themed entertainment interface device" in that band fits a park-side reader at interactive spots. It could talk to UHF tags in wands, Power Up Bands or other props. This is unconfirmed; the filing summary does not name the target devices.
- There are two possible reasons a wand filing is missing. (a) The wand is filed under a contract manufacturer's grantee code, not Universal's; first-generation wands were also made by third parties. (b) The wand contains only passive or receive-only parts. Passive NFC tags, passive UHF RFID tags and IR photodiodes need no FCC intentional-radiator grant. An active BLE radio would normally need one, so the lack of any findable filing is weak evidence against BLE in the wand.
- Do not quote a wand FCC ID, chip names, or "BLE/NFC confirmed by FCC." No such source was found.

### Gaps
- Full grantee list for 2BCG5 (fccid.io/2BCG5 could not be fetched). It is worth checking for other IDs from about 2024–2025, such as wand or "interactive object" filings.
- Internal or external photos and test reports for ITP-15 and RV-TP, which might show what the spot hardware talks to.
- Whether a contract manufacturer's grantee holds a wand filing.

## Q2: Are there any teardowns of the gen-2 wand?

### Takeaway
I found no teardown of the gen-2 wand (YouTube, Reddit, Hackaday, iFixit, blogs) through search. The only hardware details found come from retail and guide pages.

### Cited Findings
- A search for teardowns returned only unrelated devices (Wii Remote, Steam Controller, Amazon Dash Wand). — search summary; see [Touring Plans](https://touringplans.com/blog/universal-debuts-second-generation-interactive-wands/) for the product context
- Battery: 1x AAAA (LR8), included. — [WDWNT release details](https://wdwnt.com/2025/02/breaking-release-date-details-of-second-generation-interactive-wands-coming-to-universal-orlando); [Shopville listing](https://myshopville.com/products/universal-studios-harry-potter-redwood-interactive-wand-2nd-generation) (14 in length, includes 1x AAAA)
- One guide says the battery lasts about 3,000 spells and that a divot at the wand's base allows battery replacement. — [Undercover Tourist guide](https://www.undercovertourist.com/blog/second-generation-interactive-wands-universal-orlando/) / [The Park Prodigy](https://theparkprodigy.com/complete-guide-to-universal-wands/) (search summary; I could not tell which of the two made each claim)
- Retail price example: $85 (Silver Lime). The box includes a spell-location map. — [Universal shop](https://shop.universalorlando.com/shop/second-generation-interactive-wand-silver-lime)
- First-gen wands were passive: an IR retroreflective tip bounced IR from camera illuminators back to the camera. — [William Osman, "Hacking Harry Potter Wands"](http://www.williamosman.com/2017/12/hacking-harry-potter-wands.html); [Hackaday](https://hackaday.com/2020/04/05/harry-potter-wand-hack-makes-magic-real/); Universal patent [US 11,373,516](https://uspto.report/patent/grant/11,373,516) (tracking a passive wand via its retroreflective tip)

### Inferences
- The gen-2 wand very likely contains: a battery-powered MCU; a vibration motor (ERM or LRA); a tip LED; a tag that the phone can read for app pairing (NFC is most likely; see Q3); and some receiver for the "spell succeeded" signal from the park (see Q4). A rated life of about 3,000 spells on one AAAA cell points to a very low-power design. That suits a receive-only IR photodiode or a passive RFID front end better than a continuously advertising BLE radio, though a duty-cycled BLE radio is not ruled out.
- The gen-2 wand presumably still keeps a retroreflective tip, so the gen-1 camera tracking system keeps working. That is inference; I found no source confirming it.

### Gaps
- Any photo of the gen-2 PCB, chip markings, presence of an accelerometer, or presence of an IR photodiode behind the tip.

## Q3: How does app pairing work (NFC vs BLE), and what permissions does the Universal app request?

### Takeaway
Pairing is done by scanning the barcode on the box, or by tapping the wand's side to the phone. Tap-to-pair strongly suggests an NFC tag in the wand. One reseller listing states NFC outright, while another says "Bluetooth"; neither is authoritative. Tracker reports of the Android app list NFC, Bluetooth scan/connect and vibrate permissions. Universal's own privacy pages mention BLE beacons in the park but do not mention NFC.

### Cited Findings
- Quickest pairing is scanning the box barcode; without the box, tap the wand's side to the phone. — [Touring Plans](https://touringplans.com/blog/universal-debuts-second-generation-interactive-wands/)
- Official flow: download the Universal Orlando Resort app, pair the wand in Universal Play, sign in. Multiple wands can pair to one device. — [Universal Orlando, Wand Magic](https://www.universalorlando.com/web/en/us/things-to-do/universal-play/wand-magic)
- A reseller says pairing uses the wand's "built-in NFC tag" and that range varies by phone. — [Poshmark listing](https://poshmark.com/listing/Harry-Potter-2nd-Gen-Interactive-Wand-Universal-Studios-Pine-Pre-Owned-Surplus-6af39b50105c584624b2f257); contradicted by an [eBay listing](https://www.ebay.com/itm/117530429099) that says to hold the middle of the wand near the phone "to connect via Bluetooth." Both are non-authoritative seller text.
- Android app (com.universalstudios.orlandoresort) permissions per Exodus Privacy reports: an April 2022 report (v1.44.2) lists Bluetooth pairing and settings, location and Wi-Fi state. Later reports list NFC control plus Bluetooth scan/connect, camera and microphone, and another lists NFC and vibrate. — [Exodus report 251824](https://reports.exodus-privacy.eu.org/en/reports/251824), [Exodus report 475768](https://reports.exodus-privacy.eu.org/en/reports/475768), [Exodus report 192671](https://reports.exodus-privacy.eu.org/en/reports/192671) (search summaries; the version and date for each report could not be confirmed)
- Universal says its app uses one-way Bluetooth beacons in the park, and that users can toggle BLE in device settings. — [Universal Orlando Mobile App Privacy FAQ](https://services.universalorlando.com/MobileApp/PrivacyFAQ.html)
- iOS listing for reference: [App Store id878217080](https://apps.apple.com/app/id878217080) (privacy labels not retrieved)

### Inferences
- The NFC permission seems to appear only in the newer app builds, which lines up with wand pairing (2025) and with Super Nintendo World Power Up Band pairing (also tap-to-phone). The most likely pairing design: the phone reads an NFC tag (NDEF/UID) in the wand. The tag carries the wand's identity, and the app links that ID to the guest account in the cloud. After that, no wand-to-phone radio link is needed.
- The app's Bluetooth permissions are explained by Universal's own park-beacon disclosure. They do not prove the wand uses BLE.
- If the wand does carry a standard NFC tag, a home setup could read its UID or NDEF with any NFC phone or a PN532/RC522 reader at the tapping spot. That is useful for "which wand is this" in a kids' game. It would not trigger haptics unless the tag's field also wakes the MCU, which is unknown.

### Gaps
- No confirmation of the tag type (NTAG/ISO 14443A vs ISO 15693, or a dual-interface NFC chip wired to the MCU).
- No App Store privacy-label or permission-rationale text tying NFC or Bluetooth to wands.

## Q4: What triggers the vibration at a spell spot, and does it vibrate at home?

### Takeaway
Universal and guide sources agree that the wand lights and rumbles **when the park system judges a spell successful**. This works "out of the box" without the app. Detection is still done by the spot's camera and IR system, and the wand only receives the result. No source states the channel from spot to wand. The best-supported candidates are a modulated IR or optical signal from the spot's illuminator to a sensor in the tip, or a sub-GHz/RFID-type radio message. I found no evidence the wand vibrates on its own motion at home.

### Cited Findings
- Out of the box, the new wands "rumble and light up at the tip when a spell is successfully cast"; more features unlock when the wand is paired with the app. — [Touring Plans](https://touringplans.com/blog/universal-debuts-second-generation-interactive-wands/)
- Haptic vibrations are custom to each spell; Universal markets that guests "see and feel the results" of spell-casting. — [WDWNT first look](https://wdwnt.com/2025/03/first-look-second-gen-interactive-wands-now-available-in-the-wizarding-world-of-harry-potter-at-universal-orlando); [WDWMagic](https://wdwmagic.com/wdwmagic-plus/universal-orlando-resort/news/27feb2025-new-interactive-wands-coming-to-universal-orlandos-wizarding-world-of-harry-potter.htm); [MouseInfo](https://mouseinfo.com/2025/02/universal-orlando-introducing-2nd-gen-interactive-wands-app-pairing-new-effects/); [BlogMickey](https://blogmickey.com/2025/02/second-generation-interactive-wands-harry-potter/); [ClickOrlando](https://www.clickorlando.com/theme-parks/2025/02/27/universal-orlando-to-introduce-next-generation-interactive-wands-new-wand-experiences-see-when/)
- Guides describe detection as the spot's camera or sensor tracking light reflected from the wand while the guest stands on a medallion. When the system detects a correct movement, it triggers the effect, and the gen-2 wand lights and vibrates. — [Undercover Tourist](https://www.undercovertourist.com/blog/second-generation-interactive-wands-universal-orlando/); [Theme Park Pro](https://themeparkpro.com/harry-potter-wands-at-universal/); [Smart Moms Travel Blog](https://smartmomstravelblog.com/a-parents-guide-to-using-interactive-wands-at-universal-orlando/)
- Guides say the lights and vibration can be turned off, or the casting made more forgiving, in the app. — search summary of the guides above (attribution to a specific guide not confirmed)
- Theme Park Insider (Dec 2026) says gen-2 "added haptic feedback in the wands with the synchronization features of the Power Up Bands," which is why the wands needed a battery. — [Theme Park Insider, Dec 2026](https://www.themeparkinsider.com/flume/202612/12800/)
- One review says gen-2 adds "a companion app that works at home." It does not say whether the wand itself vibrates at home. — [The Books Review](https://www.thebooksreview.com/blog/interactive-wands-review-wizarding-world-harry-potter/) (low-authority source)

### Inferences
- Because the wand confirms a successful cast without the app, the park must signal the wand directly, with no phone in the loop. That rules out the phone or BLE-to-phone as the trigger path.
- An on-board motion sensor alone cannot be the trigger: success is judged by the park camera system, and the wand does not report vibrating at random during home waving. The wand may still contain an accelerometer for wake-up, but that is unconfirmed.
- The most likely channels are ranked below. All are inference.
  1. **Optical/IR downlink to the tip.** Spots already flood the area with IR for retroreflective tracking. The "correct spell" result could be sent as a modulated IR burst from the same illuminators to a photodiode or IR receiver in the tip. That is cheap, uses very little power (consistent with about 3,000 spells per AAAA), and only reaches a wand that is pointed at the spot. Universal's patents explicitly describe fixed emitters sending EM radiation (LEDs or laser diodes) to wand-like objects to power or activate effects (see Q5). Per-spell vibration patterns could be stored in firmware and selected by a code in the burst.
  2. **Sub-GHz/UHF RFID radio.** The 902–928 MHz Universal "interface device" (ITP-15) could address a UHF tag or receiver in the wand. That would allow identifying which wand cast. It is less directional than IR.
  3. **BLE from spot to wand.** Possible, but it needs an always-listening radio (power cost), and it would normally need an FCC filing for the wand, which I did not find.
- **Home triggering, practical view.** If (1) is correct, an IR LED driven with the right carrier and code might trigger the haptics. Because the protocol is unknown, that would take capturing the spot's IR with a photodiode or IR receiver module in the park. A standard TV remote (38 kHz NEC/RC5) would only work by coincidence. If (2) is correct, home triggering would need a UHF RFID reader and knowledge of the command scheme. Reading wand identity via NFC (Q3) is the most realistic home interaction. Retroreflective IR camera tracking, as in gen 1, also works at home with any IR camera and IR illuminator, but without haptics.

### Gaps
- No source states whether the wand vibrates only when pointed at the spot, or also when merely nearby.
- No source on whether a failed cast gives any feedback.
- No confirmed report of vibration happening outside the park.

## Q5: What Universal patents cover wands with IR receivers, energy harvesting or haptics?

### Takeaway
Several Universal City Studios patents and applications describe exactly the candidate mechanisms. They cover fixed emitters sending EM radiation (LEDs or lasers) to handheld objects with retroreflective markers to power or activate on-board effects; RF energy-harvesting guest devices; and haptic-feedback spell training and wireless-power wand applications that explicitly reference the gen-2 wands. Patents show what Universal has filed, not what is actually inside the product.

### Cited Findings
- **US 12,061,351 B2**, "Interactive object systems and methods" (priority 2020-04-15, granted 2024-08-13, Universal City Studios LLC). A fixed emitter in the environment sends electromagnetic radiation (LEDs, laser diodes) of the appropriate wavelength. That radiation powers any interactive object facing it, which may also carry a retroreflective marker, so the object can be detected, tracked and powered to activate special effects. — [USPTO full text PDF](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/12061351) (via search summary)
- **US 12,267,129 B2** / **US 11,996,908** / **US 11,025,305 B2**, "Systems and methods for a wirelessly powered interactive guest device" (inventors Wei Cheng Yeh, Travis Jon Cossairt, Akiva Meir Krauthamer; family priority March 2019). A control system emits radio waves, and the guest device (torch, amulet, bracelet) harvests the energy to run its processor, sensor, indicator or communicator without a battery. — [USPTO Official Gazette](https://patentsgazette.uspto.gov/week13/OG/html/1533-1/US12267129-20250401.html); [Google Patents US11025305](https://patents.google.com/patent/US11025305); [Justia US11996908](https://patents.justia.com/patent/11996908)
- **US 11,373,516**: tracking a passive wand via IR reflections from a retroreflective tip, and actuating an effect based on the detected path (Kawash et al., Universal). — [uspto.report](https://uspto.report/patent/grant/11,373,516)
- Nov 2026 application, as reported: a haptic-feedback system to teach guests correct spell casting, "making use of" the gen-2 wands' haptic ability. — [Theme Park Insider, Nov 2026](https://www.themeparkinsider.com/flume/202611/12790/)
- Dec 2026 application, "Interactive Object System and Methods," as reported: wireless power transfer to guest-held objects, possibly by infrared, ultraviolet, laser or other EM radiation. Background: gen-2 wands added haptics plus Power Up Band-style synchronization and therefore needed a power source. — [Theme Park Insider, Dec 2026](https://www.themeparkinsider.com/flume/202612/12800/)
- Apr 2026 application, as reported: a controller that harvests acoustic waves to power lights or haptics. — [Theme Park Insider, Apr 2026](https://www.themeparkinsider.com/flume/202604/12403/)
- Universal Pepper's-ghost patent US 12,216,836 B2: an IR emitter aimed at a handheld device with an IR reflector. — [Google Patents](https://patents.google.com/patent/US12216836B2/en)

### Inferences
- Universal's filing history consistently favours **optical (IR/laser) links from fixed emitters to handheld objects**, alongside retroreflective tracking. That is the strongest available support for mechanism (1) in Q4. The Dec 2026 application's suggestion that power transfer is still being explored implies the shipping gen-2 wand relies on its AAAA battery, not harvesting.
- Theme Park Insider's date ("introduced with Epic Universe last year") conflicts with the March 1, 2025 launch reported elsewhere; treat that outlet's dates as imprecise. — [WDWNT](https://wdwnt.com/2025/02/breaking-release-date-details-of-second-generation-interactive-wands-coming-to-universal-orlando)

### Gaps
- Patent claims were not read in full (patents.google.com was blocked). In particular, I could not check whether US 12,061,351 describes a photodiode or data downlink, in addition to power, for the wand.
- No application numbers for the Nov and Dec 2026 filings.

## Q6: Has anyone triggered gen-2 haptics outside the park?

### Takeaway
I found no hobbyist report of triggering gen-2 wand haptics outside the park, whether by IR remote, IR LED, phone, RFID reader or anything else. Existing hobbyist work covers only gen-1 style IR retroreflective tracking.

### Cited Findings
- Hobbyist projects rebuild passive-wand IR tracking at home (IR camera plus IR illuminator), with no haptics. — [William Osman](http://www.williamosman.com/2017/12/hacking-harry-potter-wands.html); [Hackaday 2020](https://hackaday.com/2020/04/05/harry-potter-wand-hack-makes-magic-real/)
- Searches for gen-2 haptics hacks returned only unrelated IR-remote wand products (Kymera wand, motion-remote wand patents). — [The Wand Company Kymera](https://www.thewandcompany.com/kymera-wand/)

### Inferences
- A realistic home plan for a kids' game:
  - (a) Track wands optically. This works with gen-1 and gen-2 if the tip is still retroreflective.
  - (b) Identify each wand by NFC tap, assuming a standard NFC tag.
  - (c) Supply feedback from the home setup itself (lights, sounds) instead of the wand's motor.
- Triggering the wand's own haptics would need reverse-engineering the park downlink, for example by capturing the IR at a spell spot with an IR receiver or photodiode and a logic analyser. No public work on that exists yet.

### Gaps
- No Reddit or YouTube reports could be read directly; Reddit-specific threads did not surface in search.
