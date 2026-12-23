# PLAN4: the owner's brief for the Owner Dashboard, word for word (23 December 2026)

SUPABURB — ULTIMATE OWNER DASHBOARD & ADMINISTRATION SYSTEM

PROJECT OBJECTIVE

I want you to significantly upgrade SUPABURB’s existing admin panel and turn it into a complete, polished, functional in-game Owner Dashboard.

This is a real feature that must be implemented into the actual Roblox game, not a mock-up, concept, separate prototype or development-only interface.

There are two authorised group owners. Both must receive full owner permissions and access to all owner features.

I want to be able to manage, inspect, test, navigate and control the game much more easily without constantly needing Roblox Studio.

I also want both owners to have an incredibly distinctive, shiny, exclusive owner identity in-game.

The overall quality should be extremely high. The dashboard should feel like a premium part of SUPABURB.

IMPORTANT PROJECT RULES:

* Inspect the existing project before changing anything.
* Preserve the existing F4 admin functionality wherever possible.
* Do not create duplicate systems unnecessarily.
* Do not break existing gameplay, player data, saving, progression or multiplayer.
* Do not change combat balance.
* Use the existing source/build workflow.
* Do not implement fake or nonfunctional buttons.
* Do not claim features work without testing them.
* Keep the implementation simple, maintainable and secure.

⸻

PART 1 — VERIFY THE TWO OWNERS

There are exactly two authorised group owners who should receive full owner access.

The project notes identify the developer accounts as:

* helladave
* DOWNRIGHTCH33KY

Verify their actual Roblox UserIds using the existing project configuration or reliable owner-provided information.

Do not guess IDs or rely on usernames alone.

Both accounts must receive identical full owner permissions.

Create a central owner permission configuration that is easy to maintain.

Requirements:

* Use immutable Roblox UserIds.
* Validate every privileged action on the server.
* Never trust client-side owner checks.
* Never allow ordinary admins to grant themselves owner permissions.
* Never allow players to spoof owner status.
* Never expose privileged remote functionality to ordinary players.
* Make sure permissions work across all game modes and supported servers.

If an owner ID cannot be verified, report that clearly rather than inventing one.

⸻

PART 2 — COMPLETE OWNER DASHBOARD REDESIGN

Transform the existing F4 admin panel into a proper Owner Dashboard.

I want it to look exceptional.

It should have:

* A polished visual design.
* Clear navigation.
* Distinct categories.
* Searchable player lists.
* Useful information displays.
* Command descriptions.
* Confirmation prompts for dangerous actions.
* Success and failure notifications.
* Smooth transitions.
* Proper loading states.
* Responsive layouts.
* Mobile and controller support.

The dashboard should match SUPABURB’s visual identity:

* Black and white comic panels.
* Lime highlights.
* Strong typography.
* Purple and void-inspired details.
* Distinctive icons.
* Subtle animated effects.
* Bangers-style lettering where appropriate.

Avoid generic Roblox admin panel styling.

Suggested dashboard sections

1. Overview
2. Player Management
3. Teleports
4. Server Management
5. Events
6. Testing Tools
7. Game Information
8. Owner Settings
9. Action History

Organise these into a clear interface.

Do not place every feature into one overwhelming screen.

The dashboard should open and close reliably and must not interfere with combat controls.

Retain F4 as the existing PC shortcut if appropriate, but make sure the interface can also be opened through a suitable mobile/controller-accessible method.

⸻

PART 3 — OWNER OVERVIEW

Create a useful overview page.

Display information such as:

* Current server player count.
* Maximum player capacity.
* Current game mode.
* Current floor.
* Active session information.
* Current map.
* Active boss, if applicable.
* Active events.
* Server uptime, where available.
* Relevant server status.
* Useful error information.

Make the overview informative without filling it with meaningless statistics.

⸻

PART 4 — TELEPORT SYSTEM

I particularly want a powerful and convenient teleport interface.

I want to be able to navigate practically the entire game through the dashboard.

Player teleports

Allow owners to:

* Teleport themselves to a selected player.
* Bring a selected player to themselves.
* Teleport between players.
* Return selected players to the lobby.
* Teleport to a player’s current map.
* Spectate players where supported.

Provide searchable player selection.

Location teleports

Create a destination list using the actual game’s map and spawn systems.

Include available destinations such as:

* Main lobby.
* Rooftop training area.
* Training deck.
* Prospit.
* Derse.
* The Veil.
* Troll hives.
* Adventure locations.
* Dream Bubbles.
* Session locations.
* Current floor.
* Boss arenas.
* Other important locations.

Do not invent coordinates or assume destinations exist.

Inspect the actual project and register real destinations.

Where possible, use named spawn points, map identifiers or destination references rather than fragile hardcoded coordinates.

Teleport safety

* Validate destinations on the server.
* Handle unloaded maps.
* Prevent void or inaccessible spawns.
* Avoid leaving players in broken game states.
* Preserve session state where possible.
* Warn before disrupting active gameplay.
* Provide clear failure feedback.

⸻

PART 5 — PLAYER MANAGEMENT

Create a full player management interface.

Selecting a player should display relevant information:

* Username.
* Display name.
* Character.
* Current game mode.
* Current floor.
* Current location.
* Relevant progression.
* Connection status.

Provide useful owner actions:

* Teleport to player.
* Bring player to owner.
* Return player to lobby.
* View player information.
* Heal or revive where supported.
* Reset a stuck character.
* Spectate.
* Send a server-side notification.
* Inspect relevant gameplay attributes.

Consider appropriate moderation actions, including kick and temporary restrictions.

Dangerous actions must require confirmation.

Do not expose private information, account credentials or unnecessary personal data.

⸻

PART 6 — SERVER MANAGEMENT

Add practical server-management tools.

Potential features:

* View server information.
* View current player count.
* Inspect active game mode.
* Inspect session status.
* Broadcast announcements.
* Send maintenance notifications.
* Start supported test sessions.
* End supported test sessions.
* Return players to the lobby when appropriate.
* Inspect active events.
* View relevant errors.

Server-wide actions should have clear confirmation prompts.

Do not implement arbitrary code execution.

Do not introduce dangerous commands simply for the sake of having more features.

⸻

PART 7 — EVENT MANAGEMENT

I want to be able to test and manage supported in-game events.

Provide controls for:

* Testing rare encounters.
* Testing boss introductions.
* Testing floor transitions.
* Testing seasonal events.
* Testing reward presentations.
* Testing character unlocks.
* Testing mastery rewards.
* Testing sticker reactions.
* Testing special character events.

Reuse actual game systems.

Do not create separate fake event implementations.

Testing should not accidentally award permanent progression or rewards to real players.

Provide a clear distinction between test events and genuine gameplay.

⸻

PART 8 — DEVELOPMENT AND TESTING TOOLS

Build a useful testing section.

Where supported by the existing systems, allow owners to:

* Teleport to specific maps.
* Spawn supported test enemies in an appropriate test environment.
* Start supported boss encounters.
* Test character abilities.
* Test ultimate abilities.
* Test God Tier presentations.
* Test UI screens.
* Test notifications.
* Test floor transitions.
* Test victory and defeat screens.
* Inspect relevant player attributes.
* Reset test states.

Avoid unrestricted spawning or testing commands that can corrupt live sessions.

Where possible, restrict disruptive tools to private or dedicated test environments.

Do not bypass server authority or damage player saves.

⸻

PART 9 — OWNER COMMAND SYSTEM

Alongside the visual dashboard, consider a command interface.

I want useful commands for:

* Teleportation.
* Player management.
* Announcements.
* Server information.
* Event testing.
* Character testing.
* Location navigation.

Include:

* Autocomplete where practical.
* Command suggestions.
* Clear syntax.
* Useful descriptions.
* Permission validation.
* Helpful error messages.
* Confirmation for destructive commands.

The dashboard should remain the primary way to use these features.

Do not build an unnecessary scripting language or arbitrary code execution console.

⸻

PART 10 — OWNER ACTION HISTORY

Create an action log.

Record:

* Which owner performed the action.
* What action was performed.
* Which player was affected, if relevant.
* When it occurred.
* Whether it succeeded.

Keep logging lightweight and useful.

Do not collect unnecessary personal information.

Make it possible to review recent administrative actions to help diagnose mistakes.

⸻

PART 11 — EXCLUSIVE OWNER NAMEPLATE

THIS IS VERY IMPORTANT.

I want both owners to have a huge, shiny, recognisable owner designation above their characters and in appropriate social interfaces.

The owner tag should feel prestigious, exclusive and visually impressive.

Suggested text:

✦ SUPABURB OWNER ✦

You may improve the exact wording and presentation.

Visual design

I want:

* Shiny metallic lettering.
* Animated reflective shine.
* A distinctive owner emblem.
* Subtle glow.
* Small animated highlights.
* A premium-looking nameplate.
* Excellent readability.
* A special entrance effect.

My preferred direction is polished silver/chrome lettering with a moving white or rainbow-like shine, a small lime star emblem and a dark comic-panel backing.

It should be eye-catching without looking tacky.

Where it appears

Show the owner designation in appropriate places:

* Above the character.
* Player lists.
* Player cards.
* Profiles.
* Lobby social interfaces.
* Relevant multiplayer interfaces.

Avoid cluttering unrelated screens.

Animation

Consider:

* Moving shine across the text.
* Subtle glow animation.
* Small emblem animation.
* Special owner join presentation.
* Smooth appearance transitions.

Keep performance in mind.

Exclusivity

Only the two verified owner UserIds receive this designation.

It must not be obtainable through:

* Grist.
* Robux.
* Ordinary achievements.
* Normal title rewards.
* Commands available to ordinary players.

The server must determine the status.

The client must never be able to fake the owner designation.

Both owners should receive the same exclusive title.

⸻

PART 12 — OWNER JOIN ANNOUNCEMENT

Create an optional special owner-join announcement.

When either owner joins, display a distinctive comic-style notification.

For example:

“✦ A SUPABURB OWNER HAS ENTERED THE SESSION ✦”

The presentation should be memorable but not obnoxious.

Requirements:

* Only trigger on genuine joining.
* Do not repeat on respawn.
* Do not spam when changing maps.
* Support a setting to disable it.
* Work correctly in multiplayer.
* Identify the correct owner.

⸻

PART 13 — ADDITIONAL OWNER QUALITY-OF-LIFE FEATURES

Consider useful additions that make managing the game easier.

Examples:

* Quick teleport shortcuts.
* Favourite destinations.
* Recently visited locations.
* Quick return-to-lobby control.
* Search across dashboard sections.
* Copyable player identifiers where appropriate.
* Server announcement presets.
* Current event overview.
* Dashboard notifications.
* A clear owner permission indicator.

Only add features that have a genuine purpose.

Do not turn the dashboard into an overwhelming collection of unnecessary buttons.

⸻

PART 14 — SECURITY AND SAFETY

This system has powerful permissions, so security is essential.

Requirements:

* Server-side permission checks for every action.
* Validate all remote arguments.
* Validate target players.
* Validate teleport destinations.
* Rate-limit sensitive commands.
* Prevent client-side privilege escalation.
* Prevent ordinary players from invoking owner actions.
* Avoid unrestricted code execution.
* Confirm destructive operations.
* Log meaningful actions.
* Avoid leaking private player information.

Do not assume that hiding the dashboard makes an action secure.

Every privileged operation must independently verify permissions on the server.

⸻

PART 15 — IMPLEMENTATION AND TESTING

Before implementation:

1. Inspect the current F4 admin panel.
2. Inspect existing owner configuration.
3. Verify both owners’ UserIds.
4. Inspect remote events and functions.
5. Inspect teleport and map systems.
6. Inspect player management systems.
7. Inspect session and game-mode handling.
8. Inspect existing UI conventions.
9. Identify reusable systems.

Then implement in stages.

Stage 1 — Permissions and foundations

* Verify owner IDs.
* Secure permissions.
* Audit remotes.
* Establish shared owner configuration.

Stage 2 — Dashboard redesign

* Rebuild or refine the interface.
* Add navigation.
* Add overview.
* Add responsive support.

Stage 3 — Teleports and player management

* Add player search.
* Add player teleports.
* Add location teleports.
* Add player actions.

Stage 4 — Server and event controls

* Add announcements.
* Add server information.
* Add event controls.
* Add supported management tools.

Stage 5 — Testing tools and commands

* Add safe testing functions.
* Add command interface.
* Add action history.

Stage 6 — Exclusive owner identity

* Add owner nameplate.
* Add owner visual effects.
* Add owner join notification.
* Verify exclusivity.

Stage 7 — Quality assurance

* Test both owner accounts.
* Test ordinary accounts.
* Test multiplayer.
* Test PC.
* Test mobile.
* Test controller.
* Test every privileged remote.

Do not implement everything in one rushed batch.

⸻

PART 16 — FINAL ACCEPTANCE CHECKLIST

Before calling the feature complete, verify:

* Both owners can open the dashboard.
* Both owners have identical permissions.
* No ordinary player can open or use owner functionality.
* Server-side permission checks work.
* Teleports work correctly.
* Location destinations are real.
* Player management works.
* Server announcements work.
* Testing tools call actual game systems.
* Destructive actions require confirmation.
* Action history works.
* Owner nameplates appear correctly.
* Owner nameplates cannot be spoofed.
* Owner join announcements work.
* F4 functionality is preserved or improved.
* Mobile and controller access works.
* Existing game modes remain functional.
* Player progression and saving are unaffected.

If any item cannot be tested, explicitly report that it remains unverified.

⸻

FINAL GOAL

I want SUPABURB to have an exceptional in-game owner management experience.

I want to be able to:

* Teleport around the entire game.
* Manage players.
* Inspect servers.
* Test encounters.
* Trigger supported events.
* Make announcements.
* Diagnose issues.
* Navigate the game easily.

And I want both owners to have an exclusive, incredibly shiny, unmistakable owner identity.

Make the dashboard genuinely useful, secure, polished and fully integrated into the actual game.

Do not sacrifice existing functionality to achieve this. Quality, reliability and security come first.
