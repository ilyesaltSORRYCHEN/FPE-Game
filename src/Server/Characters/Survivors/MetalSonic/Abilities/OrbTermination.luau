--!strict

local OrbTermination = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared

local Packages = Shared.Packages
local Services = Shared.Services

local TypeDefinitions = require(Packages.FastCast2.TypeDefinitions)
local CastUtils = require(Services.CastService.Dependencies.CastUtils)

function OrbTermination.CastTerminating(castData: TypeDefinitions.ActiveCastData)
	local projectile = CastUtils.GetCosmeticBulletInstance(castData)
	if projectile then
		projectile:Destroy()
	end
end

return OrbTermination