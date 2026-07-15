local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Shared = ReplicatedStorage.Shared
local Types = require(Shared.Types)

return {
	DISPLAY_ORDER = 5;
	
	MAX_HEALTH = 100;

	WALK_SPEED = 7;
	RUN_SPEED = 34;
	JUMP_POWER = 70;
	
	PUNCHPHASES = {
		PHASE1 = 3;
		PHASE2 = 5.75;
	};

	ANIMATION_SPEED = {
		IDLE = 0.5;
	};
};