--!strict

local Shop = {
	["LastMenu"] = "MainMenu";
	
	["PlayingSong"] = false;
	["CharacterType"] = "Executioner" :: CharacterTypes;
	["CosmeticSelected"] = nil;
	
	["Connections"] = {} :: {RBXScriptConnection};
	["Songs"] = {};
	["Cosmetics"] = {
		["Executioner"] = {
			"Info";
			"Variants";
			"Emotes";
		};
		["Survivor"] = {
			"Info";
			"Top";
			"Body";
			"Bottom";
			"Accessories";
			"Colors";
			"Emotes";
		};
	};
	["Colors"] = {
		["Executioner"] = Color3.new(1, 0, 0.219608);
		["Survivor"] = Color3.new(0, 0.95, 1);
	};
}

local ChatService = game:GetService("Chat")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared


local Assets = Shared.Assets
local Actors = Shared.Characters
local UtilFolder = Shared.Utilities

local Sounds = Assets.Sounds

local Utilities = require(UtilFolder.Utilities)
local Transitions = require(script.Parent.Parent.Transitions)

local Dependencies = script.Parent.Dependencies
local Shopkeepers = require(Dependencies.Shopkeepers)
local Tweens = require(Dependencies.Tweens)
local Songs = require(Dependencies.Songs)

local ShopFolder = workspace.Map.Shop

local DebounceDelay = 3

Shop.Debounce = false
Shop.Open = false

function Shop:Init()
	local Player = Players.LocalPlayer :: Player
	local Mouse = Player:GetMouse()
	local PlayerGui = Player.PlayerGui
	local Camera = workspace.CurrentCamera
	local MainGui = PlayerGui:WaitForChild("MainUI", 15)

	local ShopColorCorrection = Instance.new("ColorCorrectionEffect")
	ShopColorCorrection.Name = "ShopEffect"
	ShopColorCorrection.Brightness = 0
	ShopColorCorrection.Contrast = 0.15
	ShopColorCorrection.Saturation = 0.075
	ShopColorCorrection.TintColor = Color3.fromRGB(255, 255, 255)
	ShopColorCorrection.Enabled = false
	ShopColorCorrection.Parent = Lighting
	Shop.ColorCorrection = ShopColorCorrection

	local ShopBlur = Instance.new("BlurEffect")
	ShopBlur.Name = "ShopBlur"
	ShopBlur.Size = 0
	ShopBlur.Enabled = false
	ShopBlur.Parent = Lighting
	Shop.Blur = ShopBlur

	local CharacterSelected = false
	local SwitchDebounce = false

	local ScreenX = 0
	local ScreenY = 0
	
	local ShopCameraFolder = workspace.Map.Cameras.Shop :: BasePart
	
	local OriginalCameraPosition = ShopCameraFolder:WaitForChild("Idle", 15).CFrame
	local OriginalLobbyVolume = Sounds.Music:FindFirstChild("Lobby").Volume
	
	local swayIntensity = 0.05
	local swaySpeed = 1
	local bobSpeed = 10
	local bobAmount = 0.1
	local bobTime = 0

	local Frame = script:FindFirstChildOfClass("Frame"):Clone() :: typeof(script.Shop)
	local Items = Frame.Items
	local Info = Items.Info
	local Characters = Items.Characters
	
	local OriginalInfoPosition = Info.Position :: UDim2
	Info.Position = UDim2.fromScale(OriginalInfoPosition.X.Scale, 1.1)
	Info.Visible = true
	
	Shop.Frame = Frame

	Frame.Parent = MainGui
	Frame.Visible = false
	
	Tweens.Default(Frame.Song.Album.Vinyl, "Rotation", 360, {
		Duration = 5;
		Repeat = true;
	}):Play()
	
	Tweens.Default(Frame.Song.Album.Cover, "Rotation", 3, {
		Duration = 3;
		Repeat = true;
		Reverse = true;
	}):Play()
	
	Songs:Show(false, true)
	
	
	--[[
		Switches the Current type of items to be displayed.
		@param ManualType string - The Type of Character/Item to be Displayed.
	]]
	local function Switch(Type : string)
		if not SwitchDebounce then
			SwitchDebounce = true
			if not CharacterSelected then
				Characters[`{Shop.CharacterType}s`].Visible = false
				
				Shop.CharacterType = Type
				Sounds.SFX.UI.Toggle:Play()

				local FormattedCharacterFrame : ScrollingFrame = Characters[`{Shop.CharacterType}s`]

				for _, ShopUIInstance in {Frame, script.Templates} do -- Tween Colors to Red and Blue
					for _, ColorInstance in pairs(ShopUIInstance:GetDescendants()) do
						if ColorInstance:GetAttribute("StrokeTween") or not ColorInstance:GetAttribute("IgnoreTween") then
							if ColorInstance.Name == "Underline" then
								ColorInstance.BackgroundColor3 = Shop.Colors[Shop.CharacterType]
							elseif ColorInstance:IsA("ScrollingFrame") then
								ColorInstance.ScrollBarImageColor3 = Shop.Colors[Shop.CharacterType]
							elseif ColorInstance:IsA("UIStroke") then
								Tweens.Default(ColorInstance, "Color", Shop.Colors[Shop.CharacterType], {Duration = 0.25}):Play()
							end
						end
					end
				end
				
				FormattedCharacterFrame.Visible = true
				FormattedCharacterFrame.Position = UDim2.fromScale(0.075, FormattedCharacterFrame.Position.Y.Scale)
				
				Tweens.Default(FormattedCharacterFrame, "Position", UDim2.fromScale(0.05, FormattedCharacterFrame.Position.Y.Scale), {Duration = 0.45}):Play()
				
				--[[Frame.Items.Background.Position = UDim2.fromScale(0.265, Frame.Items.Background.Position.Y.Scale)
				TweenService:Create(Frame.Items.Background, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					["Position"] = UDim2.fromScale(0.24, Frame.Items.Background.Position.Y.Scale);
				}):Play()]]
			else
				CharacterSelected = false
				
				Tweens.Default(ShopBlur, "Size", 0, {Duration = 0.45}):Play()
				
				Tweens.Default(Frame.Items.Info, "Position", UDim2.fromScale(OriginalInfoPosition.X.Scale, 1.1), {Duration = 0.45}):Play()
				
				if Type then
					Switch("Executioner")
				else
					Sounds.SFX.UI.Toggle:Play()
					Sounds.SFX.UI.Woosh:Play()
				end
				
				for _, CharacterType in {"Executioner"; "Survivor";} do
					Characters[`{Shop.CharacterType}s`].Visible = true
					--Frame.Items.Cosmetics[`{CharacterType}s`].Visible = false
				end
			end
			task.delay(0.5, function()
				SwitchDebounce = false
			end)
		end
	end
	
	
	
	--[[
		Closes the Shop and Returns the camera back to the Player's Position
		and resets all Shop UI Elements that the Player was on.
		@param DelayDuration number - The amount of time to wait before closing the Shop.
		@param DebounceDuration number - The amount of time to wait before allowing the Shop to be opened again.
	]]
	local function Return(DelayDuration : number)
		if not Shop.Debounce then
			Shop.Debounce = true
			
			if Shop.Open then
				Shop.PlayingSong = false
				for _, ShopSong in pairs(Sounds.Music.Shop:GetChildren()) do
					if ShopSong:IsA("Sound") then
						ShopSong:Stop()
					end
				end

				Shopkeepers:Speak("Exit")

				task.delay(DelayDuration / 2, function()
					Tweens.Transition(Shop.Frame.Transitions:FindFirstChild("VerticalSlide"), "Right", 1)
					
					Tweens.Default(Camera, "CFrame", ShopCameraFolder:FindFirstChild(script.Name).Out.CFrame, {Duration = 0.5}):Play()
					
					task.delay(DelayDuration / 2, function()
						local LastMenuModule = Shop.LastMenu.Location
						
						Tweens.Default(Sounds.Music.Lobby, "Volume", OriginalLobbyVolume, {Duration = 0.65}):Play()
						
						Frame.Visible = false
						ShopColorCorrection.Enabled = false
						ShopBlur.Enabled = false
						Camera.CameraSubject = Player.Character
						Camera.CameraType = Enum.CameraType.Custom
						Camera.FieldOfView = OriginalFOV
						workspace.Map.Cameras.Shop.Idle.CFrame = OriginalCameraPosition
						Shop.Open = false
						
						Transitions.new({
							["OldMenu"] = script.Name;
							["NewMenu"] = Shop.LastMenu.Name;
						})
						LastMenuModule.OpenMenu()
						
						UpdateShopkeeper(false)
						
						Switch("Executioner")
					end)
				end)

				task.delay(DebounceDelay, function()
					Shop.Debounce = false
				end)
			end
		end
	end
	
	
	
	--[[
		Loops through the Buttons and connect them to the "Switch" function.
	]]
	for _, Button : TextButton in pairs(Frame.Buttons.Types:GetChildren()) do
		Button.MouseButton1Click:Connect(function()
			Switch(Button.Name)
		end)
	end
	
	
	
	
	Frame.Buttons.Return.MouseButton1Click:Connect(function()
		Return(1)
	end)
	
	
	
	Shop.Connections.Camera = RunService.RenderStepped:Connect(function(DeltaTime)
		if Camera.CameraType == Enum.CameraType.Scriptable and workspace.Map.Cameras:FindFirstChild(script.Name) and Shop.Open then
			local baseCFrame = workspace.Map.Cameras:FindFirstChild(script.Name).Idle.CFrame
			Camera.CFrame = Camera.CFrame:Lerp(baseCFrame * CFrame.Angles(math.rad((Mouse.Y - Mouse.ViewSizeY / 2) / Mouse.ViewSizeY * -4), math.rad((Mouse.X - Mouse.ViewSizeX / 2) / Mouse.ViewSizeX * -4), 0), DeltaTime) --* offset
		end
	end)
	
	
	
	--[[
		If Shop.Debounce is false, then the Shop will open,
		and if True, then it will close, calling the "Return" function.
	]]
	function Shop.OpenMenu()
		if not Shop.Debounce then
			Shop.Debounce = true
			ShopColorCorrection.Enabled = true
			ShopBlur.Enabled = true
			Sounds.SFX.UI.Bell:Play()

			Tweens.Transition(Shop.Frame.Transitions:FindFirstChild("VerticalSlide"), "Left", 0.5)

			Tweens.Default(Sounds.Music.Lobby, "Volume", 0, {Duration = 0.5}):Play()

			if not Shop.Open then
				Shopkeepers.Update(true)

				Shop.Open = true
				Frame.Visible = true
				Camera.CameraSubject = workspace.Map.Shop.Shopkeepers[Shop.Shopkeeper].Humanoid
				Camera.CameraType = Enum.CameraType.Scriptable
				Camera.CFrame = workspace.Map.Cameras:FindFirstChild(script.Name).Out.CFrame
				Camera.FieldOfView = 60

				Tweens.Default(Camera, "CFrame", workspace.Map.Cameras:FindFirstChild(script.Name).Idle.CFrame, {Duration = 0.5}):Play()

				task.spawn(StartSongs)

				task.delay(0.5, ShopkeeperSpeak, "Enter")
			end

			task.delay(DebounceDelay, function()
				Shop.Debounce = false
			end)
		end
	end
	
	
	
	for CharacterType : CharacterTypes, IsExe : boolean in {["Executioner"] = true; --[["Survivor"] = false;]]} do
		local CharactersFrame = script.Templates.ItemsFrame:Clone()
		CharactersFrame.Name = `{CharacterType}s`
		CharactersFrame.Parent = Frame.Items.Characters
		CharactersFrame.Visible = CharacterType == Shop.CharacterType and true or false
		CharactersFrame.Container.CosmeticsList:Destroy()
		
		--[[local CosmeticsFrame = script.Templates.ItemsFrame:Clone()
		CosmeticsFrame.Name = `{CharacterType}s`
		CosmeticsFrame.Parent = Frame.Items.Cosmetics
		CosmeticsFrame.Visible = false
		CosmeticsFrame.Container.CharactersList:Destroy()
		
		for CosmeticOrder : number, CosmeticType : string in Shop.Cosmetics[CharacterType] do
			local NewCosmeticTab = script.Templates.CosmeticTab:Clone()
			NewCosmeticTab.Button.Text = CosmeticType
			NewCosmeticTab.Name = CosmeticType
			NewCosmeticTab.LayoutOrder = CosmeticOrder
			NewCosmeticTab.Parent = CosmeticsFrame.Container
			
			NewCosmeticTab.Button.MouseButton1Click:Connect(function()
				Sounds.SFX.UI.Toggle:Play()
				Shop.CosmeticSelected = CosmeticType
			end)
		end]]
		
		for _, Character : Folder in pairs(Actors[`{CharacterType}s`]:GetChildren()) do -- Character Icons
			if Character:IsA("Folder") then
				local CharDependencies = Character:WaitForChild("Dependencies")
				local CharConfig = CharDependencies:WaitForChild(`{Character.Name}.Config`) and require(CharDependencies[`{Character.Name}.Config`]) or nil
				
				local NewCharacterButton : ImageButton = script.Templates.CharacterIcon:Clone()
				NewCharacterButton.Name = Character.Name
				NewCharacterButton.Title.Text = CharConfig.DISPLAY_NAME or Character.Name
				NewCharacterButton.LayoutOrder = CharConfig.DISPLAY_ORDER or 0
				
				NewCharacterButton.Icon.Image = CharConfig.ICON
				
				
				
				if not IsExe then
					NewCharacterButton.Title.TextColor3 = Shop.Colors[CharacterType]
					NewCharacterButton.Title.Font = Enum.Font.SpecialElite
					NewCharacterButton.Title.UIStroke:Destroy()
				else
					NewCharacterButton.Cost.Visible = true
					NewCharacterButton.Title.UIStroke.Color = Shop.Colors[CharacterType]
				end
				
				
				
				if CharConfig.PRICE then
					NewCharacterButton.Cost.Rings.Text = if CharConfig.PRICE and CharConfig.PRICE <= 0 then "Free" else tostring(CharConfig.PRICE)
				end
				
				

				NewCharacterButton.Parent = CharactersFrame:FindFirstChild("Container")
				
				
				
				NewCharacterButton.MouseButton1Click:Connect(function()
					CharacterSelected = true
					Sounds.SFX.UI.Toggle:Play()
					Sounds.SFX.UI.Woosh:Play()
					Frame.Items.Info.Title.Text = CharConfig.Name
					Frame.Items.Info.Render.Image = CharConfig.RENDER
					--Frame.Items.Info.Bio.Description.Text = CharConfig.Description

					if not CharConfig.PRICE then
						NewCharacterButton.Cost.Visible = false
					end
					
					CharactersFrame.Visible = false
					CosmeticsFrame.Visible = true
					
					Tweens.Default(ShopBlur, "Size", 15, {Duration = 0.45}):Play()
					
					Tweens.Default(Frame.Items.Info, "Position", UDim2.fromScale(OriginalInfoPosition.X.Scale, OriginalInfoPosition.Y.Scale), {Duration = 0.45}):Play()
					
					--[[CosmeticsFrame.Position = UDim2.fromScale(0.265, CosmeticsFrame.Position.Y.Scale)
					Tweens.Default(CosmeticsFrame, "Position", UDim2.fromScale(0.24, CosmeticsFrame.Position.Y.Scale), {Duration = 0.45}):Play()
					]]
				end)
			end
		end
	end
end


type CharacterTypes = "Executioner" | "Survivor"


return Shop