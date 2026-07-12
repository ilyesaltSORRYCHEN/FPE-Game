--!strict

local LoadingCharacter = {}

const ReplicatedStorage = game:GetService("ReplicatedStorage")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
const TweenService = game:GetService("TweenService")

const Shared = ReplicatedStorage.Shared
const UtilFolder = Shared.Utilities
const Characters = Shared.Characters
const Assets = Shared.Assets

function LoadingCharacter.Update(Viewport : ViewportFrame, Character : Model)
	local WorldModel = Viewport:FindFirstChildOfClass("WorldModel") :: WorldModel
	WorldModel:ClearAllChildren()
	
	local TypeFolder = Characters:FindFirstChild(`{Character:GetAttribute("Type")}s`) :: Folder
	local CharacterFolder = TypeFolder:FindFirstChild(Character:GetAttribute("Character")) :: Folder
	
	local Models = CharacterFolder:FindFirstChild("Models") :: Folder
	local Animations = CharacterFolder:FindFirstChild("Animations") :: Folder
	
	local Movement = Animations:FindFirstChild("Movement") :: Folder
	
	local CharacterModel = (Models:FindFirstChild(Character:GetAttribute("Skin") :: string) :: Model):Clone() :: Model
	local Humanoid = CharacterModel:FindFirstChildOfClass("Humanoid") :: Humanoid
	local Animator = Humanoid:FindFirstChildOfClass("Animator") :: Animator 
	local RunAnimation = Movement:FindFirstChild("Run") :: Animation
	
	for _, CharAsset in CharacterModel:GetDescendants() do
		if CharAsset:IsA("SurfaceAppearance") then
			CharAsset:Destroy()
		elseif CharAsset:IsA("BasePart") then
			CharAsset.Color = Color3.new(1, 1, 1)
			CharAsset.Material = Enum.Material.Neon
		end
	end
	
	CharacterModel.Parent = WorldModel
	
	local Run = Animator:LoadAnimation(RunAnimation) :: AnimationTrack
	Run.Looped = true
	CharacterModel:PivotTo(CFrame.new(0, 0, 0))
	Run:Play()
end

return LoadingCharacter