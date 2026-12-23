# Wand Play v43: a deep audit and what came out of it

## A straight answer on "1000"
I audited the whole system: the game, all 25 screens on 4 screen sizes, every spoken line, the Kinect helper path and the offline setup. I did not find 1000 changes worth making. Getting to that number would have meant padding the list with things like "changed a colour" or "renamed a variable". I would rather show you the real list.

Below is everything the audit actually found, and every change that went into v43: **83 real changes**. If you want another round, the "Still to do" list at the end is where it would start.

## How the audit was done
- **Every screen on 4 screen sizes.** All 25 screens were played automatically with a finger as the wand, at iPad landscape, iPad portrait, phone and TV (1920×1080) sizes: 100 runs in total.
  - Result: **0 errors**. The slowest frame (95th percentile) was 40 ms or less everywhere, in a desktop browser, so the iPad itself still needs checking.
- **Every spoken line.** All 168 lines the game can say were checked against the recorded voice clips: **0 missing**. A tracker now also records any line that is ever said without a clip.
- **Screenshots of every screen** were reviewed by eye, in landscape and portrait.
- **Every tracing shape** (10 numbers and 6 shapes) was traced automatically, start to finish.
- **Regression:** the v42 checks, the Kinect body games, wand tracking, the real helper script in demo mode, and every regular game.

## What the audit found (fixed in v43)
1. **Laser power:** drawing with the wand didn't fill the new goal meter, so the game almost never reached its finale. Drawing now counts.
2. **Friends row:** the row of friends at the bottom covered game pieces (balloons, fireworks launchers, xylophone bars). It now fades when the wand comes near it.
3. **Robot crates:** the goal was too high for how the game plays (3 points per 45 touches in the test). The goal is lowered from 12 to 9, and it still adapts after that.
4. **Learning content:** letters were still the only thing to trace. There were no numbers, no shapes and no name.
5. **Sticker rewards:** finales gave stars, but nothing to collect and keep.
6. **Doors:** a child who can't read yet had no way to know what each door was except its picture.
7. **Days:** nothing marked the first play of a day or a return after a few days away.
8. **Grown-up view:** there was no day-by-day history, and no single button to clear his data.
9. **Accessibility:** the iPad's "Reduce Motion" setting was respected only by the start button. Colour-only games had no help for colour blindness.
10. **Pet:** the pet had nothing to do.

## The 83 changes

### Tracing: numbers, shapes and his name (1–18)
1. New tracing set: **numbers 0–9**, with stroke paths for each.
2. The 5 is traced the way it's taught: down, around, then the hat. A one-stroke 5 had a corner that was too hard to follow.
3. Each number is voiced when finished: "Three! Three cars!" (10 lines).
4. The celebration shows that many things: 3 cars for 3, and nothing at all for 0.
5. Each number has its own intro: "Let's make three!" (10 lines).
6. New tracing set: **6 shapes**: circle, square, triangle, star, heart and diamond.
7. Each shape is voiced: "Heart! I love you!" (6 lines).
8. Each shape has an intro: "Let's make a star!" (6 lines).
9. **His name:** a grown-up types it in settings, he traces it letter by letter, and at the end he hears "You wrote your name!" with a party.
10. The name is kept on this iPad only. It is limited to letters A–Z and 12 characters.
11. **A mix:** letters, numbers and shapes take turns.
12. New setting, "What he traces": letters, numbers, shapes, a mix, or his name.
13. Each set remembers where he got to.
14. An intro line plays when a set starts: "Let's draw numbers!", "Let's draw shapes!", "Let's write your name!".
15. Changing the setting during play restarts tracing right away.
16. If the name is empty, the name mode falls back to letters.
17. All 16 new shapes were traced automatically, start to finish.
18. The progress line in settings shows the name being traced.

### Three new games (19–36)
19. **Shape pop:** shapes with faces float up, and the voice asks for one ("Find the star!").
20. In Shape pop, a white bubble at the top shows the asked-for shape as a picture.
21. Any other shape still pops happily and is named ("That's a circle!"). Nothing is ever wrong.
22. Little ones get 3 shapes; older kids get 5.
23. Shape names are spoken at most once every 1.5 s, so fast popping doesn't make the voice stutter.
24. **Drawing:** a blank page where the wand paints a rainbow line.
25. In Drawing, spells stamp stars (circle spell) or hearts (wave spell).
26. Little ones get a thicker line.
27. A full page gets "What a beautiful picture!", stars, and a fresh page.
28. Finished pictures go on the **fridge**: the last 6 drawings appear in grown-up settings. These are only the lines he drew; the camera is never used.
29. The page keeps its drawing when the iPad turns.
30. **Feed the pet:** food falls, and touching it makes it fly into the pet's mouth.
31. The pet munches, giggles and sends hearts, with voice lines "Yum yum!", "More please!" and "Feed the pet! Touch the food!".
32. The pet grows a little as it is fed, up to 30% bigger.
33. After 40 foods the pet wears a crown, in every game.
34. Each new game has a door picture, a goal, a demo target and an intro line.
35. The new games are in the "Games in the mix" toggles and in the favourites stats.
36. The new games are placed before the body games, so Kinect play is unchanged.

### Stickers and the daily present (37–50)
37. Every finale gives a **new sticker**, from a set of 60 that don't repeat until he has them all.
38. The sticker pops up big, then flies to the corner, and the voice says "A new sticker!".
39. The **sticker book:** every sticker he has, on a book page.
40. Touching a sticker makes it bounce, chime and giggle.
41. A spell in the sticker book makes them all dance.
42. The book is one of the doors once he has a sticker.
43. The book says "Wow! So many stickers!" after 30.
44. The book closes by itself after 40 s with nothing touched.
45. **A present** opens the first play of each day.
46. He opens it by touching and holding it (a ring fills), or with any spell.
47. It opens with confetti, a cheer, "Surprise!" and a new sticker.
48. If nobody touches it within 25 s, it opens by itself.
49. With the Kinect, his hands can open it.
50. It only happens once a day (it remembers the date).

### Doors, finales and voice (51–60)
51. The doors now **say their names** as soon as the wand touches them ("Dinosaurs!", "Car wash!"): 33 new name clips. This helps a child who can't read yet.
52. Door names are spoken at most once every 0.9 s.
53. Finales now come in 3 styles: the big star, a rainbow, or his friends dancing.
54. 3 more finale lines: "Super star!", "Woo hoo! You're amazing!" and "High five! You did it!".
55. Idle hints now also teach the newer spells, for example "Hold your wand very still for a power spell!" and "Zig zag up and down for lightning!".
56. A greeting for coming back after a few days: "Welcome back! I missed you!".
57. A greeting after 7 days in a row: "Hooray! You played every day this week!".
58. 103 new voice clips in all, in the same voice (436 lines in total).
59. A record of lines said without a clip, for checking.
60. Intro lines for the 3 new games.

### Grown-up and privacy (61–68)
61. "Last 7 days" in settings: minutes played each day.
62. The settings also show the number of stickers and how much the pet has been fed.
63. The fridge row shows his last 6 drawings.
64. Play history is kept for at most 15 days, and older days are deleted.
65. New button, "Clear his history": play times, favourites, drawings, his name and the adapted goals. It asks first.
66. The name field ignores the game's keyboard shortcuts while typing.
67. Everything stays on this device; nothing is sent anywhere.
68. The offline cache was renamed so the iPad picks up v43 cleanly.

### Accessibility and comfort (69–74)
69. If the iPad has "Reduce Motion" turned on, calm mode starts on. A grown-up can still turn it off.
70. New option, "Shapes on colour balloons": each colour gets its own small shape, for colour-blind players.
71. The friends row fades when the wand is near it, so pieces under it stay visible.
72. Friends fade back in smoothly afterwards.
73. Stickers and finales follow calm mode (fewer sparkles).
74. Bigger tracing tolerance for little ones still applies to the new numbers and shapes.

### Fixes and tuning (75–83)
75. Laser power: drawing now fills the meter, one point per long stroke.
76. Robot crates: goal lowered from 12 to 9.
77. Drawing: a full page now takes about half as much drawing.
78. Number 5: easier to trace (change 2).
79. Spoken lines are guarded against playing after their screen has changed.
80. Fixed a drawing crash in the first build, before it shipped: stamps now use their own drawing code.
81. The tests now measure games without the finale (it was ending games mid-test).
82. The all-games test now covers all 23 games instead of 10.
83. The Kinect tests now work out where the body games are, so new games can be added before them.

## Test results (v43)

**Audit:** 100 screen-size runs with 0 errors; frames 40 ms or less (95th percentile).

**New features (finger as the wand):**
- Present: shown first and opened by holding. It gave a sticker, and the voice played "Surprise! … Welcome back! … A new sticker!".
- Tracing:
  - All 10 numbers and all 6 shapes traced to the end.
  - Name "MAX" traced; the shapes voiced "Circle! Round like a ball!" and so on.
- Shape pop: 5 points ("Find the heart!", "That's a triangle!").
- Drawing: 47 points; a full page gave "What a beautiful picture!".
- Feed the pet: 19 foods fed, then the finale.
- Doors: hovering a door said "Fish!".
- Sticker book: the voice played.
- Finale: the sticker count went from 3 to 4.
- Laser: 12 points from drawing alone.
- Settings: the 7-day line showed.
- Missing clips: none. Errors: none.

**v42 checks:** all pass (doors, goals, counting, colours, house, sparkles, zigzag, power spell, offline ready).

**All games:** all 23 ran with no errors.

**Kinect (pretend sensor):**
- Hands-up start in 6.9 s.
- Body-part pops: 9.

| Body game | Score |
|---|---|
| Magic shadow | 35 |
| Snow day | 13 |
| Body paint | 10 |
| Bubble bounce | 37 |
| Body music | 14 |
| Copy me | 4 |

- Wand tracking: 300 of 300 frames, error 1.1%.
- The real helper script in demo mode: connected at 30 fps.

## Still to do (the honest backlog)
- **Real-device checks I can't do from here:**
  - frame rate on the iPad 9th gen with the new games
  - the real Kinect sensor
  - how loud the voice is on the TV
- **Ideas for a later round:**
  - lowercase letters
  - tracing short words ("CAT", "MOM")
  - a second pet to choose
  - a sticker-book page for each season
  - a two-player mode on touch
- **Before he plays: remove the recorder and save feature.** It is still in the iPad build (it is already off in Kinect mode).
