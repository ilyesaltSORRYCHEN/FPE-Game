local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Shared = ReplicatedStorage.Shared
local Types = require(Shared.Types)

return {
	DISPLAY_ORDER = 1;
	
	MAX_HEALTH = 100;

	WALK_SPEED = 8;
	RUN_SPEED = 28;
	JUMP_POWER  = 70;
} :: Types.CharacterConfig