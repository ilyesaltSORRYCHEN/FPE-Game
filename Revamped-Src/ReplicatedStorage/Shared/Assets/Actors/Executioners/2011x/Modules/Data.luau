local CooldownService = require(game.ReplicatedStorage.Shared.Services.CooldownService)

local _2011xData = {
	["DisplayName"] = "2011X";
	["Description"] = "Evil red eye sonic";
	["Icon"] = "rbxassetid://" -- Icon in the Shop or just blank.
}

_2011xData.Stats = {
	["Speed"] = 8;
	["SprintSpeed"] = 53.5; 
	["JumpPower"] = 100;
	["AnimTransition"] = {
		["Fade"] = 0.2;
		["Speed"] = 2;
	};
}

_2011xData.Cooldowns = {
	["Charge"] = CooldownService.Construct(nil, 3, true);
	["Invisible"] = CooldownService.Construct(nil, 3, true);
	["God Trickery"] = CooldownService.Construct(nil, 3, true);
	["Rage Mode"] = CooldownService.Construct(nil, 3, true)
}

--Blaze's function to play his emotes.
local function _11xPlayEmote(Actor : SharedTypes.Actor<string>, EmoteName : string)
	local Hum   : Humanoid = Actor.Rig and Actor.Rig:FindFirstChildWhichIsA("Humanoid") :: Humanoid
	if not Hum then return end
	local Emote : AnimationTrack = Actor.AnimationTracks.Emotes[EmoteName]

	if Emote.IsPlaying then
		Emote:AdjustWeight(2, 0.8)
		Emote:Stop() 
		return;
	end;
	if _2011xData.ActiveEmote then  _2011xData.ActiveEmote:Stop() end

	Hum.WalkSpeed = 0
	if Actor.StateMachine:IsState("UsingAbility") then 
		Emote:Play(0.5, 80) 
	else 
		Emote:Play(0.5, 15)
	end
	_2011xData.ActiveEmote = Emote

	Actor.StateMachine.OnSwitched:Once(function()
		Emote:AdjustWeight(2, 0.8)
		Emote:Stop() 
	end)

	Hum.Running:Once(function()
		Emote:AdjustWeight(2, 0.8)
		Emote:Stop() 	
	end)
end

_2011xData.Skills = {
	[1] = { -- Links to the Ability in the Moveset so no need for Manual naming
		["Cooldown"] = 30;
		["Id"]	 = "Charge";
		["Name"] = "Charge";
		["Keybind"]		= Enum.KeyCode.Q;
		["AbilityIcon"] = "rbxassetid://";
	};
	[2] = {
		["Cooldown"] = 25;
		["Id"]	 = "Invisible";
		["Name"] = "Invisible";
		["Keybind"]		= Enum.KeyCode.E;
		["AbilityIcon"] = "rbxassetid://";
	};
	[3] = {
		["Cooldown"] = 25;
		["Id"]	 = "God Trickery";
		["Name"] = "God Trickery";
		["Keybind"]		= Enum.KeyCode.R;
		["AbilityIcon"] = "rbxassetid://";
	};
}

_2011xData.Emotes = {
	[1] = {
		Name  = "Fuck Kolossos";
		Price = 400;
		Icon  = "rbxassetid://118394789253807";
		Play  = function(Actor : SharedTypes.Actor<string>)
			_11xPlayEmote(Actor, "Hype")
		end;


	};
}

_2011xData.Sounds = {
	["TerrorRadius"] = "rbxassetid://";
	["Chase"] = "rbxassetid://";
	["LastLife"] = "rbxassetid://";
}

return _2011xData