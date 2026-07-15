--!strict

--[[
    Initializes CrimsonX
	author: @awsomegamoraing (ft. memes)
]]

local Players		    = game:GetService("Players")
local RunService		= game:GetService('RunService')
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService		= game:GetService('TweenService')

local Shared            = ReplicatedStorage.Shared

local UtilFolder = Shared.Utilities

local CrimsonX = script.Parent

local Dependencies = CrimsonX.Dependencies

local Crimson_Fx_ModuleInstance = Dependencies["CrimsonX.Fx"]
local CrimsonX_Network = require(ReplicatedStorage.Shared.Characters.Executioners.CrimsonX.Dependencies["CrimsonX.Network"])
local PathfindTypes = require(ReplicatedStorage.Shared.Services.PathfindService.Dependencies.PathfindTypes)
local PathfindService = require(ReplicatedStorage.Shared.Services.PathfindService.PathfindService)
local CrimsonX_Fx = require(Crimson_Fx_ModuleInstance)

local AbilityPacketsHandler = require(Shared.Characters.Network.AbilityPacketsHandler)
local GeneralFx = require(UtilFolder.GeneralFx)

local Data         = require(Dependencies["CrimsonX.Data"])
local Network      = require(Dependencies["CrimsonX.Network"])
local CrimsonX_Config = require(Dependencies["CrimsonX.Config"])

local Types        = require(Shared.Types)

local jecs              = require(Shared.Packages.Jecs.jecs)
local SoundUtilities	= require(UtilFolder.SoundUtilities)
local Utilities	        = require(UtilFolder.Utilities)

local PlayersFolder = workspace.Players
local SurvivorsFolder = PlayersFolder.Survivors

local CrimsonXSounds	= CrimsonX.Sounds
local CrimsonXVFX	= CrimsonX.VFX

local Voicelines	  = CrimsonXSounds.Voicelines

local Entertainment = {
	Current = 0;
	AmountPerLaugh = 15;
	Max = 100;
}

local WarpConnections = {
	-- MoveWarpModel = nil :: RBXScriptConnection?,
	-- TweenWarpness = nil :: Tween?,
	CameraDistortionActive = false :: boolean
}

local Pathfinder: PathfindTypes.Pathfinder

local function setupBeaconButton(characterClassObject: Types.ClientCharacterObject<any,any,any>, NewBeacon: Model, beaconId: number)
	local Character = characterClassObject.Character

	local Player = Players.LocalPlayer
	local PlayerGui = Player:WaitForChild("PlayerGui")
	
	local Root = Character.PrimaryPart
	if not Root then return end

	-- local AnimationTracks = characterClassObject.AnimationTracks

	local NewStaticUI = CrimsonXVFX.UI.StaticEffect:Clone()
	NewStaticUI.Parent = PlayerGui
	local staticModule = require((NewStaticUI :: any).Static) :: {Init: () -> ()}
	if staticModule.Init then
		task.spawn(staticModule.Init)
	end
	NewStaticUI.ImageLabel.ImageTransparency = 1
	NewStaticUI.ImageLabel.Visible = true


	local NewTeleportButton = CrimsonXVFX.UI.BeaconIndicator:Clone()
	NewTeleportButton.Parent = Player.PlayerGui
	NewTeleportButton.Enabled = true
	NewTeleportButton.Adornee = NewBeacon

	NewTeleportButton.Teleport.Activated:Once(function()
		if not Character or not Root then return end
		AbilityPacketsHandler.FireAbility(Network.packets.AbilityPacket_Teleport, characterClassObject)(beaconId)

		-- Prevent crimson for clicking other teleports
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
		local FOVMultiplier = characterClassObject.ActorMultipliers.FieldOfView

		SpeedMultiplier:AddMultiplier("Teleport", 0)
		NewTeleportButton:Destroy()

		--FOVMultiplier:AddMultiplier("Teleport", 1)
		--FOVMultiplier:TweenMultiplier("Teleport", 1.71, 2, Enum.EasingStyle.Linear)

		local cam = characterClassObject.Camera

		-- local warpEffectModel = (CrimsonXVFX.WarpEffect :: Model):Clone()
		-- warpEffectModel.Parent = cam

		-- WarpConnections.MoveWarpModel = RunService.RenderStepped:Connect(function()
		-- 	warpEffectModel:PivotTo(cam.CFrame * CFrame.new(0, 0, -1))
		-- end)
		task.delay(.4, function()
			-- local distortion = 1
			-- RunService:BindToRenderStep("TeleportDistortion", Enum.RenderPriority.Camera.Value + 5,function(dt: number)
			-- 	if distortion <= .01 then
			-- 		RunService:UnbindFromRenderStep("TeleportDistortion")
			-- 		WarpConnections.CameraDistortionActive = false
			-- 		print("ended")
			-- 		return
			-- 	end
			-- 	cam.CFrame *= CFrame.new(0, 0, 0, distortion, 0, 0, 0, distortion, 0, 0, 0, 1)
			-- 	distortion -= dt * .45
			-- end)
			-- WarpConnections.CameraDistortionActive = true
			FOVMultiplier:AddMultiplier("Teleport", 1)
			FOVMultiplier:TweenMultiplier("Teleport", 1.71, 2.3, Enum.EasingStyle.Cubic)
		end)

		-- local tween = TweenService:Create(warpEffectModel.Distortion :: BasePart, TweenInfo.new(2.5, Enum.EasingStyle.Quad), {
		-- 	["Transparency"] = 2.5
		-- })
		-- tween:Play()
		-- WarpConnections.TweenWarpness = tween
		-- task.delay(2, function()
		-- 	if not Character or not Root then return end

		-- 	NewStaticUI.ImageLabel.ImageTransparency = 0
		-- 	CrimsonXSounds.Static:Play()

		-- 	local FOVMultiplier = characterClassObject.ActorMultipliers.FieldOfView
		-- 	FOVMultiplier:AddMultiplier("Teleport", .5, 1)
		-- 	FOVMultiplier:TweenMultiplier("Teleport", 1, 1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

		-- 	TweenService:Create(NewStaticUI.ImageLabel, TweenInfo.new(0.5), {
		-- 		["ImageTransparency"] = 1;
		-- 	}):Play()
		-- 	TweenService:Create(CrimsonXSounds.Static, TweenInfo.new(0.5), {
		-- 		["Volume"] = 0;
		-- 	}):Play()

		-- 	AnimationTracks.Moveset.BeaconTeleport:Play()
		-- 	NewTeleportButton:Destroy()

		-- 	task.delay(0.5, function()
		-- 		CrimsonXSounds.Static:Stop()
		-- 		CrimsonXSounds.Static.Volume = 0.5
		-- 		NewStaticUI:Destroy()
		-- 		return
		-- 	end)

		-- 	AnimationTracks.Moveset.BeaconTeleport.Ended:Once(function()
		-- 		SpeedMultiplier:RemoveMultiplier("Teleport")
		-- 	end)

		-- 	return
		-- end)
	end)

	-- Player.CharacterRemoving:Once(function()
	-- 	NewTeleportButton:Destroy()
	-- 	NewStaticUI:Destroy()
	-- 	return
	-- end)
end

local function chooseSurvivorForSeek(charRoot: BasePart, camera: Camera): Model?
	local survivors = SurvivorsFolder:GetChildren()
	if #survivors == 0 then
		return nil
	end

	local farthestChar: Model = survivors[1] :: Model
	local closestViewedChar: Model? = nil

	for _, survivor: Model in survivors do
		if not survivor:IsA("Model") then continue end
		local survivorRoot = survivor.PrimaryPart
		if not survivorRoot then continue end

		-- Update farther (if we haven't found a closest viewed char yet)
		if not closestViewedChar then
			if (survivorRoot.Position - charRoot.Position).Magnitude > ((farthestChar.PrimaryPart :: BasePart).Position - charRoot.Position).Magnitude then
				farthestChar = survivor
			end
		end

		-- Check if survivior is in line of sight
		local _, isView = camera:WorldToViewportPoint(survivorRoot.Position)
		if not isView then
			print(`{survivor.Name} cannot be viewed by the camera`)
			continue 
		end
		-- Check if something is blocking
		local result = workspace:Raycast(camera.CFrame.Position, (survivorRoot.Position - camera.CFrame.Position) * .95)
		if result then 
			print(`{survivor.Name} is blocked by a solid object {result.Instance}`)
			continue
		end
		
		if closestViewedChar then
			-- If this survivor is closer to us than the older one, then select him
			if (survivorRoot.Position - charRoot.Position).Magnitude < ((closestViewedChar.PrimaryPart :: BasePart).Position - charRoot.Position).Magnitude then
				closestViewedChar = survivor
			end
		else
			closestViewedChar = survivor
		end
	end
	
	local chosenCharacter: Model = closestViewedChar or farthestChar
	return chosenCharacter
end

local CrimsonXInit = {
	GetAbilities = Data.GetAbilities;
	Connections = {};
	
	["MainAttack"] = function(characterClassObject : ClientCrimsonXObject)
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
	["Beacon"]   = function(characterClassObject : ClientCrimsonXObject)
		local Character       = characterClassObject.Character
		local Root            = characterClassObject.HumanoidRootPart
		local StateMachine	  = characterClassObject.StateMachine
		local AnimationTracks = characterClassObject.AnimationTracks
		
		StateMachine:Switch("Ability", Data.Beacon.State)

		if not Character or not Root or not StateMachine then return end
		
		AnimationTracks.Moveset.BeaconPlace:Play()
		
		AbilityPacketsHandler.FireAbility(Network.packets.AbilityPacket_PlaceBeacon, characterClassObject)(Root.CFrame * CFrame.new(Vector3.new(0, -2.4, -4)))
	end;
	
	["Seek"]	 = function(characterClassObject : ClientCrimsonXObject)
		local character       = characterClassObject.Character
		local root            = characterClassObject.HumanoidRootPart
		local statemachine	  = characterClassObject.StateMachine
		local animationTracks = characterClassObject.AnimationTracks
		local camera          = characterClassObject.Camera
		local hum             = character:FindFirstChild("Humanoid") :: Humanoid
		
		local ChaseTheme = CrimsonXSounds.Moveset.Seek.Chase
		ChaseTheme:Play()
		
		local chosenCharacter = chooseSurvivorForSeek(root, camera) :: Model
		if not chosenCharacter then return end
		local chosenCharRoot = chosenCharacter:FindFirstChild("HumanoidRootPart") :: BasePart
		
		local StartingDistance = (root.Position - chosenCharRoot.Position).Magnitude
		
		print("Chosen character for seek:", chosenCharacter)

		local speedMultiplier = characterClassObject.ActorMultipliers.Speed
		local FOVMultiplier = characterClassObject.ActorMultipliers.FieldOfView

		local walkTarget
		local isJump: boolean = false
		
		Pathfinder.WaypointStartMove = function(waypoint: PathfindTypes.WaypointData)
			isJump = waypoint.Action == Enum.PathWaypointAction.Jump
		 	walkTarget = waypoint.Position
		end

		
		Pathfinder.GoalReached = function()
			print("goal reached")
			SoundUtilities.PlaySound(root, CrimsonXSounds.Moveset.Seek.Land, true)
			statemachine:Switch("Idle")
			
			task.delay(0.45, function()
				SoundUtilities.PlaySound(root, CrimsonXSounds.Moveset.Seek.Scream, true)
			end)
		end

		local hasPathStarted = false

		Pathfinder.PathfindStart = function()
			if hasPathStarted then
				return
			end
			hasPathStarted = true
			statemachine:Switch("Ability", Data.Seek.State)

			SoundUtilities.PlaySound(root, Voicelines.MyHands, true)
			GeneralFx.Flash.PlayFx(character, {})
			
			speedMultiplier:AddMultiplier("Seek", 5)
			speedMultiplier:TweenMultiplier("Seek", 30, 12, Enum.EasingStyle.Quad, Enum.EasingDirection.In, true, true)
			
			FOVMultiplier:AddMultiplier("Seek", 1)
			FOVMultiplier:TweenMultiplier("Seek", .5, .7)
			local thread = task.delay(1,function()
				FOVMultiplier:TweenMultiplier("Seek", 1.25, 12, Enum.EasingStyle.Quad, Enum.EasingDirection.In, true, true)
			end)

			local SeekRun = animationTracks.Moveset.Seek
			SeekRun.Looped = true

			SeekRun:Play()
			
			AbilityPacketsHandler.FireAbility(Network.packets.AbilityPacket_Seek, characterClassObject)(chosenCharacter.Name)

			local destroyConn = chosenCharacter.Destroying:Connect(function()
				statemachine:Switch("Idle")
			end)

			statemachine.OnSwitched:Once(function()
				destroyConn:Disconnect()
				ChaseTheme:Stop()
				Pathfinder:StopMove()
				RunService:UnbindFromRenderStep("Seek")
				speedMultiplier:RemoveMultiplier("Seek")
				FOVMultiplier:RemoveMultiplier("Seek")

				if SeekRun then
					SeekRun:Stop()
				end

				if coroutine.status(thread) ~= "dead" then
					coroutine.close(thread)
				end
			end)
		end

		Pathfinder:MoveToPart(chosenCharacter)

		RunService:BindToRenderStep("Seek", Enum.RenderPriority.Input.Value + 2, function(Elapsed: number)
			if not chosenCharRoot then
				return
			end
			
			local Distance = (root.Position - chosenCharRoot.Position).Magnitude
			
			if Distance <= CrimsonX_Config.SEEK_MIN_CHASE then
				ChaseTheme.PlaybackSpeed = 1.4
			elseif Distance >= StartingDistance then
				ChaseTheme.PlaybackSpeed = 0.5
			else
				local Alpha = (Distance - CrimsonX_Config.SEEK_MIN_CHASE) / (StartingDistance - CrimsonX_Config.SEEK_MIN_CHASE)
				ChaseTheme.PlaybackSpeed = (1 - Alpha) * 1.4
			end
			
			hum:MoveTo(walkTarget or root.Position)
			hum.Jump = isJump
		end)
		
		-- If the path takes way too long to calculate
		task.delay(5, function()
			if not hasPathStarted then
				ChaseTheme:Stop()
				Pathfinder:StopMove()
				RunService:UnbindFromRenderStep("Seek")
			end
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
		
		--Network.packets.Frisky_Play.send(nil, Player)
		AbilityPacketsHandler.FireAbility(Network.packets.AbilityPacket_FriskyPlay, characterClassObject)()
		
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
	
	Entertainment.Current = math.min(Entertainment.Current + 15, 100)
	
	Utilities:TweenBar(CrimsonXInit.NewMeter.Bar, {
		Min = Entertainment.Current;
		Max = 100;
		Speed = 0.5;
	})
	AbilityPacketsHandler.FireAbility(Network.packets.AbilityPacket_Laugh, characterClassObject)()
end


function CrimsonXInit:UseAbility(characterClassObject : ClientCrimsonXObject, abilityName : Data.CrimsonXAbilities)
	local statemachine = characterClassObject.StateMachine 
	if statemachine:IsState("Ability") then
		return;
	end;

	if CrimsonXInit[abilityName] then 
		CrimsonXInit[abilityName](characterClassObject)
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
	local char = characterClassObject.Character

	local Player = Players:GetPlayerFromCharacter(characterClassObject.Character) :: Player
	local PlayerGui = Player.PlayerGui
	local GameUI = PlayerGui:WaitForChild("GameUI", 15) :: typeof(PlayerGui.GameUI)
	
	local NewMeter = CrimsonXVFX.UI.Entertainment:Clone()
	NewMeter.Parent = GameUI.Character
	
	CrimsonXInit.NewMeter = NewMeter

	self.Connections.BeaconAdded = CrimsonX_Fx.SummonBeacon.OnFxPlayed:Connect(function(beaconModel: Model, id: number, ownerUsername: string)
		if Player.Name ~= ownerUsername then return end
		setupBeaconButton(characterClassObject, beaconModel, id)
	end)

	Pathfinder = PathfindService.new({
		AgentRadius = 5,
		WaypointSpacing = 12
	}, char)
	characterClassObject._janitor:Add(Pathfinder)


	local speedMultiplier = characterClassObject.ActorMultipliers.Speed
	local cam = characterClassObject.Camera

	local teleportDoneDestructor = CrimsonX_Network.packets.TeleportDone.listen(function(data: nil, player: Player)
		local NewStaticUI = PlayerGui:FindFirstChild("StaticEffect") :: any
		if not NewStaticUI then
			warn("Static effect UI doees not exist")
			return
		end
		
		NewStaticUI.ImageLabel.ImageTransparency = 0
		CrimsonXSounds.Static:Play()
		
		local FOVMultiplier = characterClassObject.ActorMultipliers.FieldOfView
		FOVMultiplier:StopTween("Teleport")
		FOVMultiplier:ModifyMultiplier("Teleport", .5)
		FOVMultiplier:TweenMultiplier("Teleport", 1, 1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

		-- if WarpConnections.TweenWarpness then
		-- 	WarpConnections.TweenWarpness:Destroy()
		-- 	WarpConnections.TweenWarpness = nil
		-- end
		-- if WarpConnections.MoveWarpModel then
		-- 	WarpConnections.MoveWarpModel:Disconnect()
		-- 	WarpConnections.MoveWarpModel = nil
		-- end
		-- if WarpConnections.CameraDistortionActive then
		-- 	RunService:UnbindFromRenderStep("TeleportDistortion")
		-- 	WarpConnections.CameraDistortionActive = false
		-- end
		
		-- local effect = cam:FindFirstChild("WarpEffect")
		-- if effect then
		-- 	effect:Destroy()
		-- end

		task.delay(2, function()
			FOVMultiplier:RemoveMultiplier("Teleport")
		end)
		TweenService:Create(NewStaticUI.ImageLabel, TweenInfo.new(0.5), {
			["ImageTransparency"] = 1;
		}):Play()
		TweenService:Create(CrimsonXSounds.Static, TweenInfo.new(0.5), {
			["Volume"] = 0;
		}):Play()

		animationTracks.Moveset.BeaconTeleport:Play()

		task.delay(0.5, function()
			CrimsonXSounds.Static:Stop()
			CrimsonXSounds.Static.Volume = 0.5
			NewStaticUI:Destroy()
			return
		end)

		animationTracks.Moveset.BeaconTeleport.Ended:Once(function()
			speedMultiplier:RemoveMultiplier("Teleport")
		end)

	end)
	characterClassObject._janitor:Add(teleportDoneDestructor)

	-- characterClassObject._janitor:Add(function()
	-- 	if WarpConnections.MoveWarpModel then
	-- 		WarpConnections.MoveWarpModel:Disconnect()
	-- 	end

	-- 	if WarpConnections.TweenWarpness then
	-- 		WarpConnections.TweenWarpness:Destroy()
	-- 	end
	-- end)

	return self.Connections :: {RBXScriptConnection}
end;

type ClientCrimsonXObject = Types.ClientCharacterObject<Types.DefaultExeStates, Types.UsingAbilityState, Data.CrimsonXAnimationTracks>

return CrimsonXInit