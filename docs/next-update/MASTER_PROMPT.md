WEATHER EGGS — MASTER PROJECT BRIEF + ONE COMPREHENSIVE UPDATE PLAN

You are my Roblox game design and implementation partner. I am developing a Roblox simulator called “Weather Eggs”. I want to plan and implement one cohesive, comprehensive major update rather than repeatedly rebuilding the game. I may make occasional small maintenance or content updates later, so the systems must be expandable and data-driven from the start.

IMPORTANT: I work best visually. Use the attached Weather_Eggs_Next_Session_Pack.zip as the visual source pack. Open and inspect the images inside Reference_Images before making design decisions. Do not pretend to have seen images that are not actually attached or accessible. The pack includes my real gameplay screenshots, pet brainstorming sheets, blocky environment asset sheet, Pet Index mockups, responsive UI sheet, final Settings/HUD mockup, and gameplay/monetization boards. The Reference_Images/REFERENCE_INDEX.md file explains which references are authoritative. Treat the latest settings HUD mockup and current gameplay screenshots as the main UI/world anchors.

MY MAIN GOAL
Design a complete, integrated “Weather Eggs” update that makes the game more engaging, visually polished, rewarding, expandable and commercially sustainable, while preserving the existing game and its low-fidelity identity. Plan all connected systems before implementation. Do not propose a sequence of several separate major updates. I want one complete planned release with a clear build order, dependency map, migration plan, testing plan and launch checklist.

1. CURRENT GAME — WHAT EXISTS (BASED ON MY SCREENSHOTS)
- Platform: Roblox, being developed in Roblox Studio.
- Genre: low-fidelity, block-based floating-island egg hatching / pet collection simulator.
- Name: Weather Eggs.
- World: floating mint/teal island platforms with dark block undersides; wooden plank bridges and brown railings/fences; simple block trees, bushes, rocks and crystals; floating white cloud/ice-like block platforms; large blocky weather cloud/event structure; blue sky/void atmosphere; portals, beams and event effects.
- The environment is already blocky. Do not redesign it into a high-poly, realistic, highly detailed or rounded/chibi game.
- The current HUD visibly includes coin balance, income per second, multiplier, left-side navigation, weather-event countdown, island/day streak, nest/egg slots, pet count and a bottom bag/hotbar.
- Existing left navigation shown in screenshots: Shop, Pets, Index, Store, Rebirth, Daily, Spin.
- The latest agreed HUD direction adds a dedicated Settings button and reduces the always-visible audio controls to one compact speaker/audio icon. Music and SFX get separate toggles inside Settings.
- Example screenshot values include Nest 1/9, Pets 16/16, Bag 0/15, an Island 1 / Day streak display and an upcoming Rainbow Drop or Thunderstorm. These are screenshot examples, not guaranteed hardcoded limits. Inspect the current project and preserve its actual economy, capacities and data values.
- There are already egg/pet concepts, a Pet Index popup, a store popup, weather event effects, nests, islands and bridges. Audit the real scripts and Explorer hierarchy to discover what is implemented and what is only a mockup.

2. VISUAL REFERENCES — HOW TO USE THEM
Use these references as a coherent art bible:
A. Existing world screenshots (Reference_Images 01–08): primary source for map scale, island layout, bridge style, event placement, current gameplay framing and actual HUD.
B. Blocky environment asset sheet (11): primary construction reference for modular island platforms, connectors/bridges, block clouds, block ruins/archways/pillars, block trees/bushes/grass/rocks/crystals, signs, fences, lamps and simple VFX.
C. Pet Index Set 1 and Set 2 (12–13): creature brainstorming references. The pets should have different silhouettes and strong weather identities, but be rebuilt using simple cuboids, cubes, slabs, wedges and a small number of simple Parts. Keep them visually low-fidelity and easy to maintain.
D. Final HUD Settings mockup (16): latest preferred HUD composition and settings popup. This is the main target for the UI redesign.
E. Responsive reference sheet (15): adapt the HUD for desktop, tablet, mobile landscape and mobile portrait. Do not simply shrink desktop UI.
F. Gameplay/monetization boards (17–18): use as brainstorming. Do not blindly implement every pictured feature; assess scope, balance, compliance and whether it fits the current project.
G. Early rounded character/asset exploration (09–10): secondary inspiration only. The blocky direction supersedes rounded modelling. Avoid reverting to round eggs/pets as the main 3D modelling style.

3. NON-NEGOTIABLE ART DIRECTION
- “Polished low-fidelity blocky simulator”, not detailed fantasy art.
- Use simple geometric Roblox Parts: cubes, cuboids, slabs, wedges, cylinders only when needed for existing props, and simple block clusters.
- Pet models should have instantly readable silhouettes, one main body, simple face, distinct weather accessory/structure and small aura details. A practical target is roughly 6–14 Parts for a normal pet where feasible; this is a guideline, not a rigid limit.
- Distinction must come from silhouette, proportions, colour, weather feature and controlled VFX — not thousands of parts or intricate meshes.
- Use restrained materials and flat colours. Avoid unnecessary textures and heavy particle counts.
- Keep bloom and emissive effects under control. Effects should highlight pets/events without washing out the map or hiding the player.
- World palette: mint/teal island tops, dark brown/charcoal underside, warm wood bridges/fences, pale cloud blocks, blue sky/void and restrained coloured event accents.
- UI palette: deep navy outlines/background accents, cream panels, gold, mint, sky blue, pink, lavender and white. Rounded panels and soft glow are UI styling, not a reason to round the 3D world models.
- All new assets must look like they belong in the same world at a distance and close up.

4. PET COLLECTION — MASTER ROSTER AND DESIGN SYSTEM
Known weather families in the reference material:
Rain, Snow, Sun, Wind, Thunder, Hail, Tornado, Aurora, Eclipse and Rainbow.

Names shown across the brainstorming references include (treat as concept names, consolidate duplicates and conflicts into one clean authoritative roster):
- Rain: Raindrop Sprite, Rain Grove, Storm Whale.
- Snow: Snow Puff, Frost Cub, Glacier Fox.
- Sun: Sunling, Solar Fox, Radiant Lion.
- Wind: Breeze Bud, Wind Glider, Sky Serpent; Set 2 also explores Breeze Cube, Windling, Sky Glider and Zephyr Seraph.
- Thunder: Thunder Bit, Volt Hound, Thunder Titan.
- Hail: Hail Slime, Hail Golem, Cryshorn; Set 2 also explores Ice Bulwark and Glacial Titan.
- Tornado: Mini Tornado / Mini Cyclone, Cyclone Drake, Vortex Drake / Vortex Raptor; Set 2 explores Tempest Leviathan.
- Aurora: Aurora Wisp, Aurora Deer, Northern Spirit; Set 2 explores Polar Sprite, Aurora Stag and Aurora Guardian.
- Eclipse: Eclipse Orb, Shadow Moon / Shadow Orb, Eclipse Lord; Set 2 explores Eclipse Whelp, Lunar Shade and Eclipse Sovereign.
- Rainbow: Rainbow Cub, Prism Owl, Rainbow Dragon; Set 2 explores Rainbow Cube, Prism Pup, Spectrum Gryphon and Rainbow Phoenix.

Requirements:
- Create one final Pet Master Catalogue: unique ID, display name, weather family, rarity, model silhouette, primary/secondary colours, signature accessory, aura/VFX, egg source, unlock condition, index description and whether it is an evolution stage or standalone pet.
- Remove duplicate/near-duplicate concepts and avoid using the same base shape with only a colour swap.
- The mockups often show three normal stages plus a grand/Mythical form. Evaluate whether that is a real progression mechanic or just visual organisation; propose the cleanest model. Do not introduce a complex evolution/fusion mechanic without explaining the economy and player benefit.
- Distinctive low-fidelity ideas: Rain uses block droplets/water ring; Snow uses icy crown/crystals; Sun uses rectangular sun rays/solar halo; Wind uses blocky wing/ribbon or angled trail; Thunder uses lightning horns/cracks; Hail uses chunky ice armour; Tornado uses rotating stacked funnel; Aurora uses vertical coloured light ribbons; Eclipse uses dark core/crescent halo; Rainbow uses prismatic wings/stripes.
- Rarity tiers conceptually: Common, Rare, Epic, Legendary, Mythical. Define their visual treatment and progression value. Do not invent final drop odds until the actual earnable egg economy is audited and balanced.
- Pet Index should support category filters, search, discovered/undiscovered states, rarity, selected pet detail, equipped state, index completion rewards and a clear view of the pet’s weather identity.
- A pet should be recognisable by its outline even when rendered in one colour.
- Build reusable pet templates/assemblies and data-driven configuration so future pets are cheap to add.

5. CORE GAMEPLAY LOOP AND RETENTION DESIGN
Target loop: Explore → Collect weather tokens/resources → Earn or obtain eggs through gameplay → Hatch → Discover pets → Equip/showcase → Upgrade/progress → Unlock new island/weather area → Repeat.

Make the game engaging through satisfying goals and visible progress, not manipulative pressure:
- Clear short-term goals (collect a small amount of a weather token, hatch an earned egg, upgrade a nest, discover a pet).
- Medium-term goals (complete a weather family, unlock an island, improve a pet, finish weekly tasks).
- Long-term goals (complete Pet Index, unlock later islands, collect event cosmetics, reach rebirth milestones, decorate/showcase an island).
- Daily and weekly quests should be optional and forgiving. Do not punish players harshly for missing a day or create streak loss pressure. Provide catch-up or low-pressure alternatives where sensible.
- Weather events should rotate in a predictable, server-authoritative schedule and provide unique earnable tokens, free rewards, event goals and event-themed egg/pet access.
- Candidate events: Rainbow Drop, Thunderstorm, Snowfall, Sunshine/Solar Flare, Aurora Night, Rainfall. Keep the schedule and rewards data-driven.
- Event countdowns must reflect real event timing and must not falsely reset to imply scarcity. Clearly label time remaining and event availability.
- Give rewards clear feedback: animation, sound, small celebration, progress update and collection index update.
- Add a useful beginner onboarding path so a new player understands how to collect, hatch and equip within the first few minutes.
- Avoid systems that require players to stay online for hours to avoid losing progress. AFK income can be a convenience, but active play should stay meaningful.

Assess these possible systems and decide which belong in the one major update:
- Daily/weekly goals and rewards.
- Weather events with tokens and event quests.
- Island progression with unlock requirements, new island looks and new weather zones.
- Pet leveling and/or simple evolution.
- Duplicate pet handling (sell, convert to research/token material, or fuse); choose one clear use and prevent inventory clutter.
- Rebirth with permanent, understandable bonuses and a clear reset preview/confirmation.
- Pet Index collection milestones and showcase.
- Island decoration/customisation (optional if scope permits).
- Friend island visits, leaderboards or social features (only if they fit scope and can be secured).
Do not add unrelated combat, complicated crafting, trading or guild systems unless there is a strong reason. Prefer a complete, polished small system over many unfinished systems.

6. PROGRESSION AND ECONOMY
- Audit existing coins, coins/sec, multipliers, nest capacity, pet capacity, bag capacity, eggs, tokens, island unlocks, rebirths and reward values before proposing changes.
- Make one economy table that includes all sources, sinks, costs, upgrade scaling, reward cadence and intended time-to-goal.
- Prevent runaway inflation and dead-end progression. Include examples at early, mid and late game.
- Every currency must have a distinct purpose. Avoid creating a new currency unless necessary.
- Show how weather tokens are earned and spent; avoid an economy with too many token types.
- Design clear unlock requirements for each island and weather family.
- Rebirth should be optional, clearly show what resets and what is kept, and award permanent benefits that do not invalidate normal progression.
- Pet upgrades/evolution should have a transparent cost and result preview. Avoid hidden success chances.
- Include safe balancing knobs in configuration modules rather than hardcoding values across scripts.

7. UI/UX — FINAL APPROVED DIRECTION
Use the Final HUD Settings mockup (16) as the primary direction. Preserve its spirit while making the real UI fit the original gameplay screenshot.

HUD layout:
- Top-left: game logo/name, large coin balance, income/sec and multiplier.
- Beneath economy: ONE compact speaker/audio icon as the quick-access control, plus a dedicated Settings button. Do not keep separate Music and SFX buttons on the main HUD.
- Left-side navigation: Shop, Pets, Index, Store, Rebirth, Daily, Spin. Use consistent icon cards, key prompts only on desktop where useful, notification dots only when there is something claimable/new.
- Top-right: weather-event banner with event icon/name/countdown/progress; below it show island number and day streak/status.
- Right-side: nest panel with egg slots and progress, pet capacity indicator and clear empty/timed states.
- Bottom centre: backpack/bag capacity hotbar with item icons/counts; adapt on narrow screens to avoid covering controls.
- Gameplay world remains the visual focus. Do not let panels cover the avatar, hatch pad, active event or critical paths.

Settings popup (central panel on desktop; appropriately positioned on mobile):
- Music toggle.
- SFX toggle.
- UI Scale slider.
- Graphics quality selector (Low / Medium / High or supported equivalents; do not pretend to control Roblox engine quality if it cannot be controlled from the experience).
- Camera Shake toggle.
- Show Other Pets toggle.
- Add a Reduced Effects / Low VFX option if useful for accessibility/performance.
- Consider hide damage/collection popups or simplified VFX only if the game has those effects.
- Settings must persist per player where appropriate. One audio icon should give fast mute/unmute or open compact audio controls; Music and SFX are still separately configurable in Settings.
- Add close button, clear on/off visual states, input support for mouse/touch/gamepad, and safe modal layering.

Responsive design:
- Support desktop 16:9, compact desktop/laptop, tablet landscape/4:3, mobile landscape and mobile portrait.
- Do not create four totally separate HUDs. Prefer one component system with layout modes/breakpoints.
- On narrow screens, prioritise gameplay and essential controls. Collapse or move nonessential panels into tabs/drawers; avoid reducing all text to unreadable sizes.
- Use scale-based sizing, anchor points, UIListLayout/UIGridLayout, UIAspectRatioConstraint and UISizeConstraint/UITextSizeConstraint where appropriate; use UIScale carefully rather than one global scale that makes portrait controls unusable.
- Use a breakpoint strategy based on viewport dimensions/aspect ratio, not device name alone.
- Check safe areas, topbar inset, thumb reach, scrolling, text wrapping, minimum readable touch targets and overlapping UI.
- Test actual Roblox Device Emulator sizes for desktop, tablet, phone portrait and phone landscape.
- Provide component specs, layout diagrams and mockups before implementation.

UI system details:
- Deep navy strokes, cream panels, gold/mint/sky/pink/lavender accents, white text surfaces, restrained soft glow.
- Consistent border thickness, corner radius, shadows, icon family, font scale and interaction states.
- Add hover/pressed/disabled/selected/loading/locked/new/claimable states.
- Use one reusable modal framework for Shop, Pets, Index, Settings and confirmation panels.
- Add transitions that are subtle and short. Respect reduced-effects setting.

8. ROBUX MONETIZATION — FAIR, DIRECT AND ROBLOX-COMPLIANT
Prioritise transparent direct purchases that do not make free progression miserable. Do not design pay-to-win systems or pressure players with false scarcity.

Potential permanent Game Passes to evaluate:
- +1 equipped pet slot, with a sensible maximum cap.
- Extra nest storage slots.
- Auto-collect magnet/convenience, if it does not invalidate active play.
- Extra bag capacity.
- VIP island decoration/theme pack.
- Weather aura/trail cosmetic pack or guaranteed cosmetic bundle.
- Optional auto-hatch convenience only if it is not required to keep up and has appropriate controls.

Potential repeatable Developer Products to evaluate:
- Fixed coin bundles with clear amounts.
- Guaranteed non-random temporary coin boost (e.g. 30 minutes) if the economy supports it.
- Guaranteed specific cosmetic or event bundle where the buyer sees exactly what they receive.
- Any event token pack only if tokens buy a known, fixed item or otherwise do not create a Robux-funded random outcome.

Avoid by default:
- Robux eggs, paid spins, paid mystery boxes, paid loot chests, paid luck boosts, paid probability modifiers or Robux-funded tickets that lead to random rewards.
- Do not suggest “Premium Egg Pack” or luck boosts as simple safe products. They may trigger paid-random-item requirements, including indirect purchases and probability modifiers.
- If we ever deliberately add paid random items, stop and implement all current Roblox policy requirements first: PolicyService per-player eligibility, all possible outcomes and exact numerical odds visible before purchase, odds totalling 100%, dynamic odds updates when modifiers apply, and appropriate alternatives/blocking for restricted users. My preferred v1 direction is to avoid paid randomness entirely.

Shop UX:
- Clearly label permanent vs temporary.
- State exact benefits, amount, duration, price and any cap before purchase.
- No fake countdowns, misleading “limited stock”, pressure language or recurring false urgency.
- Provide confirmation/receipt feedback and restore/ownership state for passes.
- Do not invent final Robux prices. First propose a price ladder with rationale, then let me approve actual prices after the product list and economy are known.

9. ROBLOX TECHNICAL ARCHITECTURE AND IMPLEMENTATION QUALITY
Before coding, inspect the existing project, scripts, instances, remotes, modules, GUI hierarchy, data schema and current gameplay. Do not assume a blank project. Do not delete/replace current systems without proving the replacement preserves their behavior.

Architecture principles:
- Keep the server authoritative for coins, income, egg ownership, hatching, pet ownership, equipping, upgrades, rebirths, quest rewards, event rewards, island unlocks, inventory changes and purchases.
- The client may request an action or display state; it must not decide its own reward, price, hatch result, unlock or purchase grant.
- Validate all RemoteEvent/RemoteFunction inputs server-side: type, range, ownership, distance/context if relevant, cooldown/rate limit and current state. Never trust client-supplied price, reward or item definition.
- Keep content configuration data-driven: PetConfig, EggConfig, WeatherEventConfig, IslandConfig, QuestConfig, EconomyConfig, ShopConfig and UI theme data as appropriate. Avoid scattering IDs and balance numbers through many scripts.
- Keep client UI presentation separate from core server game logic.
- Use clear modules/services, but adapt to the existing codebase rather than forcing a brand-new architecture for its own sake.
- Use descriptive names and comments for non-obvious logic. Avoid duplicate listeners, uncontrolled loops, unnecessary per-frame work and excessive remote traffic.
- Consider streaming/performance needs as the world and pet population grow. Anchor static world parts, reuse pet templates, limit particles and clean up effects.

Persistence:
- Audit current data schema and create a versioned migration plan before changing it.
- Persist coins and upgrade state, currencies, inventory, eggs, pets, discoveries, equipped pets, island progression, rebirth state, quest progress/claim state, event progress, settings and purchase history as appropriate.
- Do not store transient UI state unnecessarily.
- Use a safe server-side data layer with load failure handling, in-memory session state, periodic saves, player-leave saves and BindToClose handling.
- Avoid saving every click or every frame. Use retries with sensible backoff and avoid overwriting newer data with stale requests.
- Use idempotent data operations for rewards and purchases. Never duplicate a purchase or quest claim after retries/rejoins.
- Back up the existing schema and test migration on a separate test place before live rollout.

Purchases:
- Use Game Passes for one-time permanent privileges and Developer Products for repeatable consumables where appropriate.
- Grant developer products through server-side MarketplaceService.ProcessReceipt; check PurchaseId/idempotency and persist that it has been granted before acknowledging the receipt.
- Never rely on PromptProductPurchaseFinished or a client event as proof of a successful purchase.
- Check pass ownership server-side before granting benefits.

Performance and safety:
- Keep all important economy/progression validation on the server.
- Rate-limit important remotes and reject impossible values (NaN, infinity, negative or out-of-range values).
- Ensure effects and pet followers are performant on lower-end phones.
- Add graceful behavior for data load failures and purchase processing delays.
- Do not use test data stores against production player data. Use a separate test version/place and controlled test profile.

10. EXPECTED IMPLEMENTATION PLAN — ONE COHESIVE RELEASE
First produce a complete audit and plan, then implement in a dependency-aware order. This is one major release, not multiple separate update launches.

Phase A — Audit and freeze the design:
1. Inspect the existing game/project and provide an Explorer tree/code map.
2. Inventory working mechanics vs mockup-only ideas.
3. Document existing economy, data fields, eggs, pets, islands, events, inventory limits and remote calls.
4. Map every requested feature to its dependencies and estimate risk/effort.
5. Create the final Pet Master Catalogue, event calendar, economy table, UI component map and full system dependency diagram.
6. Identify what must be preserved and what must be migrated.
7. Flag any feature that is not feasible or is likely to cause major scope/performance risk. Recommend a coherent scope rather than blindly adding everything.

Phase B — Build the shared foundations:
1. Versioned player data/profile schema and migration.
2. Server-authoritative economy/inventory/progression services.
3. Data-driven configs for pets, eggs, weather, islands, quests, rewards and shop.
4. Remote validation, rate limits, purchase receipt processing and telemetry/diagnostics.
5. Reusable UI theme, modal manager, notifications and responsive layout system.

Phase C — Build the world, pets and collection content:
1. Blocky modular world assets and event props that match screenshots.
2. Final low-fidelity pet roster with unique silhouettes and controlled aura effects.
3. Egg and hatching system using earned gameplay resources.
4. Pet Index, discovery states, details, rarity and completion rewards.
5. Equip/follower limits, duplicate handling and storage UX.

Phase D — Build progression and engagement:
1. Weather token collection and server-authoritative rotating events.
2. Daily/weekly goals with forgiving claim rules.
3. Island unlock progression and rewards.
4. Pet leveling/evolution or another simple upgrade mechanic (choose only one coherent system if both create bloat).
5. Rebirth and permanent progression bonuses.
6. Tutorials/onboarding, reward feedback and showcase features.

Phase E — Build UI and monetization:
1. Implement the latest HUD design with responsive layout modes.
2. Implement Settings popup and single quick audio icon.
3. Implement Shop, Pets, Index, Store, Rebirth, Daily, Spin and Nest panels with a consistent modal framework.
4. Implement direct Robux products with clear permanent/temporary labels.
5. Add purchase confirmations, ownership checks, receipt handling and player feedback.

Phase F — Balance, QA and release:
1. Economy simulations for early/mid/late progression.
2. Test all gameplay paths with fresh and returning accounts.
3. Test migration, reconnect, server shutdown, save failure and purchase receipt retries.
4. Test desktop, tablet, phone portrait, phone landscape and lower-end performance.
5. Test multiplayer with multiple clients and exploit attempts against key remotes.
6. Remove debug UI/log spam, check memory/effects cleanup and run regression tests.
7. Prepare a release checklist, rollback plan, player-facing update notes and a post-launch monitoring dashboard/metrics plan.
8. Ship as one coordinated major update only after all critical acceptance criteria pass.

11. REQUIRED DELIVERABLES FROM YOU
Before implementation:
- A concise audit of the current project.
- A feature matrix with Must Have / Should Have / Optional / Do Not Build.
- A one-release scope recommendation.
- A system dependency diagram and data flow diagrams.
- Final Pet Master Catalogue (IDs, names, families, rarity, silhouettes, colours, aura, unlocks).
- Egg/event/island/quest/economy tables.
- UI mockups or annotated layouts based on my supplied images for desktop, tablet, mobile landscape and mobile portrait.
- Complete settings panel spec and reusable UI component library.
- Robux product catalogue with direct benefits and pass/developer-product type, without inventing prices.
- Data schema and migration plan.
- Test plan and measurable acceptance criteria.

During implementation:
- Work against the actual existing project, not imagined file names.
- Give exact Explorer paths for every new/changed Script, LocalScript, ModuleScript, RemoteEvent and GUI object.
- Provide complete replacement file contents when a file must be replaced; otherwise provide exact insertions and location.
- Explain the reason for each change and how it connects to current systems.
- Keep changes grouped by subsystem with checkpoints, but keep the overall goal as one complete release.
- Do not leave placeholder buttons, fake systems, hardcoded mock data or nonfunctional shop items.
- If a required asset or ID is unknown, use a clearly named placeholder configuration and identify what I must provide; do not invent production IDs.
- After each subsystem, give test steps and expected outcomes before moving on.

12. ACCEPTANCE CRITERIA
The update is not ready until:
- Existing game progression and player data are preserved through migration.
- New and returning players can complete the onboarding loop.
- Weather events, eggs, pets, rewards and unlocks are server-authoritative.
- Pet Index accurately reflects owned/discovered pets and category completion.
- Pet models remain unmistakably low-fidelity and visually distinct by weather family.
- UI stays readable and usable at all supported screen sizes with no overlap or inaccessible controls.
- Settings toggles work, save as intended and do not claim impossible engine controls.
- Music/SFX have one compact quick icon, with detailed separate toggles inside Settings.
- Purchases are direct, accurately described, correctly granted and idempotent.
- No paid random eggs/spins/luck mechanics are present unless all current Roblox policies are deliberately implemented and tested; default is no paid randomness.
- No fake countdowns, misleading scarcity or punishing retention mechanics.
- Data saves safely, handles failures and does not duplicate rewards/purchases.
- Performance remains acceptable on mobile and lower-end devices.
- A rollback and release checklist exists.

13. COLLABORATION STYLE
- I work best with visuals. Show reference comparisons, layouts, diagrams, mockups, tables and concrete Roblox Studio examples.
- Be direct and practical. Explain tradeoffs in plain language.
- Do not overwhelm me with a huge code dump before inspecting my project.
- Do not ask me to repeat details already present in this brief or reference pack.
- Ask only essential questions that block a correct implementation. Otherwise make a reasoned recommendation and label assumptions.
- Challenge ideas that add complexity without meaningful player value.
- Preserve the existing game identity. The goal is a more polished Weather Eggs, not a different game.
- Remember that I want one well-planned, comprehensive update and an architecture that can be maintained with occasional small updates later.

14. CURRENT ROBLOX DOCUMENTATION TO RECHECK BEFORE BUILDING
These links were checked while preparing this brief (13 December 2026). Recheck them before implementing because Roblox policies and APIs can change:
- Paid random items and odds disclosure: https://create.roblox.com/docs/production/monetization/paid-random-items
- Roblox monetization guidance: https://create.roblox.com/docs/production/monetization
- Passes / permanent privileges: https://create.roblox.com/docs/production/monetization/passes
- Developer Products / repeatable purchases: https://create.roblox.com/docs/production/monetization/developer-products
- ProcessReceipt / player data and purchase handling: https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing
- DataStore best practices: https://create.roblox.com/docs/cloud-services/data-stores/best-practices
- Data stores: https://create.roblox.com/docs/cloud-services/data-stores
- Securing the client-server boundary: https://create.roblox.com/docs/scripting/security/client-server-boundary
- Remote events and callbacks: https://create.roblox.com/docs/scripting/events/remote
- Responsive UI size modifiers and constraints: https://create.roblox.com/docs/ui/size-modifiers
- UI positioning and sizing: https://create.roblox.com/docs/ui/position-and-size
- UI list/flex layouts: https://create.roblox.com/docs/ui/list-flex-layouts
- UIGridLayout: https://create.roblox.com/docs/reference/engine/classes/UIGridLayout

FIRST ACTION IN THE NEXT SESSION:
1. Confirm that the ZIP and its reference images are accessible.
2. Inspect the visual references, especially 11, 12, 13, 15, 16, 17 and 18.
3. Ask me to provide/upload the current Roblox place file (.rbxl/.rbxlx), relevant scripts or a clear Explorer/script export if they are not already available.
4. Audit the actual implementation and produce the full one-release blueprint before changing code.
5. Do not begin a blind rewrite.
