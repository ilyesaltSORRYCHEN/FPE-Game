--!strict

local Viewport = {}

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Assets = Shared.Assets
local Sounds = Assets.Sounds
local Characters = Shared.Characters
local Types = require(Shared.Types)

local PlayersFolder = workspace.Players

local characterTypeData = {
	Executioner = {
		Ambient = Color3.fromRGB(35, 35, 45);
		LightColor = Color3.fromRGB(255, 0, 55);
		LightDirection = Vector3.new(-5, 5, -5);
	};
	Survivor = {
		Ambient = Color3.fromRGB(60, 45, 55);
		LightColor = Color3.fromRGB(0, 200, 255);
		LightDirection = Vector3.new(50, -5, 10);
	};
}

function Viewport.New(frame)
	local Player = Players.LocalPlayer :: Player
	local Character = Player.Character :: Model
	
	local ViewportFrame = frame.Info.Viewport.Character :: typeof(Player.PlayerGui.GameUI.Game.Info.Viewport.Character)
	
	local WorldModel = ViewportFrame:FindFirstChild("WorldModel") :: WorldModel
	WorldModel:ClearAllChildren()
	
	local Type = Character:GetAttribute("Type")
	local CharacterName = Character:GetAttribute("Character")
	local SkinName = Character:GetAttribute("Skin")
	
	
	local CharacterFolder = Characters:FindFirstChild(`{Type}s`):FindFirstChild(CharacterName) :: Folder
	
	
	local Models = CharacterFolder:FindFirstChild("Models") :: Folder
	local Animations = CharacterFolder:FindFirstChild("Animations") :: Folder
	local MovementAnimations = Animations:FindFirstChild("Movement") :: Folder
	local IdleAnimation = MovementAnimations:FindFirstChild("Idle") :: Animation
	
	
	local ViewportModel = Models:FindFirstChild(SkinName):Clone() :: Model
	local Humanoid = ViewportModel:FindFirstChildOfClass("Humanoid") :: Humanoid
	local Animator = Humanoid:FindFirstChildOfClass("Animator") :: Animator
	
	for CharacterType, Data in characterTypeData do
		if CharacterType == Type then
			for Property, Value in Data do
				if ViewportFrame[Property] then
					ViewportFrame[Property] = Value
				end
			end
		end
	end
	
	ViewportModel.Parent = WorldModel
	ViewportModel:PivotTo(CFrame.new(0, 0,0))
	
	local ViewportIdle = IdleAnimation:Clone()
	ViewportIdle.Parent = ViewportModel
	
	local IdleTrack = Animator:LoadAnimation(ViewportIdle) :: AnimationTrack
	IdleTrack.Looped = true
	IdleTrack:Play()
end

return Viewport