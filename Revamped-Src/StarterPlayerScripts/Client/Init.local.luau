local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Shared			= ReplicatedStorage.Shared


local Effects    = require(script.Parent.ConstantEffects)
local GameUi     = require(Shared.ClientSystems.Player.Menus.Game)
local Obstacles  = require(Shared.Services.ObstacleService)
local Smartbone  = require(Shared.Libraries.Schematics.SmartBone)

require(script.Parent.ClientReceiver)
GameUi.Init()
Effects.Initialize()
Smartbone.Start()


game.Players.LocalPlayer.CharacterAdded:Connect(function(Char : Model)
	Char:WaitForChild("HumanoidRootPart")
	local Hum : Humanoid = Char:WaitForChild("Humanoid") :: Humanoid
	Obstacles.Refresh(Hum)
end)
