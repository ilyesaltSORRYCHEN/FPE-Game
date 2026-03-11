local Loading = {
	["LoadingDuration"] = 6;
	["ScreenDuration"] = 3;
	
	["Tips"] = {};
	["TipsDuration"] = 3.5;
	["ShowTips"] = false;
}

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Libraries = ReplicatedStorage.Shared.Libraries
local Assets = ReplicatedStorage.Shared.Assets

local Sounds = Assets.Sounds

local Util = require(ReplicatedStorage.Shared.Utilities.Utilities)

local Tips = require(script.Tips)

local function UpdateTips()
	table.clear(Loading.Tips)
	for _, Tip in Tips.Gameplay do
		table.insert(Loading.Tips, Tip)
	end
end

function Loading.Init(Characters : {[string] : Frame})
	local Player    : Player    = Players.LocalPlayer
	local PlayerGui             = Player.PlayerGui
	local GameUI                = PlayerGui:WaitForChild("GameUI", 15)
	
	local Frame                 = script.Loading:Clone() :: typeof(script.Loading)

	local Preload               = Frame.Pre              
	local Postload              = Frame.Post             
	local PlaceHolder			= Postload.IconsColumn
	local Icons				    = {}
	
	for key, CharacterIcon in Characters do 
		local NewIcon = PlaceHolder:Clone()
		table.insert(Icons, NewIcon)
		NewIcon.Visible = true
		NewIcon.Parent = PlaceHolder.Parent
		NewIcon.Name = `{key}_{NewIcon.Name}`
	end;
	
	local StartPositions = {
		["MapCard"] = UDim2.fromScale(-0.52, 0.28);

		["Chain1"] = UDim2.fromScale(-1.5, -1.6);
		["Chain2"] = UDim2.fromScale(-0.78, -2.4);

		["SpikesColumn"] = UDim2.fromScale(-0.22, 0);
		["SpikesRow"] = UDim2.fromScale(-1.1, 0.1);
	};
	
	local OriginalPositions = {
		["MapCard"] = nil;

		["Chain1"] = nil;
		["Chain2"] = nil;
		
		["IconsColumn"] = nil;
		["IconsRow"] = nil;

		["SpikesColumn"] = nil;
		["SpikesRow"] = nil;
	};
	
	local NewPositions = {
		["MapCard"] = UDim2.fromScale(-0.52, 0.28);
		
		["Chain1"] = UDim2.fromScale(0.41, -0.625);
		["Chain2"] = UDim2.fromScale(0.035, 0.85);
		
		["IconsColumn"] = UDim2.fromScale(-0.125, 0.075);
		["IconsRow"] = UDim2.fromScale(0.615, 1);
		
		["SpikesColumn"] = UDim2.fromScale(-0.22, 0);
		["SpikesRow"] = UDim2.fromScale(0.05, 0.4);
	};
	
	Loading.Frame = Frame
	Frame.Parent = PlayerGui:WaitForChild("GameUI")
	
	
	Preload.Visible = false
	Postload.Visible = false
	
	
	Preload.Viewport.ImageTransparency = 1
	
	
	for _, TextLabel : TextLabel in Preload:GetDescendants() do
		if TextLabel:IsA("TextLabel") then
			TextLabel.TextTransparency = 1
		end
	end
	
	for _, LoadingObject : GuiObject in Postload:GetChildren() do
		if LoadingObject:IsA("GuiObject") then
			OriginalPositions[LoadingObject.Name] = LoadingObject.Position
		end
	end
	
	
	local function ChangeTip(Instant : boolean?, Duration : number)
		local FinalDuration = Duration or 0.25
		
		local function ChangeTipInstant()
			if #Loading.Tips <= 0 then
				UpdateTips()
			end

			Preload.Tips.Text = Util:Randomize(Loading.Tips)
			table.remove(Loading.Tips, table.find(Loading.Tips, Preload.Tips.Text))
		end
		
		if not Instant then
			TweenService:Create(Preload.Tips, TweenInfo.new(FinalDuration), {
				["TextTransparency"] = 1;
			}):Play()
			
			task.delay(FinalDuration, function()
				ChangeTipInstant()
				
				TweenService:Create(Preload.Tips, TweenInfo.new(FinalDuration), {
					["TextTransparency"] = 0;
				}):Play()
			end)
		else
			ChangeTipInstant()
		end
	end
	
	
	local function PreTween(Goal : number)
		for _, TextLabel : TextLabel in Preload:GetDescendants() do
			if TextLabel:IsA("TextLabel") then
				TweenService:Create(TextLabel, TweenInfo.new(1), {
					["TextTransparency"] = Goal;
				}):Play()
			end
		end
		
		TweenService:Create(Preload.Viewport, TweenInfo.new(1), {
			["ImageTransparency"] = Goal;
		}):Play()
	end
	
	
	local function TweenIn(Duration : number)
		Postload.Visible = true
		
		
		TweenService:Create(Preload, TweenInfo.new(1), {
			["BackgroundTransparency"] = 1;
		}):Play()
		
		
		for _, LoadingObject : GuiObject in Postload:GetChildren() do
			if StartPositions[LoadingObject.Name] then
				LoadingObject.Position = StartPositions[LoadingObject.Name]
			end
		end


		for _, LoadingObject : GuiObject in Postload:GetChildren() do
			if OriginalPositions[LoadingObject.Name] then
				TweenService:Create(LoadingObject, TweenInfo.new(Duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					["Position"] = OriginalPositions[LoadingObject.Name];
				}):Play()
			end
		end
		
		
		for _, Layout : string in {"Column", "Row"} do
			for _, CharacterIcon : Frame in Postload[`Icons{Layout}`]:GetChildren() do
				if CharacterIcon:IsA("Frame") then
					CharacterIcon.Icon.Position = Layout == "Column" and UDim2.fromScale(-2, 0) or UDim2.fromScale(0, 2)
				end
			end
		end
		
		
		task.delay(0.1, function()
			for _, CharacterIcon : Frame in Postload.IconsColumn:GetChildren() do
				if CharacterIcon:IsA("Frame") then
					TweenService:Create(CharacterIcon.Icon, TweenInfo.new(Duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						["Position"] = UDim2.fromScale(0, 0);
					}):Play()
				end
				task.wait(0.1)
			end
		end)
		
		
		for _, CharacterIcon : Frame in Postload.IconsRow:GetChildren() do
			if CharacterIcon:IsA("Frame") then
				TweenService:Create(CharacterIcon.Icon, TweenInfo.new(Duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					["Position"] = UDim2.fromScale(0, 0);
				}):Play()
			end
		end
	end
	
	
	local function TweenOut(Duration : number)
		for _, LoadingObject : GuiObject in Postload:GetChildren() do
			if OriginalPositions[LoadingObject.Name] then
				LoadingObject.Position = OriginalPositions[LoadingObject.Name]
			end
		end
		
		for _, LoadingObject : GuiObject in Postload:GetChildren() do
			if NewPositions[LoadingObject.Name] then
				TweenService:Create(LoadingObject, TweenInfo.new(Duration, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
					["Position"] = NewPositions[LoadingObject.Name];
				}):Play()
			end
		end
		
		task.delay(Duration, function()
			for _, icon in Postload.IconsColumn:GetChildren() do 
				icon:Destroy()
			end;
			for _, icon in Postload.IconsRow:GetChildren() do 
				icon:Destroy()
			end;
			Postload.Visible = false
		end)
	end
	

		
		TweenService:Create(Sounds.Music.Lobby, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			["Volume"] = 0;
		}):Play()
		
		Preload.BackgroundTransparency = 1
		Preload.Visible = true
		TweenService:Create(Preload, TweenInfo.new(1), {
			["BackgroundTransparency"] = 0;
		}):Play()
		
		ChangeTip(true)
		
		task.delay(3, function()
			Loading.ShowTips = true
			PreTween(0)
			
			TweenService:Create(Preload, TweenInfo.new(1), {
				["BackgroundTransparency"] = 0;
			}):Play()
			
			task.delay(Loading.LoadingDuration, function()
				Loading.ShowTips = false
				PreTween(1)
				
				task.wait(2)
				TweenIn(0.75)
				
				task.wait(Loading.ScreenDuration)
				Sounds.SFX.Woosh:Play()
				TweenOut(0.75)
				
			end)
		end)
	
	
	task.delay(5, function()
		local DurationBetween = 2.3
		
		for i, Dot : TextLabel in pairs(Preload.Dots:GetChildren()) do
			local OriginalXPosition = Dot.Position.X.Scale
			
			local FallTween = TweenService:Create(Dot, TweenInfo.new(1), {
				["Position"] = UDim2.fromScale(OriginalXPosition, 0.94);
			})
			
			local JumpTween = TweenService:Create(Dot, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				["Position"] = UDim2.fromScale(OriginalXPosition, 0.92);
			})
			
			task.delay(DurationBetween, function()
				FallTween:Play()
				FallTween.Completed:Connect(function()
					JumpTween:Play()
					task.wait(0.25)
					FallTween:Play()
				end)
			end)
			DurationBetween += 2.3
		end
	end)
	
	
	task.spawn(function()
		while task.wait() do
			if Loading.ShowTips then
				ChangeTip(false)
				task.wait(Loading.TipsDuration)
			end
		end
	end)
end

return Loading