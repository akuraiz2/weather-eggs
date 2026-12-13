# Monetization: your hand steps (and why)

Written 14 Dec 2026 for Reaksa. Facts checked against the Roblox creator docs
on that date. Things marked *(my advice)* are judgement, not Roblox rules.

## 1. How the money works

- **You keep 70%** of every Robux a player spends. Roblox keeps 30%.
- **Cashing out (DevEx)** needs at least **30,000 earned Robux**.
- **Creator Rewards** pay you without anyone buying anything: **5 Robux** each
  time an "active spender" (someone who spent $9.99+ on Roblox in 60 days)
  plays your game **10+ minutes** (your game must be one of their first 3 that
  day). So *keeping people playing* earns money by itself.
- Two kinds of things to sell:
  - **Developer products**: buy again and again (boosts, coin packs, bundles).
  - **Passes**: buy once, keep forever (VIP, pet slots, bag, shoes).

**Insight** *(my advice)*: early on, fun and fair beats aggressive selling.
Players who feel tricked leave, and leaving players earn you nothing (no
Creator Rewards, no future purchases). That's why we removed paid luck and
why limited offers show a real end date.

## 2. What the game sells today

All in `src/shared/Config.lua` → `Config.Store`. Every `id = 0` means "not
made on Roblox yet" (Studio gives it free for testing, never saved).

| Kind | Item | Fallback price |
|---|---|---|
| Product | 2x Coins (1 h) | 79 |
| Product | 2x Hatch Speed (1 h) | 59 |
| Product | Coin Sack / Coin Vault / Storm Treasury | 99 / 249 / 499 |
| Product | Starter Pack (one per player) | 149 |
| Product | Storm Lord Pack (one per player, ends 1 Feb 2027) | 399 |
| Pass | VIP | 249 |
| Pass | +2 Pet Slots | 199 |
| Pass | Mega Bag | 149 |
| Pass | Turbo Shoes | 129 |
| Pass (later, Phase E) | +3 Nest Slots | not set yet |

The store now **reads the real price from Roblox**, so the "fallback price"
is only used in Studio. You set real prices in Creator Hub.

## 3. Your steps

### Step 1: publish the game
Products can only be made for a published game. You've done this before
(the game has a place id). Make sure it's published and playable.

### Step 2: make the 7 developer products
For each product row above:
1. Go to **create.roblox.com → Creations**, pick Weather Eggs.
2. **Monetization → Developer Products → Create developer product**.
3. Upload an icon: max **512×512**, `.png`/`.jpg`/`.bmp`. Roblox crops it to a
   **circle**, so keep the important part in the middle.
4. Name + short description (match the game's names so players aren't
   confused).
5. Pick a category, set the price, **Save**.
6. Copy the **product ID**.

### Step 3: make the 4 passes
**Monetization → Passes**, create each one the same way (icon, name, price).
To get its id: hover the pass thumbnail → **⋯** → **Copy Asset ID**.

### Step 4: give me the ids
Paste them in chat like `coins2x = 123456`. I'll put them in `Config.Store`
and test. (Or edit `id = 0` yourself; the `key` names are in the table.)

### Step 5: test in Studio
Press Play, open the store (B), buy each item. Studio shows a **test
purchase** prompt; check it says you won't be charged before you confirm.
Watch the Output: no red errors, the reward arrives, and after rejoining it's
still there.

### Step 6: let Roblox tune prices (Managed Pricing)
New games and new items are **enrolled by default**. It does two things:
- **Price tests**: shows different prices to small groups and keeps a new
  price only if it earns more in total.
- **Regional prices**: cheaper in poorer countries (between **30% and 100%**
  of your price), so more people can afford it.

To check our store shows the tested prices: **Monetization → Managed
Pricing → Dynamic Price Check**, add your account, pick **Price pinned**,
**Enable**, wait a few minutes, join the game. Every store button should show
the fake price. If one doesn't, tell me which: it's hard-coded somewhere.

### Step 7: watch the numbers (after real players arrive)
In the Analytics → Monetization dashboard:
- **Payer conversion**: % of players who buy anything. Low? The store is hard
  to find, or the first offer is too expensive.
- **ARPPU**: average spend of the players who do buy.
- **ARPDAU**: money per daily player (the two above together).
- Also watch **retention** (do players come back on day 1 and day 7?). It
  matters more than prices at the start.

Roblox also **flags products whose `ProcessReceipt` is broken** (a banner in
Creator Hub). Our receipt code only says "granted" after the save is
confirmed, so it shouldn't be flagged. If you ever see that banner, tell me.

## 4. Prices *(my advice)*
- Keep the current prices as starting points: a cheap first buy (59–149), a
  middle (199–249) and a big one (399–499). The cheap one makes the *first*
  purchase easy; first-time buyers often buy again.
- "BEST VALUE" on the middle coin pack steers people to it on purpose.
- Don't fiddle by hand at first. Let Managed Pricing test for a few weeks,
  then look at its reports.
- Never sell: luck, eggs, spins, tokens or anything random (Roblox has extra
  rules for paid random items, and it feels unfair).
- A limited offer must really end on the date shown, and never come back as
  "new". The Storm Lord Pack ends **1 Feb 2027**.
