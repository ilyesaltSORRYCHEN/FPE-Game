--!strict

local EmotesMenu = {}


const Players = game:GetService("Players")
const Lighting = game:GetService("Lighting")
const TweenService = game:GetService("TweenService")

const Client = script.Parent.Parent.Parent

local KeybindHandler = require(Client.KeybindHandler.KeybindHandler)

local Dependencies = script.Parent.Dependencies
local RadialMenu = require(Dependencies.RadialMenu)

function EmotesMenu:Init()
	local Player = Players.LocalPlayer :: Player
	local Mouse = Player:GetMouse() :: Mouse
	local PlayerGui = Player.PlayerGui
	
	local self = setmetatable({}, EmotesMenu)
	
	local GameUI = PlayerGui:WaitForChild("GameUI", 15) :: ScreenGui
	
	local NewEmoteWheel = RadialMenu.new(6, 0.45, 0)
	
	local NewBlur = Instance.new("BlurEffect")
	NewBlur.Parent = Lighting
	NewBlur.Size = 0
	
	NewEmoteWheel.Frame.Parent = GameUI
	NewEmoteWheel.Frame.Visible = false
	
	local function Toggle(State : boolean)
		if GameUI.Enabled then
			NewEmoteWheel.Frame.Visible = State

			TweenService:Create(NewEmoteWheel.Frame, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				["Size"] = State and UDim2.fromScale(1, 1) or UDim2.fromScale(0, 0);
			}):Play()

			TweenService:Create(NewBlur, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				["Size"] = State and 10 or 0;
			}):Play()
		end
	end
	
	NewEmoteWheel:SetRadialProps({
		["ImageTransparency"] = 0;
		["ImageColor3"] = Color3.new(1, 1, 1);
	})
	
	NewEmoteWheel.Hover:Connect(function()
		
	end)
	
	NewEmoteWheel.Clicked:Connect(function()
		Toggle(false)
	end)
end

return EmotesMenu