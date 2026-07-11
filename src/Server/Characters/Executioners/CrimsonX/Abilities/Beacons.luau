--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")


local Shared = ReplicatedStorage.Shared

local Characters = Shared.Characters
local UtilFolder = Shared.Utilities

local CrimsonX_Fx = require(ReplicatedStorage.Shared.Characters.Executioners.CrimsonX.Dependencies["CrimsonX.Fx"])
local GeneralFx = require(ReplicatedStorage.Shared.Utilities.GeneralFx)
local AbilityPacketsHandlerServer = require(ServerScriptService.Server.Characters.AbilityNetwork.AbilityPacketsHandlerServer)
local CharacterManager = require(ServerScriptService.Server.ServerSystems.CharacterService.CharacterManager)
local ServerComponents = require(ServerScriptService.Server.ServerSystems.CharacterService.Dependencies.Ecs.ServerComponents)
local DamageService = require(ServerScriptService.Server.ServerSystems["DamageService"].DamageService)
local ServerTypes = require(ServerScriptService.Server.Types)
local Utilities = require(UtilFolder.Utilities)

local CrimsonXFolder = Characters.Executioners.CrimsonX
local CrimsonXSounds = CrimsonXFolder.Sounds
local CrimsonXVFX = CrimsonXFolder.VFX
local CrimsonXDependencies = CrimsonXFolder.Dependencies
local CrimsonX_Network = require(CrimsonXDependencies["CrimsonX.Network"])

local BeaconFolder = CrimsonXVFX.Beacons
local BeaconChoices = BeaconFolder:GetChildren()

local Beacons = {}

local beaconId = 0

local AbilityConfig: ServerTypes.AbilityConfig = {
	AbilityName = "Beacons",
	Cooldown = 3,
	Duration = 2.15
}

local CharacterWorld = CharacterManager.GetWorld()

function Beacons.InitAbility(CharacterObject: ServerTypes.RuntimeCharacterObject)
	local char = CharacterObject.Character
	local player = CharacterObject.Player
	local actor = CharacterObject.ActorEntity
	if not actor then return end

	local beacons = CharacterWorld:get(actor, ServerComponents.Beacons) :: {ServerComponents.Beacon}

	-- Everytime time a player joins, summon the beacons for them
	local playerAdded = Players.PlayerAdded:Connect(function(joinedPlayer: Player)
		for id, beacon in beacons do
			CrimsonX_Fx.SummonBeacon.PlayFx(char, {
				BeaconInstance = beacons[id].ClientModel,
				OwnerUsername  = player.Name,
				Placement      = beacon.CFrame,
				BeaconId       = id,
				Seed           = math.random(0, 255)
			}, joinedPlayer, false)
		end
	end)

	local function abilityStart(placeCF: CFrame)
		placeCF *= CFrame.Angles(0, math.rad(math.random(0,360)), 0)
		
		beaconId += 1
		local currentBeaconId = beaconId

		GeneralFx.Sound.PlayFx(char, {
			Sound = CrimsonXSounds.Moveset.Beacon.Place1
		})

			
		local newBeacon = Utilities:Randomize(BeaconChoices) :: Model

		-- Initialize server part for hurtboxes (to implement damaging logic for the beacon) when I come back, for now it's commented
		local serverPart = Instance.new("Part")
		serverPart.CFrame = placeCF
		serverPart.Transparency = 1
		serverPart.Anchored = true
		serverPart.Name = "ServerBeacon"
		serverPart.Parent = workspace

		local beaconSize = newBeacon:GetExtentsSize()

		local damagableComponent = DamageService.CreateBasicDamagableObject(100, serverPart, beaconSize)
		damagableComponent.OnDamageTaken:Connect(function(damageAmount: number)
			print(`Beacon taken {damagableComponent} damage, health is now {damagableComponent._health}`)
		end)
		damagableComponent.Died:Once(function()
			print(`Nooooo beacon died :(`)
		end)
		damagableComponent.Destroyed:Once(function()
			beacons[currentBeaconId] = nil
			CrimsonX_Fx.DestroyBeacon.PlayFx(currentBeaconId)
			serverPart:Destroy()
		end)
		
		beacons[currentBeaconId] = {
			CFrame = placeCF,
			ClientModel = newBeacon,
			DamageComponent = damagableComponent
		}

		task.delay(2.15 - math.clamp(player:GetNetworkPing(), 0, .2), function()			
			CrimsonX_Fx.SummonBeacon.PlayFx(char, {
				BeaconInstance = newBeacon,
				OwnerUsername  = player.Name,
				Placement      = placeCF,
				BeaconId       = currentBeaconId,
				Seed           = math.random(0, 255) -- Maximum is 255
			})
			return
		end)
	end

	local function abilityValidate(placeCF: CFrame): boolean
		return ((char.PrimaryPart :: BasePart).Position - placeCF.Position).Magnitude <= 25
	end

	local function abilityDestroy()
		playerAdded:Disconnect()
		for _, beacon in beacons do
			beacon.DamageComponent:Destroy()
		end
		table.clear(beacons)
	end

	AbilityPacketsHandlerServer.CreateAbilityListener(CharacterObject, CrimsonX_Network.packets.AbilityPacket_PlaceBeacon, AbilityConfig)(abilityStart, nil, abilityValidate, abilityDestroy)
end

-- CrimsonX_Network.packets.PlaceBeacon.listen(function(Data, Player)
-- 	local Character = Player.Character :: Model
-- 	local Root = Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	
-- 	if not Character or not Root then return end
	
-- 	SoundUtilities.PlaySound(Root, CrimsonXSounds.Moveset.Beacon.Place1, true)
		
-- 	task.delay(Data.Delay, function()
-- 		--basically we set it up this way so that we don't just have a single global for beacons
		
-- 		if not Character or not Root then return end

-- 		local BeaconFolder = CrimsonXVFX.Beacons
-- 		local BeaconChoices = BeaconFolder:GetChildren()

-- 		if #BeaconChoices <= 0 then
-- 			return
-- 		end
		
-- 		local NewBeacon = Utilities:Randomize(BeaconChoices):Clone() :: Model
-- 		NewBeacon.Name = `Beacon_{NewBeacon.Name}`
-- 		NewBeacon.Parent = workspace.Map.Game.Objects

-- 		NewBeacon:PivotTo(Data.CFrame)
		
-- 		if NewBeacon:FindFirstChild("Behavior") then
-- 			require(NewBeacon.Behavior):Init()
-- 		end

-- 		local BeaconData = {
-- 			Model = NewBeacon,
-- 			CFrame = Data.CFrame,
-- 			CreatedAt = os.clock(),
-- 		} :: BeaconData
		
-- 		SoundUtilities.PlaySound(Root, CrimsonXSounds.Moveset.Beacon.Place2, true)
-- 		NewBeacon:SetAttribute("Owner", Player.Name)
		
-- 		return
-- 	end)
-- end)

-- CrimsonX_Network.packets.Teleport.listen(function(Beacon, Player)
-- 	local Character = Player.Character
-- 	local Root = Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	
-- 	if not Character or not Root then return end
	
-- 	SoundUtilities.PlaySound(Root, CrimsonXSounds.Moveset.Beacon.Teleport, true)
-- 	SoundUtilities.PlaySound(Root, CrimsonXSounds.Moveset.Beacon.Appear, true)
	
-- 	Utilities:VFX(Character.HumanoidRootPart.TeleportVFX, 1)
	
-- 	Root.CFrame = Beacon:GetPivot()
-- 	Beacon:Destroy()
	
-- 	task.delay(1, function()
-- 		if not Character or not Root then return end
		
-- 		local RandomVoiceline = Utilities:Randomize(CrimsonXSounds.Voicelines.Teleport:GetChildren()) :: Sound
-- 		RandomVoiceline:Play()
-- 	end)
-- end)


return Beacons