--!strict
--!optimize 2
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Shared = ReplicatedStorage.Shared
local Types = require(Shared.Types)

return {
	DISPLAY_ORDER = 2;
	ICON = "rbxassetid://94821498068601";
	PRICE = 0;

	WALK_SPEED = 8;
	RUN_SPEED  = 36;

	ANIMATION_SPEED = {
		IDLE = 0.45;
		WALK = 0.45;
		RUN = 0.45;
		FALL = 0.45;
	};

	CHARGE_SPEED = 3;
	CHARGE_PHASE1_DURATION = 8;
	GRAB_DURATION = 1;
	GRAB_SPEED = 3.5;
	GRAB_COLOR = Color3.new(0.513725, 0, 0);
	---Used for forcing a set of keybinds.
	--[[KEYBINDS = {
		{
			Ability = "Charge";
			Keybind = Enum.KeyCode.F
		}
	};]]
}
