--!strict

--[[
    Initializes CrimsonX
	author: @awsomegamoraing
]]

local Players		    = game:GetService("Players")
local RunService		= game:GetService('RunService')
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService		= game:GetService('TweenService')

local Shared            = ReplicatedStorage.Shared

local UtilFolder = Shared.Utilities

local CrimsonX = script.Parent

local Dependencies = CrimsonX.Dependencies

local Crimson_Fx_ModuleInstance = ReplicatedStorage.Shared.Characters.Executioners.CrimsonX.Dependencies["CrimsonX.Fx"]
local CrimsonX_Fx = require(ReplicatedStorage.Shared.Characters.Executioners.CrimsonX.Dependencies["CrimsonX.Fx"])
local CrimsonX_Network = require(ReplicatedStorage.Shared.Characters.Executioners.CrimsonX.Dependencies["CrimsonX.Network"])
local AbilityPacketsHandler = require(ReplicatedStorage.Shared.Characters.Network.AbilityPacketsHandler)
local GeneralFx = require(ReplicatedStorage.Shared.Utilities.GeneralFx)

local Data         = require(Dependencies["CrimsonX.Data"])
local Network      = require(Dependencies["CrimsonX.Network"])
const CONFIG	   = require(Dependencies["CrimsonX.Config"])

local Types        = require(Shared.Types)

local jecs              = require(Shared.Packages.Jecs.jecs)
local SoundUtilities	= require(UtilFolder.SoundUtilities)
local Utilities	        = require(UtilFolder.Utilities)

local CrimsonXSounds	= CrimsonX.Sounds
local CrimsonXVFX	= CrimsonX.VFX

local Voicelines	  = CrimsonXSounds.Voicelines

local Entertainment = {
	Current = CONFIG.LAUGH_STARTING_AMOUNT;
	AmountPerLaugh = CONFIG.AMOUNT_PER_LAUGH;
	Max = CONFIG.MAX_LAUGH;
}

function setupBeaconButton(characterClassObject: Types.ClientCharacterObject<any,any,any>, NewBeacon: Model, beaconId: number)
	local Character = characterClassObject.Character
	local Player = Players:GetPlayerFromCharacter(Character) :: Player

	local PlayerGui = Player:WaitForChild("PlayerGui")
	
	local Root = Character.PrimaryPart
	if not Root then return end

	local AnimationTracks = characterClassObject.AnimationTracks

	local NewStaticUI = CrimsonXVFX.UI.StaticEffect:Clone()
	NewStaticUI.Parent = PlayerGui
	NewStaticUI.Static.Enabled = true
	NewStaticUI.ImageLabel.ImageTransparency = 1
	NewStaticUI.ImageLabel.Visible = true


	local NewTeleportButton = CrimsonXVFX.UI.BeaconIndicator:Clone()
	NewTeleportButton.Parent = Player.PlayerGui
	NewTeleportButton.Enabled = true
	NewTeleportButton.Adornee = NewBeacon

	NewTeleportButton.Teleport.Activated:Once(function()
		if not Character or not Root then return end
		AbilityPacketsHandler.FireAbility(Network.packets.AbilityPacket_Teleport, characterClassObject)(beaconId)

		for _, OtherBillboard : BillboardGui in PlayerGui:GetChildren() do
			if OtherBillboard:IsA("BillboardGui") and OtherBillboard.Name:find("Beacon") then
				if OtherBillboard ~= NewTeleportButton then
					OtherBillboard.Active = false
					task.delay(3, function()
						OtherBillboard.Active = true
					end)
				end
			end
		end

		local SpeedMultiplier = characterClassObject.ActorMultipliers.Speed

		SpeedMultiplier:AddMultiplier("Teleport", 0)
		NewTeleportButton:Destroy()

		task.delay(2, function()
			if not Character or not Root then return end

			--Network.packets.Teleport.send(NewBeacon)
			NewStaticUI.ImageLabel.ImageTransparency = 0
			CrimsonXSounds.Static:Play()

			local FOVMultiplier = characterClassObject.ActorMultipliers.FieldOfView
			FOVMultiplier:AddMultiplier("Teleport", .5, 1)
			FOVMultiplier:TweenMultiplier("Teleport", 1, 1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

			TweenService:Create(NewStaticUI.ImageLabel, TweenInfo.new(0.5), {
				["ImageTransparency"] = 1;
			}):Play()
			TweenService:Create(CrimsonXSounds.Static, TweenInfo.new(0.5), {
				["Volume"] = 0;
			}):Play()

			AnimationTracks.Moveset.BeaconTeleport:Play()
			NewTeleportButton:Destroy()

			task.delay(0.5, function()
				CrimsonXSounds.Static:Stop()
				CrimsonXSounds.Static.Volume = 0.5
				NewStaticUI:Destroy()
				return
			end)

			AnimationTracks.Moveset.BeaconTeleport.Ended:Once(function()
				SpeedMultiplier:RemoveMultiplier("Teleport")
			end)

			return
		end)
	end)

	Player.CharacterRemoving:Once(function()
		NewTeleportButton:Destroy()
		NewStaticUI:Destroy()
		return
	end)
end

local CrimsonXInit = {
	GetAbilities = Data.GetAbilities;
	Connections = {};
	
	["MainAttack"] = function(characterClassObject : ClientCrimsonXObject, CrimsonXWorld : jecs.World, CrimsonXEntity : jecs.Entity)
		local Character       = characterClassObject.Character

		local AnimationTracks = characterClassObject.AnimationTracks
		
		local Humanoid = Character:FindFirstChild("Humanoid") :: Humanoid
				
		local M1 = AnimationTracks.Moveset.M1
		local M1_Run = AnimationTracks.Moveset.M1_Run
		
		if Humanoid.WalkSpeed ~= Humanoid:GetAttribute("BaseSpeed") then
			M1_Run:Play()
			return
		end
		
		M1:Play()
		AbilityPacketsHandler.FireAbility(Network.packets.AbilityPacket_MainAttack, characterClassObject)()
	end;
	["Beacon"]   = function(characterClassObject : ClientCrimsonXObject, CrimsonXWorld : jecs.World, CrimsonXEntity : jecs.Entity)
		local Character       = characterClassObject.Character
		local Root            = characterClassObject.HumanoidRootPart
		local StateMachine	  = characterClassObject.StateMachine
		local AnimationTracks = characterClassObject.AnimationTracks
		
		StateMachine:Switch("Ability", Data.Beacon.State)

		if not Character or not Root or not StateMachine then return end
		
		AnimationTracks.Moveset.BeaconPlace:Play()
		
		AbilityPacketsHandler.FireAbility(Network.packets.AbilityPacket_PlaceBeacon, characterClassObject)(Root.CFrame * CFrame.new(Vector3.new(0, -2.4, -4)))
		-- Network.packets.PlaceBeacon.send({
		-- 	CFrame = Root.CFrame * CFrame.new(Vector3.new(0, -2.4, -4)) * CFrame.Angles(0, math.rad(math.random(0, 360)), 0);
		-- 	BeaconType = "Default";
		-- 	Delay = 2.15;
		-- }, Player)

	end;
	
	["Seek"]	 = function(characterClassObject : ClientCrimsonXObject, CrimsonXWorld : jecs.World, CrimsonXEntity : jecs.Entity)
		--CHARGE_PACKET.send("Seeking")
		local character       = characterClassObject.Character
		local root            = characterClassObject.HumanoidRootPart
		local statemachine	  = characterClassObject.StateMachine
		local animationTracks = characterClassObject.AnimationTracks

		local Player = Players:GetPlayerFromCharacter(character)

		local SeekRun		  = animationTracks.Moveset.Seek
		SeekRun.Looped = true

		SeekRun:Play()
		Network.packets.Seek.send(CONFIG.SEEK_SPEED, Player)

		statemachine:Switch("Ability", Data.Seek.State)
		SoundUtilities.PlaySound(root, Voicelines.MyHands, true)

		local speedMultiplier = characterClassObject.ActorMultipliers.Speed
		speedMultiplier:AddMultiplier("Seek", 0)
		speedMultiplier:TweenMultiplier("Seek", 1, 12, Enum.EasingStyle.Quad, Enum.EasingDirection.In, false, true)

		--EcsSystems.Flash(character, CrimsonXWorld:get(CrimsonXEntity, Data.Laugh.Flash) :: Components.FlashComponent)
		GeneralFx.Flash.PlayFx(character, {})

		statemachine.OnSwitched:Once(function()
			SeekRun:Stop()
		end)
	end;
	
	["Frisky Play"] = function(characterClassObject : ClientCrimsonXObject, CrimsonXWorld : jecs.World, CrimsonXEntity : jecs.Entity)
		local character       = characterClassObject.Character
		local statemachine	  = characterClassObject.StateMachine
		local animationTracks = characterClassObject.AnimationTracks
		
		local FriskyStance = animationTracks.Moveset.FriskyStance
		FriskyStance.Looped = true
		
		local Player = Players:GetPlayerFromCharacter(character) :: Player
		
		statemachine:Switch("Ability", Data.Beacon.State)
		
		FriskyStance:Play()
		
		Network.packets.Frisky_Play.send(nil, Player)
		
		statemachine.OnSwitched:Once(function()
			FriskyStance:Stop()
		end)
	end;
};


function CrimsonXInit.Laugh(characterClassObject : ClientCrimsonXObject, CrimsonXWorld : jecs.World, CrimsonXEntity : jecs.Entity)
	local root            = characterClassObject.HumanoidRootPart
	local statemachine	  = characterClassObject.StateMachine
	local animationTracks = characterClassObject.AnimationTracks

	local LaughTrack	  = animationTracks.Moveset.Laugh
	LaughTrack.Looped = false

	LaughTrack:Play()

	SoundUtilities.PlaySound(root, CrimsonXSounds.Voicelines.Laugh, true)
	statemachine:Switch("Ability", Data.Laugh.State)
	
	Entertainment.Current = math.min(Entertainment.Current + CONFIG.AMOUNT_PER_LAUGH, CONFIG.MAX_LAUGH)
	
	Utilities:TweenBar(CrimsonXInit.NewMeter.Bar, {
		Min = Entertainment.Current;
		Max = CONFIG.MAX_LAUGH;
		Speed = 0.5;
	})
	AbilityPacketsHandler.FireAbility(CrimsonX_Network.packets.AbilityPacket_Laugh, characterClassObject)()
end


function CrimsonXInit:UseAbility(characterClassObject : ClientCrimsonXObject, abilityName : Data.CrimsonXAbilities)
	local statemachine = characterClassObject.StateMachine 
	if statemachine:IsState("Ability") then
		return;
	end;

	if CrimsonXInit[abilityName] then 
		CrimsonXInit[abilityName](characterClassObject, Data:GetWorld(), Data:GetEntity())
	else
		-- If the ability name is not found, use the default (which is directly firing off the ability packet)
		local mainPacket = (Network.packets :: any)[`AbilityPacket_{abilityName}`]
		if not mainPacket then
			warn(`No ability packet found for {abilityName} for {characterClassObject.Character.Name}`)
			return
		end
		AbilityPacketsHandler.FireAbility(mainPacket, characterClassObject)()
	end;
end;

function CrimsonXInit.GetFxModule(): ModuleScript
	return Crimson_Fx_ModuleInstance
end

function CrimsonXInit:Init(characterClassObject : ClientCrimsonXObject, animationTracks : Data.CrimsonXAnimationTracks) : ({RBXScriptConnection})?
	if RunService:IsServer() then 
		return nil;
	end;
	
	local Player = Players:GetPlayerFromCharacter(characterClassObject.Character) :: Player
	local PlayerGui = Player.PlayerGui
	local GameUI = PlayerGui:WaitForChild("GameUI", 15) :: typeof(PlayerGui.GameUI)
	
	local NewMeter = CrimsonXVFX.UI.Entertainment:Clone()
	NewMeter.Parent = GameUI.Character
	
	CrimsonXInit.NewMeter = NewMeter
	local beaconAdded = CrimsonX_Fx.SummonBeacon.OnFxPlayed:Connect(function(beaconModel: Model, id: number, ownerUsername: string)
		if Player.Name ~= ownerUsername then return end
		setupBeaconButton(characterClassObject, beaconModel, id)
	end)

	characterClassObject._janitor:Add(beaconAdded)

	--[[self.Connections.IdleTap = animationTracks.Movement.Idle:GetMarkerReachedSignal("Step"):Connect(function()
		if Humanoid.MoveDirection.Magnitude < 0.5 and Humanoid.FloorMaterial ~= Enum.Material.Air then
			BaseNetwork.Utilities.packets.Sound.send({
				Origin = characterClassObject.HumanoidRootPart;
				Sound = CrimsonXSounds.Movement.Step;
				Play = true;
			}, Players:GetPlayerFromCharacter(Character))
		end
	end)]]
	
	Data.construct(characterClassObject.HumanoidRootPart, animationTracks)
	
	return self.Connections :: {RBXScriptConnection}
end;

type ClientCrimsonXObject = Types.ClientCharacterObject<Types.DefaultExeStates, Types.UsingAbilityState, Data.CrimsonXAnimationTracks>

--type BeaconType = Model : {PrimaryPart : BasePart, Behavior : ModuleScript}
--[[type BeaconContents = {Origin : BasePart, Behavior : ModuleScript}
type CrimsonXBeacon = Model<BeaconContents>]]

return CrimsonXInit