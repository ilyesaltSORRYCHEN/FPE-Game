--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared            = ReplicatedStorage.Shared

local jecs = require(Shared.Packages.Jecs.jecs)


--[[
    Module for storing all ability-related components
    author: @chenerations
]]


local Components = {
		["Velocity"] = jecs.component() :: jecs.Component<VelocityComponent>;
		["Flash"]	 = jecs.component() :: jecs.Component<FlashComponent>
	}

const COMPONENTS = Components

export type ComponentName = keyof<typeof(COMPONENTS)>

export type FlashComponent = {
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

export type VelocityComponent = {
	Drift    : boolean?;
	Velocity : Vector3?
};

return Components