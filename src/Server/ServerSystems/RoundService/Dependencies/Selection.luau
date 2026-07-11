--!strict

local Selection = {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage.Shared

local Assets = Shared.Assets
local Packages = Shared.Packages
local Characters = Shared.Characters


local AvailableCharacters = require(Characters.Available)


const Types 		   = require(Shared.Types)
const Network		   = require(Shared.BaseNetwork)
const Utilities = require(Shared.Utilities.Utilities)

const ServerCharacters = ServerScriptService.Server.Characters
const CharacterService = require(ServerScriptService.Server.ServerSystems.CharacterService.CharacterService)

const CharacterPackets = Network.Character.packets

const SELECTION_PACKETS = Network.Selection.packets

local CharacterPositionIndex = 0

Selection.Players = {
	Current = {} :: {UpdatePlayerData};
	Remaining = {} :: {RemainingPlayerData};
}

Selection.Characters = {
	Survivors = {};
	Executioners = {};
} :: {[CharacterTypes] : {Types.CharacterName}}

local function UpdatePlayerStatus(Data, Index)
	local TypeFormat = `{Data.Type}s` :: CharacterTypes
	local SelectedType = Selection.Characters[TypeFormat]
	
	table.insert(Selection.Players.Current, Data)
	table.remove(SelectedType, table.find(SelectedType, Data.Character))
	
	Selection.Players.Remaining[Index] = nil
end

local function GetHighestPlayer(GivenPlayers : {Player}) : Player
	table.sort(GivenPlayers, function(a : Player, b : Player)
		return a.leaderstats.Chance.Value > b.leaderstats.Chance.Value
	end)
	
	return GivenPlayers[1]
end

local function PlayerSelected(Data : UpdatePlayerData, Player : Player) : any
	local TypeFormat = `{Data.Type}s` :: CharacterTypes
	
	for _, GivenData in Selection.Players.Remaining do
		if GivenData.Player == Data.Player then
			print(Selection.Characters, Selection.Characters[TypeFormat])
			print(Selection.Characters[TypeFormat][Data.Character])
			if Selection.Characters[TypeFormat][Data.Character] then
				local TypeFolder = Characters:FindFirstChild(Data.Type) :: Instance
				local CharacterFolder = TypeFolder:FindFirstChild(Data.Character :: string)
				print(Player)
				
				for _, Table in Selection.Players do
					for _, GivenData in Selection.Players[Table] do
						SELECTION_PACKETS.UpdatePlayer.sendTo(Data, Player)
					end
				end

				UpdatePlayerStatus(Data, i)

				-- Later, Add a system so that a Player gets another Players' Cosmetics
			end
		end
	end
end


function Selection.Start(GivenPlayers : {Player})
	for _, Table in Selection.Players do
		table.clear(Table)
	end

	for _, Table in Selection.Characters do
		table.clear(Table)
	end
	
	for CharacterType : CharacterTypes, Characters in AvailableCharacters do
		for _, Character : Types.CharacterName in Characters do
			table.insert(Selection.Characters[CharacterType], Character)
		end
	end
	
	local SelectedPlayer = GetHighestPlayer(GivenPlayers)
	
	for _, Player : Player in GivenPlayers do
		local Type : Types.CharacterType = SelectedPlayer == Player and "Executioner" or "Survivor"

		table.insert(Selection.Players.Remaining, {
			["Player"] = Player;
			["Type"] = Type;
		})
		
		if not workspace:GetAttribute("SkipSelection") then
			SELECTION_PACKETS.Start.sendTo(Type, Player)
		end
	end
end


function Selection.LoadCharacters(GivenPlayers) : AddedPlayer
	for i, Data : UpdatePlayerData in Selection.Players.Remaining do
		local TypeFormat = `{Data.Type}s` :: CharacterTypes
		
		local RandomCharacter = Utilities:Randomize(Selection.Characters[TypeFormat]) :: Types.CharacterName
		Data.Character = RandomCharacter
		
		CharacterService.new(Data.Player, Data.Character)

		UpdatePlayerStatus(Data, i)
	end
	
	for _, Data : UpdatePlayerData in Selection.Players.Current do
		CharacterService.new(Data.Player, Data.Character)
	end
end

SELECTION_PACKETS.SelectCharacter.listen(PlayerSelected)

Players.PlayerRemoving:Connect(function(LeavingPlayer : Player)
	for _, Table in Selection.Players do
		for i, Data : UpdatePlayerData | RemainingPlayerData in Table do
			if Data.Player == LeavingPlayer then
				Table[i] = nil
				Network.Selection.packets.RemovePlayer.sendToList(LeavingPlayer, table.freeze(table.clone(Table)))
			end
		end
	end
end)

type NewPlayer = {Chance : number}
type AddedPlayer = {[Player] : NewPlayerData}
type UpdatedPlayer = {[Player] : UpdatePlayerData}


type NewPlayerData = {
	["Type"] : Types.CharacterType;
	["Character"] : Types.CharacterName;
}

type RemainingPlayerData = {
	["Player"] : Player;
	["Type"] : Types.CharacterType;
}

type UpdatePlayerData = {
	["Player"] : Player;
	["Type"] : Types.CharacterType;
	["Character"] : Types.CharacterName;
}

type CharacterTypes = "Executioners" | "Survivors"


return Selection