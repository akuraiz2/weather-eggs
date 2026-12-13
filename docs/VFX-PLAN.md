# Weather Eggs: VFX, animation and feel plan

The game is now a **feel-first** game: every action should look and feel good.
Gameplay is done (Phases 0–8). This plan covers what to build next. Read it before any visual work.

## 1. Feel rules (apply to everything)
- **Every action gets 3 answers:** motion (squash, bounce, fly), light/particles (burst, glow, trail), and a number/UI response (coins fly to the HUD, a pill bumps).
- **Rarity is loud.** Rain/Snow = small and quick. Sun = warm glow. Thunder = sparks and a flash. Rainbow = everything, plus a beam into the sky. Shiny = gold and a short slow moment.
- **Fast in, slow out.** Effects pop in within 0.1s (Back/Elastic easing) and fade out over 0.3–0.6s.
- **Low-fi shapes, high-quality light.** Keep simple parts; make it look good with neon, bloom, particles, beams and colour.
- **Colours come from the reference sheet** (Config egg `color`/`accent`). No new colours without a reason.
- **Never block play.** No effect stops movement or input, except the short rebirth and shiny moments.

## 2. Tech setup (build first)
- **`src/client/Fx/` (client VFX library).** One module per effect family: `Burst`, `Trail`, `Pop`, `Fly`, `Shake`, `Flash`, `Numbers`. Each one is a single function, like `Fx.burst(position, color, size)`.
- **`Fx` RemoteEvent.** The server sends `{ kind, position, data }` and the client plays the effect. The server never builds effects (except world objects everyone must see, like lightning). This keeps the server light and lets each player scale quality.
- **Quality levels.** Read `UserSettings().GameSettings.SavedQualityLevel`. On low quality or phones, use half the particles, no shadows and fewer trails. One `Fx.quality` number scales everything.
- **Pools.** Reuse parts and emitters for frequent effects (catches, coins) so the game doesn't create and destroy objects every second.
- **Lighting preset.** Bloom (Intensity 0.6, Size 24, Threshold 1.5), ColorCorrection (existing EventTint), Atmosphere (light haze, sky blue), SunRays (low), and a soft stylised skybox. Neon parts glow because of the bloom.
- **Sounds come with each effect** (a separate list, see §13). They are planned with the effects, but are optional at first.

## 3. World and ambience
- **Storm cloud:** puffs that slowly turn, a dark underside, rain particles falling onto the field, and a soft flash inside it every 5–10s.
- **Field:** grass-coloured wind streaks (Beams/Trails) drifting across, and small puddles that ripple when an egg lands.
- **Islands:** a gentle bob (±0.3 studs, 6s cycle, different phase each island), and cloud wisps drifting underneath.
- **Bridges:** a small bounce when walked on (planks dip), and sparkle dust at the edges.
- **Sky below the map:** a sea of soft clouds far below that slowly scroll, so falling off feels like falling.
- **Day mood:** fixed afternoon. Each event changes the sky (see §9).

## 4. Falling eggs (field)
- **Spawn:** the cloud puffs and bulges right before an egg drops out.
- **Fall:** the egg spins slowly while falling, with a trail in its accent colour (thicker for rarer eggs).
- **Landing:** squash and stretch (0.15s), a dust ring, and a puddle ripple.
- **Idle on the ground:**
  - Rain/Snow: a soft wobble.
  - Sun: a warm pulsing glow.
  - Thunder: small spark particles.
  - Rainbow: a vertical beam to the sky, visible from anywhere on the map, with a colour-cycling glow.
- **About to despawn:** blinks for the last 5s, then disappears in a small poof.
- **Heatwave melt:** a Snow egg shrinks, drips water particles, and leaves a puddle decal that fades.

## 5. Catching and carrying
- **Catch:**
  - The egg pops (scale up 1.3 then 0), and a ghost copy flies in an arc to the player's back.
  - A burst in the egg's colour plays.
  - "+1 Thunder" floats up.
  - The matching HUD bag slot pops in with a bounce.
- **Carried eggs show on your back:** a small stack of mini eggs (one per bag slot), which sway as you run. This is big for feel and for showing off rare eggs to other players.
- **Bag full:** the bag bar shakes and flashes coral, and the back stack glows.
- **Fall/death drop:** eggs scatter from the stack and fade.

## 6. Nest and selling
- **Drop at nest:** eggs fly one by one (0.08s apart) from your back into the nest, each landing with a bounce.
- **Sold eggs:** each one turns into a few coin sprites that fly to the HUD Coins pill. The pill bumps and its number rolls up.
- **Nest idle:**
  - Eggs gently rock.
  - The timer billboard uses a radial or progress ring, not just text.
- **Cloud bonus:** if a bought cloud matches an egg's weather, a thin beam connects the cloud to that egg.

## 7. Hatching (the main event, make it great)
- **Build-up:** the wobble grows stronger over the last 5s, with crack decals at 3, 2 and 1s, and light leaking out of the cracks.
- **Burst:**
  - The shell breaks into 6–8 pieces that fly out and fade.
  - Confetti in the egg's colours pops out.
  - A flash of light plays.
- **Pet appears:** it pops up with squash and stretch, hops once, turns to face the owner, and its name and rate float above it ("Thunder pet +8/s").
- **Shiny hatch:**
  - Gold flash, then a quick slow moment (0.4s, a camera nudge toward the pet).
  - A "SHINY!" banner slams onto the screen, and gold sparkles rain across it.
  - A gold ring pulses around the island, and everyone nearby sees a gold beam.
- **Rainbow hatch:** a rainbow ring shockwave and a rainbow arc over the island for 5s.
- **New index entry:** a small card flips in at the side of the screen ("NEW! Shiny Sun +5% coins").
- **Pet replaced:** the old pet waves, poofs into coins that fly to the HUD, then the new pet lands in its spot.

## 8. Pets (alive, not statues)
- **Idle:** a little hop every 2–5s (random timing), slow breathing scale, blinks (eyes scale Y to 0.1 for 0.1s), and looking toward the nearest player.
- **Weather touches:**
  - Rain pet: drips falling.
  - Snow pet: flakes drifting.
  - Sun pet: rotating rays and a warm light.
  - Thunder pet: sparks and a quick flicker now and then.
  - Rainbow pet: a colour-cycling trail when it hops.
- **Earning:** every few seconds, a "+8" coin pops above each pet. The pets take turns, so the island feels busy.
- **Shiny pets:** a gold halo that slowly rotates, sparkles, and gold sparkles where they land after a hop.
- **Optional, later:** your best pet follows you around the map (client-side only, for show).
- **Selling (hold R):** the pet shrinks, turns into coins, and the coins fly to the HUD.

## 9. Weather events
- **Announcement:** a big banner slams in from the top with the event colour and icon, a short screen flash in the event colour, and the HUD event pill pulses.
- **Countdown:** in the last 10s before an event, the cloud darkens or brightens and the HUD pill shakes each second.
- **Thunderstorm:**
  - Darker sky and heavy rain particles on everyone's screen.
  - Lightning warning: a yellow ring that pulses faster, with sparks crawling inward.
  - Strike: a jagged bolt made of several neon segments, a white flash for nearby players, camera shake, and a scorch mark that fades.
  - Zapped players: a short spark effect on the character, and eggs knocked from their back stack.
- **Heatwave:**
  - Warm tint, stronger sun rays and floating heat particles (shimmering dots rising).
  - Nest timers glow orange and tick faster, with a small "x2" badge.
  - Snow eggs melt (see §4).
- **Rainbow Drop:**
  - A rainbow arc across the sky.
  - Each Rainbow egg falls with a big beam and trail.
  - On-screen arrows at the screen edge point to rainbow eggs that are off-screen.
  - Catching one: a big burst plus a server-wide toast "Bo caught a Rainbow egg!".
- **Event end:** the colours fade back over 2s.

## 10. Stealing and chasing
- **Steal hold:** a custom progress ring around the egg in the thief's colour.
- **Grab:**
  - The egg pops onto the thief's head (bigger than back eggs, easy to see).
  - The glow outline pulses.
  - Footprint particles follow the thief.
- **Victim:** a red vignette pulses at the screen edges, the alert banner shakes, and an arrow at the screen edge points toward the thief.
- **Tag:**
  - A star burst plays on the thief and they stagger briefly (stun visuals only).
  - The egg flies in a big arc back to the nest.
  - The victim sees "TAGGED!".
- **Got away:** a confetti puff at the thief's nest and the egg settles in.
- **Shield:** a soft bubble dome over the victim's nest while the shield is on, which flickers before it ends.

## 11. Rewards, index and rebirth
- **Come-back card:**
  - Slides in, and the offline coins number rolls up quickly.
  - A coin shower plays behind the card.
  - The streak shows as a flame icon that grows with the streak.
  - Egg gifts appear as a wrapped gift box that opens with a pop.
- **Index panel:**
  - Tiles flip in one by one.
  - Found tiles shine on hover.
  - Shiny tiles sparkle.
  - Completing a set: confetti plus a banner "Normal set complete! +25%".
- **Rebirth (a big moment, about 3s):**
  1. Screen darkens and the camera pulls up above the island.
  2. Pets lift and spin into a light column at the island centre, and the clouds fade.
  3. A white flash, then "REBIRTH 2: x2 COINS" slams in.
  4. The island resets with a soft wave of light, and the camera returns.
  5. A rebirth badge (a star with a number) appears on the island sign and next to the player's name.

## 12. HUD and UI feel
- **Buttons:** press scale 0.92, release with a spring to 1.05 then 1. Hover makes them slightly bigger and brighter.
- **Panels:** open with UIScale 0.8 → 1 (Back easing) and a fade, and close in reverse.
- **Coins pill:** the number rolls up, the pill bumps on each gain, and the colour pulses for big gains.
- **Rate pill:** pulses green when the rate goes up.
- **Toasts:** slide in with a bounce, a small icon for the message type (coin, egg, warning), and several toasts stack instead of replacing each other.
- **Floating numbers:** the world numbers (+10, +1 Thunder) use a bold font with an ink outline, drift up and fade.
- **Bag bar:** slots pop when filled, and the bar shakes when it's full.
- **Guide line:** an animated beam texture (scrolling arrows) instead of a flat line.

## 13. Sounds to plan (with the effects)
Catch pop, bag full thud, nest drop plops, coin clinks (pitch rises with amount), hatch crack, hatch burst, shiny chime, rainbow sparkle, thunder rumble and strike, heatwave hum, event fanfare, steal alarm, tag boing, shield hum, button click, panel whoosh, rebirth swell, daily gift jingle. Use Roblox's free sound library first.

## 14. Textures needed (upload later, or start with built-in textures)
1. A soft round glow (for bursts and light)
2. A 4-point sparkle/star
3. A ring or shockwave
4. A swirl
5. A lightning bolt strip (for beams)
6. A coin icon
7. A rainbow gradient strip (for beams and trails)
8. Crack decals (3 stages)
9. Scrolling arrows (for the guide beam)
10. A soft cloud puff
11. A vignette (red, for stealing)
12. Event icons: storm, sun, rainbow

All white-on-transparent PNGs, so effects can colour them in code.

## 15. Build order (most feel per effort first)
1. Tech setup: the Fx library, the Fx remote, the Lighting preset and the quality setting.
2. Core loop juice: catch pop and fly, eggs on your back, nest drop, coins flying to the HUD, number roll-ups.
3. The full hatching sequence, including the shiny and rainbow versions.
4. Live pets: idle hops, blinks, weather touches and coin pops.
5. HUD feel: buttons, panels, stacked toasts.
6. Events: banner, thunderstorm, heatwave, rainbow drop.
7. Stealing visuals and the shield dome.
8. Come-back card, index and the rebirth sequence.
9. World ambience: storm cloud, field, island bob, cloud sea.
10. Sounds pass, then a performance pass on phones.

## 16. Ideas for later
- Pet follow mode, pet emotes.
- Island themes unlocked by rebirths (grass → snow → sunset → storm).
- Trails and auras bought with coins (cosmetic shop).
- A weekly "Weather Festival" with special visuals.
- A photo mode or island showcase for players to share.
