--!strict

local EmoteHandler = {}

local Players			= game:GetService('Players')
local ReplicatedStorage = game:GetService('ReplicatedStorage')

local Shared 			= ReplicatedStorage.Shared

local Characters 		= Shared.Characters
local Types 			= require(Shared.Types)

function EmoteHandler:Play(Player : Player, CharacterName : Types.CharacterName, Type : Types.CharacterType, EmoteName : string)
	local TypeFolder = Characters:FindFirstChild(`{Type}s`) :: Folder
	local CharacterFolder = TypeFolder:FindFirstChild(CharacterName) :: typeof(Characters.Executioners.CrimsonX)
	
	local Sounds = CharacterFolder.Sounds.Emotes :: Folder
	local Dependencies = CharacterFolder.Dependencies :: Folder
	local Emotes = require(Dependencies[`{CharacterName}.Emotes`]) :: Types.EmoteConfig
	
	local EmoteSound = Sounds:FindFirstChild(EmoteName) :: Sound
	local CloneSound = EmoteSound:Clone()
	CloneSound.Name = "Emote"
	
	local Character = Player.Character :: Model
	local Root = Player:FindFirstChild("HumanoidRootPart") :: BasePart
	
	CloneSound.Parent = Root
	CloneSound:Play()
end

return EmoteHandler