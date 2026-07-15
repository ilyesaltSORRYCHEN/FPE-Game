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
local Packages = Shared.Packages

local Janitor = require(Packages.Janitor)

local MainMenuMusic = Sounds.Music.MainMenu

local LoadedMenus = {} :: SharedMenus


local UserInterface = script.Parent


local Tweens = require(script.Tweens)
local Transitions = require(UserInterface.Transitions)
local Types = require(UserInterface.MenuTypes)


MainMenu.Open = true
MainMenu.Loaded = false
MainMenu.Debounce = false
MainMenu.Connections = {} :: {Camera : RBXScriptConnection}



function MainMenu:Init()
	local Player = Players.LocalPlayer :: Player
	local Mouse = Player:GetMouse() :: Mouse
	local PlayerGui = Player.PlayerGui

	local Character = Player.Character or Player.CharacterAdded:Wait()

	local Camera = workspace.Camera :: Camera

	local MainUI = PlayerGui:WaitForChild("MainUI", 15) :: typeof(PlayerGui.MainUI)

	local Frame = MainUI:WaitForChild("MainMenu", 15) :: typeof(MainUI.MainMenu)
	MainMenu.Frame = Frame

	local ButtonFunctions = {}

	for _, Menu : ModuleScript in script.Parent:GetChildren() do
		if Menu:IsA("Folder") and Menu ~= script and not Menu:GetAttribute("IgnoreMenu") then
			local Module = Menu:FindFirstChild("Init")
			local MenuName = Menu:GetAttribute("Custom") or Menu.Name :: MenuType
			local MenuModule = require(Module) :: Types.ModuleMenuDetails

			LoadedMenus[MenuName] = MenuModule

			ButtonFunctions[MenuName] = function()
				if not MenuModule.Debounce then
					if MenuModule.LastMenu then
						MenuModule.LastMenu = {
							["Name"] = script.Name;
							["Location"] = {
								OpenMenu = MainMenu.OpenMenu;	
								LastMenu = script.Name;
							};
						}
					end

					TweenService:Create(Sounds.Music.MainMenu, TweenInfo.new(0.45), {
						["Volume"] = 0;
					}):Play()

					task.spawn(function()
						if MainMenu.Connections and MainMenu.Connections.Camera then
							repeat
								MainMenu.Connections.Camera:Disconnect()
								task.wait()
							until not MainMenu.Connections.Camera
						end

						repeat
							Camera.CameraSubject = Character:FindFirstChildOfClass("Humanoid")
							Camera.CameraType = Enum.CameraType.Custom
							task.wait()
						until Camera.CameraType == Enum.CameraType.Custom
					end)

					Transitions.new({
						["OldMenu"] = script.Name;
						["NewMenu"] = Menu.Name;
					})

					if LoadedMenus[MenuName].OpenMenu then
						LoadedMenus[MenuName].OpenMenu()
					end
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
	
	local NewJanitor = Janitor.new()
	
	function MainMenu.OpenMenu()
		local CameraPart : BasePart = workspace.Map.Cameras:WaitForChild(script.Name, 15) :: BasePart

		Frame.Visible = true
		MainMenuMusic.Volume = MainMenuMusic:GetAttribute("Volume")
		--MainMenuMusic:Play()

		Camera.CameraType = Enum.CameraType.Scriptable
		Camera.CFrame = CameraPart.CFrame
		MainMenu.Open = true

		MainMenu.Connections.Camera = RunService.RenderStepped:Connect(function(DeltaTime : number)
			local CameraPosition = workspace.Map.Cameras:FindFirstChild(script.Name)
			if Camera.CameraType == Enum.CameraType.Scriptable and CameraPosition and CameraPosition.CFrame and MainMenu.Open then
				Camera.CFrame = Camera.CFrame:Lerp(CameraPart.CFrame * CFrame.Angles(math.rad((Mouse.Y - Mouse.ViewSizeY / 2) / Mouse.ViewSizeY * -4), math.rad((Mouse.X - Mouse.ViewSizeX / 2) / Mouse.ViewSizeX * -4), 0), DeltaTime) --* offset
			end
		end)
	end

	MainMenu.OpenMenu()
	MainMenu.Loaded = true
end

return MainMenu