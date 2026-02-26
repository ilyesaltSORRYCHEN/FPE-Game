local RunService	      = game:GetService('RunService')
local ReplicatedStorage   = game:GetService('ReplicatedStorage')
local ServerScriptService = game:GetService('ServerScriptService')
local Players			  = game:GetService('Players')

local Shared			  = ReplicatedStorage.Shared
local Server			  = ServerScriptService.Server

local ActionRemote    = Shared.Remotes.Action
local Replicator	  = Shared.Remotes.Replicator
local State	  		  = Shared.Remotes.State

local SonicServerAbilities = {}



SonicServerAbilities["Sonic Dropdash Hit"] = function(Plr : Player, Hit : BasePart, HitCount)
	local VictimEXE = Hit.Parent
	local VictimPlr : Player = Players:GetPlayerFromCharacter(VictimEXE)

	if not VictimPlr then return end
	if HitCount > 2 then 
		State:FireClient(Players:GetPlayerFromCharacter(VictimEXE), "Stunned", {StunDuration = 3, StunName = "Sonic Dropdash", Stacks = true},  Plr.Character.PrimaryPart)
	else 
		State:FireClient(Players:GetPlayerFromCharacter(VictimEXE), "Stunned", {StunDuration = 1.5, StunName = "Sonic Dropdash", Stacks = true}, Plr.Character.PrimaryPart)
	end
end


return SonicServerAbilities
