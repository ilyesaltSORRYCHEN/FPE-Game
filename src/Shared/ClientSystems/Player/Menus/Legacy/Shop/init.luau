local Shop = {
	["PlayingSong"] = false;
	["CharacterType"] = "Executioner";
	["CosmeticSelected"] = nil;
	
	["Connections"] = {} :: RBXScriptConnection;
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
		["Executioner"] = Color3.new(1, 0, 0);
		["Survivor"] = Color3.new(0, 0.95, 1);
	};
	
	["Shopkeeper"] = nil;
	["AvailableShopkeepers"] = {};
	["Shopkeepers"] = {};
	
	--[["Shopkeepers"] = {
		["Tarven"] = {
			["Dialogue"] = {
				["Enter"] = {
					"hello, take anything you need";
					"my, my, look who it is";
				};
				["Exit"] = {
					"Bye bye now.";
					"Later then.";
					"Take care now.";
					"Be safe out there.";
				};
			};
		};
		["MrsSega"] = {
			["Dialogue"] = {
				["Enter"] = {
					"THEY CALL ME THE GODMOTHER.";
				};
				["Exit"] = {
					"who tf is needlemouse.";
				};
			};
		};
		["Lucien"] = {
			["Dialogue"] = {
				["Enter"] = {
					"im the best sonic oc.";
					"yo brosynthesis, i'm lucien.";
				};
				["Exit"] = {
					"i'm so lucius.";
					"dont carne my asada.";
				};
			};
		};
	};]]
}

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ChatService = game:GetService("Chat")

local Assets = ReplicatedStorage:WaitForChild("Assets")
local Remotes = ReplicatedStorage:FindFirstChild("Remotes")
local Libraries = ReplicatedStorage:WaitForChild("Libraries")

local Actors = Assets:WaitForChild("Actors")
local Sounds = Assets:FindFirstChild("Sounds")

local Util = require(Libraries.Utilities)

for _, Shopkeeper : Folder in pairs(Sounds.SFX.Shopkeepers:GetChildren()) do
	Shop.Shopkeepers[Shopkeeper.Name] = {
		["Dialogue"] = {};
	}
	table.insert(Shop.AvailableShopkeepers, Shopkeeper.Name)
	for _, DialogueType : Folder in pairs(Shopkeeper:GetChildren()) do
		Shop.Shopkeepers[Shopkeeper.Name].Dialogue[DialogueType.Name] = {}
		for _, Dialogue : Sound in pairs(DialogueType:GetChildren()) do
			table.insert(Shop.Shopkeepers[Shopkeeper.Name].Dialogue[DialogueType.Name], Dialogue.Name)
		end
	end
end

local function ShopkeeperSpeak(Type : string)
	local DialogueType : string? = Type or nil
	if DialogueType then
		local CurrentShopkeeper : string = Shop.Shopkeeper
		local RandomDialogue : string = Util:Randomize(Shop.Shopkeepers[CurrentShopkeeper].Dialogue[DialogueType])
		local DialogueVoice : Sound = Sounds.SFX.Shopkeepers[CurrentShopkeeper][DialogueType][RandomDialogue]
		
		ChatService:Chat(workspace.Map.Shop.NPCs.Shopkeeper:FindFirstChild("DialoguePart"), RandomDialogue)
		
		if DialogueVoice.IsLoaded then
			DialogueVoice:Play()
		end
	else
		warn("Not a valid dialogue type")
	end
end

local function UpdateSongs()
	table.clear(Shop.Songs)
	for _, Song : Sound in pairs(Sounds.Music.Shop:GetChildren()) do
		table.insert(Shop.Songs, Song.Name)
	end
end

local function StartSongs()
	local SongFrame = Shop.Frame.Bottom:FindFirstChild("Song")
	UpdateSongs()
	for i = 1, #Shop.Songs do
		task.wait(1)
		local FinalDuration = 0
		local Song = Sounds.Music.Shop:FindFirstChild(Util:Randomize(Shop.Songs))

		Song:Play()
		Song.Looped = false
		FinalDuration = Song.TimeLength
		Sounds.SFX.RecordScratch:Play()
		Shop.PlayingSong = true
		SongFrame.Current.Text = `Now Playing: {Song.Name} - By {Song:GetAttribute("Credits") or "Anonymous"}`

		task.delay(0.25, function()
			TweenService:Create(SongFrame, TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
				["Position"] = UDim2.fromScale(0.025, SongFrame.Position.Y.Scale);
			}):Play()
			TweenService:Create(SongFrame.Current, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
				["Position"] = UDim2.fromScale(0.25, SongFrame.Position.Y.Scale);
			}):Play()
			task.delay(5, function()
				TweenService:Create(SongFrame, TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
					["Position"] = UDim2.fromScale(-0.075, SongFrame.Position.Y.Scale);
				}):Play()
				TweenService:Create(SongFrame.Current, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
					["Position"] = UDim2.fromScale(-1.5, SongFrame.Position.Y.Scale);
				}):Play()
			end)
		end)

		repeat
			if not Shop.PlayingSong then return end
			task.wait(1)
			FinalDuration -= 1
		until FinalDuration <= 0

		table.remove(Shop.Songs, table.find(Shop.Songs, Song.Name))

		if Shop.PlayingSong and i == #Shop.Songs then
			task.delay(2, function()
				StartSongs()
			end)
		end
	end
end

local function Transition(Direction : string, Duration : number)
	local TransitionFrame = Shop.Frame.Transitions:FindFirstChild("VerticalSlide")
	TransitionFrame.Visible = true
	if Direction == "Left" then
		TransitionFrame.Position = UDim2.fromScale(0, 0)
		TweenService:Create(TransitionFrame, TweenInfo.new(Duration or 1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
			["Position"] = UDim2.fromScale(-1.4, 0)
		}):Play()
	else
		TransitionFrame.Position = UDim2.fromScale(1.4, 0)
		TweenService:Create(TransitionFrame, TweenInfo.new(Duration or 1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
			["Position"] = UDim2.fromScale(-1.4, 0)
		}):Play()
	end
	Sounds.SFX.Woosh2:Play()
end

function Shop.Init()
	local Lobby = require(script.Parent.Lobby)

	repeat task.wait() until Lobby.Loaded

	local Player = Players.LocalPlayer
	local Mouse = Player:GetMouse()
	local PlayerGui = Player.PlayerGui
	local Camera = workspace.CurrentCamera
	local MainGui = PlayerGui:WaitForChild("MainUI")

	local ShopColorCorrection = Instance.new("ColorCorrectionEffect")
	ShopColorCorrection.Name = "ShopEffect"
	ShopColorCorrection.Brightness = 0
	ShopColorCorrection.Contrast = 0.15
	ShopColorCorrection.Saturation = 0.075
	ShopColorCorrection.TintColor = Color3.fromRGB(255, 255, 255)
	ShopColorCorrection.Enabled = false
	ShopColorCorrection.Parent = Lighting

	local ShopBlur = Instance.new("BlurEffect")
	ShopBlur.Name = "ShopBlur"
	ShopBlur.Size = 0
	ShopBlur.Enabled = false
	ShopBlur.Parent = Lighting

	local CharacterSelected = false
	local OpenDebounce = false
	local SwitchDebounce = false

	local ScreenX = 0
	local ScreenY = 0

	local OriginalFOV = Camera.FieldOfView
	local OriginalCameraPosition = workspace.Map.Cameras.Shop:WaitForChild("Idle", 5).CFrame
	local OriginalLobbyVolume = Sounds.Music:FindFirstChild("Lobby").Volume

	local MapFolder = workspace.Map:FindFirstChild("Shop")
	
	local swayIntensity = 0.05
	local swaySpeed = 1
	local bobSpeed = 10
	local bobAmount = 0.1
	local bobTime = 0

	local Frame = script.Shop:Clone()
	local OriginalInfoPosition = Frame.Items.Info.Position :: UDim2
	Frame.Items.Info.Position = UDim2.fromScale(OriginalInfoPosition.X.Scale, 1.1)
	Frame.Items.Info.Visible = true
	
	Shop.Frame = Frame
	Shop.Open = false

	Frame.Parent = MainGui
	Frame.Visible = false

	TweenService:Create(Frame.Bottom.Song.Vinyl, TweenInfo.new(5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), {
		["Rotation"] = 360;
	}):Play()
	
	local function Switch(ManualType : string)
		if not SwitchDebounce then
			SwitchDebounce = true
			if not CharacterSelected then
				Frame.Items.Characters[`{Shop.CharacterType}s`].Visible = false
				
				if not ManualType then
					Shop.CharacterType = if Shop.CharacterType == "Executioner" then "Survivor" else "Executioner"
					Sounds.SFX.UI.Toggle:Play()
				else
					Shop.CharacterType = ManualType
				end

				local FormattedCharacterFrame = Frame.Items.Characters[`{Shop.CharacterType}s`]

				for _, ShopUIInstance in {Frame, script.Templates} do -- Tween Colors to Red and Blue
					for _, ColorInstance in pairs(ShopUIInstance:GetDescendants()) do
						if ColorInstance:GetAttribute("StrokeTween") or not ColorInstance:GetAttribute("IgnoreTween") then
							if ColorInstance.Name == "Underline" then
								ColorInstance.BackgroundColor3 = Shop.Colors[Shop.CharacterType]
							elseif ColorInstance:IsA("ScrollingFrame") then
								ColorInstance.ScrollBarImageColor3 = Shop.Colors[Shop.CharacterType]
							elseif ColorInstance:IsA("UIStroke") then
								TweenService:Create(ColorInstance, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
									["Color"] = Shop.Colors[Shop.CharacterType];
								}):Play()
							end

							Shop.Frame.Items.Title.Size = UDim2.fromScale(Shop.Frame.Items.Title.Size.X.Scale, 0.185)
							TweenService:Create(Shop.Frame.Items.Title, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
								["Size"] = UDim2.fromScale(Shop.Frame.Items.Title.Size.X.Scale, 0.17)
							}):Play()
						end
					end
				end
				
				Frame.Items.Title.Text = `{Shop.CharacterType}s`
				FormattedCharacterFrame.Visible = true
				FormattedCharacterFrame.Position = UDim2.fromScale(0.265, FormattedCharacterFrame.Position.Y.Scale)
				TweenService:Create(FormattedCharacterFrame, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					["Position"] = UDim2.fromScale(0.24, FormattedCharacterFrame.Position.Y.Scale);
				}):Play()
			else
				CharacterSelected = false
				Frame.Buttons.Switch.Text = "Switch"

				TweenService:Create(ShopBlur, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					["Size"] = 0;
				}):Play()
				TweenService:Create(Frame.Items.Info, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					["Position"] = UDim2.fromScale(OriginalInfoPosition.X.Scale, 1.1)
				}):Play()
				
				if ManualType then
					Switch("Executioner")
				else
					Sounds.SFX.UI.Toggle:Play()
					Sounds.SFX.UI.Woosh:Play()
				end
				
				for _, CharacterType in {"Executioner"; "Survivor";} do
					Frame.Items.Characters[`{Shop.CharacterType}s`].Visible = true
					Frame.Items.Cosmetics[`{CharacterType}s`].Visible = false
				end
			end
			task.delay(0.5, function()
				SwitchDebounce = false
			end)
		end
	end
	
	local function Return(DelayDuration : number, DebounceDuration : number)
		if not OpenDebounce then
			OpenDebounce = true
			
			if Shop.Open then
				Shop.PlayingSong = false
				for _, ShopSong in pairs(Sounds.Music.Shop:GetChildren()) do
					if ShopSong:IsA("Sound") then
						ShopSong:Stop()
					end
				end

				ShopkeeperSpeak("Exit")

				task.delay(DelayDuration / 2, function()
					Transition("Right")
					TweenService:Create(Camera, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
						["CFrame"] = workspace.Map.Cameras:FindFirstChild(script.Name).Out.CFrame;
					}):Play()
					task.delay(DelayDuration / 2, function()
						TweenService:Create(Sounds.Music.Lobby, TweenInfo.new(0.65), {
							["Volume"] = OriginalLobbyVolume;
						}):Play()
						
						Frame.Visible = false
						Lobby.Frame.Visible = true
						ShopColorCorrection.Enabled = false
						ShopBlur.Enabled = false
						Camera.CameraSubject = Player.Character
						Camera.CameraType = Enum.CameraType.Custom
						Camera.FieldOfView = OriginalFOV
						workspace.Map.Cameras.Shop.Idle.CFrame = OriginalCameraPosition
						Shop.Open = false

						Switch("Executioner")
					end)
				end)

				task.delay(DebounceDuration, function()
					OpenDebounce = false
				end)
			end
		end
	end
	
	Lobby.Frame.MenuButtons.Shop.MouseButton1Click:Connect(function()
		if not OpenDebounce then
			Shop.Shopkeeper = Util:Randomize(Shop.AvailableShopkeepers)

			for _, Image in pairs(MapFolder.NPCs.Shopkeeper.ImagePart.SurfaceGui:GetChildren()) do
				if Image:IsA("ImageLabel") then
					Image.Visible = Image.Name == Shop.Shopkeeper and true or false
				end
			end

			OpenDebounce = true
			ShopColorCorrection.Enabled = true
			ShopBlur.Enabled = true
			Sounds.SFX.UI.Bell:Play()

			Transition("Left", 0.5)

			TweenService:Create(Sounds.Music.Lobby, TweenInfo.new(0.5), {
				["Volume"] = 0;
			}):Play()

			if not Shop.Open then
				Shop.Open = true
				Frame.Visible = true
				Lobby.Frame.Visible = false
				Camera.CameraSubject = MapFolder.NPCs.Shopkeeper.Humanoid
				Camera.CameraType = Enum.CameraType.Scriptable
				Camera.CFrame = workspace.Map.Cameras:FindFirstChild(script.Name).Out.CFrame
				Camera.FieldOfView = 60

				TweenService:Create(Camera, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
					["CFrame"] = workspace.Map.Cameras:FindFirstChild(script.Name).Idle.CFrame;
				}):Play()

				task.spawn(StartSongs)

				task.delay(0.5, ShopkeeperSpeak, "Enter")
			end

			task.delay(2, function()
				OpenDebounce = false
			end)
		end
	end)
	
	Frame.Buttons.Switch.MouseButton1Click:Connect(Switch)
	Frame.Buttons.Return.MouseButton1Click:Connect(function()
		Return(1, 2)
	end)
	Remotes.CharacterSelect.OnClientEvent:Connect(function()
		Return(0.5, 5)
	end)

	Shop.Connections.Camera = RunService.RenderStepped:Connect(function(DeltaTime)
		if Camera.CameraType == Enum.CameraType.Scriptable and workspace.Map.Cameras:FindFirstChild(script.Name) and Shop.Open then
			local baseCFrame = workspace.Map.Cameras:FindFirstChild(script.Name).Idle.CFrame
			local offset = CFrame.new()

			-- Subtle sway
			local time = tick()
			local swayX = math.cos(time * swaySpeed) * swayIntensity
			local swayY = math.sin(time * swaySpeed) * swayIntensity

			offset *= Vector3.new(1, 1, 1) --CFrame.Angles(math.rad(swayY), math.rad(swayX), 0)

			--Camera.CFrame = baseCFrame * offset
			Camera.CFrame = Camera.CFrame:Lerp(baseCFrame * CFrame.Angles(math.rad((Mouse.Y - Mouse.ViewSizeY / 2) / Mouse.ViewSizeY * -4), math.rad((Mouse.X - Mouse.ViewSizeX / 2) / Mouse.ViewSizeX * -4), 0), DeltaTime) --* offset
		end
	end)

	for CharacterType, IsExe in {["Executioner"] = true; ["Survivor"] = false;} do
		local CharactersFrame = script.Templates.ItemsFrame:Clone()
		CharactersFrame.Name = `{CharacterType}s`
		CharactersFrame.Parent = Frame.Items:FindFirstChild("Characters")
		CharactersFrame.Visible = CharacterType == Shop.CharacterType and true or false
		CharactersFrame.Container.CosmeticsList:Destroy()
		
		local CosmeticsFrame = script.Templates.ItemsFrame:Clone()
		CosmeticsFrame.Name = `{CharacterType}s`
		CosmeticsFrame.Parent = Frame.Items:FindFirstChild("Cosmetics")
		CosmeticsFrame.Visible = false
		CosmeticsFrame.Container.CharactersList:Destroy()
		
		for CosmeticOrder, CosmeticType in Shop.Cosmetics[CharacterType] do
			local NewCosmeticTab = script.Templates.CosmeticTab:Clone()
			NewCosmeticTab.Button.Text = CosmeticType
			NewCosmeticTab.Name = CosmeticType
			NewCosmeticTab.LayoutOrder = CosmeticOrder
			NewCosmeticTab.Parent = CosmeticsFrame.Container
			
			NewCosmeticTab.Button.MouseButton1Click:Connect(function()
				Sounds.SFX.UI.Toggle:Play()
				Shop.CosmeticSelected = CosmeticType
			end)
		end
		
		for _, Character : Folder in pairs(Actors[`{CharacterType}s`]:GetChildren()) do -- Character Icons
			if Character:IsA("Folder") then
				local CharacterData = Character:WaitForChild("Modules") and Character.Modules:WaitForChild("Data") and require(Character.Modules.Data)
				local CustomIcon = typeof(CharacterData.Icon) == "table" and CharacterData.Icon.ID and true or false
				local FullyCustomIcon = not CustomIcon and typeof(CharacterData.Icon) == "Instance" and true or false
				local NewCharacterButton = (CustomIcon and script.Templates.CustomIcon or FullyCustomIcon and CharacterData.Icon or script.Templates.DefaultIcon):Clone() :: ImageButton
				NewCharacterButton.Name = Character.Name
				NewCharacterButton.Title.Text = CharacterData.Name
				NewCharacterButton.LayoutOrder = CharacterData.Order or 0
				
				if not FullyCustomIcon then
					if not CustomIcon then
						NewCharacterButton.Image = CharacterData.Icon
					else
						NewCharacterButton.Icon.Image = CharacterData.Icon.ID
						NewCharacterButton.Icon.Position = CharacterData.Icon.Position or NewCharacterButton.Icon.Position
						NewCharacterButton.Icon.Size = CharacterData.Icon.Size or NewCharacterButton.Icon.Size
						NewCharacterButton.Background.ImageColor3 = Shop.Colors[CharacterType]
						
						if not IsExe then
							NewCharacterButton.Title.TextColor3 = Shop.Colors[CharacterType]
							NewCharacterButton.Title.Font = Enum.Font.SpecialElite
							NewCharacterButton.Title.UIStroke:Destroy()
						else
							NewCharacterButton.Cost.Visible = true
							NewCharacterButton.Title.UIStroke.Color = Shop.Colors[CharacterType]
						end
					end
				end

				if CharacterData.Price then
					NewCharacterButton.Cost.Rings.Text = if CharacterData.Price and CharacterData.Price <= 0 then "Free" else tostring(CharacterData.Price)
				end

				NewCharacterButton.Parent = CharactersFrame:FindFirstChild("Container")
				NewCharacterButton.MouseButton1Click:Connect(function()
					CharacterSelected = true
					Frame.Buttons.Switch.Text = "Return"
					Sounds.SFX.UI.Toggle:Play()
					Sounds.SFX.UI.Woosh:Play()
					Frame.Items.Info.Title.Text = CharacterData.Name
					Frame.Items.Info.Render.Image = CharacterData.Render
					Frame.Items.Info.Bio.Description.Text = CharacterData.Description

					if not CharacterData.Price then
						NewCharacterButton.Cost.Visible = false
					end
					
					CharactersFrame.Visible = false
					CosmeticsFrame.Visible = true

					TweenService:Create(ShopBlur, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						["Size"] = 15;
					}):Play()

					TweenService:Create(Frame.Items.Info, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						["Position"] = UDim2.fromScale(OriginalInfoPosition.X.Scale, OriginalInfoPosition.Y.Scale);
					}):Play()
					
					CosmeticsFrame.Position = UDim2.fromScale(0.265, CosmeticsFrame.Position.Y.Scale)
					TweenService:Create(CosmeticsFrame, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						["Position"] = UDim2.fromScale(0.24, CosmeticsFrame.Position.Y.Scale);
					}):Play()
				end)
			end
		end
	end
end

return Shop
