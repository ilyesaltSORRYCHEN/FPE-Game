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
local Shared            = ReplicatedStorage.Shared

local Assets = Shared.Assets
local Sounds = Assets.Sounds

local CrimsonX = script.Parent

local Dependencies = CrimsonX.Dependencies
local CharacterEcs = Shared.Characters["Characters.ECS"]
local EcsSystems   = require(CharacterEcs.Systems.EcsSystems)
local Components   = require(CharacterEcs.Components.Components)
local Types        = require(Shared.Types)
local Data         = require(Dependencies["CrimsonX.Data"])
local Network      = require(Dependencies["CrimsonX.Network"])
const CONFIG	   = require(Dependencies["CrimsonX.Config"])
local AbilityUtils = require(Shared.Utilities.AbilityUtilities)

--Network = Network.packets
---local UserInputService  = game:GetService('UserInputService')

local jecs              = require(Shared.Packages.Jecs.jecs)
local SoundUtilities	= require(Shared.Utilities.SoundUtilities)
local Utilities	        = require(Shared.Utilities.Utilities)

local CrimsonXSounds	= CrimsonX.Sounds
local CrimsonXVFX	= CrimsonX.VFX

local Voicelines	  = CrimsonXSounds.Voicelines

---wont be constant because skins can change the sounds.
---local ChargeWarn		= CrimsonXSounds:FindFirstChild("Danger") :: Sound ---yk that little WHOOSH sound that plays
--when CrimsonX is in the charge startup? that.


---Constants (in this case, ability network packets)
--const CHARGE_PACKET     = Network.Laugh
--const BEACON_PACKET     = Network.Beacon

local CrimsonXInit = {
	GetAbilities = Data.GetAbilities;
	["Laugh"]   = function(characterClassObject : ClientCrimsonXObject, CrimsonXWorld : jecs.World, CrimsonXEntity : jecs.Entity)
		--CHARGE_PACKET.send("Laugh Start")
		local character       = characterClassObject.Character
		local root            = characterClassObject.HumanoidRootPart
		local statemachine	  = characterClassObject.StateMachine
		
		SoundUtilities.PlaySound(root, CrimsonXSounds.Voicelines.Laugh, true)
		statemachine:Switch("Ability", Data.Laugh.State)
		
		EcsSystems.Flash(character, CrimsonXWorld:get(CrimsonXEntity, Data.Laugh.Flash) :: Components.FlashComponent)

		statemachine.OnSwitched:Once(function()
			SoundUtilities.PlaySound(root, Voicelines.Round3, true)
		end)
	end;
	
	["Seek"]	 = function(characterClassObject : ClientCrimsonXObject, CrimsonXWorld : jecs.World, CrimsonXEntity : jecs.Entity)
		--CHARGE_PACKET.send("Seeking")
		local character       = characterClassObject.Character
		local root            = characterClassObject.HumanoidRootPart
		local statemachine	  = characterClassObject.StateMachine
		local animationTracks = characterClassObject.AnimationTracks
		
		local abilityDuration = Data.Seek.State.AbilityDuration
		
		local SeekRun		  = animationTracks.Movement.Run
		SeekRun.Looped = true
		
		local SeekSpeed = 12
		local SeekMultiplier = 0.1
		local _SeekConnection : RBXScriptConnection
		local CrimsonXVelocity = Vector3.zero
		
		statemachine:Switch("Ability", Data.Seek.State)
		SoundUtilities.PlaySound(root, Voicelines.MyHands, true)
		
		EcsSystems.Flash(character, CrimsonXWorld:get(CrimsonXEntity, Data.Laugh.Flash) :: Components.FlashComponent)
		
		task.delay(1, function()
			if not character or not root or not statemachine then return end
			
			Sounds.Music.Drowning:Play()
			
			for _, Victim : Model in workspace.Players.Survivors:GetChildren() do
				if Victim and Victim:FindFirstChild("Humanoid") and Victim:FindFirstChild("HumanoidRootPart") then
					local VictimHum = Victim:FindFirstChild("Humanoid") :: Humanoid
					local VictimRoot = Victim:FindFirstChild("HumanoidRootPart") :: BasePart
					
					local Distance = (root.Position - VictimRoot.Position).Magnitude
						
					SeekRun:Play()
						
					TweenService:Create(root, TweenInfo.new(abilityDuration, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
						["CFrame"] = VictimRoot.CFrame;
					}):Play()
					

					task.delay(abilityDuration - (abilityDuration / 6), function()
						if not character or not root or not VictimRoot or not statemachine then return end
						SoundUtilities.PlaySound(root, Voicelines.Die, true)
					end)

					task.delay(abilityDuration, function()
						if not character or not root or not VictimRoot or not statemachine then return end
						SeekRun:Stop()
						SoundUtilities.PlaySound(VictimRoot, CrimsonXSounds.Moveset.Seek.Land, true)
						SoundUtilities.PlaySound(VictimRoot, CrimsonXSounds.Moveset.Seek.Scream, true)
						--_SeekConnection:Disconnect()
					end)
					
					--[[_SeekConnection = RunService.PreRender:Connect(function(Elapsed : number)
						if not character or not root or not VictimRoot or not statemachine then
							_SeekConnection:Disconnect()
						end
						SeekSpeed -= (Elapsed / 100) --* SeekMultiplier
						--SeekMultiplier += 0.01
						
						local NewCFrame, NewVelocity = TweenService:SmoothDamp(root.CFrame, VictimRoot.CFrame, Vector3.zero, SeekSpeed, math.huge, Elapsed)
						--print(Elapsed)
						root.CFrame = NewCFrame
					end)]]

					break
				end
			end
		end)
	end;
	
	["Beacon"]   = function(characterClassObject : ClientCrimsonXObject, CrimsonXWorld : jecs.World, CrimsonXEntity : jecs.Entity)
		--CHARGE_PACKET.send("Laugh Start")
		local character       = characterClassObject.Character
		local root            = characterClassObject.HumanoidRootPart
		local statemachine	  = characterClassObject.StateMachine
		
		statemachine:Switch("Ability", Data.Beacon.State)

		SoundUtilities.PlaySound(root, CrimsonXSounds.Moveset.Beacon.Place1, true)
		
		task.delay(1--[[2.15]], function()
			if not character or not root or not statemachine then return end
			
			local Player = Players:GetPlayerFromCharacter(character) :: Player
			local PlayerGui = Player.PlayerGui
			local Camera = workspace.CurrentCamera :: Camera
			local OriginalFOV = Camera.FieldOfView
			
			local NewBeacon : Model = CrimsonXVFX.Beacons:FindFirstChild(Utilities:Randomize(CrimsonXVFX.Beacons:GetChildren()).Name):Clone()
			NewBeacon.Parent = workspace.Map.Testing
			NewBeacon:PivotTo((root.CFrame * CFrame.new(Vector3.new(0, -2.2, 0)) * CFrame.Angles(0, math.rad(180), 0)))
			
			SoundUtilities.PlaySound(root, CrimsonXSounds.Moveset.Beacon.Place2, true)
			SoundUtilities.PlaySound(NewBeacon.PrimaryPart, CrimsonXSounds.Moveset.Beacon.MainAmbience1, true)
			SoundUtilities.PlaySound(NewBeacon.PrimaryPart, CrimsonXSounds.Moveset.Beacon.MainAmbience2, true)
			
			
			if NewBeacon and NewBeacon:FindFirstChild("Behavior") then
				require(NewBeacon.Behavior).Init()
			end
			
			
			local function ChangeVisibility(Opacity : number)
				for _, MeshPart : BasePart in character:GetDescendants() do
					for _, Exclude : string in {"RootPart", "HumanoidRootPart", "LeftEye", "RightEye"} do
						if MeshPart:IsA("BasePart") and MeshPart.Name ~= Exclude then
							MeshPart.Transparency = Opacity or 0
						end
					end
				end
			end
			
			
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
				if not character or not root or not statemachine then return end
				
				for _, OtherBillboard : BillboardGui in PlayerGui:GetChildren() do
					if OtherBillboard:IsA("BillboardGui") and OtherBillboard.Name == "BeaconIndicator" then
						if OtherBillboard ~= NewTeleportButton then
							OtherBillboard.Active = false
							task.delay(3, function()
								OtherBillboard.Active = true
							end)
						end
					end
				end
				
				ChangeVisibility(1)
				
				NewTeleportButton:Destroy()
				
				
				root.Anchored = true
				TweenService:Create(root, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
					["CFrame"] = NewBeacon:GetPivot() * CFrame.new(Vector3.new(0, 2.2, 0));
				}):Play()
				
				task.delay(2, function()
					if not character or not root or not statemachine then return end
					
					ChangeVisibility(0)
					
					Camera.FieldOfView = OriginalFOV - (OriginalFOV / 4)
					NewStaticUI.ImageLabel.ImageTransparency = 0
					CrimsonXSounds.Static:Play()
					
					
					TweenService:Create(Camera, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						["FieldOfView"] = OriginalFOV;
					}):Play()
					TweenService:Create(NewStaticUI.ImageLabel, TweenInfo.new(0.5), {
						["ImageTransparency"] = 1;
					}):Play()
					TweenService:Create(CrimsonXSounds.Static, TweenInfo.new(0.5), {
						["Volume"] = 0;
					}):Play()
					
					
					root:PivotTo(NewBeacon.PrimaryPart.CFrame)
					root.Anchored = false
					
					NewBeacon:Destroy()
					NewTeleportButton:Destroy()
					
					
					SoundUtilities.PlaySound(root, CrimsonXSounds.Moveset.Beacon.Teleport, true)
					SoundUtilities.PlaySound(root, CrimsonXSounds.Moveset.Beacon.Appear, true)
					
					Utilities:VFX(root.TeleportVFX, 2)
					
					task.delay(0.5, function()
						
						SoundUtilities.PlaySound(root, Utilities:Randomize(Voicelines.Teleport:GetChildren()), true)
						CrimsonXSounds.Static:Stop()
						CrimsonXSounds.Static.Volume = 0.5
						NewStaticUI:Destroy()
						
						return
					end)
				end)
			end)
			
			Player.CharacterRemoving:Connect(function()
				NewBeacon:Destroy()
				NewTeleportButton:Destroy()
				NewStaticUI:Destroy()
				return
			end)
		end)
	end;
};




function CrimsonXInit:UseAbility(characterClassObject : ClientCrimsonXObject, abilityName : Data.CrimsonXAbilities)
	local statemachine = characterClassObject.StateMachine 
	if statemachine:IsState("Ability") then
		return;
	end;

	if CrimsonXInit[abilityName] then 
		CrimsonXInit[abilityName](characterClassObject, Data:GetWorld(), Data:GetEntity())
	end;
end;



function CrimsonXInit:Init(characterClassObject : ClientCrimsonXObject, animationTracks : Data.CrimsonXAnimationTracks)  
	if RunService:IsServer() then 
		return;
	end;
	
	CrimsonX.VFX.TeleportVFX:Clone().Parent = characterClassObject.HumanoidRootPart
	
	Data.construct(characterClassObject.HumanoidRootPart, animationTracks)
end;

type ClientCrimsonXObject = Types.ClientCharacterObject<Types.DefaultExeStates, Types.UsingAbilityState, Data.CrimsonXAnimationTracks>

--type BeaconType = Model : {PrimaryPart : BasePart, Behavior : ModuleScript}
--[[type BeaconContents = {Origin : BasePart, Behavior : ModuleScript}
type CrimsonXBeacon = Model<BeaconContents>]]



return CrimsonXInit