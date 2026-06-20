local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Shared = ReplicatedStorage.Shared
local Types = require(Shared.Types)


local duh = {
	DISPLAY_ORDER = 1;
	ICON = "rbxassetid://90272050522986";
	PRICE = 1666;
	
	WALK_SPEED = 8;
	JUMP_POWER = 70;
	
	M1_DURATION = 0.5;
	M1_DELAY = 0.5;	
	
	LAUGH_DURATION = 3;

	AMOUNT_PER_LAUGH = 15;
	MAX_LAUGH = 100;
	LAUGH_STARTING_AMOUNT = 0;

	SEEK_SPEED = 60;
	SEEK_DURATION = 12;
	
    BEACON_PLACE_DURATION = 2;

    ---Used for forcing a set of keybinds.
    --[[KEYBINDS = {
		{
			Ability = "Charge";
			Keybind = Enum.KeyCode.F
		}
	};]]
}

return duh