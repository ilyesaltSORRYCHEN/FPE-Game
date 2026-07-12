--!strict

local RoundService = {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage.Shared

local Packages = Shared.Packages
local Assets = Shared.Assets

local Sounds = Assets.Sounds

local Types 		   = require(Shared.Types)
local Network		   = require(Shared.BaseNetwork)
local Utilities = require(Shared.Utilities.Utilities)

local ServerTypes 		   = require(ServerScriptService.Server.Types)

local CharacterService = require(script.Parent.Parent.CharacterService.CharacterService)


local Bytenet		= require(Packages["ByteNet-Max"].Bytenet)


local ServiceFolder = script.Parent
local Dependencies = ServiceFolder.Dependencies

local CONFIG = require(ServiceFolder.Config)
local Maps = require(Dependencies.Maps)
local Lighting = require(Dependencies.Lighting)
local Selection = require(Dependencies.Selection)


local CharacterPackets = Network.Character.packets


RoundService.SkipDisabled = false
RoundService.Active = true
RoundService.CurrentTime = CONFIG.TIME.INTERMISSION
RoundService.CurrentStatus = CONFIG.STATUS.INTERMISSION
RoundService.Players = {} :: {Player}


RoundService.Session = {
	LastPlayer = nil :: Player?;
	CurrentPlayers = {} :: {Player};
	CurrentMap = nil :: ServerTypes.MapData?;
	ElapsedTime = 0 :: number;
}


local function SendPlayerPacket(GivenPacket, Data)
	GivenPacket.sendToList(Data, RoundService.Session.CurrentPlayers)
end

local function RunInStudio() : (boolean)
	if RunService:IsStudio() and not CONFIG.PLAY_IN_STUDIO then
		return false
	else
		return true
	end
end


function RoundService:Init()
	task.spawn(function()
		if not RunInStudio() then
			return
		end
		
		Network.Players.packets.Status.listen(function(Status, Player)
			if Status == "Playing" then
				if not table.find(self.Players, Player) then
					table.insert(self.Players, Player)
				end
			else
				table.remove(self.Players, table.find(self.Players, Player))
			end
		end)
		
		self:Intermission()
	end)
end

function RoundService:Intermission()
	Maps:ChooseRandomMap()
	Lighting:Apply(Shared.LobbyLighting:FindFirstChild("Lighting"))
	
	self:LoopCycle(CONFIG.TIME.INTERMISSION, CONFIG.STATUS.INTERMISSION, function()
		if #self.Players < CONFIG.MAX_PLAYERS then
			self.Active = false
			workspace:SetAttribute("Time", CONFIG.STATUS.MAX_PLAYERS)
			workspace:SetAttribute("Status", CONFIG.STATUS.INTERMISSION)
		else
			self.Active = true
		end
	end)
	
	self.Session.CurrentPlayers = table.clone(self.Players)
	table.clear(self.Players)
	
	self:Selection()
end



function RoundService:Selection()
	Selection.Start(self.Session.CurrentPlayers)
	
	for _, Player in self.Session.CurrentPlayers do
		Player.leaderstats.Chance.Value += 1
	end
	
	if not workspace:GetAttribute("SkipSelection") then
		SendPlayerPacket(Network.Selection.packets.Screen, nil)
		
		self:LoopCycle(CONFIG.TIME.SELECTION, CONFIG.STATUS.SELECTION)
	end
	
	Selection.LoadCharacters()
	
	self:LoadMap()
end


function RoundService:LoadMap()
	local MapData = Maps:New()
	self.Session.CurrentMap = MapData
	self.SkipDisabled = true
	
	SendPlayerPacket(Network.UI.packets.Loading, MapData)
	workspace:SetAttribute("InGame", true)
	
	task.wait(MapData.LoadDuration)
	MapData.Map:WaitForChild("Spawns", 10)
		
	if MapData.Map.Spawns:FindFirstChild("Springs") then
		local SpringsTable: {{CFrame: CFrame, Power: Vector3?, Cooldown: number?, LandingSpot: Vector3?}} = {}
		for _, Spring in MapData.Map.Spawns.Springs:GetChildren() do

			local spot = Spring:FindFirstChild("LandingSpot") :: Attachment?
			local spotPos: Vector3?
			if spot then
				spotPos = spot.WorldPosition
			else
			end

			table.insert(SpringsTable, {
				CFrame = Spring.CFrame;
				Power = Spring:GetAttribute("Power");
				Cooldown = Spring:GetAttribute("Cooldown");
				LandingSpot = spotPos
			})
		end
		
		SendPlayerPacket(Network.Map.packets.Springs, SpringsTable)
	end
	
	self.SkipDisabled = false
	self:BeginRound()
end


function RoundService:BeginRound()
	self:LoopCycle(CONFIG.TIME.DEFAULT_ROUND_TIME, CONFIG.STATUS.INGAME, function()
		local CurrentMap = Maps:GetMap()
		
		if self.CurrentTime <= CONFIG.TIME.FINAL then
			Maps:SpawnEscapeRing()
		end
		
		if CurrentMap.Audio.Escape:GetAttribute("Delay") and self.CurrentTime <= (CONFIG.TIME.FINAL - CurrentMap.Audio.Escape:GetAttribute("Delay")) then
			Maps:PlayEscapeTheme()
		end
		
		if #workspace.Players.Survivors:GetChildren() == 1 and not self.Session.LastPlayer then
			self.Session.LastPlayer = workspace.Players.Survivors:FindFirstChildOfClass("Model") :: Model
			workspace:SetAttribute("Solo", true)
			
			local SoloTheme = Sounds.Music.Solo:FindFirstChild(self.Session.LastPlayer.Name) :: Sound
			if SoloTheme and not SoloTheme.IsPlaying then
				SoloTheme:Play()
				for _, Audio in ipairs(CurrentMap.Audio:GetChildren()) do
					if Audio:IsA("Sound") then
						Audio:Stop()
					end
				end
			end
		end
		
		RoundService.Session.ElapsedTime += 1
	end)
	
	self:EndRound()
end


function RoundService:EndRound()
	workspace:SetAttribute("InGame", false)
	workspace:SetAttribute("Solo", false)
	
	Maps:Clean()
	
	for _, Player in self.Session.CurrentPlayers do
		table.insert(self.Players, Player)
	end
	
	table.clear(self.Session.CurrentPlayers)
	self.Session.CurrentMap = nil
	self.Session.LastPlayer = nil
	self.SkipDisabled = true
	
	for _, GameAudio in {Assets.Sounds.Music.Maps, Assets.Sounds.Music.Solo} do
		for _, Audio in GameAudio:GetDescendants() do
			if Audio:IsA("Sound") then
				Audio:Stop()
			end
		end
	end
	
	for _, Player in Players:GetPlayers() do
		Player:LoadCharacterAsync()
	end
	
	self:Results()
end


function RoundService:Results()
	task.delay(CONFIG.TIME.RESULTS_WAIT, function()
		-- ALLOW PLAYERS TO SKIP RESULTS
		self.SkipDisabled = false
	end)
	
	self:LoopCycle(CONFIG.TIME.RESULTS_MAX, CONFIG.STATUS.RESULTS)
	
	self:Intermission()
end







function RoundService:LoopCycle(Time : number, Status : string, Callback : () -> ()?)
	if not Time then
		warn("No Time was Given to Loop!")
		return
	else
		self.CurrentTime = Time
	end
	
	self.CurrentStatus = tostring(Status) or "?"
	
	repeat
		task.wait()
		if workspace:GetAttribute("Enabled") then
			if self.CurrentTime <= 0 then
				break
			end
			
			task.wait(1)
			
			if Callback and type(Callback) == "function" then
				Callback()
			end
			
			if self.Active then
				self.CurrentTime -= 1
				workspace:SetAttribute("Time", self.CurrentTime)
				workspace:SetAttribute("Status", self.CurrentStatus)
			end
		end
	until self.CurrentTime <= 0
end






Players.PlayerRemoving:Connect(function(LeavingPlayer)
	if table.find(RoundService.Session.CurrentPlayers, LeavingPlayer) then
		table.remove(RoundService.Session.CurrentPlayers, table.find(RoundService.Session.CurrentPlayers, LeavingPlayer))
	elseif table.find(RoundService.Players, LeavingPlayer) then
		table.remove(RoundService.Players, table.find(RoundService.Players, LeavingPlayer))
	end
end)


type AddedPlayer = {[string] : AddedPlayerData}

type AddedPlayerData = {
	Player : Player;
	Type : Types.CharacterType;
	Character : Types.CharacterName;
}


return RoundService