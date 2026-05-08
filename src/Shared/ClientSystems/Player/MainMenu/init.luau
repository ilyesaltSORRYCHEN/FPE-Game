--!strict

type MenuType = "Shop" | "Inventory" | "Lobby"

type MenuData = {
	Frame : Frame;
	LastMenu : {};
	OpenMenu : () -> ()
}

type SharedMenus = {[MenuType] : MenuData}

local MainMenu = {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Assets = Shared.Assets
local Sounds = Assets.Sounds

local LoadedMenus = {} :: SharedMenus

local Tweens = require(script.Tweens)
local Transitions = require(script.Parent.Transitions)



MainMenu.Open = true
MainMenu.Loaded = false
MainMenu.Connections = {}



function MainMenu:Init()
	local Player = Players.LocalPlayer :: Player
	local Mouse = Player:GetMouse() :: Mouse
	local PlayerGui = Player.PlayerGui :: StarterGui
	
	local Camera = workspace.Camera :: Camera
	
	local MainUI = PlayerGui:WaitForChild("Lobby", 15)
	
	local Frame = script:FindFirstChildOfClass("Frame"):Clone()
	Frame.Parent = MainUI
	
	MainMenu.Frame = Frame
	Sounds.Music.MainMenu:Play()
	
	local ButtonFunctions = {}
	
	for _, Menu : ModuleScript in script.Parent.Menus:GetChildren() do
		if Menu:IsA("ModuleScript") and Menu ~= script and not Menu:GetAttribute("IgnoreMenu") then
			local MenuName = Menu:GetAttribute("Custom") or Menu.Name :: MenuType
			local MenuModule = require(Menu) :: MenuData
			
			LoadedMenus[MenuName] = MenuModule
			
			ButtonFunctions[MenuName] = function()
				if MenuModule.LastMenu then
					MenuModule.LastMenu = {
						["Name"] = script.Name;
						["Location"] = require(Shared.ClientSystems.Player.MainMenu);
					}
				end
				
				TweenService:Create(Sounds.Music.MainMenu, TweenInfo.new(0.45), {
					["Volume"] = 0;
				}):Play()

				if MainMenu.Connections and MainMenu.Connections.Camera then
					MainMenu.Connections.Camera:Disconnect()
				end
				
				Transitions:new({
					["OldMenu"] = script.Name;
					["NewMenu"] = Menu.Name;
				})
				
				if LoadedMenus[MenuName].OpenMenu then
					LoadedMenus[MenuName].OpenMenu()
				end
			end
		end
	end
	
	for _, Button : GuiButton in Frame.Buttons:GetChildren() do
		if Button:IsA("GuiButton") then
			local Function = ButtonFunctions[Button.Name :: MenuType] or nil
			if Function then
				Button.MouseButton1Click:Connect(function()
					Frame.Visible = false
					Function()
				end)
			end
			Button.MouseEnter:Connect(function()
				Tweens.ButtonTweenOut(Button)
			end)
			Button.MouseLeave:Connect(function()
				Tweens.ButtonTweenBack(Button)
			end)
		end
	end
	
	function MainMenu.OpenMenu()
		local CameraPart : BasePart = workspace.Map.Cameras:FindFirstChild(script.Name) :: BasePart
		
		Frame.Visible = true
		Sounds.Music.MainMenu.Volume = 0.5
		Sounds.Music.MainMenu:Play()
		
		Camera.CameraType = Enum.CameraType.Scriptable
		Camera.CFrame = CameraPart.CFrame
		MainMenu.Open = true
		
		MainMenu.Connections.Camera = RunService.RenderStepped:Connect(function(DeltaTime)
			if Camera.CameraType == Enum.CameraType.Scriptable and workspace.Map.Cameras:FindFirstChild(script.Name) and MainMenu.Open then
				Camera.CFrame = Camera.CFrame:Lerp(CameraPart.CFrame * CFrame.Angles(math.rad((Mouse.Y - Mouse.ViewSizeY / 2) / Mouse.ViewSizeY * -4), math.rad((Mouse.X - Mouse.ViewSizeX / 2) / Mouse.ViewSizeX * -4), 0), DeltaTime) --* offset
			end
		end)
	end
	
	MainMenu.OpenMenu()
	MainMenu.Loaded = true
end

return MainMenu