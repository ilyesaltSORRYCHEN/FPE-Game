local ReplicatedStorage = game:GetService('ReplicatedStorage')
local SharedTypes		= require(ReplicatedStorage.Shared.SharedTypes)
local CooldownService = require(ReplicatedStorage.Shared.Services.CooldownService)
local ActionRemote		= ReplicatedStorage.Shared.Remotes.Action

local BlazeData = {
	["DisplayName"] = "Blaze";
	["Description"] = "The Sol that still burns.";
	["Icon"] = "rbxassetid://" -- Icon in the Shop or just blank.
}

BlazeData.Cooldowns = {
	["Sol Boost"] = CooldownService.Construct(nil, 2, true),
	["Sol Kick"] = CooldownService.Construct(nil, 2, true)

}

BlazeData.Stats = {
	["Speed"] = 7;
	["SprintSpeed"] = 37;
	["JumpPower"] = 70;
	["AnimTransition"] = {
		["Fade"] = 0.2;
		["Speed"] = 1;
	};
}

BlazeData.Skills = {
	{ -- Links to the Ability in the Moveset so no need for Manual naming
		["Cooldown"] = 16;
		["CooldownIcon"] = "rbxassetid://";
		["Id"] 		 = "Sol Kick";
		["Name"]	 = "Round Kick";
		["Keybind"]	 = Enum.KeyCode.E
	};
	{ -- Links to the Ability in the Moveset so no need for Manual naming
		["Cooldown"] = 20;
		["CooldownIcon"] = "rbxassetid://";
		["Id"] 		 = "Sol Boost";
		["Name"]	 = "Sol Boost like a fucking loser.";
		["Keybind"]	 = Enum.KeyCode.R
	};
}

--Blaze's function to play her emotes.
local function BlazePlayEmote(Actor : SharedTypes.Actor<string>, EmoteName : string)
	local Hum   : Humanoid = Actor.Rig and Actor.Rig:FindFirstChildWhichIsA("Humanoid") :: Humanoid
	if not Hum then return end
	local Emote : AnimationTrack = Actor.AnimationTracks.Emotes[EmoteName]

	if Emote.IsPlaying then
		Emote:AdjustWeight(2, 0.8)
		Emote:Stop() 
		return;
	end;
	if BlazeData.ActiveEmote then  BlazeData.ActiveEmote:Stop() end

	Hum.WalkSpeed = 0
	if Actor.StateMachine:IsState("UsingAbility") then 
		Emote:Play(0.5, 80) 
	else 
		Emote:Play(0.5, 15)
	end
	BlazeData.ActiveEmote = Emote
	
	Actor.StateMachine.OnSwitched:Once(function()
		Emote:AdjustWeight(2, 0.8)
		Emote:Stop() 
	end)

	Hum.Running:Once(function()
		Emote:AdjustWeight(2, 0.8)
		Emote:Stop() 	
	end)
end




BlazeData.Emotes = {
	[1] = {
		Name  = "Strike A Pose!";
		Price = 400;
		Icon  = "rbxassetid://99351766346322",
		Play  = function(Actor : SharedTypes.Actor<BlazeEmoteName>)
			BlazePlayEmote(Actor, "Strike A Pose")
		end,
		
		
	};
	[2] = {
		Name  = "Spokky Month!";
		Price = 400;
		Icon  = "rbxassetid://99351766346322",
		Play  = function(Actor : SharedTypes.Actor<BlazeEmoteName>)
			BlazePlayEmote(Actor, "Spooky Month")
		end,


	};
}

BlazeData.Sounds = {
	"Balls"
}


type BlazeEmoteName = "Strike A Pose"

return BlazeData