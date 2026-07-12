--!strict

local Selection = {}

const UserInputService = game:GetService("UserInputService")
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
const TweenService = game:GetService("TweenService")

const Shared = ReplicatedStorage.Shared
const UtilFolder = Shared.Utilities
const Characters = Shared.Characters
const Assets = Shared.Assets

const Sounds = Assets.Sounds
const SelectionSounds = Sounds.SFX.Selection

const Network = require(Shared.BaseNetwork)
const Types = require(Shared.Types)

const Available = require(Characters.Available)

const Utilities = require(UtilFolder.Utilities)

const SELECTION_PACKETS = Network.Selection.packets

Selection.Connections = {}
Selection.Characters = {
	Survivors = {} :: {Types.CharacterName};
	Executioners = {} :: {Types.CharacterName};
}

Selection.Players = {} :: {PlayerData}

Selection.Selected = "" :: Types.CharacterName
Selection.Index = 1


local Selected = false

const Colors = {
	Survivors = Color3.fromRGB(0, 255, 255);
	Executioners = Color3.fromRGB(255, 0, 55);
}

local function AddConnection(...)
	Selection.Connections[#Selection.Connections + 1] = ...
end

local function Update(Frame : MainFrame, Type : Types.CharacterType)
	print()
	
	table.clear(Selection.Players)
	
	for _, Table in Selection.Characters do
		table.clear(Table)
	end
	
	local TypeFormat = `{Type}s`

	for _, UIObject : GuiObject in Frame.Selected:GetDescendants() do
		if UIObject:IsA("TextLabel") or UIObject:IsA("TextButton") then
			UIObject.TextColor3 = Colors[TypeFormat]
		elseif UIObject:IsA("ImageButton") then
			UIObject.ImageColor3 = Colors[TypeFormat]
		end
	end

	for i : "Executioners" | "Survivors", Data in Available do
		if i == TypeFormat then
			for _, Character : Types.CharacterName in Data do
				local TypesFolder = Characters:FindFirstChild(TypeFormat)
				local CharacterFolder = TypesFolder:FindFirstChild(Character)
				local Config = CharacterFolder:FindFirstChild("Dependencies") and require(CharacterFolder.Dependencies:FindFirstChild(`{Character}.Config`)) :: Types.CharacterConfig
				
				local Index = (Config and Config.DISPLAY_ORDER :: number) or (#Selection.Characters[TypeFormat] :: typeof(Selection.Characters.Survivors) + 1)
				
				Selection.Characters[TypeFormat][Index] = Character
			end
		end
	end
end


local function UpdatePlayerTab(Frame : MainFrame, Data : any, PlayerLeft : boolean?)
	local TypeFrame = Frame.Players:FindFirstChild(`{Data.Type}s`) :: Frame
	local ExistingTab = TypeFrame:FindFirstChild(Data.Player.Name) :: TabExample
	
	if not PlayerLeft and not Data:IsA("Player") then
		ExistingTab.Icon.Visible = true
		ExistingTab.Character.Text = Data.Character
	else
		ExistingTab.Icon.Visible = false
		ExistingTab.Player.Text = "(Left)"
	end
end

function Selection.Start(Frame : MainFrame)
	local Player = Players.LocalPlayer :: Player
	
	SELECTION_PACKETS.Start.listen(function(Type)
		Utilities.DisconnectConnections(Selection.Connections)
		Selection.Index = 1
		Selected = false
		
		local TypeFormat = `{Type}s`
		
		Update(Frame, Type)
		Selection.Selected = Selection.Characters[TypeFormat][1]
		
		local function SelectCharacter()
			if not Selected then
				print(Selection)
				SELECTION_PACKETS.SelectCharacter.send({
					["Player"] = Player;
					["Character"] = Selection.Selected;
					["Type"] = Type;
				}, Player)

				Frame.Selected.Character.TextTransparency = 0.45

				Utilities.DisconnectConnections(Selection.Connections)
				SelectionSounds.Selected:Play()
				Selected = true
			else
				SelectionSounds.Fail:Play()
			end
		end
		
		for GivenIndex : number, Instruction : string in {[1] = "Next"; [-1] = "Previous";} do
			local Button = Frame.Selected.Buttons:FindFirstChild(Instruction) :: ImageButton
			AddConnection(Button.Activated:Connect(function()
				Selection.Index += GivenIndex
				Selection.Selected = Utilities:Indexed(Selection.Characters[TypeFormat] :: typeof(Selection.Characters.Survivors), Selection.Index) :: Types.CharacterName
				Frame.Selected.Character.Text = Selection.Selected :: Types.CharacterName
				SelectionSounds.Swap:Play()
			end))
		end
		
		AddConnection(UserInputService.InputBegan:Connect(function(Input)
			for _, ButtonName in {"Space", "Return", "ButtonX", "ButtonR2"} do
				if Input.KeyCode == Enum.KeyCode[ButtonName] then
					SelectCharacter()
				end
			end
		end))
		
		AddConnection(Frame.Selected.Character.Activated:Connect(SelectCharacter))
	end)
	
	SELECTION_PACKETS.UpdatePlayer.listen(function(Data, Player)
		print(Data, Player)
		if not table.find(Selection.Players, Data) then
			local NewPlayerTab : TabExample = script:FindFirstChild(Data.Type):Clone() :: TabExample
			NewPlayerTab.Name = Data.Player.Name
			NewPlayerTab.Character.Text = "?"
			NewPlayerTab.Player.Text = Utilities:FormatUsername(Data.Player)
			NewPlayerTab.Icon.Visible = false
			NewPlayerTab.Parent = Frame.Players:FindFirstChild(`{Data.Type}s`)
			
			table.insert(Selection.Players, Data)
			print("added player:", Data.Player)
		else
			UpdatePlayerTab(Frame, Data, false)
			print("updated player:", Data.Player)
		end
	end)
	
	SELECTION_PACKETS.RemovePlayer.listen(function(LeavingPlayer)
		for _, Data in Selection.Players do
			if Data.Player == LeavingPlayer then
				UpdatePlayerTab(Frame, LeavingPlayer, true)
			end
		end
	end)
end

type MainFrame = typeof(script.Parent.Parent.Init.Selection)
type TabExample = typeof(script.Survivor)

return Selection