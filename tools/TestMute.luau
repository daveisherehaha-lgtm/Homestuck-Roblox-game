local function hush(s) if s:IsA("Sound") or s:IsA("SoundGroup") or s:IsA("AudioPlayer") then s.Volume = 0 s:GetPropertyChangedSignal("Volume"):Connect(function() if s.Volume ~= 0 then s.Volume = 0 end end) end end
for _, r in { workspace, game:GetService("SoundService"), game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("Lighting") } do
	for _, d in r:GetDescendants() do hush(d) end
	r.DescendantAdded:Connect(hush)
end