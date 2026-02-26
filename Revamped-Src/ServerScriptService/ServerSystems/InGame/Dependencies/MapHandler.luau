local ReplicatedStorage = game:GetService('ReplicatedStorage')
local ServerStorage     = game:GetService('ServerStorage')
local Lighting			= game:GetService('Lighting')
local Types				= require(ReplicatedStorage.Shared.SharedTypes)




type MapObject = {
	TimeOfDay 	: string?;
	Sky			: Sky;
	CC 			: ColorCorrectionEffect
	
}


local MapHandler = {}
local MORNING_TIME = "08:00:00"


MapHandler._mapdata = {
	["Not Perfect"] = {
		["TimeOfDay"] = "00:00:00";
		["Sky"]		  = ServerStorage.MapData["Not Perfect"]:FindFirstChildWhichIsA("Sky");
		["Ost"]		  = ServerStorage.MapData["Not Perfect"]:FindFirstChildWhichIsA("Sound")
	};
	["Test"] = {
		["TimeOfDay"] = MORNING_TIME
	}
	
	
}


function MapHandler.SetLighting(MapName : Types.MapName)
	if MapHandler._mapdata[MapName] then 
		local MapObject : MapObject = MapHandler._mapdata[MapName]
		MapObject.Sky.Parent = Lighting
		Lighting.TimeOfDay   = MapObject.TimeOfDay or MORNING_TIME
		
		if MapObject.CC then
			MapObject.CC.Parent = Lighting
		end;
	end;
end;

function MapHandler.SetOst(MapName : Types.MapName)
	if MapHandler._mapdata[MapName] then 
		local Ost : Sound = MapHandler._mapdata[MapName].Ost:Clone()
		Ost.Parent = game.SoundService.Music
		Ost:Play()
		
		
	end
end



return MapHandler
