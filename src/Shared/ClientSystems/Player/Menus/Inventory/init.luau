--!strict
type CharacterTypes = "Executioner" | "Survivor"


local Inventory = {
	["Connections"] = {};
	["List"] = {
		["Executioners"] = {};
		["Survivors"] = {};
	};
	["Selected"] = {
		["Executioner"] = "CrimsonX";
		["Survivor"] = "Cream";
	};
	["Index"] = {
		["Executioner"] = 1 :: number;
		["Survivor"] = 1 :: number;
	};
	["Colors"] = {
		["Executioner"] = Color3.new(1, 0, 0);
		["Survivor"] = Color3.new(1, 1, 1);
	};
	["CharacterType"] = "Survivor" :: CharacterTypes;
	["CameraPosition"] = "Idle" :: "Idle" | "View";
}


local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared


local Assets = Shared.Assets
local Actors = Shared.Characters
local Utilities = Shared.Utilities

local Sounds = Assets.Sounds

local Util = require(Utilities.Utilities)
local Transitions = require(script.Parent.Parent.Transitions)

local HolderFolder = workspace.Map.Inventory:FindFirstChild("Character")


--[[
	Updates what Character is displayed in the Inventory 3D Space.
	(Executioner/Survivor)
	@param Character string - The name of the Character to display.
	@param CharacterType string - The type of Character to display.
]]
local function UpdateCharacter(Character : string, CharacterType : CharacterTypes)
	pcall(function()
		local CharacterName = typeof(Character) == "string" and Character or Character.Name
		
		if not HolderFolder:FindFirstChild(CharacterName) then
			if HolderFolder:FindFirstChildOfClass("Model") then
				local ExistingCharacter : Model = HolderFolder:FindFirstChildOfClass("Model")
				ExistingCharacter.PrimaryPart:WaitForChild("Weld", 15):Destroy()
				ExistingCharacter.Parent = HolderFolder:FindFirstChild("ExistingCharacters")
				ExistingCharacter:PivotTo(HolderFolder:WaitForChild("Platform").CFrame)
				ExistingCharacter.PrimaryPart.Anchored = true
			end
			
			local NewRig : Model = HolderFolder:FindFirstChild("ExistingCharacters"):FindFirstChild(CharacterName)
			local Holder : BasePart = HolderFolder:WaitForChild("Holder", 5)
			local NewWeld = Instance.new("Weld")
			Holder.Rotation = Vector3.new(0, -180, 0)
			
			NewRig.Parent = HolderFolder
			NewRig.PrimaryPart.Anchored = false
			NewRig:PivotTo(Holder.CFrame)
			NewRig.Name = CharacterName
			
			NewWeld.Parent = NewRig.PrimaryPart
			NewWeld.Part0 = Holder
			NewWeld.Part1 = NewRig.PrimaryPart
			
			Inventory.Selected[Inventory.CharacterType] = CharacterName
			Inventory.Frame.Bottom.SelectedCharacter.Text = CharacterName
			
			Inventory.CurrentRig = NewRig
		end
	end)
end

function Inventory:Init()
	local Player = Players.LocalPlayer :: Player
	local Mouse  = Player:GetMouse() :: Mouse
	local PlayerGui = Player.PlayerGui
	local Camera = workspace.CurrentCamera :: Camera
	local MainGui = PlayerGui:WaitForChild("Lobby", 15)
	
	if not MainGui:FindFirstChild("Inventory") then
		local OpenDebounce = false
		local SwitchDebounce = false
		
		local OriginalFOV = Camera.FieldOfView
		local OriginalLobbyVolume = Sounds.Music:FindFirstChild("Lobby").Volume


		local Frame = script:FindFirstChildOfClass("Frame"):Clone()
		Frame.Parent = MainGui
		Frame.Visible = false


		Inventory.Frame = Frame
		Inventory.Open = false
		
		
		
		for CharacterType : string, IsExe : boolean in {["Executioner"] = true; ["Survivor"] = false;} do
			for _, Character : Folder in pairs(Actors[CharacterType]:GetChildren()) do
				if Character:IsA("Folder") and Character:FindFirstChild("Models") and Character.Models:FindFirstChildOfClass("Model") then
					local CharModels : Folder = Character:FindFirstChild("Models") :: Folder
					local CharDependencies : Folder = Character:FindFirstChild("Dependencies") :: Folder
					local CharAnimations : Folder = Character:FindFirstChild("Animations") :: Folder
					
					local CharacterRig : Model = CharModels:FindFirstChildOfClass("Model"):Clone() :: Model
					
					local CharConfig = CharDependencies:FindFirstChild(`{Character.Name}.Config`) and require(Character.Dependencies[`{Character.Name}.Config`])
					local CharOrder : number = (CharConfig.DISPLAY_ORDER or #Inventory.List[`{CharacterType}s`]) + 1

					local RigHumanoid : Humanoid = CharacterRig:FindFirstChildOfClass("Humanoid")

					Inventory.List[`{CharacterType}s`][CharOrder] = Character.Name
					
					CharacterRig.Name = Character.Name
					CharacterRig.Parent = HolderFolder:FindFirstChild("ExistingCharacters")
					CharacterRig.PrimaryPart.Anchored = true
					CharacterRig:PivotTo(HolderFolder:WaitForChild("Platform", 15).CFrame)

					if CharAnimations:FindFirstChild("Movement") and CharAnimations.Movement:FindFirstChild("Idle") then
						RigHumanoid.Animator:LoadAnimation(CharAnimations.Movement.Idle):Play(0)
					end
					
					--[[if Character:FindFirstChild("Cosmetics") then
						for _, Cosmetic : Folder in pairs(Character:FindFirstChild("Cosmetics"):GetChildren()) do
							local NewCosmeticItems = script.Templates.ItemsFrame:Clone()
							NewCosmeticItems.Parent = Frame.Items.Cosmetics
							for _, CosmeticContent : any in pairs(Cosmetic:GetChildren()) do
								if CosmeticContent:IsA("ModuleScript") then
									local CosmeticData = require(CosmeticContent)
									
									local CosmeticButton = script.Templates.CosmeticButton:Clone()
									CosmeticButton.Parent = NewCosmeticItems.Container
									CosmeticButton.Name = CosmeticContent.Name
									CosmeticButton.Text = CosmeticData.DisplayName or CosmeticContent.Name
									
									CosmeticButton.MouseButton1Click:Connect(function()
										Sounds.SFX.UI.Paint:Play()
										if Inventory.CurrentRig == CharacterRig then
											for Type, Color in pairs(CosmeticData.Colors) do
												for _, BodyPart : BasePart in pairs(Inventory.CurrentRig:GetDescendants()) do
													if BodyPart:GetAttribute("Color") and BodyPart:GetAttribute("Color") == Type then
														BodyPart.Color = Color
													end
												end
											end
										end
									end)
								end
							end
						end
					end]]
				end
			end
		end
		
		
		

		for ButtonType : string, Index : number in {["Next"] = 1; ["Previous"] = -1;} do
			local Button : TextButton | ImageButton = Frame.Buttons:FindFirstChild(ButtonType)
			Button.MouseButton1Click:Connect(function()
				Inventory.Index[Inventory.CharacterType] += Index
				
				local CharacterList = Inventory.List[`{Inventory.CharacterType}s`]
				local CharacterIndex = Inventory.Index[Inventory.CharacterType]
				local CharacterSelected = Util:Index(CharacterList, CharacterIndex)
				
				Sounds.SFX.UI.Toggle:Play()
				UpdateCharacter(CharacterSelected, Inventory.CharacterType)
			end)
		end
		
		
		
		
		local StarterRig = Actors[Inventory.CharacterType][Inventory.Selected[Inventory.CharacterType]]
		UpdateCharacter(StarterRig, Inventory.CharacterType)
		
		
		--[[
			Closes the Inventory and Returns the camera back to the Player's Position
			and resets all Shop UI Elements that the Player was on.
			@param DelayDuration number - The amount of time to wait before closing the Shop.
			@param DebounceDuration number - The amount of time to wait before allowing the Shop to be opened again.
		]]
		local function Return(DelayDuration : number, DebounceDuration : number)
			if not OpenDebounce then
				OpenDebounce = true
				Sounds.SFX.Woosh2:Play()

				if Inventory.Open then
					Inventory.Open = false

					for _, ShopSong in pairs(Sounds.Music.Shop:GetChildren()) do
						if ShopSong:IsA("Sound") then
							ShopSong:Stop()
						end
					end

					task.delay(DelayDuration, function()
						TweenService:Create(Sounds.Music.Lobby, TweenInfo.new(0.65), {
							["Volume"] = OriginalLobbyVolume;
						}):Play()
						Frame.Visible = false
						Camera.CameraSubject = Player.Character
						Camera.CameraType = Enum.CameraType.Custom
						Camera.FieldOfView = OriginalFOV
					end)

					task.delay(DebounceDuration, function()
						OpenDebounce = false
					end)
				end
			end
		end
		
		
		--[[
			Switches the Current type of Characters to be displayed.
			(Executioner/Survivor)
			@param ManualType string - The Type of Character/Item to be Displayed.
		]]
		local function Switch(ManualType : CharacterTypes)
			if not SwitchDebounce then
				SwitchDebounce = true

				if not ManualType then
					Inventory.CharacterType = if Inventory.CharacterType == "Executioner" then "Survivor" else "Executioner"
					Sounds.SFX.UI.Toggle:Play()
				else
					Inventory.CharacterType = ManualType
				end

				for _, ShopUIInstance in {Frame, script.Templates} do -- Tween Colors to Red and Blue
					for _, ColorInstance in pairs(ShopUIInstance:GetDescendants()) do
						if ColorInstance:GetAttribute("StrokeTween") or not ColorInstance:GetAttribute("IgnoreTween") then
							if ColorInstance.Name == "Underline" then
								ColorInstance.BackgroundColor3 = Inventory.Colors[Inventory.CharacterType]
							elseif ColorInstance:IsA("ScrollingFrame") then
								ColorInstance.ScrollBarImageColor3 = Inventory.Colors[Inventory.CharacterType]
							elseif ColorInstance:IsA("UIStroke") then
								TweenService:Create(ColorInstance, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
									["Color"] = Inventory.Colors[Inventory.CharacterType];
								}):Play()
							elseif ColorInstance:IsA("TextLabel") then
								TweenService:Create(ColorInstance, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
									["TextColor3"] = Inventory.Colors[Inventory.CharacterType];
								}):Play()
							end

							Inventory.Frame.Items.Title.Size = UDim2.fromScale(Inventory.Frame.Items.Title.Size.X.Scale, 0.185)
							TweenService:Create(Inventory.Frame.Items.Title, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
								["Size"] = UDim2.fromScale(Inventory.Frame.Items.Title.Size.X.Scale, 0.17)
							}):Play()
						end
					end
				end

				Frame.Items.Title.Text = `{Inventory.CharacterType}s`
				
				UpdateCharacter(Inventory.Selected[Inventory.CharacterType], Inventory.CharacterType)
				
				task.delay(0.5, function()
					SwitchDebounce = false
				end)
			end
		end
		
		function Inventory.OpenMenu()
			if not OpenDebounce then
				local InventoryCamera = workspace.Map.Cameras:FindFirstChild(script.Name) :: BasePart
				
				OpenDebounce = true
				Sounds.SFX.Woosh2:Play()
				
				Sounds.Music.Shop:FindFirstChild("Get On Up Again"):Play()
				
				Inventory.Open = true
				Inventory.CameraPosition = "Idle"
				
				local NewCameraPosition = InventoryCamera:WaitForChild(Inventory.CameraPosition) :: BasePart

				Frame.Visible = true
				Camera.CameraType = Enum.CameraType.Scriptable
				Camera.CFrame = InventoryCamera.Out.CFrame
				Camera.FieldOfView = 60

				TweenService:Create(Camera, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					["CFrame"] = NewCameraPosition.CFrame;
				}):Play()

				Inventory.Connections.Camera = RunService.RenderStepped:Connect(function(DeltaTime)
					if Camera.CameraType == Enum.CameraType.Scriptable and Inventory.Open and workspace.Map.Cameras:FindFirstChild(script.Name) then
						local sin = math.sin(tick() * 3) * 0.2
						local cos = math.cos(tick() * 2) * 0.1

						NewCameraPosition.CFrame *= CFrame.Angles(math.rad(sin * 0.1), math.rad(cos * 0.07), math.rad(sin * 0.3))
						Camera.CFrame = Camera.CFrame:Lerp(NewCameraPosition.CFrame * CFrame.Angles(math.rad((Mouse.Y - Mouse.ViewSizeY / 2) / Mouse.ViewSizeY * -4), math.rad((Mouse.X - Mouse.ViewSizeX / 2) / Mouse.ViewSizeX * -4), 0), DeltaTime)
					end
				end)
					

				task.delay(2, function()
					OpenDebounce = false
				end)
			end
		end

		Frame.Buttons.View.MouseButton1Click:Connect(function()
			Inventory.CameraPosition = Inventory.CameraPosition == "Idle" and "View" or "Idle"
			TweenService:Create(Camera, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				["CFrame"] = workspace.Map.Cameras:FindFirstChild(script.Name)[Inventory.CameraPosition].CFrame;
			}):Play()
		end)
		
		Frame.Buttons.Return.MouseButton1Click:Connect(function()
			Return(1, 2)
		end)

		--[[Remotes.CharacterSelect.OnClientEvent:Connect(function()
			Return(0.5, 5)
		end)]]
		
		Frame.Buttons.Switch.MouseButton1Click:Connect(Switch)
	end
end

return Inventory