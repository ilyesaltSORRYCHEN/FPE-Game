--!strict

local MapsService = {}

const ServerStorage = game:GetService("ServerStorage")
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const ServerScriptService = game:GetService("ServerScriptService")

const ServerTypes = require(ServerScriptService.Server.Types)

const Shared = ReplicatedStorage.Shared
const Types = require(Shared.Types)
const Network = require(Shared.BaseNetwork)

local Utilities = require(Shared.Utilities.Utilities)

const Assets = Shared.Assets

const Sounds = Assets.Sounds
const MapAudio = Sounds.Music.Maps


const Maps = ServerStorage.Maps


const Lighting = require(script.Parent.Lighting)
const Config = require(script.Parent.Parent.Config)


const LoadAssetDuration = 0.7


MapsService.CurrentMap = nil :: ServerTypes.MapData?


function MapsService:Init()
	local NextMapBoard = workspace.Map.Lobby.NextMap
	local SurfaceGui = NextMapBoard.Screen.SurfaceGui
	
	local function UpdateNextMap()
		local NextMapFolder = Maps.Current:FindFirstChild(workspace:GetAttribute("NextMap")) :: typeof(Maps.Current.Testing)
		local NewMapInfo = require(NextMapFolder.Init) :: ServerTypes.MapInfo

		SurfaceGui.Map.Text = NewMapInfo.DISPLAY_NAME or workspace:GetAttribute("NextMap")
		SurfaceGui.Render.Image = NewMapInfo.RENDER or ""
	end
	
	UpdateNextMap()
	workspace:GetAttributeChangedSignal("NextMap"):Connect(UpdateNextMap)
end

function MapsService:New()
	local NextMap = workspace:GetAttribute("NextMap") :: string
	
	local MapFolder = Maps.Current:FindFirstChild(NextMap) :: typeof(Maps.Current.Testing)
	
	local NewMapModel = Instance.new("Model") :: typeof(Maps.Current.Testing.Map)
	NewMapModel.Parent = workspace.Map.Game
	
	local OriginalMap = MapFolder:FindFirstChildOfClass("Model")
	local LightingAssets = MapFolder.Lighting
	
	local Data = {
		Map = NewMapModel;
		
		Info = MapFolder:FindFirstChild("Init") and require(MapFolder.Init);
		
		Audio = MapAudio:FindFirstChild(NextMap) or MapAudio:FindFirstChild("Default");
		
		LoadDuration = (#OriginalMap:GetChildren() * LoadAssetDuration) + LoadAssetDuration;
		
		Lighting = {
			Main = LightingAssets.Main;
			Escape = LightingAssets.Escape;
		}
	} :: ServerTypes.MapData
	
	MapsService.CurrentMap = Data
	
	task.spawn(function()
		task.delay((Data.LoadDuration :: number) + 5, function()
			if not workspace:GetAttribute("Solo") then
				local Ambience = Data.Audio.Ambience
				Ambience.Looped = true
				Ambience:Play()
			end
		end)
		
		for _, MapAsset in OriginalMap:GetChildren() do
			local MapAssetClone = MapAsset:Clone()
			MapAssetClone.Parent = NewMapModel
			task.wait(LoadAssetDuration)
		end
		
		for _, Type in workspace.Players:GetChildren() do
			for _, PlayingCharacter : Model in Type:GetChildren() do
				if not PlayingCharacter:HasTag("NPC") then
					for _, Spawns in NewMapModel.Spawns:GetChildren() do
						if Spawns.Name == Type.Name then
							local SpawnLocations = Spawns:GetChildren()
							local RandomSpawn = Utilities:Randomize(SpawnLocations) :: BasePart
							local Root = PlayingCharacter:FindFirstChild("HumanoidRootPart") :: BasePart
							Root.Anchored = true
							Root.CFrame = RandomSpawn.CFrame * CFrame.new(0, 2, 0)
							
							task.delay(1, function()
								Root.Anchored = false
							end)
						end
					end
				end
			end
		end
		
		Lighting:Apply(Data.Lighting.Main)
	end)
	
	workspace:SetAttribute("CurrentMap", NextMap)
	
	return Data
end



function MapsService:ChooseRandomMap()
	workspace:SetAttribute("NextMap", tostring(Utilities:Randomize(ServerStorage.Maps.Current:GetChildren())))
end

function MapsService:PlayEscapeTheme()
	local Data = self.CurrentMap :: ServerTypes.MapData
	if not Data.Audio.Escape.IsPlaying and not workspace:GetAttribute("Solo") then
		Data.Audio.Escape:Play()
		Data.Audio.Ambience:Stop()
	end
end

function MapsService:SpawnEscapeRing()
	if not workspace.Map.Game.Objects:FindFirstChild("EscapeRing") then
		local Data = self.CurrentMap :: ServerTypes.MapData
		local RingSpawns = Data.Map.Spawns.Escapes:GetChildren()
		
		local NewRing = Assets.VFX.EscapeRing:Clone() :: typeof(Assets.VFX.EscapeRing)
		local RingBehavior = require(NewRing.Behavior)
		
		local RandomSpawn = Utilities:Randomize(RingSpawns) :: BasePart
		
		NewRing.Parent = workspace.Map.Game.Objects
		NewRing:PivotTo(RandomSpawn.CFrame * CFrame.new(0, 10, 0))
		
		Sounds.SFX.RingSpawn:Play()
		
		if Data.Lighting.Escape then
			Lighting:Apply(Data.Lighting.Escape)
		end
		
		if Data.Info.EVENTS and Data.Info.EVENTS.ESCAPE then
			Data.Info.EVENTS.ESCAPE()
		end
		
		RingBehavior:Init()
		
		self:PlayEscapeTheme(Data)
	end
end




function MapsService:Clean()
	if workspace.Map.Game:FindFirstChildOfClass("Model") then
		workspace.Map.Game:FindFirstChildOfClass("Model"):Destroy()
	end
	
	for _, Folder in workspace.Map.Game:GetChildren() do
		if Folder:IsA("Folder") then
			Folder:ClearAllChildren()
		end
	end
	
	Lighting:Apply(Shared.LobbyLighting.Lighting)
	workspace:SetAttribute("CurrentMap", nil)
end



function MapsService:GetMap() : (ServerTypes.MapData)
	return MapsService.CurrentMap :: ServerTypes.MapData
end



type SpawnTypes = "Executioners" | "Survivors" | "Escapes"

return MapsService