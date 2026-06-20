--!strict

local Shopkeepers = {}

local ChatService = game:GetService("Chat")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared

local Assets = Shared.Assets
local Characters = Shared.Characters
local UtilFolder = Shared.Utilities

local Sounds = Assets.Sounds
local Voicelines = Sounds.SFX.Shopkeepers

local Utilities = require(UtilFolder.Utilities)

local ShopFolder = workspace.Map.Shop
local ShopkeepersFolder = ShopFolder.Shopkeepers

Shopkeepers.Selected = "Wisteria" :: Current
Shopkeepers.Current = {} :: {[Current] : {Dialogue : {[DialogueType] : {string}}}}
Shopkeepers.Available = {} :: {Current}

for _, Shopkeeper : Model in Sounds.SFX.Shopkeepers:GetChildren() do
	local Name = Shopkeeper.Name :: Current
	
	Shopkeepers.Current[Name] = {
		Dialogue = {};
	}
	table.insert(Shopkeepers.Available, Name)
	
	for _, DialogueType : Folder in Shopkeeper:GetChildren() do
		local DialogueTypeName = DialogueType.Name :: DialogueType
		Shopkeepers.Current[Name].Dialogue[DialogueTypeName] = {}
		
		for _, Dialogue : Sound in DialogueType:GetChildren() do
			table.insert(Shopkeepers.Current[Name].Dialogue[DialogueTypeName], Dialogue.Name)
		end
	end
end


--[[
	Allows the Shopkeeper to speak a random line
	by the Given Type of Dialogue it can say.
	@param Type string - The Type of Dialogue the Shopkeeper can say.
]]
function Shopkeepers.Speak(Type : DialogueType)
	local DialogueType = Type or nil :: DialogueType?
	
	if DialogueType then
		local CurrentShopkeeper = Shopkeepers.Selected
		local RandomDialogue : DialogueType = Utilities:Randomize(Shopkeepers.Current[CurrentShopkeeper].Dialogue[DialogueType])
		
		local ShopkeeperVoiceFolder = Voicelines:FindFirstChild(CurrentShopkeeper) :: Folder
		local ShopkeeperVoiceType = ShopkeeperVoiceFolder:FindFirstChild(DialogueType) :: Folder
		local DialogueVoice : Sound = ShopkeeperVoiceType:FindFirstChild(RandomDialogue) :: Sound
		
		local ShopkeeperModel = ShopkeepersFolder:FindFirstChild(CurrentShopkeeper) :: Model
		local DialoguePart = ShopkeeperModel:FindFirstChild("DialoguePart") or ShopkeeperModel:FindFirstChild("Head") :: BasePart
		
		ChatService:Chat(DialoguePart, RandomDialogue)

		if DialogueVoice.IsLoaded then
			DialogueVoice:Play()
		end
	else
		warn("Not a valid dialogue type")
	end

	return
end



--[[
	Updates the Current Shopkeeper shown within the Player's Shop Menu.
	@param Open boolean - If the Shop Menu is open or not.
]]
function Shopkeepers.Update(Open : boolean)
	if Open then
		local NewShopkeeper : Current = Utilities:Randomize(Shopkeepers.Available)
		Shopkeepers.Selected = NewShopkeeper

		local ShopkeeperRig : Model = ShopkeepersFolder:FindFirstChild(NewShopkeeper) :: Model
		ShopkeeperRig:PivotTo(ShopFolder.Origin.CFrame)

		if Assets.Shopkeepers:FindFirstChild(NewShopkeeper) then
			local ShopkeeperDecoration : Instance = Assets.Shopkeepers:FindFirstChild(NewShopkeeper):Clone() :: Instance
			ShopkeeperDecoration.Parent = ShopFolder.Shop:FindFirstChild("Custom")
		end
	else
		for _, Shopkeeper : Model in ShopkeepersFolder:GetChildren() do
			if Shopkeeper:IsA("Model") then
				Shopkeeper:PivotTo(ShopFolder.Holder.CFrame)
			end
		end

		ShopFolder.Shop:FindFirstChild("Custom"):ClearAllChildren()
	end
end

type Current = "Wisteria" | "MrsSega" | "Archivist"
type DialogueType = "Confirm" | "Denied" | "Enter" | "Exit" | "Granted"

return Shopkeepers