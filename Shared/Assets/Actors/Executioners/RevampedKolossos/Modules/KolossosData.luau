local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Shared			= ReplicatedStorage.Shared

local CooldownService   = require(Shared.Services.CooldownService)
local SharedTypes		= require(Shared.SharedTypes)
local ActionRemote		= Shared.Remotes.Action

local KolossosData = {
	["DisplayName"] = "Kolossos";
	["Description"] = "Big ahh evil sonic with weird arm.";
	["Icon"] = "rbxassetid://" -- Icon in the Shop or just blank.
}

KolossosData.Cooldowns = {
	["Kolossos Charge"] = CooldownService.Construct(nil, 3, true);
	["Grab"] = CooldownService.Construct(nil, 3, true);
	["Block"] = CooldownService.Construct(nil, 3, true);
	["Kolossos Indicator"] = CooldownService.Construct(nil, 2, true);
}


KolossosData.Skills = {
	[1] = { -- Links to the Ability in the Moveset so no need for Manual naming
		["Cooldown"] = 15;
		["Id"]	 = "Block";
		["Name"] = "Block";
		["Keybind"]		= Enum.KeyCode.F;
		["AbilityIcon"] = "rbxassetid://";
	};
	[2] = { 
		["Cooldown"] = 25;
		["Id"]	 = "Kolossos Charge";
		["Name"] = "Charge";
		["Keybind"]		= Enum.KeyCode.E;
	};
	[3] = { 
		["Cooldown"] = 17; 
		["Id"]	 = "Grab";
		["Name"] = "Grab",
		["Keybind"]		= Enum.KeyCode.G
	};
	[4] = { 
		["Cooldown"] = 18;
		["Id"]	 = "Kolossos Indicator";
		["Name"] = "It sees you.";
		["Keybind"]		= Enum.KeyCode.R
	};
}



KolossosData.Stats = {
	["Speed"] = 8;
	["SprintSpeed"] = 52;
	["JumpPower"] = 80;
	["AnimTransition"] = {
		["Fade"] = 0.2;
		["Speed"] = 1;
	};
}



KolossosData.ActiveEmote = nil :: AnimationTrack
--Kolossos's function to play his emotes.
local function KolossosPlayEmote(Actor : SharedTypes.Actor<string>, EmoteName : string)
	local Hum   : Humanoid = Actor.Rig and Actor.Rig:FindFirstChildWhichIsA("Humanoid") :: Humanoid
	if not Hum then return end
	local Emote : AnimationTrack = Actor.AnimationTracks.Emotes[EmoteName]
	local EmoteSong : Sound		 = Actor.Folder.Sounds.Emotes[EmoteName]

	if Emote.IsPlaying then
		Emote:AdjustWeight(2, 0.8)
		Emote:Stop() 
		ActionRemote:FireServer("Emote End", Emote.Name, EmoteSong)
		return;
	end;
	if KolossosData.ActiveEmote then 	ActionRemote:FireServer("Emote End", KolossosData.ActiveEmote.Name, EmoteSong) KolossosData.ActiveEmote:Stop() end

	Hum.WalkSpeed = 0
	if Actor.StateMachine:IsState("UsingAbility") then 
		Emote:Play(0.5, 80) 
	else 
		Emote:Play(0.5, 15)
	end
	ActionRemote:FireServer("Emote", Emote.Name, EmoteSong)
	KolossosData.ActiveEmote = Emote
	
	Actor.StateMachine.OnSwitched:Once(function()
		ActionRemote:FireServer("Emote End", Emote.Name, EmoteSong)
		Emote:AdjustWeight(2, 0.8)
		Emote:Stop() 
	end)
	
	Hum.Running:Once(function()
		ActionRemote:FireServer("Emote End", Emote.Name, EmoteSong)
		Emote:AdjustWeight(2, 0.8)
		Emote:Stop() 	
	end)
end


--TODO : wow this part sucks! refactor it later bread.
KolossosData.Emotes = {
	[1] = {
		Name  = "Metroman";
		Price = 400;
		Icon  = "rbxassetid://118394789253807";
		Play  = function(Actor : SharedTypes.Actor<string>)
			KolossosPlayEmote(Actor, "MetroMan")
		end;


	};
	[2] = {
		Name  = "Miss Me";
		Price = 400;
		Icon  = "rbxassetid://118394789253807";
		Play  = function(Actor : SharedTypes.Actor<string>)
			KolossosPlayEmote(Actor, "MissMe")
		end;


	};
	[3] = {
		Name  = "Laugh";
		Price = 400;
		Icon  = "rbxassetid://118394789253807";
		Play  = function(Actor : SharedTypes.Actor<string>)
			KolossosPlayEmote(Actor, "Laugh")
		end;


	};

}

KolossosData.Sounds = {
	["TerrorRadius"] = "rbxassetid://";
	["Chase"] = "rbxassetid://";
	["LastLife"] = "rbxassetid://";
}

return KolossosData