local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Shared			= ReplicatedStorage.Shared
local ClientSystems		= Shared.ClientSystems

local Effects    = require(script.Parent.ConstantEffects)
local Smartbone  = require(Shared.Libraries.Schematics.SmartBone)
local GameUi     = require(ClientSystems.Player.Menus.Game)
local Obstacles  = require(ClientSystems.Character.Environment.SpringService)
local Panel	     = require(ClientSystems.Player.Menus.NewPanel)

Panel.Init()
Effects.Initialize()
GameUi.Init()
Smartbone.Start()
require(script.Parent.ClientReplication.ReceivingAbilityReplication)



game.Players.LocalPlayer.CharacterAdded:Connect(function(Char : Model)
	Char:WaitForChild("HumanoidRootPart")
	local Hum : Humanoid = Char:WaitForChild("Humanoid") :: Humanoid
	Obstacles.Refresh(Hum)
end)
