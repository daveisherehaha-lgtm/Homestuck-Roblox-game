# Rig, rest pose and animation

## How a model is put together

Your `parts(pal)` function returns `groups, rootSize`. `assemble` in `Underlings.luau` does the rest:

```lua
local function assemble(kind, groups, size)
	local model = Instance.new("Model")
	model.Name = kind
	local root = Instance.new("Part")
	root.Name, root.Size, root.Transparency = "Root", size, 1
	root.Anchored, root.CanCollide, root.CanQuery, root.CanTouch = true, false, false, false
	root.Parent = model
	model.PrimaryPart = root
	for _, g in groups do
		local built = require(script.Parent.Carve)(g.shapes)
		if g.mat then built.body.Material = g.mat end -- how it takes the light: only where a sculpt asks
		for _, pair in { { built.body, built.offset }, { built.ink, built.inkOffset } } do
			local mp, off = pair[1], pair[2]
			if mp then
				mp.Anchored, mp.Name = false, g.name
				local m = Instance.new("Motor6D")
				m.Name, m.Part0, m.Part1 = g.name, root, mp
				m.C0, m.C1 = g.joint, CF(g.joint.Position - off)
				if g.parent then m:SetAttribute("Chain", g.parent) end
				m.Parent = mp
				mp.Parent = model
			end
		end
	end
	return model
end

local templates = {}
--[[ A new copy of an underling: kind (a key of KINDS: "imp", "jacknoir", "blackking"...), variant (any whole number from 1; picks which drawn one it
copies: imp 1 is the red one on the couch, ogre 1 is John's crude ogre). Root sits at the feet. ]]
function U.new(kind, variant)
	local k = KINDS[kind]
	variant = ((variant or 1) - 1) % #k.looks + 1
	local key = kind .. ":" .. variant
	if not templates[key] then
		local pal = k.looks[variant]
		templates[key] = assemble(kind, k.parts(pal))
		templates[key]:SetAttribute("Flip", pal.flip or 1)
	end
	local copy = templates[key]:Clone()
	U.animate(copy)
	return copy
end
```

- An invisible, anchored **Root** sits at the feet. Move it and the model follows.
- Each group becomes one body MeshPart and one ink MeshPart, each on a Motor6D named after the group. `C0` is the joint; the parent's name goes in an attribute called `Chain`.
- The finished model is a **template**, cached under `kind:variant` and cloned for each copy. So `parts` runs once for each look.
- `g.mat` sets the material of the body mesh in that group, and nothing else needs it.

Joint names are yours to choose, but most kinds use: `torso, head, armL/R, foreL/R, handL/R, legL/R, shinL/R, footL/R`, and `hips` for people. **L is the character's left, which is -X.** Keep these names if you want to reuse a pose function or `H.legs` and `H.arm`.

**Where the joint goes:** where the thing would really turn. The head turns at the neck, not at its middle. The torso turns at the waist (imp 1.1, Droog 4.6). An arm turns at the first point of its spline.

**What earns a group of its own:** whatever should move by itself or arrive late. The imp's four cap points, a rag, a tail, a hat that can jump. Everything else goes into the group it is fixed to, because every group costs two draw calls.

## The rest pose is the character

Pose functions return *turns away from the shape as you built it*. So:

- Build the attitude in. Lean, head tilt, elbow out, weight on one leg, hand in pocket. Then zero is already them.
- If you build them standing to attention and pose the attitude in code, it disappears in every state where the code does something else.
- Limbs start slightly bent. A straight limb has no elbow and pops when it bends.
- For somebody whose stance changes a lot (Bro), build a stance that shows the joints well, and pose from there.

## Signs

`A(x, y, z)` is `CFrame.Angles`. For a model facing -Z:

| Joint | Turn | What it does |
|---|---|---|
| arm, leg (hanging) | x **+** | swings **forward** |
| body, torso, head | x **+** | tips **back**; the head looks up |
| body, torso, head | x **-** | leans **forward**; the head looks down |
| knee (`shin`) | x **-** | bends the way a knee bends |
| elbow (`fore`) | x **+** | bends the way an elbow bends |
| arm | z = `side * out`, side -1 for L and +1 for R | moves **away** from the body |
| any | y **+** | turns towards the character's left |
| jaw | `A(-gape, 0, 0)` | opens |
| wing | `A(0, -side * sweep, side * lift)` | folds back, lifts |

Why + means two things: a hanging limb and an upright body are on opposite sides of their joints, and it is the same rotation. If a pose comes out backwards, it is nearly always this. Test one joint at a time.

The same signs hold for the players' R15 joints in `Poses.luau`: shoulders, hips and elbows bend with +x, knees with -x.

## The loop

```lua
RunService.PreRender:Connect(function(dt)
	dt = math.min(dt, 0.1)
	local cam, t = workspace.CurrentCamera.CFrame.Position, os.clock()
	for model, r in rigs do
		local root = model.PrimaryPart
		if not root or not model:IsDescendantOf(workspace) then continue end
		local pos = root.Position
		local v = r.lastPos and (Vector3.new(pos.X, 0, pos.Z) - Vector3.new(r.lastPos.X, 0, r.lastPos.Z)).Magnitude / dt or 0
		r.lastPos = pos
		r.speed += (math.min(v, 24) - r.speed) * math.min(1, dt * 8)
		if (pos - cam).Magnitude > 220 then continue end
		r.root, r.scale = root, model:GetScale() -- for people, who keep their feet where they put them (client/Human)
		local body, P = POSES[r.kind](r, dt, t)
		local s = r.scale -- poses are drawn at scale 1; ScaleTo has already scaled the parts and C1s
		body = body.Rotation + body.Position * s
		local world = {}
		for _, j in r.order do
			local q = P[j.name] or I
			if r.person and s ~= 1 then q = q.Rotation + q.Position * s end
			local c0 = (j.parent and world[j.parent] or body) * CF(j.at * s) * q
			world[j.name] = c0 * CF(-j.at * s)
			for _, m in j.motors do m.C0 = c0 end
		end
	end
end)
```

- One loop for all of them, before each frame. Beyond 220 studs from the camera they aren't posed.
- Your function gets `r` (the rig's memory), `dt` and `t`, and returns `body` (the whole model's offset from its root) and `P`, a table from joint name to CFrame.
- A joint you leave out of `P` stays at rest.
- Write poses at scale 1. The loop scales them.
- It **runs in Edit mode too.** A head that looks crooked in a screenshot may just be turning.

What is in `r`: `speed` (smoothed, 0 to 24), `phase` (yours to advance), `seed` (its own random number), `flip`, `springs`, `atkT` and `atkW` (when an attack began, and its wind-up in seconds), `hurtT`, `dieT`, `act`, `actT`, `actW` (a move started by `U.play`). Clear `atkT` and `hurtT` yourself when the move is over; leave `dieT`.

From outside: `U.new(kind, variant)`, `U.attack(model, windup)`, `U.hurt(model)`, `U.die(model)`, `U.play(model, name)`.

## Springs and easing

```lua
-- A damped spring per key, sub-stepped so a slow frame can't blow it up. Underdamped: it wobbles as it settles.
function spring(r, key, target, dt, k, c)
	local st = r.springs[key]
	if not st then st = { x = target, v = 0 } r.springs[key] = st end
	local n = math.ceil(dt * 240)
	local h = dt / n
	for _ = 1, n do
		st.v += (k * (target - st.x) - c * st.v) * h
		st.x += st.v * h
	end
	return st.x
end
function ease(x) x = math.clamp(x, 0, 1) return 1 - (1 - x) ^ 3 end
```

- `ease` is fast in, soft landing. Use it for wind-ups and recoveries.
- The strike itself is **not** eased: `(k - W) / 0.13`, straight. Easing a strike makes it a push.
- Springs with a low third number overshoot. That is the follow-through. Pairs in use: forearms 110, 7. Light cap points 70, 4 and 60, 3.5. The heavy swoop 55, 4.5. Stiff things (Bro's lean) 60, 9.
- Give a late part about 70% of its parent's swing as target. It sags *and* lags.

## Timing in use

| | Imp | Midnight Crew | Bro |
|---|---|---|---|
| full walk at speed | 9 | 10 | 7.5, run 15 |
| wind-up | `W`, from the server | same | same |
| strike | 0.13 s | 0.12 s | 0.09 s |
| back to normal by | W + 0.5 | W + 0.55 | W + 0.6 |
| hurt | 0.4 s | 0.35 s | 0.34 s |
| death | 0.7 s | 0.7 s | 0.42 s down, then the head drops |

**`W` belongs to the server.** It is the player's warning. Never shorten the picture of it, and never put the strike before `W`. Damage, speed and hitboxes aren't yours to change when you animate.

## What each state needs

- **Idle:** breath, a shift of weight, a look about, each on its own slow sine and offset by `r.seed`. Two sines whose speeds don't divide never visibly repeat.
- **Walk:** legs against arms, `±s`. The body bobs on `abs(cos)`, so twice a step. Lean *into* it (x negative). Who are they? The imp skips, the ogre rocks, the crew stride with straight backs, Lil Cal is hauled along on strings.
- **Attack:** wind-up that opens the silhouette (arms up and *out*), a strike that crosses the body, a recovery you can read.
- **Hurt:** to the extreme in the first 12% of the time, back over the rest.
- **Death:** ends in a shape lying *on* the floor. Look at it from the side for hats and heads through the ground, and keep it still after that. `Creatures.luau` clears the body away after about four seconds.
- **One thing nobody else does.** Lil Cal's head jumps from pose to pose and never eases, because a puppet's head would.

Write the movement down as a paragraph before writing any numbers. Every pose function in the source has one above it.

## People walk on their feet

A creature can get away with legs on a sine. A person who slides over the floor looks fake at once. `Human.luau` has:

- **`H.walk(r, dt, t, m)`** works out where both feet are from how the root really moved. A foot on the floor is held in the *world* until it is lifted. Starting, stopping, turning on the spot and shifting weight all come out of that. `m` is how this person walks: `walk`, `run` (speeds), `stride`, `lift`, `bob`, `sway`, `twist` (each `{ walking, running }`), `stance` and `track` (where the feet go standing and moving), `slack`, `step`.
- **`H.legs(r, P, body, feet, ankle, ball, knees)`** puts the legs on those feet. `body` and `P.hips` must be set first.
- **`H.arm(r, L, at, elbow, turn)`** and **`H.setArm(P, L, r1, r2, r3)`** send a hand to a place: "his hand goes to the peak of his cap" and not "shoulder 1.2, elbow 0.9".
- **`H.move(keys, k)`** plays a table of keys, `{ { time, { name = value, ... } }, ... }`, each name eased between its own keys, and says when it is over.
- **`H.glance(r, dt, t, who, wide)`** looks at things the way people do: hold, then flick.

Set `r.person = true` in the pose, so that the loop knows its values are places as well as turns.

What makes Bro read as a person, in order of effect: feet that stay put; the body stops before the clothes and the head get there first on a turn; the weight changes hip every few seconds; he looks at *you*; and he has three habits that nobody else has.

## Putting a new kind in the game

In `src/client/Underlings.luau`, next to the lines that already do it for `Exiles` or `Felt`:

1. Load it: `local Name = require(script.Parent.Name)(TALK)`, then `U.NAME = Name.looks`.
2. Shapes: `for kind, looks in U.NAME do KINDS[kind] = { parts = Name.parts[kind], looks = looks } end`
3. Motion: `for kind, pose in Name.pose do POSES[kind] = pose end`
4. If it has moves of its own, add it to the chain in `U.play`.

In `src/client/Creatures.luau`, if it is an enemy: `for kind, looks in U.NAME do LOOKS[kind] = looks end`. That builds it in the background after joining, and lays the sculpted body over the server's model. The server's model has the hitbox and the AI, with a `Kind` attribute that matches your kind's name. Its plain parts stay as the fallback where meshes aren't allowed.

Something that is only seen in one place (a Denizen, an ancestor) stays out of that queue and is built when somebody goes there.

What each enemy is on the server (health, damage, speed) is in `Content.luau` and `Enemies.luau`. That is a different job. Don't change it while sculpting.
