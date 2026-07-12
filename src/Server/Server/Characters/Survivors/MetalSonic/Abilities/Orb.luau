--!strict

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage.Shared
local Packages = Shared.Packages
local UtilFolder = Shared.Utilities
local Services = Shared.Services

local MetalSonicFolder = Shared.Characters.Survivors.MetalSonic

local CharacterManager = require(ServerScriptService.Server.ServerSystems.CharacterService.CharacterManager)
local Utilities = require(UtilFolder.Utilities)
local GeneralFX = require(UtilFolder.GeneralFx)
local SoundUtilities = require(UtilFolder.SoundUtilities)
local DamageService = require(ServerScriptService.Server.ServerSystems.DamageService.DamageService)

local CastService = require(Services.CastService.CastService)
local CastEnum = require(Services.CastService.Dependencies.CastEnum)

local Sounds = MetalSonicFolder.Sounds
local VFX = MetalSonicFolder.VFX

local Dependencies = MetalSonicFolder.Dependencies

local Network = require(Dependencies["MetalSonic.Network"])

local CastTermination = script.Parent.OrbTermination

Network.packets.Orb.listen(function(Data, Player)
	local Character = Player.Character :: ModelExample

	if not Character then
		return
	end
	local charObj = CharacterManager.GetCharacterFromCharacterModel(Character)
	if not charObj then return end
	
	local RootPart = Character:FindFirstChild("HumanoidRootPart") :: BasePart
	local Humanoid = Character:FindFirstChildOfClass("Humanoid") :: Humanoid
	local VFXPart = Character:FindFirstChild("OrbVFX")
	
	local OrbClone = VFX.Projectile
	
	Utilities:VFX(Character.VFX, true)
	
	task.delay(Data.Delay, function()
		if not Character or not RootPart or not Humanoid then return end
		
		local rayParams = RaycastParams.new()
		rayParams.FilterType = Enum.RaycastFilterType.Exclude
		rayParams.FilterDescendantsInstances = {Character}

		local caster = CastService.new(CastEnum.Modes.Raycast, CastEnum.Targets.Object, rayParams, OrbClone, CastTermination)

		caster.CastBehavior.Acceleration = Vector3.new(0, -0.5, 0)

		caster.OnHit:Connect(function(castData, rayResult, segVelo)
			local hit = rayResult.Instance :: BasePart
			if not hit then
				return
			end

			local damageComponent = DamageService.GetDamagableObjectFromHurtPart(hit)
			if not damageComponent then return end

			damageComponent:TakeDamage(12.5, charObj.DamageSourceComponent)
		end)

		local charCF = Character:GetPivot()
		local dir = (Data.TargetPosition - charCF.Position).Unit
		caster:Cast({
			Direction = dir;
			Origin = charCF.Position;
			Speed = 80;
		}, 
		{
			HitCount = 3
		})
		
		Utilities:VFX(Character.VFX, false)
		Utilities:VFX(VFXPart, 1)
		GeneralFX.Sound.PlayFx(Character, {
			Sound = MetalSonicFolder.Sounds.Moveset.Orb.Blast;
			IsPlay = true;
		})
	end)
end)

type ModelExample = typeof(MetalSonicFolder.Models.MetalSonic)

return nil