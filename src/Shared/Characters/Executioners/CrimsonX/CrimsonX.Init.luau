--!strict

--[[
    Initializes CrimsonX, the dependencies shouldn't
    be used outside of this.

	author: @awsomegamoraing
]]

local Players		    = game:GetService("Players")
local RunService		= game:GetService('RunService')
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService		= game:GetService('TweenService')
local UserInputService	= game:GetService('UserInputService')

local Shared            = ReplicatedStorage.Shared

local Assets = Shared.Assets
local UtilFolder = Shared.Utilities
local Packages = Shared.Packages

local Sounds = Assets.Sounds

local CrimsonX = script.Parent

local Dependencies = CrimsonX.Dependencies
local CharacterEcs = Shared.Characters.CharactersEcs

local AbilityPacketsHandler = require(ReplicatedStorage.Shared.Characters.Network.AbilityPacketsHandler)
local EcsSystems   = require(CharacterEcs.Systems.EcsSystems)
local Components   = require(CharacterEcs.Components.Components)

local Data         = require(Dependencies["CrimsonX.Data"])
local Network      = require(Dependencies["CrimsonX.Network"])
const CONFIG	   = require(Dependencies["CrimsonX.Config"])

local Types        = require(Shared.Types)
local BaseNetwork        = require(Shared.BaseNetwork)
local AbilityUtils = require(Shared.Utilities.AbilityUtilities)

local Signal       		= require(Packages.Signal)
local jecs              = require(Shared.Packages.Jecs.jecs)
local SoundUtilities	= require(UtilFolder.SoundUtilities)
local Utilities	        = require(UtilFolder.Utilities)

local CrimsonXSounds	= CrimsonX.Sounds
local CrimsonXVFX	= CrimsonX.VFX

local Voicelines	  = CrimsonXSounds.Voicelines

local Entertainment = {
	Current = 0;
	AmountPerLaugh = 15;
	Max = 100;
}

local CrimsonXInit = {
	GetAbilities = Data.GetAbilities;
	Connections = {};
	
	--[["MainAttack"] = function(characterClassObject : ClientCrimsonXObject, CrimsonXWorld : jecs.World, CrimsonXEntity : jecs.Entity)
		local character       = characterClassObject.Character
	 	local root            = characterClassObject.HumanoidRootPart
	 	local statemachine	  = characterClassObject.StateMachine
		
	 	local Player = Players:GetPlayerFromCharacter(character) :: Player
	 	AbilityPacketsUtility.FireAbility(Network.packets.AbilityPacket_MainAttack, characterClassObject)()
	end;]]
	
	["Beacon"]   = function(characterClassObject : ClientCrimsonXObject, CrimsonXWorld : jecs.World, CrimsonXEntity : jecs.Entity)
		local character       = characterClassObject.Character
		local root            = characterClassObject.HumanoidRootPart
		local statemachine	  = characterClassObject.StateMachine
		local animationTracks = characterClassObject.AnimationTracks
		
		statemachine:Switch("Ability", Data.Beacon.State)

		if not character or not root or not statemachine then return end

		local Player = Players:GetPlayerFromCharacter(character) :: Player
		local PlayerGui = Player.PlayerGui
		local Camera = workspace.CurrentCamera :: Camera
		local OriginalFOV = Camera.FieldOfView
		
		animationTracks.Moveset.BeaconPlace:Play()

		Network.packets.PlaceBeacon.send({
			CFrame = root.CFrame * CFrame.new(Vector3.new(0, -2.2, 0)) * CFrame.Angles(0, math.rad(180), 0);
			BeaconType = "Default";
			Delay = 2.15;
		}, Player)
	end;
	
	["Seek"]	 = function(characterClassObject : ClientCrimsonXObject, CrimsonXWorld : jecs.World, CrimsonXEntity : jecs.Entity)
		--CHARGE_PACKET.send("Seeking")
		local character       = characterClassObject.Character
		local root            = characterClassObject.HumanoidRootPart
		local statemachine	  = characterClassObject.StateMachine
		local animationTracks = characterClassObject.AnimationTracks
		local abilityDuration = Data.Seek.State.AbilityDuration

		local Player = Players:GetPlayerFromCharacter(character)

		local SeekRun		  = animationTracks.Moveset.Seek
		SeekRun.Looped = true

		SeekRun:Play()
		Network.packets.Seek.send(CONFIG.SEEK_SPEED, Player)

		statemachine:Switch("Ability", Data.Seek.State)
		SoundUtilities.PlaySound(root, Voicelines.MyHands, true)

		EcsSystems.Flash(character, CrimsonXWorld:get(CrimsonXEntity, Data.Laugh.Flash) :: Components.FlashComponent)

		statemachine.OnSwitched:Once(function()
			SeekRun:Stop()
		end)
	end;
	
	["Frisky Play"] = function(characterClassObject : ClientCrimsonXObject, CrimsonXWorld : jecs.World, CrimsonXEntity : jecs.Entity)
		local character       = characterClassObject.Character
		local root            = characterClassObject.HumanoidRootPart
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
	local character       = characterClassObject.Character
	local root            = characterClassObject.HumanoidRootPart
	local statemachine	  = characterClassObject.StateMachine
	local animationTracks = characterClassObject.AnimationTracks

	local LaughTrack	  = animationTracks.Moveset.Laugh
	LaughTrack.Looped = false

	LaughTrack:Play()

	SoundUtilities.PlaySound(root, CrimsonXSounds.Voicelines.Laugh, true)
	statemachine:Switch("Ability", Data.Laugh.State)
	
	if Entertainment.Current >= Entertainment.Max then
		Entertainment.Current = Entertainment.Max
	else
		Entertainment.Current += Entertainment.AmountPerLaugh
	end
	CrimsonXInit.Signal:Fire(Entertainment.Current)

	statemachine.OnSwitched:Once(function()
		SoundUtilities.PlaySound(root, Voicelines.TryAgain, true)
	end)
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



function CrimsonXInit:Init(characterClassObject : ClientCrimsonXObject, animationTracks : Data.CrimsonXAnimationTracks) : ({RBXScriptConnection})?
	if RunService:IsServer() then 
		return nil;
	end;
	
	local Character = characterClassObject.Character
	local Humanoid = Character:FindFirstChildOfClass("Humanoid") :: Humanoid
	
	local Player = Players:GetPlayerFromCharacter(Character) :: Player
	local PlayerGui = Player.PlayerGui
	local GameUI = PlayerGui:WaitForChild("GameUI", 15) :: typeof(PlayerGui.GameUI)
	
	local NewMeter = CrimsonXVFX.UI.Entertainment:Clone()
	NewMeter.Parent = GameUI.Character
	
	local function UpdateMeter(GivenAmount : number)
		Utilities:TweenBar(NewMeter.Bar, {
			Min = GivenAmount;
			Max = Entertainment.Max;
			Speed = 0.5;
		})
	end
	
	if CrimsonXInit.Signal then
		CrimsonXInit.Signal:DisconnectAll()
		CrimsonXInit.Signal:Destroy()
	end
	CrimsonXInit.Signal = Signal.new()
	
	--[[self.Connections.IdleTap = animationTracks.Movement.Idle:GetMarkerReachedSignal("Step"):Connect(function()
		if Humanoid.MoveDirection.Magnitude < 0.5 and Humanoid.FloorMaterial ~= Enum.Material.Air then
			BaseNetwork.Utilities.packets.Sound.send({
				Origin = characterClassObject.HumanoidRootPart;
				Sound = CrimsonXSounds.Movement.Step;
				Play = true;
			}, Players:GetPlayerFromCharacter(Character))
		end
	end)]]
	
	UpdateMeter(Entertainment.Current)
	CrimsonXInit.Signal:Connect(UpdateMeter)
	
	self.Connections.Beacon = workspace.Map.Game.Objects.ChildAdded:Connect(function(NewBeacon)
		if NewBeacon.Name:find("Beacon") and NewBeacon:IsA("Model") and NewBeacon:GetAttribute("Owner") == Player.Name then
			local Root            = characterClassObject.HumanoidRootPart
			
			local Player = Players:GetPlayerFromCharacter(Character) :: Player
			local PlayerGui = Player.PlayerGui
			
			local NewStaticUI = CrimsonXVFX.UI.StaticEffect:Clone()
			NewStaticUI.Parent = PlayerGui
			NewStaticUI.Static.Enabled = true
			NewStaticUI.ImageLabel.ImageTransparency = 1
			NewStaticUI.ImageLabel.Visible = true


			local NewTeleportButton = CrimsonXVFX.UI.BeaconIndicator:Clone()
			NewTeleportButton.Parent = Player.PlayerGui
			NewTeleportButton.Enabled = true
			NewTeleportButton.Adornee = NewBeacon
			

			NewTeleportButton.Teleport.MouseButton1Click:Connect(function()
				if not Character or not Root then return end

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
				
				local DelayDuration = 2
				local SpeedMultiplier = Utilities:NewMultiplier(Character, "Speed", "Teleport", 0)
				
				NewTeleportButton:Destroy()
				
				Network.packets.Teleport.send({
					Beacon = NewBeacon;
					Delay = DelayDuration;
				}, Player)

				task.delay(2, function()
					if not Character or not Root then return end
					
					NewStaticUI.ImageLabel.ImageTransparency = 0
					CrimsonXSounds.Static:Play()
					
					local FOVMultiplier = Utilities:NewMultiplier(Character, "FieldOfView", "Teleport", 0.25)
					
					TweenService:Create(FOVMultiplier, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						["Value"] = 1;
					}):Play()
					TweenService:Create(NewStaticUI.ImageLabel, TweenInfo.new(0.5), {
						["ImageTransparency"] = 1;
					}):Play()
					TweenService:Create(CrimsonXSounds.Static, TweenInfo.new(0.5), {
						["Volume"] = 0;
					}):Play()
					
					animationTracks.Moveset.BeaconTeleport:Play()
					NewTeleportButton:Destroy()

					task.delay(0.5, function()
						CrimsonXSounds.Static:Stop()
						CrimsonXSounds.Static.Volume = 0.5
						NewStaticUI:Destroy()
						return
					end)
					
					task.delay(1, function()
						FOVMultiplier:Destroy()
						return
					end)
					
					animationTracks.Moveset.BeaconTeleport.Ended:Once(function()
						SpeedMultiplier:Destroy()
					end)
					
					return
				end)
			end)

			Player.CharacterRemoving:Connect(function()
				NewTeleportButton:Destroy()
				NewStaticUI:Destroy()
				return
			end)
		end
	end)
	
	Data.construct(characterClassObject.HumanoidRootPart, animationTracks)
	
	return self.Connections :: {RBXScriptConnection}
end;

type ClientCrimsonXObject = Types.ClientCharacterObject<Types.DefaultExeStates, Types.UsingAbilityState, Data.CrimsonXAnimationTracks>

--type BeaconType = Model : {PrimaryPart : BasePart, Behavior : ModuleScript}
--[[type BeaconContents = {Origin : BasePart, Behavior : ModuleScript}
type CrimsonXBeacon = Model<BeaconContents>]]

return CrimsonXInit