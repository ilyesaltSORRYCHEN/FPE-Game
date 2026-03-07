--!strict
local Players     			 = game:GetService('Players')
local ReplicatedStorage      = game:GetService('ReplicatedStorage')
local Uis			          = game:GetService('UserInputService')

local PanelUtils   = require(script.PanelUtils)
local Utilities  	= require(game.ReplicatedStorage.Shared.Utilities.Utilities)

local ActorFolders = ReplicatedStorage.Shared.Assets.Actors
local ActorRemote  = game.ReplicatedStorage.Shared.Remotes.ActorHandler


local _survivoruicolor = Color3.new(0, 1, 1)
local _exeuicolor	    = Color3.new(1, 0 ,0)



local PanelPlayerHandler = {}
PanelPlayerHandler.Players = {
	["Placeholder Player"] = ...
}

PanelPlayerHandler._currentselected = "Nobody."


--[[
	PRIVATE FUNCTION.
	To call whenever a player in the panel list is clicked.
]]
function PanelPlayerHandler._playerselected(Plr : Player)
	PanelPlayerHandler._currentselected = Plr.Name
end;



local Panel = {
	AvailableCharacters = {
		["Executioners"] = {};
		["Survivors"]    = {}
		
	};
}


Panel.SelectedCharacter = (...) :: PanelCharacter

 
local PanelUi 	   = script.Panel
local PanelPlayers : {[string] : PanelListPlayerObject} = PanelPlayerHandler.Players :: {[string] : PanelListPlayerObject}


local function _getcharacterobject(ActorFolder : Folder) : (PanelCharacter)
	local panelcharobj : PanelCharacter =  {
		Name = ActorFolder.Name;
		Type = ActorFolder.Parent and ActorFolder.Parent.Name :: "Executioners" | "Survivors";
	}
	
	return panelcharobj :: (PanelCharacter);
end;

--Initializes the admin panel.
function Panel.Init()
	local _connections : {[string] : RBXScriptConnection} = {}
	
	PanelUi = PanelUi:Clone() 
	PanelUi.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local Main		   = PanelUi.Main
	local VictimsVisible = false
	
	

	Uis.InputBegan:Connect(function(Inp : InputObject, gpe)
		if gpe then 
			return;
		end;
		if Inp.KeyCode == Enum.KeyCode.N then 
			for _, thing in PanelUi:GetChildren() do 
				thing.Visible = not thing.Visible
			end;
		end;
	end)
	local PlayerListTweens = {
		[true]  = Utilities.Tween(PanelUi.Victims, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Position = UDim2.fromScale(0.55, 0.05)});
		[false]  = Utilities.Tween(PanelUi.Victims, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Position = UDim2.fromScale(0.75, 0.05)});
	}

	local PlayerListTransparencyTweens = {
		[true]  = Utilities.Tween(PanelUi.Victims, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {ImageTransparency = 0});
		[false]  = Utilities.Tween(PanelUi.Victims, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {ImageTransparency = 1});
	}

	PlayerListTransparencyTweens[false].Completed:Connect(function()
		PanelUi.Victims.Visible = false
	end)
	--Registering characters
	
	--I opted for iterating through two GetChildren() arrays instead because actor folders have many nested instances.
	
	PanelUi.Players.MouseButton1Click:Connect(function()
		
		VictimsVisible = not VictimsVisible
		if not PanelUi.Victims.Visible then 
			PanelUi.Victims.Visible = true
		end;

		PlayerListTweens[VictimsVisible]:Play()
		PlayerListTransparencyTweens[VictimsVisible]:Play()
	end)
	
	for _, ActorFolder : Folder in ActorFolders.Executioners:GetChildren()  do
		table.insert(Panel.AvailableCharacters["Executioners"], _getcharacterobject(ActorFolder :: Folder))
	end;
	
	for _, ActorFolder : Folder in ActorFolders.Survivors:GetChildren()  do
		table.insert(Panel.AvailableCharacters["Survivors"], _getcharacterobject(ActorFolder :: Folder))
	end;
	
	--Lets just set the current character to whatever.
	local currentcharacterindex : number = 1

	Panel.SelectedCharacter = Panel.AvailableCharacters["Executioners"][1]
	
	
	_connections["Left Arrow Clicked"] = Main.Left.MouseButton1Click:Connect(function()
		if currentcharacterindex > 1 then 
			currentcharacterindex -= 1
		else 
			currentcharacterindex = 1
		end;
		Panel.SelectedCharacter = Panel.SetCharacter(Panel.AvailableCharacters[Panel.SelectedCharacter.Type][currentcharacterindex]
			or Panel.AvailableCharacters[Panel.SelectedCharacter.Type][1])
	end)
	
	
	_connections["Right Arrow Clicked"] = Main.Right.MouseButton1Click:Connect(function()
		if currentcharacterindex < #Panel.AvailableCharacters[Panel.SelectedCharacter.Type] then 
			currentcharacterindex += 1 
		else 
			currentcharacterindex = 1
		end;
		Panel.SelectedCharacter = Panel.SetCharacter(Panel.AvailableCharacters[Panel.SelectedCharacter.Type][currentcharacterindex]
			or  Panel.AvailableCharacters[Panel.SelectedCharacter.Type][1])
	end)
	
	_connections["Set Character"] = Main.CharacterName.MouseButton1Click:Connect(function()
		
		Panel.SwitchToCharacter(Players:FindFirstChild(PanelPlayerHandler._currentselected :: string) or Players.LocalPlayer :: Player, Panel.SelectedCharacter)
	end)

	_connections["Switch Character Type"] = Main.ToggleCharacterType.MouseButton1Click:Connect(function()
		if Panel.SelectedCharacter.Type == "Survivors" then 
			Panel.SelectedCharacter = Panel.SetCharacter(Panel.AvailableCharacters["Executioners"][currentcharacterindex]
				or  Panel.AvailableCharacters["Executioners"][1])
			 
			
		elseif Panel.SelectedCharacter.Type == "Executioners" then 
			Panel.SelectedCharacter = Panel.SetCharacter(Panel.AvailableCharacters["Survivors"][currentcharacterindex]
				or  Panel.AvailableCharacters["Survivors"][1])
		end		
		
	end)
	
	for _, Plr : Player in Players:GetPlayers() do 
		PanelPlayers[Plr.Name] = PanelUtils.AddPlayerToVictims(Plr, PanelUi.Victims.Player)
		_connections[Plr.Name] = (PanelPlayers[Plr.Name].MouseButton1Click:Connect(function()
			PanelPlayerHandler._playerselected(Plr)
		end) :: RBXScriptConnection)
	end;
	
	
	
	--Playeradded/removing connections.
	_connections["PlrRemoving"] =  Players.PlayerRemoving:Connect(function(Plr : Player)
		PanelPlayers[Plr.Name]:Destroy()
	end)
	
	_connections["PlrAdded"] = Players.PlayerAdded:Connect(function(Plr : Player)
		if not PanelPlayers[Plr.Name] then 
			PanelPlayers[Plr.Name] = PanelUtils.AddPlayerToVictims(Plr, PanelUi.Victims.Player)
		end;
	end)
end;


function Panel.SwitchToCharacter(target : Player, character : PanelCharacter)
	
	ActorRemote:FireServer(target, character.Name, character.Type:gsub('s', ''))
end;



local function _setuicolors(color : Color3)
	PanelUi.Main.ToggleCharacterType.ImageColor3 = color
	PanelUi.Main.Left.TextColor3 = color
	PanelUi.Main.Right.TextColor3 = color
	PanelUi.Main.CharacterName.TextColor3 = color
end



function Panel.SetCharacter(NextCharacter : PanelCharacter)
	if NextCharacter.Type == "Executioners"  then
		_setuicolors(_exeuicolor)
	elseif NextCharacter.Type == "Survivors" then 
		_setuicolors(_survivoruicolor)
	end;
	
	PanelUi.Main.CharacterName.Text = NextCharacter.Name
	return NextCharacter;
end;

type PanelListPlayerObject = TextButton & {
	UserThumbnail : ImageLabel;
	PlayerName	  : TextLabel
}

type PanelCharacter = {
	Type : "Executioners" | "Survivors";
	Name : string
	
}

return Panel
