--!strict

--[[
    Module for ability systems, 
    these should be called on components

    author: @chenerations
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared            = ReplicatedStorage.Shared
local Utilities         = require(Shared.Utilities.Utilities)


local EcsAbilitySystems = {}


export type FlashComponent = {
    SpeedIncreasePerFlash : number?;
    WaitBetweenFlash      : number?;
    FlashCount            : number?;
    FlashDuration         : number?;
    Color                 : Color3?;
}


--[[
    
]]
function EcsAbilitySystems.Flash(Character : Model, FlashComponent : FlashComponent)
    Utilities:Flash(Character, {
        ---TODO:...
    })

end;



return EcsAbilitySystems