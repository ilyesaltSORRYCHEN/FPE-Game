--!strict
--[[
    Module for handling ability keybinds/input-methods
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService  = game:GetService("UserInputService")
local Shared            = ReplicatedStorage.Shared
local Packages          = Shared.Packages
local Signal            = require(Packages.Signal)

local KeybindHandler = {

    _device = ... :: (Device)
}

const KEYBIND_ADDED_SIGNAL = Signal.new() :: Signal.Signal<>


--[[

]]
function KeybindHandler.TrackInputs()
    
end;





type Keybinds = {string}
type Device = "Mobile" | "Console" | "Desktop"

return KeybindHandler



