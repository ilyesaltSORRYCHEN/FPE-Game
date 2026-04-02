--!strict


--[[
    The data used for Kolossos[ability components, constant values, etc]
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared            = ReplicatedStorage.Shared


local jecs              = require(ReplicatedStorage.Shared.Packages.Jecs.jecs)
local Services          = require(Shared.SharedServices)
local AbilitySystems    = require(Shared.Characters.EcsSystems.EcsSystems)

local Jecs              = Services.Jecs
local World             = Jecs.world()
const KOLOSSOS_ENTITY   = World:entity()


local KolossosData = {
    ["Charge"] = {
        ["Flash"] = World:component() :: jecs.Id<AbilitySystems.FlashComponent>;

    };

}



--[[
    Sets all component data
]]
function KolossosData.construct(animationTracks)
    ---Set the world entity components, and call the systems.
    World:set(KOLOSSOS_ENTITY, KolossosData.Charge.Flash, {
        
    })
end;


type ComponentName     = string
export type KolossosAbilities = "Charge" | "Grab"
type KolossosAnimations = "Walk" | "Run" | "Idle"
return KolossosData
