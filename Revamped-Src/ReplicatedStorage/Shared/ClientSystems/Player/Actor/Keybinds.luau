--!strict
type AbilityKeybinds = {
	[number] : Enum.KeyCode
}


local Signal = require("@game/ReplicatedStorage/Shared/Libraries/Icon/Packages/GoodSignal")
local Plr 	 = game.Players.LocalPlayer :: Player

local AbilityKeybindHandler = {}

AbilityKeybindHandler.OnKeybindSwitched = Signal.new() :: BindableEvent
AbilityKeybindHandler.ActiveKeybinds    = {} :: AbilityKeybinds
AbilityKeybindHandler.MainContext		= nil :: InputContext?



--Private functions

--[[
	Converts a string to an enum.
	@param string - The key.
	@return		  -	 an Enum.Keycode
]]
local function ToEnum(string : string) : (Enum.KeyCode)
	for _, Keycode in Enum.KeyCode:GetEnumItems() do
		if Keycode.Name == string then 
			return Keycode :: (Enum.KeyCode);
		end;
	end;
end;




--functions


function AbilityKeybindHandler.Init()
	AbilityKeybindHandler.MainContext = Instance.new("InputContext")
	AbilityKeybindHandler.Parent      = Plr.PlayerScripts
end;


--[[
	Rebind a single ability.
	@param AbilityIndex - The ability index.
	@param NewKey 	   - The new Keybind.
]]
function AbilityKeybindHandler.Rebind(AbilityIndex : string, NewKey : Enum.KeyCode)
	local Bind : Enum.KeyCode = AbilityKeybindHandler.ActiveKeybinds[AbilityIndex]
	if Bind and Bind ~= NewKey then 
		AbilityKeybindHandler.ActiveKeybinds[AbilityIndex] = NewKey
		AbilityKeybindHandler.OnKeybindSwitched:Fire(AbilityIndex :: string, NewKey)
	end;
end;



--[[
	@param Abilities - A new set of abilities.
]]
function AbilityKeybindHandler.Refresh(Abilitites : {[number] : Enum.KeyCode})
	
	for AbilityIndex : number, Keybind : Enum.KeyCode in Abilitites do 
		if not AbilityKeybindHandler.ActiveKeybinds[AbilityIndex] then 
			local Binding  = Instance.new("InputBinding")
			Binding.KeyCode = Keybind
						
		end
		AbilityKeybindHandler.ActiveKeybinds[AbilityIndex] = Keybind
	end;
end;




return AbilityKeybindHandler
