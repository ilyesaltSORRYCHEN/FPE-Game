local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Players			= game:GetService('Players')

local Shared = ReplicatedStorage.Shared

local Util = Shared.Utilities
local Network		   = require(Shared.BaseNetwork)

local Utilities = require(Util.Utilities)
local SoundUtilities = require(Util.SoundUtilities)

local UtilityPackets = Network.Utilities.packets

local UtilityService = {}

function UtilityService:Init()
	UtilityPackets.Sound.listen(function(Data)
		SoundUtilities.PlaySound(Data.Origin, Data.Sound, Data.Play, Data.Cache or false)
	end)
	UtilityPackets.VFX.listen(function(Data)
		Utilities:VFX(Data.Origin, Data.EmitAmount)
	end)
end;


return UtilityService