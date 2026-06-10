local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Shared = ReplicatedStorage.Shared
local Types = require(Shared.Types)

return {
	DISPLAY_ORDER = 3;
	
	WALK_SPEED = 8;
	RUN_SPEED = 34;
	JUMP_POWER = 70;
	
	CHARGE_DURATION = 6;
} :: Types.CharacterConfig