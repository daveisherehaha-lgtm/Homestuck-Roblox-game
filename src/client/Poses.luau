--[[ Procedural R15 posing layered on top of the default animations by offsetting each joint's Transform
(the Animator rewrites Transform every frame, so the offset never piles up; C0 is read-only on upgraded avatar joints).
Runs locally for every character, so everyone sees idles, swings and showcase poses.
shortcut: code-driven poses instead of authored animations; swap in uploaded animations when you have them. ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Poses = {}
local A = CFrame.Angles
local I = CFrame.identity
local JOINTS = { Root = "LowerTorso", Waist = "UpperTorso", Neck = "Head", RightShoulder = "RightUpperArm", LeftShoulder = "LeftUpperArm",
	RightElbow = "RightLowerArm", LeftElbow = "LeftLowerArm", RightHip = "RightUpperLeg", LeftHip = "LeftUpperLeg",
	RightKnee = "RightLowerLeg", LeftKnee = "LeftLowerLeg", RightAnkle = "RightFoot", LeftAnkle = "LeftFoot" }

-- Signs: +X swings a limb forward but leans the spine BACK; knees bend with -X, elbows with +X.
-- Bent legs that keep the feet planted: the hips drop by about what the folded legs lose in height.
local function squat(p, a, split)
	split = split or 0
	p.Root = CFrame.new(0, -(1 - math.cos(a)) * 1.9, 0) * (p.Root or I)
	p.RightHip, p.LeftHip = A(a + split, 0, 0), A(a - split, 0, 0)
	p.RightKnee, p.LeftKnee = A(-2 * a, 0, 0), A(-2 * a, 0, 0)
	p.RightAnkle, p.LeftAnkle = A(a - split, 0, 0), A(a + split, 0, 0)
	return p
end

local P = {
	-- Clips are lists of { progress, joints }: anticipation, strike, follow-through, recover.
	light1 = { { 0, {} }, { 0.12, { RightShoulder = A(0.6, 0, 1.1), RightElbow = A(1.2, 0, 0), Waist = A(0, -0.6, 0) } },
		{ 0.38, squat({ RightShoulder = A(1.7, 0, -0.7), RightElbow = A(0.1, 0, 0), LeftShoulder = A(-0.5, 0, -0.3), Waist = A(-0.2, 0.7, 0) }, 0.25, 0.35) },
		{ 0.6, squat({ RightShoulder = A(1.3, 0, -1.0), Waist = A(-0.15, 0.8, 0) }, 0.2, 0.3) }, { 1, {} } },
	light2 = { { 0, {} }, { 0.12, { RightShoulder = A(1.4, 0, -1.0), RightElbow = A(0.9, 0, 0), Waist = A(0, 0.8, 0) } },
		{ 0.38, squat({ RightShoulder = A(1.6, 0, 1.2), LeftShoulder = A(0.7, 0, 0.4), Waist = A(-0.15, -0.8, 0) }, 0.25, -0.35) },
		{ 0.6, squat({ RightShoulder = A(1.1, 0, 1.4), Waist = A(-0.1, -0.9, 0) }, 0.2, -0.3) }, { 1, {} } },
	light3 = { { 0, {} }, { 0.16, { RightShoulder = A(3.0, 0, 0.1), LeftShoulder = A(2.8, 0, -0.1), RightElbow = A(0.8, 0, 0), Waist = A(0.35, 0, 0), Root = CFrame.new(0, 0.5, 0) } },
		{ 0.42, squat({ RightShoulder = A(0.9, 0, -0.1), LeftShoulder = A(0.9, 0, 0.1), Waist = A(-0.6, 0, 0), Neck = A(0.3, 0, 0) }, 0.6, 0.25) },
		{ 0.65, squat({ RightShoulder = A(0.7, 0, 0), LeftShoulder = A(0.7, 0, 0), Waist = A(-0.5, 0, 0), Neck = A(0.25, 0, 0) }, 0.5, 0.2) }, { 1, {} } },
	heavy = { { 0, {} }, { 0.28, squat({ RightShoulder = A(2.6, 0, 0.9), RightElbow = A(1.3, 0, 0), LeftShoulder = A(1.2, 0, 0.4), Waist = A(0.3, -1.0, 0) }, 0.35, -0.3) },
		{ 0.42, squat({ RightShoulder = A(1.0, 0, -0.7), LeftShoulder = A(-0.6, 0, -0.5), Waist = A(-0.55, 0.9, 0), Neck = A(0.2, -0.4, 0) }, 0.6, 0.45) },
		{ 0.7, squat({ RightShoulder = A(0.7, 0, -0.9), LeftShoulder = A(-0.5, 0, -0.4), Waist = A(-0.5, 1.0, 0), Neck = A(0.2, -0.4, 0) }, 0.55, 0.4) }, { 1, {} } },
	-- spears, rifles and needles drive forward instead of swinging
	thrust1 = { { 0, {} }, { 0.14, squat({ RightShoulder = A(0.3, 0, 0.4), RightElbow = A(1.9, 0, 0), LeftShoulder = A(1.1, 0, 0.1), Waist = A(0, -0.7, 0) }, 0.2, -0.2) },
		{ 0.36, squat({ RightShoulder = A(1.65, 0, -0.1), LeftShoulder = A(-0.7, 0, -0.4), Waist = A(-0.25, 0.7, 0), Neck = A(0.15, -0.4, 0) }, 0.4, 0.5) },
		{ 0.6, squat({ RightShoulder = A(1.5, 0, -0.1), LeftShoulder = A(-0.5, 0, -0.3), Waist = A(-0.2, 0.6, 0), Neck = A(0.1, -0.3, 0) }, 0.35, 0.4) }, { 1, {} } },
	thrust2 = { { 0, {} }, { 0.14, { RightShoulder = A(2.4, 0, 0.5), RightElbow = A(1.5, 0, 0), LeftShoulder = A(0.9, 0, 0.2), Waist = A(0.2, -0.5, 0) } },
		{ 0.36, squat({ RightShoulder = A(1.2, 0, 0), LeftShoulder = A(-0.6, 0, -0.5), Waist = A(-0.45, 0.5, 0), Neck = A(0.3, -0.2, 0) }, 0.35, -0.45) },
		{ 0.6, squat({ RightShoulder = A(1.1, 0, 0), LeftShoulder = A(-0.5, 0, -0.4), Waist = A(-0.35, 0.5, 0), Neck = A(0.2, -0.2, 0) }, 0.3, -0.4) }, { 1, {} } },
	thrust3 = { { 0, {} }, { 0.26, squat({ RightShoulder = A(0.2, 0, 0.5), LeftShoulder = A(0.5, 0, 0.3), RightElbow = A(2.0, 0, 0), LeftElbow = A(1.6, 0, 0), Waist = A(-0.2, -1.0, 0) }, 0.6, -0.3) },
		{ 0.42, squat({ Root = CFrame.new(0, 0.2, -0.9), RightShoulder = A(1.7, 0, 0), LeftShoulder = A(1.6, 0, 0.3), Waist = A(-0.35, 0.3, 0), Neck = A(0.25, 0, 0) }, 0.45, 0.75) },
		{ 0.7, squat({ Root = CFrame.new(0, 0.1, -0.7), RightShoulder = A(1.6, 0, 0), LeftShoulder = A(1.4, 0, 0.3), Waist = A(-0.3, 0.3, 0), Neck = A(0.2, 0, 0) }, 0.4, 0.65) }, { 1, {} } },
	-- a full turn with the weapon out
	spin = { { 0, {} }, { 0.16, squat({ Root = A(0, -0.6, 0), RightShoulder = A(0.9, 0, -1.0), LeftShoulder = A(0.4, 0, 0.5), Waist = A(0, 0.6, 0) }, 0.4, 0.2) },
		{ 0.32, squat({ Root = A(0, 1.5, 0), RightShoulder = A(0.5, 0, 1.5), LeftShoulder = A(0.2, 0, -1.2), Waist = A(-0.2, 0, 0) }, 0.45, 0.35) },
		{ 0.48, squat({ Root = A(0, 3.5, 0), RightShoulder = A(0.5, 0, 1.6), LeftShoulder = A(0.2, 0, -1.3), Waist = A(-0.2, 0, 0) }, 0.4, 0.35) },
		{ 0.64, squat({ Root = A(0, 5.4, 0), RightShoulder = A(0.6, 0, 1.4), LeftShoulder = A(0.2, 0, -1.0), Waist = A(-0.15, 0, 0) }, 0.35, 0.3) },
		{ 0.78, squat({ Root = A(0, 6.28, 0), RightShoulder = A(0.8, 0, 0.8), LeftShoulder = A(0.2, 0, -0.5) }, 0.3, 0.2) }, { 1, {} } },
	-- two-handed rakes
	claw1 = { { 0, {} }, { 0.12, { RightShoulder = A(2.2, 0, 1.0), RightElbow = A(0.8, 0, 0), LeftShoulder = A(0.2, 0, -0.5), Waist = A(0.1, -0.7, 0) } },
		{ 0.36, squat({ RightShoulder = A(0.9, 0, -0.9), LeftShoulder = A(-0.6, 0, -0.6), Waist = A(-0.45, 0.8, 0), Neck = A(0.3, -0.4, 0) }, 0.5, 0.4) }, { 0.6, squat({ RightShoulder = A(0.7, 0, -0.9), Waist = A(-0.35, 0.8, 0) }, 0.4, 0.3) }, { 1, {} } },
	claw2 = { { 0, {} }, { 0.12, { LeftShoulder = A(2.2, 0, -1.0), LeftElbow = A(0.8, 0, 0), RightShoulder = A(0.2, 0, 0.5), Waist = A(0.1, 0.7, 0) } },
		{ 0.36, squat({ LeftShoulder = A(0.9, 0, 0.9), RightShoulder = A(-0.6, 0, 0.6), Waist = A(-0.45, -0.8, 0), Neck = A(0.3, 0.4, 0) }, 0.5, -0.4) }, { 0.6, squat({ LeftShoulder = A(0.7, 0, 0.9), Waist = A(-0.35, -0.8, 0) }, 0.4, -0.3) }, { 1, {} } },
	claw3 = { { 0, {} }, { 0.18, squat({ RightShoulder = A(2.4, 0, 1.2), LeftShoulder = A(2.4, 0, -1.2), RightElbow = A(0.9, 0, 0), LeftElbow = A(0.9, 0, 0), Waist = A(0.4, 0, 0) }, 0.3) },
		{ 0.42, squat({ Root = CFrame.new(0, 0, -0.6), RightShoulder = A(1.0, 0, -0.8), LeftShoulder = A(1.0, 0, 0.8), Waist = A(-0.65, 0, 0), Neck = A(0.5, 0, 0) }, 0.65, 0.3) },
		{ 0.66, squat({ RightShoulder = A(0.8, 0, -0.8), LeftShoulder = A(0.8, 0, 0.8), Waist = A(-0.5, 0, 0), Neck = A(0.4, 0, 0) }, 0.5, 0.25) }, { 1, {} } },
	-- casting: what the body does depends on what the ability does
	cast_slam = { { 0, {} }, { 0.28, { Root = CFrame.new(0, 0.7, 0), RightShoulder = A(3.0, 0, 0.2), LeftShoulder = A(3.0, 0, -0.2), Waist = A(0.4, 0, 0), Neck = A(0.2, 0, 0), RightKnee = A(-1.2, 0, 0), LeftKnee = A(-0.8, 0, 0) } },
		{ 0.5, squat({ RightShoulder = A(0.6, 0, 0.1), LeftShoulder = A(0.6, 0, -0.1), Waist = A(-0.75, 0, 0), Neck = A(0.4, 0, 0) }, 0.85, 0.25) },
		{ 0.75, squat({ RightShoulder = A(0.5, 0, 0.1), LeftShoulder = A(0.5, 0, -0.1), Waist = A(-0.6, 0, 0), Neck = A(0.4, 0, 0) }, 0.7, 0.2) }, { 1, {} } },
	cast_raise = { { 0, {} }, { 0.22, squat({ RightShoulder = A(0.7, 0, -0.5), LeftShoulder = A(0.7, 0, 0.5), RightElbow = A(1.7, 0, 0), LeftElbow = A(1.7, 0, 0), Waist = A(-0.3, 0, 0), Neck = A(-0.25, 0, 0) }, 0.45) },
		{ 0.5, { RightShoulder = A(2.8, 0, 0.5), LeftShoulder = A(2.8, 0, -0.5), Waist = A(0.25, 0, 0), Neck = A(0.4, 0, 0), RightHip = A(-0.15, 0, 0) } },
		{ 0.78, { RightShoulder = A(2.6, 0, 0.7), LeftShoulder = A(2.6, 0, -0.7), Waist = A(0.2, 0, 0), Neck = A(0.3, 0, 0) } }, { 1, {} } },
	cast_sweep = { { 0, {} }, { 0.2, { RightShoulder = A(1.3, 0, -1.2), RightElbow = A(0.9, 0, 0), LeftShoulder = A(0.3, 0, -0.4), Waist = A(0, 0.8, 0) } },
		{ 0.45, squat({ RightShoulder = A(1.6, 0, 0.8), LeftShoulder = A(-0.3, 0, -0.6), Waist = A(-0.1, -0.6, 0), Neck = A(0, 0.4, 0) }, 0.25, 0.4) },
		{ 0.75, squat({ RightShoulder = A(1.6, 0, 0.6), LeftShoulder = A(-0.2, 0, -0.5), Waist = A(-0.1, -0.5, 0), Neck = A(0, 0.3, 0) }, 0.2, 0.35) }, { 1, {} } },
	cast_lunge = { { 0, {} }, { 0.15, squat({ Waist = A(-0.5, -0.5, 0), RightShoulder = A(-0.7, 0, 0.3), LeftShoulder = A(0.9, 0, 0) }, 0.7, 0.3) },
		{ 0.4, { Root = A(-0.6, 0, 0), Waist = A(-0.3, 0.4, 0), Neck = A(0.7, 0, 0), RightShoulder = A(1.9, 0, 0), LeftShoulder = A(-0.9, 0, -0.3), RightHip = A(0.9, 0, 0), RightKnee = A(-1.0, 0, 0), LeftHip = A(-0.6, 0, 0) } },
		{ 0.7, squat({ Waist = A(-0.5, 0.3, 0), Neck = A(0.4, 0, 0), RightShoulder = A(1.2, 0, -0.4), LeftShoulder = A(-0.6, 0, -0.3) }, 0.6, 0.5) }, { 1, {} } },
	rise = { RightHip = A(0.9, 0, 0), RightKnee = A(-1.3, 0, 0), LeftKnee = A(-0.3, 0, 0), RightShoulder = A(-0.4, 0, 0.5), LeftShoulder = A(0.6, 0, -0.4), Waist = A(-0.12, 0, 0) },
	fall = { RightShoulder = A(1.0, 0, 1.0), LeftShoulder = A(1.0, 0, -1.0), RightHip = A(0.35, 0, 0), LeftHip = A(-0.2, 0, 0), RightKnee = A(-0.5, 0, 0), LeftKnee = A(-0.5, 0, 0), Waist = A(-0.15, 0, 0), Neck = A(-0.2, 0, 0) },
	cast = { { 0, {} }, { 0.2, squat({ RightShoulder = A(0.4, 0, 0.5), LeftShoulder = A(0.4, 0, -0.5), RightElbow = A(1.9, 0, 0), LeftElbow = A(1.9, 0, 0), Waist = A(0.15, 0, 0) }, 0.3) },
		{ 0.45, { RightShoulder = A(1.6, 0, 0.1), LeftShoulder = A(1.6, 0, -0.1), Waist = A(-0.25, 0, 0), Neck = A(0.2, 0, 0), RightHip = A(0.35, 0, 0), LeftHip = A(-0.35, 0, 0) } },
		{ 0.7, { RightShoulder = A(1.5, 0, 0.2), LeftShoulder = A(1.5, 0, -0.2), Waist = A(-0.2, 0, 0) } }, { 1, {} } },
	ult = { { 0, {} }, { 0.3, squat({ RightShoulder = A(0.9, 0, -0.5), LeftShoulder = A(0.9, 0, 0.5), RightElbow = A(1.8, 0, 0), LeftElbow = A(1.8, 0, 0), Waist = A(-0.5, 0, 0), Neck = A(-0.3, 0, 0) }, 0.7) },
		{ 0.55, { RightShoulder = A(2.7, 0, 0.7), LeftShoulder = A(2.7, 0, -0.7), Neck = A(0.5, 0, 0), Waist = A(0.3, 0, 0), Root = CFrame.new(0, 0.8, 0), RightKnee = A(-0.8, 0, 0), LeftHip = A(-0.2, 0, 0) } },
		{ 0.8, { RightShoulder = A(2.5, 0, 0.9), LeftShoulder = A(2.5, 0, -0.9), Neck = A(0.4, 0, 0), Waist = A(0.25, 0, 0), Root = CFrame.new(0, 0.6, 0), RightKnee = A(-0.7, 0, 0) } }, { 1, {} } },
	dodge = { { 0, {} }, { 0.3, squat({ Root = A(-0.5, 0, 0), Waist = A(-0.5, 0, 0), Neck = A(0.6, 0, 0), RightShoulder = A(-0.9, 0, 0.3), LeftShoulder = A(-0.9, 0, -0.3) }, 0.8, 0.5) },
		{ 0.6, squat({ Root = A(-0.4, 0, 0), Waist = A(-0.4, 0, 0), Neck = A(0.5, 0, 0), RightShoulder = A(-0.8, 0, 0.3), LeftShoulder = A(-0.8, 0, -0.3) }, 0.6, 0.4) }, { 1, {} } },
	hurt = { { 0, {} }, { 0.2, { Waist = A(0.35, 0.3, 0), Neck = A(-0.4, -0.2, 0), RightShoulder = A(0.7, 0, 0.6), LeftShoulder = A(0.5, 0, -0.7), RightHip = A(-0.3, 0, 0) } }, { 1, {} } },
	land = { { 0, {} }, { 0.25, squat({ Waist = A(-0.3, 0, 0), Neck = A(0.2, 0, 0), RightShoulder = A(0.2, 0, 0.5), LeftShoulder = A(0.2, 0, -0.5) }, 0.55) }, { 1, {} } },
	arrive = { { 0, {} }, { 0.1, squat({ Waist = A(-0.7, 0, 0), Neck = A(-0.3, 0, 0), RightShoulder = A(1.0, 0, 0), LeftShoulder = A(-0.8, 0, -0.5) }, 1.0, 0.3) },
		{ 0.45, squat({ Waist = A(-0.6, 0, 0), Neck = A(0.3, 0, 0), RightShoulder = A(0.9, 0, 0), LeftShoulder = A(-0.7, 0, -0.5) }, 0.95, 0.3) },
		{ 0.75, { Waist = A(0.1, 0, 0), Neck = A(0.1, 0, 0), RightShoulder = A(0.1, 0, 0.3), LeftShoulder = A(0.1, 0, -0.3) } }, { 1, {} } },
	win = { { 0, {} }, { 0.15, squat({ Waist = A(-0.4, 0, 0), RightShoulder = A(-0.5, 0, 0.2), LeftShoulder = A(-0.5, 0, -0.2) }, 0.7) },
		{ 0.3, { Root = CFrame.new(0, 1.2, 0), RightShoulder = A(3.0, 0, 0.2), LeftShoulder = A(0.4, 0, -0.8), LeftElbow = A(1.6, 0, 0), Neck = A(0.4, 0, 0), RightKnee = A(-1.4, 0, 0), LeftKnee = A(-0.6, 0, 0) } },
		{ 0.42, squat({ RightShoulder = A(2.8, 0, 0.2), LeftShoulder = A(0.3, 0, -0.6), LeftElbow = A(1.6, 0, 0), Neck = A(0.2, 0, 0) }, 0.45) },
		{ 0.85, { RightShoulder = A(2.9, 0, 0.25), LeftShoulder = A(0.2, 0, -0.5), LeftElbow = A(1.7, 0, 0), Neck = A(0.3, 0.2, 0), Waist = A(0.12, 0, 0) } }, { 1, {} } },
	-- guns (server/Combat GUN): the arm comes up along the barrel, kicks, and settles; a reload looks down at the gun
	shot_r = { { 0, {} }, { 0.15, { RightShoulder = A(1.85, 0, 0), Neck = A(0.05, 0.1, 0) } }, { 0.5, { RightShoulder = A(1.57, 0, 0) } }, { 1, {} } },
	shot_l = { { 0, {} }, { 0.15, { LeftShoulder = A(1.85, 0, 0), Neck = A(0.05, -0.1, 0) } }, { 0.5, { LeftShoulder = A(1.57, 0, 0) } }, { 1, {} } },
	shot_rifle = { { 0, {} }, { 0.15, { RightShoulder = A(1.85, 0, 0.15), LeftShoulder = A(1.75, 0, -0.7), Waist = A(-0.1, -0.25, 0), Neck = A(0.05, 0.25, 0) } },
		{ 0.5, { RightShoulder = A(1.57, 0, 0.15), LeftShoulder = A(1.5, 0, -0.7), Waist = A(0, -0.25, 0), Neck = A(0.05, 0.25, 0) } }, { 1, {} } },
	shot_heavy = { { 0, {} }, { 0.35, squat({ RightShoulder = A(1.57, 0, 0.1), LeftShoulder = A(1.5, 0, -0.5), Waist = A(0, -0.2, 0) }, 0.3) },
		{ 0.48, squat({ RightShoulder = A(2.0, 0, 0.1), LeftShoulder = A(1.9, 0, -0.5), Waist = A(-0.15, -0.2, 0) }, 0.36) }, { 1, {} } },
	reload = { { 0, {} }, { 0.25, { RightShoulder = A(0.9, 0, 0.4), RightElbow = A(1.2, 0, 0), LeftShoulder = A(1.0, 0, -0.6), LeftElbow = A(1.0, 0, 0), Neck = A(-0.4, 0, 0) } },
		{ 0.65, { RightShoulder = A(1.0, 0, 0.5), RightElbow = A(1.3, 0, 0), LeftShoulder = A(0.7, 0, -0.3), LeftElbow = A(1.4, 0, 0), Neck = A(-0.4, 0, 0) } }, { 1, {} } },
	-- unlockable emotes (shared/Progress emotes)
	emote_glub = { { 0, {} }, { 0.15, squat({ RightShoulder = A(0.3, 0, 0.6), LeftShoulder = A(0.3, 0, -0.6) }, 0.6) },
		{ 0.3, { Root = CFrame.new(0, 1.1, 0), RightShoulder = A(0.2, 0, 1.2), LeftShoulder = A(0.2, 0, -1.2), Neck = A(-0.3, 0, 0) } },
		{ 0.45, squat({ RightShoulder = A(0.3, 0, 0.6), LeftShoulder = A(0.3, 0, -0.6) }, 0.5) },
		{ 0.6, { Root = CFrame.new(0, 0.9, 0), RightShoulder = A(0.2, 0, 1.2), LeftShoulder = A(0.2, 0, -1.2), Neck = A(-0.3, 0, 0) } },
		{ 0.78, squat({}, 0.35) }, { 1, {} } },
	emote_lamp = { { 0, {} }, { 0.25, { RightShoulder = A(2.9, 0, 0.15), RightElbow = A(0.2, 0, 0), Neck = A(0.45, 0, 0), Waist = A(-0.15, 0, 0) } },
		{ 0.8, { RightShoulder = A(3.0, 0, 0.1), RightElbow = A(0.1, 0, 0), LeftShoulder = A(0.3, 0, -0.3), Neck = A(0.5, 0.15, 0), Waist = A(-0.2, 0, 0) } }, { 1, {} } },
	emote_deal = { { 0, {} }, { 0.2, { Waist = A(0.35, 0, 0), RightShoulder = A(1.4, 0, -0.2), RightElbow = A(0.3, 0, 0), LeftShoulder = A(0.1, 0, -0.2), Neck = A(-0.15, 0, 0) } },
		{ 0.65, { Waist = A(0.4, 0, 0), RightShoulder = A(1.5, 0, -0.25), RightElbow = A(0.25, 0, 0), LeftShoulder = A(-0.3, 0, -0.1), Neck = A(-0.1, 0.2, 0) } }, { 1, {} } },
	emote_dream = { { 0, {} }, { 0.3, { Root = CFrame.new(0, 1.4, 0), RightShoulder = A(1.4, 0, 0.6), LeftShoulder = A(1.4, 0, -0.6), Neck = A(-0.35, 0, 0), Waist = A(-0.2, 0, 0), RightKnee = A(-0.5, 0, 0), LeftKnee = A(-0.2, 0, 0) } },
		{ 0.8, { Root = CFrame.new(0, 1.8, 0), RightShoulder = A(1.5, 0, 0.7), LeftShoulder = A(1.5, 0, -0.7), Neck = A(-0.4, 0.2, 0), Waist = A(-0.2, 0, 0), RightKnee = A(-0.6, 0, 0), LeftKnee = A(-0.3, 0, 0) } }, { 1, {} } },
	emote_encore = { { 0, {} }, { 0.18, { RightShoulder = A(2.7, 0, 0.7), LeftShoulder = A(2.7, 0, -0.7), Neck = A(0.3, 0, 0), Waist = A(0.12, 0, 0) } },
		{ 0.45, { Waist = A(-1.05, 0, 0), RightShoulder = A(0.5, 0, -0.9), RightElbow = A(1.5, 0, 0), LeftShoulder = A(-0.5, 0, -0.5), Neck = A(-0.35, 0, 0) } },
		{ 0.72, { Waist = A(-1.1, 0, 0), RightShoulder = A(0.5, 0, -0.95), RightElbow = A(1.55, 0, 0), LeftShoulder = A(-0.6, 0, -0.55), Neck = A(-0.4, 0, 0) } }, { 1, {} } },
	emote_star = (function() -- three of them
		local down, up = squat({ RightShoulder = A(0, 0, 0.15), LeftShoulder = A(0, 0, -0.15) }, 0.45), { Root = CFrame.new(0, 1.2, 0), RightShoulder = A(0, 0, 2.3), LeftShoulder = A(0, 0, -2.3), RightHip = A(0, 0, 0.45), LeftHip = A(0, 0, -0.45), Neck = A(0.15, 0, 0) }
		return { { 0, {} }, { 0.08, down }, { 0.2, up }, { 0.34, down }, { 0.48, up }, { 0.62, down }, { 0.76, up }, { 0.9, squat({}, 0.3) }, { 1, {} } }
	end)(),
	emote_pushup = (function() -- four of them, on hands and toes
		local function at(y, tilt, bend) return { Root = CFrame.new(0, y, 0) * A(tilt, 0, 0), RightShoulder = A(1.5 - bend * 0.9, 0, 0.12 + bend * 0.3), LeftShoulder = A(1.5 - bend * 0.9, 0, -0.12 - bend * 0.3), RightElbow = A(bend * 1.5, 0, 0), LeftElbow = A(bend * 1.5, 0, 0), Neck = A(0.45, 0, 0),
			RightAnkle = A(-0.9, 0, 0), LeftAnkle = A(-0.9, 0, 0) } end
		local hi, lo = at(-1.35, -1.25, 0), at(-2.05, -1.42, 1)
		return { { 0, {} }, { 0.1, squat({ RightShoulder = A(1, 0, 0), LeftShoulder = A(1, 0, 0), Waist = A(-0.5, 0, 0) }, 0.8) }, { 0.2, hi }, { 0.29, lo }, { 0.38, hi }, { 0.47, lo }, { 0.56, hi }, { 0.65, lo }, { 0.74, hi }, { 0.8, lo }, { 0.86, hi },
			{ 0.93, squat({ RightShoulder = A(1, 0, 0), LeftShoulder = A(1, 0, 0), Waist = A(-0.5, 0, 0) }, 0.8) }, { 1, {} } }
	end)(),
	emote_salute = { { 0, {} }, { 0.18, { RightShoulder = A(1.55, 0, 0.75), RightElbow = A(2.15, 0, 0), Waist = A(0.08, 0, 0), Neck = A(0.08, 0, 0) } }, { 0.75, { RightShoulder = A(1.55, 0, 0.75), RightElbow = A(2.15, 0, 0), Waist = A(0.08, 0, 0), Neck = A(0.08, 0, 0) } },
		{ 0.86, { RightShoulder = A(1.6, 0, 0.5), RightElbow = A(0.7, 0, 0) } }, { 1, {} } },
	emote_shrug = { { 0, {} }, { 0.25, { RightShoulder = A(0.35, 0, 0.55), LeftShoulder = A(0.35, 0, -0.55), RightElbow = A(1.5, 0, 0), LeftElbow = A(1.5, 0, 0), Neck = A(0.05, 0, 0.28), Waist = A(0.06, 0, 0) } },
		{ 0.7, { RightShoulder = A(0.4, 0, 0.65), LeftShoulder = A(0.4, 0, -0.65), RightElbow = A(1.6, 0, 0), LeftElbow = A(1.6, 0, 0), Neck = A(0.05, 0.1, 0.32), Waist = A(0.06, 0, 0) } }, { 1, {} } },
	emote_twirl = (function() -- twice round on one toe
		local out = { { 0, {} }, { 0.08, squat({ Root = A(0, -0.5, 0), RightShoulder = A(0.3, 0, 1.1), LeftShoulder = A(0.3, 0, -1.1) }, 0.3) } }
		for i = 0, 8 do table.insert(out, { 0.16 + i * 0.085, { Root = CFrame.new(0, 0.25, 0) * A(0, i * math.pi / 2, 0), RightShoulder = A(2.9, 0, 0.25), LeftShoulder = A(2.9, 0, -0.25), RightElbow = A(0.5, 0, 0), LeftElbow = A(0.5, 0, 0), RightHip = A(0.9, 0, 0), RightKnee = A(-1.7, 0, 0) } }) end
		table.insert(out, { 1, {} })
		return out
	end)(),
	emote_sit = (function()
		local function at(n) return { Root = CFrame.new(0, -2, 0) * A(0.12, 0, 0), RightHip = A(1.5, 0, 0.25), LeftHip = A(1.75, 0, -0.1), RightKnee = A(-0.15, 0, 0), LeftKnee = A(-0.9, 0, 0), RightShoulder = A(-0.55, 0, 0.3), LeftShoulder = A(-0.55, 0, -0.3), Neck = A(0.05, n, 0) } end
		return { { 0, {} }, { 0.04, squat({ Waist = A(-0.4, 0, 0) }, 0.8) }, { 0.09, at(0) }, { 0.35, at(0.4) }, { 0.6, at(-0.35) }, { 0.93, at(0) }, { 0.965, squat({ Waist = A(-0.4, 0, 0) }, 0.8) }, { 1, {} } }
	end)(),
	-- big humanoid foes: the strike key sits at 0.7, where the server lands the hit
	foe_strike = { { 0, {} }, { 0.5, squat({ RightShoulder = A(2.8, 0, 0.6), RightElbow = A(0.9, 0, 0), LeftShoulder = A(1.0, 0, 0.3), Waist = A(0.4, -0.7, 0) }, 0.3, -0.25) },
		{ 0.62, squat({ RightShoulder = A(3.0, 0, 0.6), RightElbow = A(1.1, 0, 0), LeftShoulder = A(1.1, 0, 0.3), Waist = A(0.5, -0.8, 0) }, 0.35, -0.25) },
		{ 0.7, squat({ RightShoulder = A(0.8, 0, -0.4), LeftShoulder = A(-0.6, 0, -0.4), Waist = A(-0.7, 0.6, 0), Neck = A(0.3, 0, 0) }, 0.65, 0.35) },
		{ 0.85, squat({ RightShoulder = A(0.7, 0, -0.4), LeftShoulder = A(-0.5, 0, -0.4), Waist = A(-0.6, 0.6, 0), Neck = A(0.3, 0, 0) }, 0.55, 0.3) }, { 1, {} } },
	foe_reveal = { { 0, squat({ Waist = A(-0.6, 0, 0), Neck = A(-0.5, 0, 0) }, 0.6) }, { 0.35, squat({ Waist = A(-0.6, 0, 0), Neck = A(-0.5, 0, 0) }, 0.6) },
		{ 0.6, { Waist = A(0.3, 0, 0), Neck = A(-0.1, 0, 0), RightShoulder = A(0.5, 0, 1.3), LeftShoulder = A(0.5, 0, -1.3) } },
		{ 0.85, { Waist = A(0.2, 0, 0), Neck = A(-0.15, 0, 0), RightShoulder = A(0.4, 0, 1.0), LeftShoulder = A(0.4, 0, -1.0) } }, { 1, {} } },
	block = { RightShoulder = A(1.5, 0, -1.1), LeftShoulder = A(1.5, 0, 1.1), RightElbow = A(0.6, 0, 0), LeftElbow = A(0.6, 0, 0), Waist = A(-0.15, 0, 0), RightHip = A(0.3, 0, 0), LeftHip = A(-0.3, 0, 0) },
	fly = { RightShoulder = A(-0.3, 0, 0.4), LeftShoulder = A(-0.3, 0, -0.4), Waist = A(-0.25, 0, 0), RightHip = A(-0.15, 0, 0), RightKnee = A(-0.7, 0, 0), LeftKnee = A(-0.2, 0, 0) },
	show_bouncy = { RightShoulder = A(2.9, 0, 0.2), Neck = A(0.2, 0, 0) },
	show_cool = { RightShoulder = A(1.3, 0, -1.2), LeftShoulder = A(1.3, 0, 1.2), Neck = A(0, 0.35, 0) },
	show_prim = { RightShoulder = A(0.4, 0, -0.4), LeftShoulder = A(0.4, 0, 0.4), Neck = A(-0.1, 0.2, 0) },
	show_slouch = { Waist = A(-0.3, 0, 0), Neck = A(-0.15, 0, 0), RightShoulder = A(0.2, 0, 0.3) },
	show_smug = { RightShoulder = A(0, 0, 0.7), Neck = A(-0.2, 0.3, 0), Waist = A(0, 0.2, 0) },
	show_sway = { Waist = A(0, 0, 0.25), Neck = A(0, 0, -0.3), LeftShoulder = A(2.4, 0, -0.3) },
	show_crouch = squat({ Waist = A(-0.5, 0, 0), RightShoulder = A(1.2, 0, 0), LeftShoulder = A(1.2, 0, 0), Neck = A(0.4, 0, 0) }, 0.6),
	show_rigid = { RightShoulder = A(0, 0, 0.35), LeftShoulder = A(0, 0, -0.35), Neck = A(-0.1, 0, 0) },
	show_gentle = { RightShoulder = A(0.3, 0, 0.2), LeftShoulder = A(0.3, 0, -0.2), Neck = A(0.15, 0, 0.1) },
	show_sniff = { Neck = A(-0.3, 0.4, 0), RightShoulder = A(1.4, 0, 0) },
	-- transformation beats
	t_raise = { RightShoulder = A(3.0, 0, 0.1), Waist = A(-0.2, 0, 0), Neck = A(0.35, 0, 0) },
	t_slam = squat({ RightShoulder = A(0.9, 0, 0), LeftShoulder = A(0.6, 0, 0), Waist = A(-0.55, 0, 0), Neck = A(0.2, 0, 0) }, 0.55, 0.25),
	t_wind = { RightShoulder = A(0.2, 0, 1.4), LeftShoulder = A(0.2, 0, -1.4), Waist = A(0, 0.4, 0), Neck = A(0.25, 0, 0) },
	t_slashL = { RightShoulder = A(1.6, 0, -1.2), Waist = A(0, 0.8, 0) },
	t_slashR = { RightShoulder = A(1.4, 0, 1.4), Waist = A(0, -0.9, 0) },
	t_draw = { RightShoulder = A(0.4, 0, -0.9), LeftShoulder = A(0.5, 0, 0.6), Waist = A(0, 0.5, 0), Neck = A(0.1, -0.4, 0) },
	t_aim = { RightShoulder = A(1.57, 0, 0.15), LeftShoulder = A(1.5, 0, -0.7), Neck = A(0.05, 0.25, 0), Waist = A(0, -0.25, 0) },
	t_throw = { RightShoulder = A(2.2, 0, 0.9), Waist = A(-0.1, -0.6, 0) },
	t_crack = { RightShoulder = A(2.7, 0, -0.3), Waist = A(-0.25, 0.3, 0) },
	t_flex = { RightShoulder = A(1.1, 0, 1.5), LeftShoulder = A(1.1, 0, -1.5), Neck = A(-0.15, 0, 0) },
	t_pounce = squat({ Waist = A(-0.7, 0, 0), RightShoulder = A(2.2, 0, 0.3), LeftShoulder = A(2.2, 0, -0.3), Neck = A(0.6, 0, 0) }, 0.8, 0.2),
	t_spin = { RightShoulder = A(0, 0, 1.6), LeftShoulder = A(0, 0, -1.6), Neck = A(0.2, 0, 0) },
	t_cower = squat({ Waist = A(-0.45, 0, 0), RightShoulder = A(1.2, 0, -0.6), LeftShoulder = A(1.2, 0, 0.6), Neck = A(-0.4, 0, 0) }, 0.5),
	t_sky = { RightShoulder = A(2.9, 0, 0.5), LeftShoulder = A(2.9, 0, -0.5), Neck = A(-0.5, 0, 0), Waist = A(-0.2, 0, 0) },
}

-- The Beta Kids fight in their own clips (client/Kits plays them), so no two of them move alike:
-- Dave cuts short and exact from a low guard, John winds up big and hops, Rose conducts with both wands and drifts back,
-- Jade kneels to shoot. Lerps take the short way round, so a spin is keyed in steps of under half a turn.
local function spinKeys(from, to, turns, lift, arms) -- keys for a turning hop, from progress `from` to `to`
	local keys, n = {}, math.ceil(turns * 5)
	for i = 1, n do
		local k = i / n
		local p = { Root = CFrame.new(0, math.sin(k * math.pi) * lift, 0) * A(0, -k * turns * math.pi * 2, 0) }
		for j, c in arms do p[j] = c end
		table.insert(keys, { from + (to - from) * k, p })
	end
	return keys
end
local function clip(...) -- joins key lists and single keys into one clip, ending at rest
	local out = { { 0, {} } }
	for _, x in { ... } do
		if type(x[1]) == "number" then table.insert(out, x) else for _, key in x do table.insert(out, key) end end
	end
	table.insert(out, { 1, {} })
	return out
end

-- Dave: a low guard, one-handed draws, the finish held a beat too long because he knows it looks good
P.dave1 = clip({ 0.1, squat({ RightShoulder = A(0.3, 0, -0.9), RightElbow = A(1.0, 0, 0), LeftShoulder = A(0.4, 0, 0.5), LeftElbow = A(1.2, 0, 0), Waist = A(0, 0.7, 0), Neck = A(0, -0.5, 0) }, 0.3, 0.3) },
	{ 0.32, squat({ RightShoulder = A(1.6, 0, 1.3), RightElbow = A(0.05, 0, 0), LeftShoulder = A(-0.4, 0, -0.4), Waist = A(-0.1, -0.8, 0), Neck = A(0, 0.6, 0) }, 0.35, 0.4) },
	{ 0.66, squat({ RightShoulder = A(1.2, 0, 1.45), LeftShoulder = A(-0.3, 0, -0.35), Waist = A(-0.05, -0.85, 0), Neck = A(0, 0.6, 0) }, 0.3, 0.35) })
P.dave2 = clip({ 0.1, squat({ RightShoulder = A(0.5, 0, 1.2), RightElbow = A(0.6, 0, 0), Waist = A(0, -0.7, 0), Neck = A(0, 0.4, 0) }, 0.25, -0.3) },
	{ 0.34, { Root = CFrame.new(0, 0.25, 0), RightShoulder = A(2.4, 0, -0.8), RightElbow = A(0.1, 0, 0), LeftShoulder = A(0.2, 0, -0.6), Waist = A(-0.25, 0.7, 0), Neck = A(0.1, -0.5, 0) } },
	{ 0.64, { Root = CFrame.new(0, 0.15, 0), RightShoulder = A(2.6, 0, -0.6), LeftShoulder = A(0.1, 0, -0.5), Waist = A(-0.2, 0.6, 0), Neck = A(0.1, -0.45, 0) } })
P.dave3 = clip({ 0.08, squat({ Root = A(0, 0.4, 0), RightShoulder = A(1.4, 0, 1.3), Waist = A(0, -0.5, 0) }, 0.3, 0.2) },
	spinKeys(0.12, 0.86, 1, 0.3, { RightShoulder = A(1.5, 0, 1.5), LeftShoulder = A(0.6, 0, -1.2), RightKnee = A(-0.4, 0, 0), LeftKnee = A(-0.4, 0, 0) }))
-- the thrust: everything in one line from the back foot to the point
P.dave_thrust = clip({ 0.1, squat({ RightShoulder = A(0.2, 0, 0.3), RightElbow = A(1.8, 0, 0), LeftShoulder = A(1.0, 0, 0.2), Waist = A(0, -0.8, 0), Neck = A(0, 0.6, 0) }, 0.35, -0.2) },
	{ 0.3, squat({ Root = CFrame.new(0, 0, -0.6), RightShoulder = A(1.6, 0, -0.1), RightElbow = A(0, 0, 0), LeftShoulder = A(-0.9, 0, -0.5), Waist = A(-0.2, 0.9, 0), Neck = A(0.1, -0.8, 0) }, 0.5, 0.75) },
	{ 0.66, squat({ Root = CFrame.new(0, 0, -0.5), RightShoulder = A(1.55, 0, -0.1), LeftShoulder = A(-0.8, 0, -0.5), Waist = A(-0.15, 0.85, 0), Neck = A(0.1, -0.75, 0) }, 0.45, 0.7) })
P.dave_heavy = clip({ 0.3, squat({ RightShoulder = A(0.2, 0, -0.5), RightElbow = A(1.3, 0, 0), LeftShoulder = A(0.5, 0, 0.6), LeftElbow = A(1.4, 0, 0), Waist = A(0.1, 1.0, 0), Neck = A(0, -0.9, 0) }, 0.55, 0.5) },
	{ 0.42, squat({ RightShoulder = A(1.6, 0, 1.5), RightElbow = A(0, 0, 0), LeftShoulder = A(-0.6, 0, -0.6), Waist = A(-0.2, -1.0, 0), Neck = A(0, 0.8, 0) }, 0.6, 0.6) },
	{ 0.8, squat({ RightShoulder = A(1.5, 0, 1.55), LeftShoulder = A(-0.6, 0, -0.6), Waist = A(-0.2, -1.0, 0), Neck = A(0, 0.8, 0) }, 0.55, 0.6) })
P.dave_flurry = clip({ 0.08, P.dave1[2][2] }, { 0.22, P.dave1[3][2] }, { 0.36, P.dave2[2][2] }, { 0.5, P.dave2[3][2] }, { 0.62, P.dave1[2][2] }, { 0.78, P.dave1[3][2] })
P.dave_ult = clip({ 0.12, { RightShoulder = A(2.2, 0, 0.15), RightElbow = A(0.6, 0, 0), LeftShoulder = A(0.3, 0, -0.4), Neck = A(0.15, 0, 0) } },
	{ 0.7, { RightShoulder = A(2.25, 0, 0.1), RightElbow = A(0.55, 0, 0), LeftShoulder = A(0.3, 0, -0.45), Neck = A(0.2, 0, 0) } },
	{ 0.8, squat({ RightShoulder = A(1.5, 0, 1.5), LeftShoulder = A(-0.6, 0, -0.6), Waist = A(-0.2, -1.0, 0), Neck = A(0, 0.8, 0) }, 0.55, 0.6) },
	{ 0.94, squat({ RightShoulder = A(1.5, 0, 1.55), Waist = A(-0.2, -1.0, 0), Neck = A(0, 0.8, 0) }, 0.5, 0.6) })

-- John: everything starts too far back and lands too hard, with a hop in it
P.john1 = clip({ 0.22, { Root = CFrame.new(0, 0.45, 0), RightShoulder = A(3.1, 0, 0.1), LeftShoulder = A(3.0, 0, -0.1), RightElbow = A(0.7, 0, 0), LeftElbow = A(0.7, 0, 0), Waist = A(0.35, 0, 0), RightKnee = A(-0.5, 0, 0) } },
	{ 0.42, squat({ RightShoulder = A(0.7, 0, 0), LeftShoulder = A(0.8, 0, 0.15), Waist = A(-0.65, 0, 0), Neck = A(0.35, 0, 0) }, 0.6, 0.3) },
	{ 0.7, squat({ RightShoulder = A(0.6, 0, 0), LeftShoulder = A(0.7, 0, 0.15), Waist = A(-0.55, 0, 0), Neck = A(0.3, 0, 0) }, 0.5, 0.3) })
P.john2 = clip({ 0.18, squat({ RightShoulder = A(1.0, 0, 1.4), LeftShoulder = A(1.0, 0, 0.9), RightElbow = A(0.5, 0, 0), LeftElbow = A(0.8, 0, 0), Waist = A(0.1, -1.2, 0), Neck = A(0, 0.8, 0) }, 0.3, -0.3) },
	{ 0.42, squat({ RightShoulder = A(1.3, 0, -1.2), LeftShoulder = A(1.3, 0, -1.4), Waist = A(-0.1, 1.2, 0), Neck = A(0, -0.6, 0) }, 0.3, 0.35) },
	{ 0.66, squat({ RightShoulder = A(1.6, 0, -1.5), LeftShoulder = A(1.5, 0, -1.6), Waist = A(-0.05, 1.35, 0), Neck = A(0, -0.7, 0), RightAnkle = A(0.5, 0, 0) }, 0.25, 0.3) })
P.john3 = clip({ 0.12, squat({ RightShoulder = A(1.5, 0, 1.5), Waist = A(0, -0.4, 0) }, 0.45, 0) },
	spinKeys(0.16, 0.84, 1, 1.8, { RightShoulder = A(1.6, 0, 1.6), LeftShoulder = A(1.5, 0, -1.6), RightKnee = A(-1.0, 0, 0), LeftKnee = A(-1.2, 0, 0), RightHip = A(0.6, 0, 0), LeftHip = A(0.7, 0, 0) }),
	{ 0.92, squat({ RightShoulder = A(1.0, 0, 0.4) }, 0.45, 0.2) })
P.john_heavy = clip({ 0.18, squat({ RightShoulder = A(0.4, 0, 0.3), LeftShoulder = A(0.4, 0, -0.3), Waist = A(-0.3, 0, 0) }, 0.6, 0) },
	{ 0.38, { Root = CFrame.new(0, 3.2, 0) * A(0.4, 0, 0), RightShoulder = A(3.0, 0, 0.2), LeftShoulder = A(3.0, 0, -0.2), RightElbow = A(0.5, 0, 0), LeftElbow = A(0.5, 0, 0), Waist = A(0.4, 0, 0),
		RightKnee = A(-1.4, 0, 0), LeftKnee = A(-1.4, 0, 0), RightHip = A(1.0, 0, 0), LeftHip = A(1.0, 0, 0) } },
	{ 0.55, squat({ RightShoulder = A(0.6, 0, 0), LeftShoulder = A(0.6, 0, 0.1), Waist = A(-0.7, 0, 0), Neck = A(0.35, 0, 0) }, 0.7, 0.25) },
	{ 0.8, squat({ RightShoulder = A(0.5, 0, 0), LeftShoulder = A(0.5, 0, 0.1), Waist = A(-0.6, 0, 0), Neck = A(0.3, 0, 0) }, 0.6, 0.25) })
-- the second and third bounces go higher: he tucks, and turns right over before he lands
local TUCK = { RightShoulder = A(2.7, 0, 0.1), LeftShoulder = A(2.7, 0, -0.1), RightElbow = A(0.7, 0, 0), LeftElbow = A(0.7, 0, 0), RightHip = A(1.4, 0, 0), LeftHip = A(1.4, 0, 0), RightKnee = A(-1.7, 0, 0), LeftKnee = A(-1.7, 0, 0) }
local function flip(lift, turn) local p = table.clone(TUCK) p.Root = CFrame.new(0, lift, 0) * A(turn, 0, 0) return p end
P.john_bounce = clip({ 0.08, squat({ RightShoulder = A(0.6, 0, 0.2), LeftShoulder = A(0.6, 0, -0.2), Waist = A(-0.35, 0, 0) }, 0.65, 0) },
	{ 0.18, flip(2.8, -0.8) }, { 0.27, flip(4.6, -2.6) }, { 0.36, flip(4.8, -4.4) }, { 0.45, flip(3, -5.9) },
	{ 0.55, squat({ RightShoulder = A(0.6, 0, 0), LeftShoulder = A(0.6, 0, 0.1), Waist = A(-0.75, 0, 0), Neck = A(0.35, 0, 0) }, 0.8, 0.25) },
	{ 0.8, squat({ RightShoulder = A(0.5, 0, 0), LeftShoulder = A(0.5, 0, 0.1), Waist = A(-0.6, 0, 0), Neck = A(0.3, 0, 0) }, 0.6, 0.25) })
P.john_ult = clip({ 0.08, squat({ RightShoulder = A(1.5, 0, 1.5), Waist = A(0, -0.4, 0) }, 0.45, 0) },
	spinKeys(0.1, 0.72, 4, 4, { RightShoulder = A(1.6, 0, 1.6), LeftShoulder = A(1.4, 0, -1.6), RightKnee = A(-0.8, 0, 0), LeftKnee = A(-1.0, 0, 0), RightHip = A(0.4, 0, 0), LeftHip = A(0.5, 0, 0) }),
	{ 0.8, { Root = CFrame.new(0, 3.5, 0) * A(0.4, 0, 0), RightShoulder = A(3.0, 0, 0.2), LeftShoulder = A(3.0, 0, -0.2), RightElbow = A(0.5, 0, 0), LeftElbow = A(0.5, 0, 0), Waist = A(0.4, 0, 0),
		RightKnee = A(-1.4, 0, 0), LeftKnee = A(-1.4, 0, 0), RightHip = A(1.0, 0, 0), LeftHip = A(1.0, 0, 0) } },
	{ 0.86, squat({ RightShoulder = A(0.6, 0, 0), LeftShoulder = A(0.6, 0, 0.1), Waist = A(-0.7, 0, 0), Neck = A(0.35, 0, 0) }, 0.7, 0.25) },
	{ 0.95, squat({ RightShoulder = A(0.5, 0, 0), LeftShoulder = A(0.5, 0, 0.1), Waist = A(-0.6, 0, 0), Neck = A(0.3, 0, 0) }, 0.6, 0.25) })

-- Rose: small exact wrist work, elbows leading, and she never steps in: she drifts back
P.rose1 = clip({ 0.15, { RightShoulder = A(1.0, 0, 0.8), RightElbow = A(1.6, 0, 0), Waist = A(0, -0.25, 0), Root = CFrame.new(0, 0.2, 0) } },
	{ 0.36, { RightShoulder = A(1.5, 0, -0.3), RightElbow = A(0.15, 0, 0), LeftShoulder = A(0.2, 0, -0.5), Waist = A(0, 0.2, 0), Root = CFrame.new(0, 0.25, 0.3) } },
	{ 0.66, { RightShoulder = A(1.4, 0, -0.35), RightElbow = A(0.2, 0, 0), LeftShoulder = A(0.2, 0, -0.5), Root = CFrame.new(0, 0.2, 0.3) } })
P.rose2 = clip({ 0.15, { LeftShoulder = A(1.0, 0, -0.8), LeftElbow = A(1.6, 0, 0), Waist = A(0, 0.25, 0), Root = CFrame.new(0, 0.2, 0) } },
	{ 0.36, { LeftShoulder = A(1.5, 0, 0.3), LeftElbow = A(0.15, 0, 0), RightShoulder = A(0.2, 0, 0.5), Waist = A(0, -0.2, 0), Root = CFrame.new(0, 0.25, 0.3) } },
	{ 0.66, { LeftShoulder = A(1.4, 0, 0.35), LeftElbow = A(0.2, 0, 0), RightShoulder = A(0.2, 0, 0.5), Root = CFrame.new(0, 0.2, 0.3) } })
P.rose3 = clip({ 0.15, { RightShoulder = A(2.0, 0, 0.6), LeftShoulder = A(2.0, 0, -0.6), RightElbow = A(0.4, 0, 0), LeftElbow = A(0.4, 0, 0), Root = CFrame.new(0, 0.3, 0.4) } },
	{ 0.3, { RightShoulder = A(1.0, 0, 1.0), LeftShoulder = A(1.0, 0, -1.0), RightElbow = A(0.3, 0, 0), LeftElbow = A(0.3, 0, 0), Root = CFrame.new(0, 0.35, 0.6) } },
	{ 0.45, { RightShoulder = A(1.6, 0, -0.15), LeftShoulder = A(1.6, 0, 0.15), Waist = A(-0.15, 0, 0), Root = CFrame.new(0, 0.3, 0.9) } },
	{ 0.72, { RightShoulder = A(1.55, 0, -0.15), LeftShoulder = A(1.55, 0, 0.15), Waist = A(-0.1, 0, 0), Root = CFrame.new(0, 0.25, 0.9) } })
P.rose_heavy = clip({ 0.35, { Root = CFrame.new(0, 0.5, 0), RightShoulder = A(2.9, 0, 0.4), LeftShoulder = A(2.9, 0, -0.4), RightElbow = A(0.3, 0, 0), LeftElbow = A(0.3, 0, 0), Neck = A(0.25, 0, 0), Waist = A(0.15, 0, 0) } },
	{ 0.5, { Root = CFrame.new(0, 0.3, 0.3), RightShoulder = A(1.4, 0, 1.1), LeftShoulder = A(1.4, 0, -1.1), Waist = A(-0.2, 0, 0) } },
	{ 0.8, { Root = CFrame.new(0, 0.3, 0.3), RightShoulder = A(1.3, 0, 1.15), LeftShoulder = A(1.3, 0, -1.15), Waist = A(-0.15, 0, 0) } })
P.rose_ult = clip({ 0.3, { Root = CFrame.new(0, 1.6, 0), RightShoulder = A(1.6, 0, 1.4), LeftShoulder = A(1.6, 0, -1.4), Neck = A(0.4, 0, 0), Waist = A(0.2, 0, 0), RightAnkle = A(-0.5, 0, 0), LeftAnkle = A(-0.5, 0, 0) } },
	{ 0.62, { Root = CFrame.new(0, 2.0, 0), RightShoulder = A(1.7, 0, 1.3), LeftShoulder = A(1.7, 0, -1.3), Neck = A(0.5, 0, 0), Waist = A(0.25, 0, 0), RightAnkle = A(-0.5, 0, 0), LeftAnkle = A(-0.5, 0, 0) } },
	{ 0.7, { Root = CFrame.new(0, 2.0, 0), RightShoulder = A(2.9, 0, 0.3), LeftShoulder = A(2.9, 0, -0.3), Neck = A(-0.2, 0, 0), RightAnkle = A(-0.5, 0, 0), LeftAnkle = A(-0.5, 0, 0) } },
	{ 0.9, { Root = CFrame.new(0, 1.2, 0), RightShoulder = A(2.8, 0, 0.35), LeftShoulder = A(2.8, 0, -0.35), Neck = A(-0.2, 0, 0) } })

-- Jade: down on one knee to take the shot, arms flung wide when she bends space
P.jade_kneel = clip({ 0.15, squat({ RightShoulder = A(1.5, 0, 0), LeftShoulder = A(1.5, 0, 0.5), LeftElbow = A(0.6, 0, 0), Neck = A(0.1, 0.2, 0), Waist = A(0, -0.3, 0) }, 0.75, 0.55) },
	{ 0.8, squat({ RightShoulder = A(1.55, 0, 0), LeftShoulder = A(1.5, 0, 0.5), LeftElbow = A(0.6, 0, 0), Neck = A(0.1, 0.2, 0), Waist = A(0, -0.3, 0) }, 0.75, 0.55) })
P.jade_fold = clip({ 0.2, { RightShoulder = A(1.4, 0, 1.3), LeftShoulder = A(1.4, 0, -1.3), Waist = A(0.15, 0, 0), Neck = A(0.2, 0, 0) } },
	{ 0.45, squat({ RightShoulder = A(1.3, 0, -0.5), LeftShoulder = A(1.3, 0, 0.5), RightElbow = A(1.2, 0, 0), LeftElbow = A(1.2, 0, 0), Waist = A(-0.3, 0, 0) }, 0.4) },
	{ 0.75, squat({ RightShoulder = A(1.2, 0, -0.45), LeftShoulder = A(1.2, 0, 0.45), RightElbow = A(1.1, 0, 0), LeftElbow = A(1.1, 0, 0), Waist = A(-0.25, 0, 0) }, 0.35) })
P.jade_ult = clip({ 0.2, { Root = CFrame.new(0, 1.0, 0), RightShoulder = A(2.9, 0, 0.2), LeftShoulder = A(1.4, 0, -1.3), Neck = A(0.3, 0, 0), Waist = A(0.15, 0, 0), RightKnee = A(-0.6, 0, 0) } },
	{ 0.62, { Root = CFrame.new(0, 1.4, 0), RightShoulder = A(2.9, 0, 0.25), LeftShoulder = A(1.5, 0, -1.2), Neck = A(0.35, 0, 0), Waist = A(0.2, 0, 0), RightKnee = A(-0.7, 0, 0) } },
	{ 0.78, squat({ RightShoulder = A(1.3, 0, -0.5), LeftShoulder = A(1.3, 0, 0.5), RightElbow = A(1.2, 0, 0), LeftElbow = A(1.2, 0, 0), Waist = A(-0.3, 0, 0) }, 0.45) },
	{ 0.92, squat({ RightShoulder = A(1.2, 0, -0.45), LeftShoulder = A(1.2, 0, 0.45), Waist = A(-0.25, 0, 0) }, 0.35) })

local IDLE = {
	bouncy = function(t) return { Waist = CFrame.new(0, math.abs(math.sin(t * 3)) * 0.06, 0) } end,
	cool = function(t) return { Neck = A(0, math.sin(t * 0.5) * 0.15, 0) } end,
	prim = function(t) return { Waist = A(0, 0, math.sin(t) * 0.03) } end,
	slouch = function(t) return { Waist = A(-0.18 + math.sin(t * 1.5) * 0.02, 0, 0), Neck = A(-0.1, 0, 0) } end,
	sway = function(t) return { Waist = A(0, 0, math.sin(t * 1.2) * 0.12), Neck = A(0, 0, math.sin(t * 1.2 + 1) * 0.15) } end,
	crouch = function(t) return squat({ Waist = A(-0.3, 0, 0), Neck = A(0.2, math.sin(t * 0.8) * 0.2, 0) }, 0.35 + math.sin(t * 1.6) * 0.03) end,
	rigid = function() return { RightShoulder = A(0, 0, 0.15), LeftShoulder = A(0, 0, -0.15) } end,
	gentle = function(t) return { Waist = A(0, 0, math.sin(t * 0.8) * 0.05) * CFrame.new(0, math.sin(t * 1.6) * 0.04, 0) } end,
	sniff = function(t) return { Neck = A(0.05, math.sin(t * 1.5) * 0.35, 0) } end,
	smug = function() return { Neck = A(-0.12, 0.15, 0) } end,
	-- for skins (shared/Skins)
	trick = function(t) -- cannot stand still and would like to know why anybody does
		local b = math.abs(math.sin(t * 4))
		return { Root = CFrame.new(0, b * 0.45, 0) * A(0, math.sin(t * 2) * 0.35, 0), Neck = A(0.12, 0, math.sin(t * 4) * 0.28), Waist = A(0.06, 0, math.sin(t * 4 + 0.6) * -0.1), RightShoulder = A(1.1 + math.sin(t * 8) * 0.5, 0, 0.55),
			LeftShoulder = A(1.1 - math.sin(t * 8) * 0.5, 0, -0.55), RightElbow = A(1.2, 0, 0), LeftElbow = A(1.2, 0, 0), RightKnee = A(-b * 0.9, 0, 0), LeftKnee = A(-b * 0.7, 0, 0) }
	end,
	adrift = function(t) -- asleep, dead, or a sprite: off the floor and not bothered
		return { Root = CFrame.new(0, 0.55 + math.sin(t * 1.1) * 0.18, 0) * A(math.sin(t * 0.7) * 0.05, 0, math.sin(t * 0.9) * 0.07), Neck = A(-0.08, math.sin(t * 0.5) * 0.12, math.sin(t * 0.8) * 0.1), RightShoulder = A(0.12, 0, 0.3 + math.sin(t * 1.1) * 0.06),
			LeftShoulder = A(0.12, 0, -0.3 - math.sin(t * 1.1) * 0.06), RightElbow = A(0.3, 0, 0), LeftElbow = A(0.3, 0, 0), RightKnee = A(-0.35, 0, 0), LeftKnee = A(-0.15, 0, 0), RightAnkle = A(-0.6, 0, 0), LeftAnkle = A(-0.6, 0, 0) }
	end,
	grim = function(t) -- held up by the back of the neck, by something that isn't there
		return { Root = CFrame.new(0, 0.9 + math.sin(t * 0.8) * 0.12, 0), Neck = A(-0.28, 0, 0.16 + math.sin(t * 0.6) * 0.05), Waist = A(-0.08, 0, 0), RightShoulder = A(-0.15, 0, 0.7 + math.sin(t * 0.9) * 0.05), LeftShoulder = A(-0.15, 0, -0.7 - math.sin(t * 0.9) * 0.05),
			RightElbow = A(0.55, 0, 0), LeftElbow = A(0.55, 0, 0), RightKnee = A(-0.2, 0, 0), LeftKnee = A(-0.45, 0, 0), RightAnkle = A(-0.8, 0, 0), LeftAnkle = A(-0.8, 0, 0) }
	end,
	-- looping stances for the menus
	ready = function(t)

		return squat({ Waist = A(-0.12 + math.sin(t * 2.4) * 0.03, 0.25, 0), Neck = A(0.1, -0.2, 0), RightShoulder = A(0.7, 0, 0.15),
			LeftShoulder = A(0.5, 0, -0.2), RightElbow = A(1.0, 0, 0), LeftElbow = A(1.1, 0, 0) }, 0.22 + math.sin(t * 2.4) * 0.04, 0.12)
	end,
	victory = function(t)
		local b = math.abs(math.sin(t * 3.2))
		return { Root = CFrame.new(0, b * 0.35, 0), RightShoulder = A(2.8 + b * 0.2, 0, 0.2), LeftShoulder = A(0.3, 0, -0.6), LeftElbow = A(1.6, 0, 0),
			RightKnee = A(-b * 0.7, 0, 0), Neck = A(0.15, math.sin(t * 1.6) * 0.2, 0), Waist = A(0.08, math.sin(t * 1.6) * 0.15, 0) }
	end,
	defeat = function(t)
		return squat({ Waist = A(-0.55 + math.sin(t * 1.1) * 0.04, 0, 0), Neck = A(-0.45, math.sin(t * 0.6) * 0.08, 0),
			RightShoulder = A(0.7, 0, 0), LeftShoulder = A(0.7, 0, 0), RightElbow = A(0.3, 0, 0), LeftElbow = A(0.3, 0, 0) }, 0.35)
	end,}
-- The Beta Kids' own idles and fighting stances, looked up by CharId ahead of the shared ones
local function beat(t) return math.abs(math.sin(t * 3.6)) end -- Dave nods along to something only he can hear
IDLE.dave = function(t) return { Neck = A(0.04 + beat(t) * 0.1, 0.15, 0), Waist = A(0, 0.05, 0), RightShoulder = A(0.1, 0, 0.12) } end
IDLE.dave_ready = function(t)
	return squat({ RightShoulder = A(0.25, 0, 0.35), RightElbow = A(0.3, 0, 0), LeftShoulder = A(0.15, 0, -0.15), Waist = A(0, -0.35, 0), Neck = A(0.04 + beat(t) * 0.08, 0.3, 0) }, 0.15, 0.15)
end
IDLE.john = function(t) -- Zillyhoo propped on his shoulder, up on his toes
	local b = math.abs(math.sin(t * 3))
	return { Root = CFrame.new(0, b * 0.08, 0), RightShoulder = A(2.1, 0, 0.25), RightElbow = A(2.0, 0, 0), Neck = A(0.05, math.sin(t * 0.9) * 0.25, 0) }
end
IDLE.john_ready = function(t)
	local b = math.abs(math.sin(t * 5))
	return squat({ Root = CFrame.new(0, b * 0.12, 0), RightShoulder = A(0.9, 0, -0.2), RightElbow = A(0.9, 0, 0), LeftShoulder = A(0.9, 0, 0.4), LeftElbow = A(1.0, 0, 0), Waist = A(0, 0.2, 0) }, 0.2, 0.2)
end
IDLE.rose = function(t) -- composed, hands folded with the wands
	return { RightShoulder = A(0.35, 0, -0.2), RightElbow = A(1.2, 0, 0), LeftShoulder = A(0.35, 0, 0.2), LeftElbow = A(1.2, 0, 0), Waist = A(0, 0, math.sin(t) * 0.03), Neck = A(-0.05, 0, 0) }
end
IDLE.rose_ready = function(t) -- off the ground, wands low and out, feet pointed: not quite standing anywhere
	return { Root = CFrame.new(0, 0.45 + math.sin(t * 1.4) * 0.12, 0), RightShoulder = A(0.3, 0, 0.45), RightElbow = A(0.5, 0, 0), LeftShoulder = A(0.3, 0, -0.45), LeftElbow = A(0.5, 0, 0),
		RightAnkle = A(-0.4, 0, 0), LeftAnkle = A(-0.5, 0, 0), LeftKnee = A(-0.3, 0, 0), Neck = A(0.1, math.sin(t * 0.5) * 0.1, 0) }
end
IDLE.jade = function(t) -- bouncing, and her head tips at anything interesting
	return { Waist = CFrame.new(0, math.abs(math.sin(t * 3)) * 0.05, 0), Neck = A(0.05, 0, math.sin(t * 0.7) * 0.18), RightShoulder = A(0.15, 0, 0.1) }
end
IDLE.jade_ready = function(t)
	local b = math.abs(math.sin(t * 4))
	return squat({ Root = CFrame.new(0, b * 0.08, 0), RightShoulder = A(0.8, 0, -0.3), RightElbow = A(1.2, 0, 0), LeftShoulder = A(1.1, 0, 0.5), LeftElbow = A(1.3, 0, 0), Neck = A(0.05, 0.15, 0) }, 0.2, 0.25)
end

local function sample(p, joint, k) -- joint offset of a pose, or of a clip at progress k
	if not p[1] then return p[joint] or I end
	for i = 2, #p do
		local a, b = p[i - 1], p[i]
		if k <= b[1] then
			local f = (k - a[1]) / (b[1] - a[1])
			return (a[2][joint] or I):Lerp(b[2][joint] or I, f * f * (3 - 2 * f))
		end
	end
	return I
end
for name, p in P do -- self-check: clips start at 0, end at rest, and their keys move forward
	if not p[1] then continue end
	assert(p[1][1] == 0 and p[#p][1] == 1 and next(p[#p][2]) == nil, "clip must run 0..1 and end at rest: " .. name)
	for i = 2, #p do assert(p[i][1] > p[i - 1][1], "clip keys out of order: " .. name) end
end

local states = setmetatable({}, { __mode = "k" })
local tracked = {} -- humanoid foes that play clips too
function Poses.track(model) tracked[model] = true end
local function stateOf(char)
	local s = states[char]
	if not s then
		s = { motors = {} }
		states[char] = s
	end
	for name, partName in JOINTS do
		local m = s.motors[name]
		if not m or not m.motor.Parent then
			local part = char:FindFirstChild(partName)
			local motor = part and part:FindFirstChild(name)
			s.motors[name] = motor and { motor = motor } or nil
		end
	end
	return s
end


local function weight(k, hold) -- 0..1 strength of a one-shot pose at progress k
	if hold then return k < 0.75 and 1 or 1 - ((k - 0.75) / 0.25) ^ 2 end
	return 1 - k * k
end
assert(weight(0, true) == 1 and weight(0.5, true) == 1 and weight(1, true) == 0 and weight(0.5) == 0.75, "pose weights")

-- Play a one-shot pose that eases out over `dur` seconds. hold = stay at full strength, then release in the last quarter.
function Poses.play(char, name, dur, hold)
	if not char or not P[name] then return end
	local s = stateOf(char)
	if s.action then -- cross-fade from the pose already showing instead of snapping
		local k = (os.clock() - s.actionT) / s.actionDur
		s.prev, s.prevK, s.prevT = s.action, math.min(k, 1), os.clock()
		s.prevW = k < 1 and (s.action[1] and 1 or weight(k, s.hold)) or 0
	end
	s.action, s.actionT, s.actionDur, s.hold = P[name], os.clock(), dur or 0.35, hold
end

function Poses.has(name) return P[name] ~= nil end
function Poses.get(name) return P[name] end -- joint offsets, for posing models outside the world (menu previews)
function Poses.idle(name, t) local f = IDLE[name] return f and f(t) or {} end
Poses.JOINTS = JOINTS
Poses.sample = sample -- (pose or clip, joint, 0 to 1), for the same

-- Which clips a weapon fights with: three lights and a heavy. Everything else swings like a hammer.
local STYLES = {
	thrust = { "thrust1", "thrust2", "thrust3", "thrust3" },
	blade = { "light1", "light2", "spin", "heavy" },
	dual = { "claw1", "claw2", "claw3", "spin" },
	swing = { "light1", "light2", "light3", "heavy" },
}
local STYLE_OF = { rifle = "thrust", trident = "thrust", lance = "thrust", needles = "thrust", lipstick = "thrust", pistols = "thrust", sword = "blade",
	sickle = "blade", cane = "blade", whip = "blade", claws = "dual", fist = "dual", dice = "dual" }
function Poses.attack(weapon, combo, heavy) return STYLES[STYLE_OF[weapon] or "swing"][heavy and 4 or combo] end
local CAST = { aoe = "cast_slam", pull = "cast_slam", zone = "cast_slam", buff = "cast_raise", heal = "cast_raise", barrage = "cast_raise", luck = "cast_raise", clones = "cast_raise",
	dash = "cast_lunge", chain = "cast_sweep", mark = "cast_sweep", shrink = "cast_sweep", mindcontrol = "cast_sweep" }
function Poses.cast(kind) return CAST[kind] or "cast" end
for _, s in STYLES do for _, name in s do assert(P[name], "missing attack clip " .. name) end end
for _, name in CAST do assert(P[name], "missing cast clip " .. name) end

function Poses.hitstop(char, dur) -- the swing catches for a moment when it connects
	local s = states[char]
	if s then s.freezeT = os.clock() + dur end
end

-- Costume pieces (Builders.gear): capes trail behind.
local function moveGear(char, s, vel, t)
	local folder = char:FindFirstChild("HSGear")
	if folder ~= s.gear then
		s.gear, s.gearParts = folder, {}
		for _, p in folder and folder:GetChildren() or {} do
			local w = p:FindFirstChildOfClass("Weld")
			local sway = w and w:GetAttribute("Sway")
			if sway then table.insert(s.gearParts, { w = w, base = w.C0, half = p.Size.Y / 2, sway = sway }) end
		end
	end
	local drag = math.clamp(-vel.Z / 22, -0.1, 1.15) + math.clamp(-vel.Y / 60, 0, 0.9)
	if char:GetAttribute("Flying") then drag = math.min(drag, 0.3) end -- the body already lies flat; more would flip the cape over the head
	drag = math.min(drag, 1.2)
	s.drag = (s.drag or 0) + (drag - (s.drag or 0)) * 0.12
	for i, g in s.gearParts or {} do
		local a = 0.1 + s.drag * g.sway + math.sin(t * (2 + s.drag * 7) + i) * (0.04 + s.drag * 0.07) -- hinged along its top edge
		g.w.C0 = g.base * CFrame.new(0, g.half, 0) * A(-a, 0, math.clamp(vel.X / 60, -0.3, 0.3)) * CFrame.new(0, -g.half, 0)
	end
end

Poses.solo = {} -- [clip] = true: the stance underneath gives way while it plays
for _, name in { "shot_r", "shot_l", "shot_rifle", "shot_heavy" } do Poses.solo[P[name]] = true end

local function approach(now, want, rate, dt) return now + (want - now) * (1 - math.exp(-rate * dt)) end

local function animate(char, root, t, dt, seed, fighting)
	local s = stateOf(char)
	local vel = root.CFrame:VectorToObjectSpace(root.AssemblyLinearVelocity)
	local speed = Vector3.new(vel.X, 0, vel.Z).Magnitude
	local flying = char:GetAttribute("Flying")
	-- standing: the character's own idle, or a fighting stance while there is trouble; one eases out before the next eases in
	local id = char:GetAttribute("CharId") or ""
	local idleFn = speed < 2 and not flying and (fighting and (IDLE[id .. "_ready"] or IDLE.ready) or IDLE[char:GetAttribute("SkinIdle") or ""] or IDLE[id] or IDLE[char:GetAttribute("Idle") or ""]) or nil
	s.idleW = approach(s.idleW or 0, (idleFn and idleFn == s.idleFn) and 1 or 0, 10, dt)
	if idleFn ~= s.idleFn and s.idleW < 0.08 then s.idleFn = idleFn end
	local idle = s.idleFn and s.idleFn(t + seed) or {}
	local hold = char:GetAttribute("Blocking") and P.block or (flying and (P["fly_" .. id] or P.fly)) or nil
	s.holdW = approach(s.holdW or 0, hold and 1 or 0, 16, dt)
	s.hold_ = hold or s.hold_
	-- in the air: tuck on the way up, reach out on the way down
	local air = not flying and (vel.Y > 8 and P.rise or (vel.Y < -14 and P.fall)) or nil
	s.airW = approach(s.airW or 0, air and 1 or 0, 9, dt)
	s.airPose = air or s.airPose
	-- momentum: lean into the run and bank through turns
	local fast = flying and 0.7 or 0.13
	local want = Vector3.new(math.clamp(vel.Z / 20, -1.5, 1.5) * fast, 0,
		math.clamp(-vel.X / 20, -1.5, 1.5) * fast * (flying and 0.5 or 1) + math.clamp(root.AssemblyAngularVelocity.Y, -6, 6) * 0.03 * math.min(speed / 16, 1))
	s.lean = (s.lean or want):Lerp(want, 1 - math.exp(-9 * dt))
	-- landing: fall speed is remembered so a hard drop gets the crouch
	local falling = vel.Y < -28
	if s.falling and not falling and vel.Y > -8 and not s.action and speed < 30 then Poses.play(char, "land", 0.4) end
	s.falling = falling
	moveGear(char, s, vel, t)
	if s.action and t < (s.freezeT or 0) then s.actionT += dt end
	local w, k = 0, 0
	if s.action then
		k = math.max(0, (t - s.actionT) / s.actionDur)
		if k >= 1 then
			s.action = nil
		else -- clips carry their own timing; static poses fade by weight with an 80ms ease-in
			w = s.action[1] and math.min(1, (t - s.actionT) / 0.04) or weight(k, s.hold) * math.min(1, (t - s.actionT) / 0.08)
		end
	end
	local iw = s.idleW -- a clip that aims has to be the whole pose: added to a stance with its arms already up, it points at the sky
	if w > 0 and Poses.solo[s.action] then iw *= 1 - w * math.clamp((1 - k) / 0.25, 0, 1) end
	local pw = s.prev and s.prevW * math.max(0, 1 - (t - s.prevT) / 0.15) or 0
	if s.prev and pw <= 0 then s.prev = nil end
	for name, m in s.motors do
		local c = idle[name] and I:Lerp(idle[name], iw) or I
		if name == "Root" then
			c *= A(s.lean.X, 0, s.lean.Z)
			if flying then c *= CFrame.new(0, math.sin(t * 2.2 + seed) * 0.14, 0) end
		elseif name == "Neck" and flying then
			c *= A(-s.lean.X * 0.6, 0, 0) -- eyes forward while the body lies flat
		end
		if s.holdW > 0.01 and s.hold_ and s.hold_[name] then c *= I:Lerp(s.hold_[name], s.holdW) end
		if s.airW > 0.01 and s.airPose and s.airPose[name] and not s.action then c *= I:Lerp(s.airPose[name], s.airW) end
		if s.action and pw > 0 and Poses.solo[s.action] then -- one shot straight after another: from arm to arm, not arm on arm
			c *= sample(s.prev, name, s.prevK):Lerp(I:Lerp(sample(s.action, name, k), w), 1 - pw)
		elseif s.action then c *= I:Lerp(sample(s.action, name, k), w) end
		if pw > 0 and not (s.action and Poses.solo[s.action]) then c *= I:Lerp(sample(s.prev, name, s.prevK), pw) end
		local cur = m.motor.Transform
		if not (m.written and cur:FuzzyEq(m.written, 1e-3)) then m.base = cur end -- Animator wrote a fresh pose this frame (fuzzy: the engine rounds what it stores, and an exact test let poses pile up on models with no animation playing)
		m.written = m.base * c
		m.motor.Transform = m.written
	end
end

RunService.PreSimulation:Connect(function(dt) -- after the Animator has written this frame's pose
	local t, server = os.clock(), workspace:GetServerTimeNow()
	for _, pl in Players:GetPlayers() do
		local char = pl.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root then animate(char, root, t, dt, pl.UserId % 10, server - (pl:GetAttribute("CombatT") or 0) < 4) end
	end
	for model in tracked do
		local root = model.Parent and model:FindFirstChild("HumanoidRootPart")
		if root then animate(model, root, t, dt, 0) else tracked[model] = nil end
	end
end)
-- For the roster's kit files (client/Kits*): their own clips and idles go in the same tables, keyed by name and CharId.
Poses.P, Poses.IDLE, Poses.clip, Poses.squat, Poses.spinKeys = P, IDLE, clip, squat, spinKeys

return Poses
