# PLAN3: the owner's brief for player profiles and stickers, word for word (23 December 2026)

Order decided by Claude: after PLAN2's Stage 4 (mastery), in place of its Profile redesign (7C), because the profile shows mastery and the best floor. No sticker art is to be made by us.

---

SUPABURB — PLAYER PROFILES, STICKER COLLECTION & IN-GAME STICKER SYSTEM

I want to add a substantial new social and personalisation feature to SUPABURB: a proper player profile showcase system and a sticker system.

This is a new feature-development task alongside the larger SUPABURB improvement plan. Do not discard, replace, or interfere with the work already being done on that plan.

IMPORTANT: DO NOT CREATE ANY STICKER ARTWORK. I already have artists creating the sticker designs. Your job is to build the systems that will eventually display, collect, equip, customise, and use those stickers. Use temporary development placeholders only where absolutely necessary, and make sure they are clearly marked as temporary rather than pretending to be finished sticker art.

The inspiration for some of these features is Dandy’s World, but SUPABURB needs its own identity, presentation, mechanics, and Homestuck-inspired visual style.

⸻

1. COMPLETE PLAYER PROFILE SHOWCASE

I want player profiles to feel like actual personal showcases, rather than just basic information screens.

Players should be able to customise their profile and choose what they want other players to see.

The profile should potentially display:

* Player name and avatar.
* Favourite character.
* Highest floor reached.
* Character mastery progress.
* Selected title.
* Achievements and badges.
* Equipped outfit or character cosmetic, where appropriate.
* Favourite stickers (once the sticker artwork and collection system are ready).
* Other useful statistics that genuinely add personality.

Do not overwhelm the page with every statistic available. Make it organised, attractive, and customisable.

Highest floor showcase

Players should be able to display their highest floor reached.

Requirements:

* Track the highest floor automatically.
* Save it persistently.
* Verify the value server-side.
* Let players choose whether it appears publicly on their profile.
* Make it clear whether the number represents the highest floor reached or highest floor successfully completed.
* Update it automatically when they beat their previous record.
* Do not let players manually enter or fake their highest floor.

This should work with the continuous floor progression system being developed in the main plan.

Favourite character showcase

Players should be able to select one favourite character from the characters they have unlocked.

Show:

* Character portrait.
* Character name.
* Optional mastery level.
* Optional selected outfit or skin.
* Optional title or achievement associated with them.

Make the favourite character feel like the centrepiece of the profile.

I would love a proper character showcase area, potentially with a character portrait, pose, or small presentation scene rather than just a name in a box.

Make sure this supports all existing playable characters and can accommodate future additions without needing the entire system rewritten.

⸻

2. PROFILE CUSTOMISATION

Players should have control over how their profile looks.

I want them to be able to choose which sections are visible, including:

* Highest floor.
* Favourite character.
* Mastery information.
* Achievements.
* Titles.
* Stickers, once implemented.
* Other profile information that makes sense.

Consider allowing players to eventually customise their profile background, layout, and decorative elements.

A particularly interesting future idea would be a scrapbook-style profile where players can arrange their favourite stickers around their favourite character.

Do not overcomplicate the first version. Build a clean foundation that can expand later.

The profile should:

* Look excellent on PC, mobile, and tablet.
* Match SUPABURB’s existing comic-inspired art direction.
* Feel personal and expressive.
* Be easy to navigate.
* Avoid generic Roblox profile UI.
* Reuse existing profile/player-card systems wherever sensible instead of creating duplicate systems.

⸻

3. STICKER COLLECTION SYSTEM

I want a proper sticker collection system.

Players should eventually be able to collect stickers through gameplay, events, achievements, challenges, and other appropriate rewards.

However, THE ARTWORK IS BEING CREATED BY MY ARTISTS. DO NOT GENERATE, DRAW, MODEL, OR INVENT ANY STICKERS.

Your responsibility is the underlying system.

Plan for:

* A sticker inventory.
* Sticker ownership tracking.
* Sticker rarity or categories, if appropriate.
* Sticker collection progress.
* Sticker details and descriptions.
* Sticker acquisition notifications.
* A sticker collection interface.
* Equipping and selecting favourite stickers.
* Future event-exclusive stickers.
* Future sticker rewards from mastery, bosses, achievements, and other activities.

Do not invent a massive arbitrary collection of stickers just to fill the interface.

Build the system so that I can add artist-created sticker assets later without having to rewrite the inventory, UI, or gameplay systems.

Use a clean sticker data structure with appropriate IDs and asset references.

When the artwork becomes available, I want it to be straightforward to add each sticker’s image, name, description, rarity, and unlock method.

⸻

4. IN-GAME STICKER USAGE — IMPORTANT

This is something I particularly want.

I want players to actually USE their stickers during gameplay, not just collect them and display them on their profiles.

Inspired by the sticker reactions in Dandy’s World, players should be able to trigger stickers during gameplay.

For example:

* A player selects an equipped sticker.
* They activate it during a session.
* A sticker reaction pops up above or near their character.
* Other players can see it.
* It remains visible briefly before disappearing.
* Different stickers can communicate different reactions, moods, or expressions.

Think of it as an expressive multiplayer communication feature.

Possible uses:

* Celebrating after defeating a boss.
* Reacting to something funny.
* Showing surprise.
* Expressing confusion.
* Encouraging teammates.
* Reacting to rare events.
* Communicating without needing to type.

The sticker should appear as a proper visual reaction, not a tiny unreadable image.

Sticker pop-up presentation

I want the pop-ups to feel satisfying and polished.

Consider:

* A quick comic-panel-style entrance.
* A little bounce or pop animation.
* A subtle visual effect.
* A short display duration.
* A clean disappearance animation.
* A small amount of variation so repeated reactions do not look completely lifeless.

The sticker should be positioned so it is visible without covering important gameplay information.

It must work in multiplayer, with other players seeing the reaction from the person who triggered it.

It should also work properly on mobile and controller.

Sticker activation controls

Design a simple system for choosing and triggering equipped stickers.

Consider:

* A small sticker/emote wheel.
* A quick-access selection system.
* A limited number of equipped quick-use stickers.
* An interface that does not obstruct combat.
* Appropriate PC, mobile, and controller controls.

Do not overload the existing combat controls.

Remember that SUPABURB already has several combat actions and mobile control limitations. Inspect the current input system before deciding how stickers should be activated.

The system must not interfere with attacks, dodges, blocks, ultimates, or existing abilities.

Multiplayer and performance

Sticker reactions should be replicated correctly to other players.

Requirements:

* Server-validated sticker ownership and activation.
* Players cannot activate stickers they do not own.
* Add reasonable activation cooldowns or rate limits to prevent spam.
* Keep network traffic lightweight.
* Clean up sticker UI after it disappears.
* Avoid creating excessive objects or effects.
* Do not allow stickers to obscure boss attacks, important HUD information, or other players’ visibility.

Consider whether stickers should be usable in every mode. They should be available in appropriate social and gameplay environments, but potentially restricted or adjusted during certain encounters if they become distracting.

⸻

5. STICKERS ON PLAYER PROFILES

Eventually, players should be able to showcase their favourite stickers on their profiles.

I particularly like the idea of arranging favourite stickers around their favourite character, almost like a personalised scrapbook or decorated character page.

For the first implementation:

* Prepare the profile layout for sticker integration.
* Prepare the data structure for favourite stickers.
* Make sure the system can retrieve equipped and owned stickers.
* Keep the feature disabled or clearly marked as awaiting artwork until the actual sticker assets are ready.

Do not create fake stickers or fill the profile with generic placeholder art.

When the artists finish their work, I want to be able to add the artwork and activate the feature without rebuilding the profile system.

⸻

6. STICKER REWARDS AND PROGRESSION

Design the system so stickers can eventually be earned through meaningful gameplay.

Potential reward sources:

* Character mastery milestones.
* Boss victories.
* Rare floor encounters.
* Hidden secrets.
* Achievements.
* Seasonal events.
* Adventure quests.
* Dream Bubble discoveries.
* Special challenges.

Do not implement every reward source immediately if it would interfere with the main progression work.

The important thing is that the architecture supports them.

Stickers should feel like fun collectibles and expressions of personality, not mandatory power upgrades.

They must never provide combat advantages or affect character strength.

⸻

7. ART DIRECTION

The entire feature must match SUPABURB.

I do not want generic Roblox UI.

Use the existing game’s established visual identity:

* Comic-panel presentation.
* Strong black-and-white contrast.
* Bangers-style typography where appropriate.
* Lime highlights.
* Homestuck-inspired visual language.
* Clear silhouettes and readable layouts.
* Fun animations and expressive presentation.

The profile should feel like a personal Homestuck-themed character dossier or scrapbook.

The sticker pop-ups should feel like expressive comic reactions.

However, do not make everything overly cluttered. The interface needs to remain readable, especially during combat.

Read the existing UI style and conventions before implementing anything.

⸻

8. IMPLEMENTATION AND TECHNICAL REQUIREMENTS

Before writing code:

1. Inspect the existing player profile and player-card systems.
2. Inspect the current saving and data structures.
3. Inspect existing inventory, collection, cosmetic, and emote systems.
4. Inspect the input system and mobile controls.
5. Inspect multiplayer replication and UI conventions.
6. Identify what can be reused instead of duplicated.

Do not create a second profile system if one already exists.

Do not break existing saves, player data, character unlocks, mastery, outfits, or progression.

Use backward-compatible data changes and sensible defaults for existing players.

Keep sticker artwork separate from sticker logic so artist assets can be added later.

Do not hardcode temporary artwork into the actual collection.

Do not introduce unnecessary dependencies or huge new frameworks.

Follow the project’s existing source/build workflow.

⸻

9. HOW TO WORK ON THIS TASK

The larger SUPABURB master plan is already being worked on.

Do not interrupt or overwrite that work.

First determine whether the profile and sticker systems depend on any unfinished changes from the master plan.

If they do, identify those dependencies and avoid building against outdated systems.

If this task can safely be developed independently, it may be worked on separately, but do not let two agents edit the same files or systems simultaneously.

If parallel agents are available:

* Give them isolated, clearly defined tasks.
* Do not have multiple agents independently rebuild the profile UI or player-data system.
* Keep one agent responsible for integration.
* Review all changes before merging.

If parallel work would create conflicts, finish the master plan first and then implement this feature.

Work in sensible stages:

1. Audit existing systems.
2. Design the profile showcase.
3. Implement profile customisation and highest-floor/favourite-character displays.
4. Build sticker inventory and collection foundations.
5. Build the in-game sticker reaction system.
6. Prepare profile sticker integration for the future artwork.
7. Test multiplayer, PC, mobile, and controller.
8. Build and fix any regressions.

Do not claim something is finished if it has only been partially implemented.

At the end, report:

* What was implemented.
* Which existing systems were reused.
* What is waiting for artist-created sticker artwork.
* What needs testing.
* Any remaining limitations.
* Which files were changed.

FINAL GOAL:

I want players to have a profile that genuinely represents them, their favourite characters, their achievements, and their accomplishments in SUPABURB.

I also want stickers to become a fun social feature that players can use to express themselves during actual gameplay, not just another collection menu.

Make the system polished, expandable, multiplayer-safe, and visually excellent.

Do not sacrifice existing gameplay or the main master-plan work to rush this feature.
