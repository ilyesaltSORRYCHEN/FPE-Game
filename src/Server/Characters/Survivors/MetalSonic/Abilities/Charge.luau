--!strict

local Players = game:GetService("Players")
local ReplicatedStorage   = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared  	 = ReplicatedStorage.Shared
local Server     = ServerScriptService.Server
local Characters = Server.Characters

local MetalSonicFolder = Shared.Characters.Survivors.MetalSonic

local Utilities = require(ReplicatedStorage.Shared.Utilities.Utilities)
local ServerTypes 	   = require(Server.Types)
local AbilityPacketsHandlerServer = require(Characters.AbilityNetwork.AbilityPacketsHandlerServer)
local CharacterManager = require(Server.ServerSystems.CharacterService.CharacterManager)
local MetalNetwork = require(MetalSonicFolder.Dependencies["MetalSonic.Network"])

---local Sounds = MetalSonicFolder.Sounds


--[[

]]

local Charge = {}

local chargeData: ServerTypes.AbilityConfig = {
	AbilityName = "Charge",
	Duration = 8,
	Cooldown = 0.1,
} ---TODO: Move

MetalNetwork.packets["Charge Start"].listen(function(data: nil, player: Player)
	print("Charge started")
end)

MetalNetwork.packets["Charge Hit"].listen(function(data: string, player: Player)
	local hitPlayer = Players:FindFirstChild(data) :: Player
	local metalSonic		  = CharacterManager.GetCharacterFromPlayer(player)   :: ServerTypes.RuntimeCharacterObject
	local hitSeveredFatesChar = CharacterManager.GetCharacterFromPlayer(hitPlayer):: ServerTypes.RuntimeCharacterObject
	if CharacterManager.IsA(hitSeveredFatesChar, "Survivor") then 
		return;
	end;
	local metalChar = metalSonic.Character
	local metalRoot = metalChar:FindFirstChild("HumanoidRootPart") :: BasePart
	local victimChar= hitSeveredFatesChar.Character
	local victimRoot= victimChar:FindFirstChild("HumanoidRootPart") :: BasePart
	victimRoot:SetNetworkOwner(player)
	metalRoot:SetNetworkOwner(player)
	victimRoot.Massless = true
	metalRoot.RootPriority = 999
	local weld = Utilities.Make("Weld", {Parent = metalChar, Part0 = metalRoot, Part1 = victimRoot, C0 = CFrame.new(0, 0, -2)})
end)

function Charge.InitAbility(metalSonic : SeveredFatesCharacter)
	---defining charge's callbacks to start/stop/cancel
	
	local function abilityStart(chargeData : ChargePacketData, context : ServerTypes.AbilityContext)
		if chargeData and chargeData.Cancel then 
			
		end;
		
    end;

    local function abilityStop(chargeData : ChargePacketData)
		
    end;

    local function abilityDestroy()

    end;

	AbilityPacketsHandlerServer.CreateAbilityListener(metalSonic, MetalNetwork.packets.AbilityPacket_Charge, chargeData)(abilityStart, abilityStop, nil, abilityDestroy)
end;

type ChargePacketData= MetalNetwork.ChargePacketData
type MetalSonicModel = typeof(MetalSonicFolder.Models.MetalSonic)
type SeveredFatesCharacter = ServerTypes.RuntimeCharacterObject ---Type alias because this name is shit,
---also called it SFCharacter instead of Character to avoid "naming collisions"(as in same-name confusions) with player.Character

return Charge