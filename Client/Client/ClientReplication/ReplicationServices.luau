--!strict
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local RunService		= game:GetService('RunService')
local Players			= game:GetService('Players')

local Shared			= ReplicatedStorage.Shared
local Assets			= Shared.Assets


--afk
-- i moved a lot of stuff
return {
	["SoundUtilities"]		= require(Shared.Utilities.SoundUtilities);
	["Utilities"]			= require(Shared.Utilities.Utilities);
	["FlashInfoObjects"]	= require(Shared.SharedObjects.FlashInfoObjects);
	["SignalRegistry"]		= require(Shared["Shared.Registry"].SignalRegistry);
	["Final80Handler"]		= require(Shared.ClientSystems.Player.InRound.Final80Handler);
	["ChaseHandler"]		= require(Shared.ClientSystems.Player.InRound.ChaseHandler);
	["SoloHandler"]			= require(Shared.ClientSystems.Player.InRound.SoloHandler);
	["Voicelines"]			= require(Shared.ClientSystems.Player.InRound.Voicelines);
}
