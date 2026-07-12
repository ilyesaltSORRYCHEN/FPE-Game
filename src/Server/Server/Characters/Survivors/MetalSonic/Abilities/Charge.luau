--!strict
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage.Shared
local Server = ServerScriptService.Server
local ServerCharacters = Server.Characters
local ServerSystems = Server.ServerSystems

local MetalSonicFolder = Shared.Characters.Survivors.MetalSonic
local UtilFolder = Shared.Utilities
const Services = Shared.Services

local Utilities = require(UtilFolder.Utilities)
local SoundUtilities = require(UtilFolder.SoundUtilities)

local HitboxServiceFolder = Services.HitboxService

local AbilityPacketsHandlerServer = require(ServerCharacters.AbilityNetwork.AbilityPacketsHandlerServer)

local CharacterManager = require(ServerScriptService.Server.ServerSystems.CharacterService.CharacterManager)
local HitboxEnum = require(HitboxServiceFolder.HitboxDependencies.HitboxEnum)
local HitboxService = require(HitboxServiceFolder.HitboxService)
local HurtboxService = require(ServerSystems.HurtboxService.HurtboxService)
local ServerTypes = require(Server.Types)
local DamageService = require(ServerScriptService.Server.ServerSystems.DamageService.DamageService)

local Sounds = MetalSonicFolder.Sounds
local Dependencies = MetalSonicFolder.Dependencies

local Network = require(Dependencies["MetalSonic.Network"])

local ChargeSounds = Sounds.Moveset.Charge

local ChargeConfig: ServerTypes.AbilityConfig = {
	AbilityName = "Charge",
	Duration = 8,
	Cooldown = 0.1,
}

Network.packets.Charge.listen(function(Data, Player)
	local character = Player.Character :: MetalSonicModel
	
	local metalObj = CharacterManager.GetCharacterFromCharacterModel(character)
	if not metalObj then return end
	
	local rootPart = character:FindFirstChild("HumanoidRootPart") :: BasePart
	local humanoid = character:FindFirstChildOfClass("Humanoid") :: Humanoid
	local torso = character:FindFirstChild("Torso")
	
	local ChargeHitObject = HitboxService.new({
		Mode = HitboxEnum.Modes.Sphere;
		Target = HitboxEnum.Targets.Entity;

		OriginPart = rootPart;
		OverlapParams = HurtboxService.GetOverlapParamsFromId(metalObj._hurtboxId);

		VisualizeHitbox = true;
		SearchFunction = CharacterManager.GetCharacterFromHurtPart;
	})
	
	--TODO: make the thing actually cancels
	
	if Data.Cancel == true then
		print("end")
		ChargeHitObject:Stop()
		
		TweenService:Create(torso.SurfaceAppearance, TweenInfo.new(1), {
			EmissiveStrength = 0;
			EmissiveTint = Color3.new(1, 1, 1);
		}):Play()
		
		return
	end
	
	if not torso then 
		return;
	end;
	
	SoundUtilities.PlaySound(rootPart, ChargeSounds.Charging, true)
	
	TweenService:Create(torso.SurfaceAppearance, TweenInfo.new(1.5), {
		EmissiveStrength = 10;
		EmissiveTint = Color3.fromRGB(255, 65, 70);
	}):Play()

	ChargeHitObject.OnHit:Connect(function(hitCharObj)
		if hitCharObj == metalObj then
			return
		end
		
		local weld = Instance.new("Weld")
		weld.Part0 = rootPart
		weld.Part1 = hitCharObj.Character.PrimaryPart
		weld.Parent = character
		weld.C1 = CFrame.new(0, 2, -3) * CFrame.Angles(0, math.rad(180), 0)
		
		task.delay(Data.Duration, function()
			weld:Destroy()
		end)
		
		ChargeHitObject:Destroy()
		
		hitCharObj.DamagableComponent:TakeDamage(25, metalObj.DamageSourceComponent)
	end)

	-- local function abilityStart(AbilityData: nil)
	-- 	ChargeHitObject:Start({
	-- 		PositionOffset = rootPart.CFrame.LookVector * 3.5,
	-- 		Radius = 12,
	-- 	})
	-- end

	-- local function abilityStop(AbilityData: nil)
	-- 	ChargeHitObject:Stop()
	-- end

	-- local function abilityDestroy()
	-- 	if not ChargeHitObject then
	-- 		return
	-- 	end
		
	-- 	ChargeHitObject:Destroy()
	-- end
	
	task.delay(Data.Delay, function()
		SoundUtilities.PlaySound(rootPart, ChargeSounds.Release1, true)
		SoundUtilities.PlaySound(rootPart, ChargeSounds.Release2, true)
		SoundUtilities.PlaySound(rootPart, ChargeSounds.Release3, true)
	end)
	
	task.delay(Data.Duration, function()
		if torso.SurfaceAppearance.EmissiveStrength == 0 then
			return
		end
		
		TweenService:Create(torso.SurfaceAppearance, TweenInfo.new(1), {
			EmissiveStrength = 0;
			EmissiveTint = Color3.new(1, 1, 1);
		}):Play()
	end)
	
	-- AbilityPacketsHandlerServer.CreateAbilityListener(metalObj, Network.packets.AbilityPacket_Charge, ChargeConfig)(abilityStart, abilityStop, nil, abilityDestroy)
end)

type MetalSonicModel = typeof(MetalSonicFolder.Models.MetalSonic)

return nil