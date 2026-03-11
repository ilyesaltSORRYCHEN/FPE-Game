--!strict
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local SharedTypes	   = require(ReplicatedStorage.Shared.SharedTypes)
local DefaultKillSound = script.DefaultKill

local KillHandler = {["Kolossos"] = {
	KillSound = DefaultKillSound,
	Animation = ReplicatedStorage.Shared.Assets.Actors.Executioners.Kolossos.Animations.Kill
	
	
}}



--[[
	Returns whether this damage would kill the given humanoid.
]]
local function WouldKill(Hum : Humanoid, Damage : number) : (boolean)
	if not Hum then return false end 
	
	local TestHealth : number = Hum.Health - Damage
	if TestHealth <= 0 then 
		return true :: (boolean);
	end;
	
	return false :: (boolean);
end;

--[[
	Attempts to kill a given victim.
]]
function KillHandler.AttemptKill(Attacker : SharedTypes.LivingEntity , Victim : SharedTypes.LivingEntity, Damage : number, OnKillCallback : () -> ()) : ()
	local VictimHumanoid : Humanoid = Victim:FindFirstChildWhichIsA("Humanoid")   :: Humanoid
	local AttackerHum	 : Humanoid = Attacker:FindFirstChildWhichIsA("Humanoid") :: Humanoid
	if not WouldKill(VictimHumanoid, Damage) then return end
	VictimHumanoid.BreakJointsOnDeath = false
	if OnKillCallback then 
		OnKillCallback()
	end
	local Animator		 : Animator = AttackerHum:FindFirstChildWhichIsA("Animator") :: Animator
	AttackerHum.WalkSpeed = 0
	AttackerHum:SetStateEnabled(Enum.HumanoidStateType.Running, false)


	local KillTrack : AnimationTrack = Animator:LoadAnimation(KillHandler["Kolossos"].Animation)
	KillTrack:Play(nil, 20, 1)
	DefaultKillSound:Play()
	
	task.delay(KillTrack.Length, function()
		AttackerHum:SetStateEnabled(Enum.HumanoidStateType.Running, true)
		AttackerHum.WalkSpeed = 8
	end)
	
	
end




return KillHandler
