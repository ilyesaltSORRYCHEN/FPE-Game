--!strict
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local ServerStorage     = game:GetService('ServerStorage')
local Lighting			= game:GetService('Lighting')
local SoundService 		= game:GetService('SoundService')

local Types				= require(ReplicatedStorage.Shared.SharedTypes)
local Utilities			= require(ReplicatedStorage.Shared.Utilities.Utilities)


---No need to yield on the server, yes this is for you awsum.
---stop yielding for stuff in replicatedstorage thats guaranteed to exist, please.
local MapData : any = ServerStorage:FindFirstChild("MapData") :: any

---Constants
local MORNING_TIME			   = "08:00:00"
local BLACKLISTED_MAP_TIMEOUT  = 3


type MapObject = {
	["Name"] 		: string;
	["TimeOfDay"] 	: string?;
	["Sky"]			: Sky;
	["CC"] 			: ColorCorrectionEffect;
	["Ost"] 		: Sound;
	["Map"] 		: Model;
	["Selection Ost"] : Sound
}


local MapHandler = {}


MapHandler.CurrentMap = (...) :: MapObject?

MapHandler._mapdata = {
	["Not Perfect"] = {
		["Name"]	  = "Not Perfect";
		["TimeOfDay"] = "00:00:00";
		["Sky"]		  = MapData["Not Perfect"]:FindFirstChildWhichIsA("Sky");
		["Ost"]		  = MapData["Not Perfect"]:FindFirstChildWhichIsA("Sound");
		["Selection Ost"] = MapData["Not Perfect"].Selection:FindFirstChildWhichIsA("Sound");
		["Map"]		  = MapData["Not Perfect"]:FindFirstChildWhichIsA("Model")
	};
	--[[["Test"] = {
		["Name"]	  = "Prototype";
		["TimeOfDay"] = MORNING_TIME
	}]]
} :: {[Types.MapName] : MapObject}


---Sets the map Lighting of a given map.
---@param MapName - The name of the map.
local function SetLighting(MapName : Types.MapName)
	if (MapHandler._mapdata[MapName]) then 
		local MapObject : MapObject = MapHandler._mapdata[MapName]
		MapObject.Sky.Parent = Lighting
		Lighting.TimeOfDay   = MapObject.TimeOfDay or MORNING_TIME
		
		if MapObject.CC then
			MapObject.CC.Parent = Lighting
		end;
	end;
end;


---Sets the map OST of a given map. (could you tell i copy pasted the other doc comment.)
---@param MapName - The name of the map.
local function SetOst(MapName : Types.MapName)
	if MapHandler._mapdata[MapName] then 
		local Ost : Sound = ((MapHandler._mapdata[MapName].Ost :: Sound) and (MapHandler._mapdata[MapName].Ost:Clone() :: Sound)) :: Sound
		Ost.Parent = game.SoundService.Music
		Ost:Play()
	end;
end;


---Selects a random map from the map rotation.
local function RandomMap() : (MapObject)
	return Utilities.RandomFromDictionairy(MapHandler._mapdata) :: (MapObject)
end;


---Removes a given map from workspace/lighting
local function removeMap(MapObj : MapObject)
	MapObj.Sky.Parent   = MapData[MapObj.Name]
	MapObj.Ost.Parent   = MapData[MapObj.Name]
	MapObj.Map.Parent = MapData[MapObj.Name]

	if MapObj.CC then 
		MapObj.CC.Parent  = MapData[MapObj.Name]
	end;
end;


--[[
	Select a map, with an optional blacklist.
]]
function MapHandler.SelectMap(Blacklist : {string})
	
	---TODO : instead of 
	local SelectedMap : MapObject = RandomMap()
	
	
	
	---TODO : Definitely needs some improvements
	if Blacklist then 
		local TimeOut : number = 0
		
		---Yield the current thread until the selected map isn't a part of the blacklist.
		repeat 
			if table.find(Blacklist, SelectedMap.Name) then 
				SelectedMap = RandomMap()
			end;
			TimeOut += task.wait(0.1)
		until (not table.find(Blacklist, SelectedMap.Name) or (TimeOut >= BLACKLISTED_MAP_TIMEOUT))
		
	end;
	
	
	if MapHandler.CurrentMap then 
		removeMap(MapHandler.CurrentMap)
	end;
	
	---Setting the current map to the new one.
	---Setting map assets(lighting, osts..)
	MapHandler.CurrentMap = SelectedMap
	SetLighting(SelectedMap.Name :: Types.MapName)
end;



function MapHandler.StartPlayingOst(MapName : Types.MapName)
	SetOst(MapName)
end;


return MapHandler
