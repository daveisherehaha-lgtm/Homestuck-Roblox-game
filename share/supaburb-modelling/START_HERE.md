# Start here

This folder teaches your Claude to make models for SUPABURB the way ours are made: characters, creatures, people, maps, skies and props.

You don't need to read the rest. It is written for your Claude.

## Where to put it

1. Unzip `supaburb-modelling.zip`. You get a folder called `supaburb-modelling`.
2. Open the folder where your copy of the game is (the one with `src` and `CLAUDE.md` in it).
3. Go into `.claude`, then `skills`. If one of those isn't there, make it. The dot at the start of `.claude` matters. (On Windows the folder may be hidden: in File Explorer, View, then Show, then Hidden items.)
4. Put the `supaburb-modelling` folder in there. It should end up like this:

   `.claude/skills/supaburb-modelling/SKILL.md`

5. Close Claude Code and open it again in the game's folder, so that it finds the new skill.

## What to say to your Claude

The first time:

> Read the supaburb-modelling skill, all of it, including the references. Then tell me in a few sentences how we make models and what the rules are.

To make something:

> Use the supaburb-modelling skill. I want to work on [character]. Find the panels and measure them first, then show me your design notes before you write any code.

To fix something:

> Use the supaburb-modelling skill. Put [character] next to Jack Noir and the comic panels, grade it with the checklist, and tell me what's wrong, worst first.

## Good to know

- Your Claude needs **Roblox Studio** open and connected to it, or it can't look at what it made. Models made without looking come out bad.
- Ask to **see pictures**: the comic next to the model, from the front, the side and the back. Don't say yes to something you've only been told about.
- Do **one or two characters at a time**.
- If something looks wrong to you, say so in your own words ("his head's too big", "looks like plastic"). That is enough for Claude to work with.
- Characters that are already approved should be left alone unless you both decide otherwise.
- The files in the `code` folder are copies, there to be read. Don't put them into the game: the game's own files may be newer.
- Pull the newest version of the game before you start, so you don't both change the same file.
- If you want this folder saved in git, tell your Claude to add it with `git add -f`: the project ignores every folder called `references`, and this one has one.
