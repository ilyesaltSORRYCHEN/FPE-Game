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

Shopkeepers.Selected = "Wisteria" :: CurrentShopkeepers
Shopkeepers.Current = {} :: {CurrentShopkeepers}
Shopkeepers.Available = {} :: {CurrentShopkeepers}

for _, Shopkeeper in Sounds.SFX.Shopkeepers:GetChildren() do
	Shopkeepers.Current[Shopkeeper.Name] = {
		Dialogue = {};
	}
	table.insert(Shopkeepers.Available, Shopkeeper.Name)
	
	for _, DialogueType : Folder in Shopkeeper:GetChildren() do
		Shopkeepers.Current[Shopkeeper.Name].Dialogue[DialogueType.Name] = {}
		
		for _, Dialogue : Sound in DialogueType:GetChildren() do
			table.insert(Shopkeepers.Current[Shopkeeper.Name].Dialogue[DialogueType.Name], Dialogue.Name)
		end
	end
end


--[[
	Allows the Shopkeeper to speak a random line
	by the Given Type of Dialogue it can say.
	@param Type string - The Type of Dialogue the Shopkeeper can say.
]]
function Shopkeepers:Speak(Type : DialogueType)
	local DialogueType : string? = Type or nil


	if DialogueType then
		local CurrentShopkeeper = self.Current
		local RandomDialogue : DialogueType = Utilities:Randomize(self.Current[CurrentShopkeeper].Dialogue[DialogueType])
		local DialogueVoice : Sound = Voicelines[CurrentShopkeeper][DialogueType][RandomDialogue] :: Sound

		ChatService:Chat(ShopkeepersFolder[CurrentShopkeeper]:FindFirstChild("DialoguePart"), RandomDialogue)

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
function Shopkeepers:Update(Open : boolean)
	if Open then
		local NewShopkeeper : Current = Utilities:Randomize(self.Available)
		self.Selected = NewShopkeeper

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