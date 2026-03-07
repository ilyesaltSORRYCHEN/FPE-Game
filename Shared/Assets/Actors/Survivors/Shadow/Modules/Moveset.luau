
type AnimationNames = "Climb" | "Run" | "Idle" | "Walk" | "Aimming" | "Dash" | "GunIdle" | "Shoot"

local UserInputService   = game:GetService('UserInputService')
local RunService	     = game:GetService('RunService')
local ReplicatedStorage  = game:GetService('ReplicatedStorage')

local Shared 			 = ReplicatedStorage.Shared
local Assets			 = Shared.Assets
local Remotes			 = Shared.Remotes

local Player 		= game.Players.LocalPlayer :: Player
local PlayerGui	    = Player.PlayerGui

local CharacterServices  = require(Assets.Actors.CharacterUtils.CharacterKitServices)
local FSMTypes			 = require(Shared.Services.StateMachine.Components.Types)
local SharedFlashObjects = require(Shared.SharedObjects.FlashInfoObjects)
local SharedTypes 	 	 = require(Shared.SharedTypes)
local ClientActor 		 = require(Shared.ClientSystems.Player.Actor.ClientActor)
local ShadowData		 = require(script.Parent.ShadowData)

local Utilities			 = CharacterServices.Utilities
local SoundUtilities	 = CharacterServices.SoundUtilities
local CameraFuncs		 = CharacterServices.CameraFunctions
local SharedStates		 = CharacterServices.StateObjectHelpers
local Movement			 = CharacterServices.Movement

local ActionRemote	 	 = Remotes.Action
local StateRemote		 = Remotes.State
local Replicator		 = Remotes.Replicator

local ShadowMoveset = {}


ShadowMoveset._bullets = 0
ShadowMoveset.IsAiming = false
ShadowMoveset._mode    = "Gun"

--[[
	Returns whether shadow is in the glock mode.
]]
local function IsInGlock() : (boolean)
	return ShadowMoveset._mode == "Gun" :: (boolean);
end;

--[[
	Returns whether shadow is in the aiming mode.
]]
local function IsAiming() : (boolean)
	return ShadowMoveset.IsAiming :: (boolean);
end;



function ShadowMoveset.Shoot(Actor : SharedTypes.Actor)
	if ShadowMoveset._bullets < 1 then  return end
	local Root		 : BasePart = Actor.Rig.HumanoidRootPart
	local ShootSound : Sound 	= Actor.Folder.Sounds.Shoot
	local ShootAnim : AnimationTrack = Actor.AnimationTracks.Shoot
	local raycastparams : RaycastParams = RaycastParams.new() raycastparams.FilterDescendantsInstances = {Actor.Rig}
	SoundUtilities.PlaySound(Root, ShootSound, true)
	ShootAnim:Play()
	ShadowMoveset._bullets -= 1
	local _Ray = workspace:Raycast(workspace.CurrentCamera.CFrame.Position, game.Players.LocalPlayer:GetMouse().Hit.LookVector * 99, raycastparams)
	if _Ray then
		
		local Exe = _Ray.Instance.Parent:FindFirstChildWhichIsA("Humanoid") and _Ray.Instance.Parent
		if Exe and Exe.Parent == workspace.Players.Executioners then 
			ActionRemote:FireServer("Shadow Shot", Exe)
		end
		
	end
	
end


function ShadowMoveset.Dash(Actor : SharedTypes.Actor, CDObj, DefaultCooldown)
	if not Actor.StateMachine:IsState("Idle") then return end
	CDObj:SetTimer(15)
	local Plr					= game.Players.LocalPlayer
	local Mouse					= Plr:GetMouse()
	local Character				= Actor.Rig
	local Root : BasePart		= Character.HumanoidRootPart
	local Dash : AnimationTrack = Actor.AnimationTracks.Dash Dash.Priority = Enum.AnimationPriority.Action 
	Dash:Play(0.4, 5, 1)
	Utilities:Flash(Character, SharedFlashObjects["Chaos Dash Flash"])
	Actor.StateMachine:Switch("UsingAbility", {PreserveAnimations = SharedStates.UsingAbilityPreserveAnims, WalkSpeed = 7})
	local DashVelocity : BodyVelocity = Utilities.Make("BodyVelocity", {Parent = Root, MaxForce = Vector3.new(90000, 90000, 90000) * 1000})
	local Connection : RBXScriptConnection
	local Now	 = workspace:GetServerTimeNow()
	Connection = RunService.RenderStepped:Connect(function()
		if workspace:GetServerTimeNow() - Now > Dash.Length then Dash:Stop() Connection:Disconnect() DashVelocity:Destroy() Actor.StateMachine:Switch("Idle") return end
		local dir = workspace.CurrentCamera.CFrame.LookVector

		DashVelocity.Velocity = Vector3.new(dir.X, math.clamp(dir.Y, -0.4, 0.4), dir.Z).Unit * 60 :: Vector3
		--Root.CFrame = CFrame.lookAt(Root.Position, Root.Position + workspace.CurrentCamera.CFrame.LookVector * Vector3.new(1, 1, 1))
	end)
	
end


function ShadowMoveset.Reload(Actor : SharedTypes.Actor, CDObj, DefaultCooldown : number)
	local Reload : Sound = Actor.Folder.Sounds.Reload
	SoundUtilities.PlaySound(Actor.Rig.HumanoidRootPart, Reload, true)
	CDObj:SetTimer(DefaultCooldown)
	Actor.StateMachine:Switch("UsingAbility",  {PreserveAnimations = SharedStates.UsingAbilityPreserveAnims, WalkSpeed = 7, AbilityDuration = 1.5})
	ShadowMoveset._bullets = 6
	
end


local LastConnection : RBXScriptConnection
 --[[
 	Shadow's aim glock ability.
 	@param Actor - The actor.
 	@param CooldownObject - The ability's Cooldown Object.
 	@param DefaultCooldown - The cooldon object's default as stored in Cooldowns.
 ]]
function ShadowMoveset.Aim(Actor : SharedTypes.Actor, CooldownObject, DefaultCooldown : number)
	local Plr				  = game.Players.LocalPlayer
	local Mouse				  = Plr:GetMouse()
	local Aim : AnimationTrack = Actor.AnimationTracks.Aimming	
	if IsAiming() then CooldownObject:SetTimer(DefaultCooldown) ShadowMoveset.IsAiming = false 	Utilities:Flash(Actor.Rig, SharedFlashObjects["Grab Flash"]) Actor.StateMachine:Switch("Idle") Aim:Stop(0.8) return end
	CooldownObject:SetTimer(0.8)
	ShadowMoveset.IsAiming = true
	Aim:Play()
	Utilities:Flash(Actor.Rig, SharedFlashObjects["Endlag Flash"])

	local now = workspace:GetServerTimeNow()
	local ShootConnection  : RBXScriptConnection
	
	ShootConnection = Mouse.Button1Down:Connect(function()
		if workspace:GetServerTimeNow() - now < 0.8 then return end
		ShadowMoveset.Shoot(Actor)
	end)
	
	LastConnection = ShootConnection
	Actor.StateMachine:Switch("UsingAbility", {PreserveAnimations = SharedStates.UsingAbilityPreserveAnims, WalkSpeed = 7})
	Actor.StateMachine.OnSwitched:Once(function()
		ShootConnection:Disconnect()
	end)	
	
	return ShootConnection :: RBXScriptConnection
end






--[[
	Switch shadows Ability mode.
]]
function ShadowMoveset.SetMode(Actor : SharedTypes.Actor)
	ShadowMoveset._mode = if ShadowMoveset._mode == "Gun" then "Chaos" else "Gun"
	if ShadowMoveset._mode == "Chaos" then 
		ClientActor.RefreshCooldowns(Actor, ShadowData, ShadowData.Cooldowns, PlayerGui.GameUI.Game.Abilities.Bar, ShadowData.SecondSkillSet)
		ClientActor.RefreshAbilityInputs(ShadowMoveset, ShadowData, ShadowData.SecondSkillSet)
	else 
		ClientActor.RefreshCooldowns(Actor, ShadowData, ShadowData.Cooldowns, PlayerGui.GameUI.Game.Abilities.Bar, ShadowData.Skills)
		ClientActor.RefreshAbilityInputs(ShadowMoveset, ShadowData, ShadowData.SecondSkillSet)
	end;
	
end



--[[
	Shadow's chaos control.
	@param Actor - Actor object.
	@param CDObj - The ability's cooldown object.
	@param DefaultDuration - The default cooldown of this ability.
]]
ShadowMoveset["Chaos Control"] = function(Actor : SharedTypes.Actor, CDObj, DefaultDuration : number)
	local raycastparams : RaycastParams = RaycastParams.new() raycastparams.FilterDescendantsInstances = {Actor.Rig}
	local Kick			: AnimationTrack = Actor.AnimationTracks.Kick
	local _Ray = workspace:Raycast(workspace.CurrentCamera.CFrame.Position, game.Players.LocalPlayer:GetMouse().Hit.LookVector * 140, raycastparams)
	local KickVfx		= Actor.Folder.Vfx.Kick:Clone() :: BasePart
	local EffectTween = Utilities.Tween(KickVfx, TweenInfo.new(1.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Size = Vector3.new(7,7, 7)})

	
	EffectTween.Completed:Once(function()
		 Utilities.Tween(KickVfx, TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Size = Vector3.new(1, 1, 1)}, "Play").Completed:Once(function()
				KickVfx:Destroy()
		 end)
	end)
	
	if _Ray then

		local Exe = _Ray.Instance.Parent:FindFirstChildWhichIsA("Humanoid") and _Ray.Instance.Parent
		if Exe and Exe.Parent == workspace.Players.Executioners then 
			ActionRemote:FireServer("Chaos Snap Start")
			
			--Set cooldonwn to 25 if it landed.
			CDObj:SetTimer(25)
			KickVfx.CFrame = Actor.Rig.HumanoidRootPart.CFrame KickVfx.Parent = workspace
			EffectTween:Play()
			SoundUtilities.PlaySound(Actor.Rig.HumanoidRootPart, Actor.Folder.Sounds.Voicelines["Chaos Control"], true)
			
			--Lets make it have a 1.5s windup.
			task.delay(1.5, function()
				Kick:Play(nil, 4, 1)
				ActionRemote:FireServer("Chaos Control", Exe)
			end)
		else 
			CDObj:SetTimer(2)
		end
		
	else
		--Okay, lets just set the cooldown to 2 if chaos snap fails.
		CDObj:SetTimer(2)
	end
end


function ShadowMoveset.Start(Actor : SharedTypes.Actor, SkillData)
	local Plr				  = game.Players.LocalPlayer
	local Mouse				  = Plr:GetMouse()
	local Abilities : Frame =  Plr.PlayerGui:WaitForChild("GameUI"):WaitForChild("Game"):WaitForChild("Abilities")
	Abilities.Visible = true
	local AbilityIcons = Abilities:WaitForChild("Bar")
	local Character	= Actor.Rig
	local Sounds	= Actor.Folder.Sounds
	UserInputService.InputBegan:Connect(function(inmp)
		if inmp.KeyCode == Enum.KeyCode.H then 
			ShadowMoveset.SetMode(Actor)
		end;
	end)
	
	SoundUtilities.PlaySound(Character.HumanoidRootPart, Sounds.Voicelines["Awaken Chaos Snap"], true)
	local AimConnection : RBXScriptConnection
	AimConnection = RunService.RenderStepped:Connect(function()
		if Actor.Rig.Humanoid.Parent ~= Actor.Rig then 
			AimConnection:Disconnect()
			return;
		end;
		if IsAiming() then
			local HumanoidRootPart = Actor.Rig.HumanoidRootPart
			HumanoidRootPart.CFrame = HumanoidRootPart.CFrame:Lerp(CFrame.new(HumanoidRootPart.Position, Vector3.new(Mouse.Hit.Position.x, HumanoidRootPart.Position.Y, Mouse.Hit.Position.z)), 1 / 2)
			Actor.Rig.Humanoid.AutoRotate = false
		else
			Actor.Rig.Humanoid.AutoRotate = true
		end
	end)
	return AimConnection
end


return ShadowMoveset