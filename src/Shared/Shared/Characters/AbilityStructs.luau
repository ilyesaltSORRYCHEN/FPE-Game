--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared            = ReplicatedStorage.Shared

local jecs = require(Shared.Packages.Jecs.jecs)


--[[
    Module for storing all ability-related components
    author: @chenerations
]]


local Components = {
	["Velocity"] = {}; ---declarations used for type
	["Flash"]	 = {}
}


export type ComponentName = keyof<typeof(Components)>

export type Flash = {
	SpeedIncreasePerFlash : number?;
	WaitBetweenFlash      : number?;
	FlashCount            : number?;
	FlashDuration         : number?;
	Color                 : Color3?;
	OutlineColor		  : Color3?;
	Transparency		  : number?;
	OutlineTransparency	  : number?;
	Sound 				  : Sound?
}

export type Velocity= {
	Drift    : boolean?;
	Velocity : Vector3?
};

return Components