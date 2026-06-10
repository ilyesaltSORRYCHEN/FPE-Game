local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Shared = ReplicatedStorage.Shared
local Types = require(Shared.Types)

return {
	DISPLAY_ORDER = 2;

	MAX_HEALTH = 100;

	WALK_SPEED = 8;
	RUN_SPEED = 34;
	JUMP_POWER = 100;

	ANIMATION_SPEED = {
		RUN = 1.05;
	};

	CheeseHp = 50;
	CheeseNbLife = 1;
	GlideSpeed = 40;
	GlideDescent = 10;

	ADRENALINE_DURATION = 10;
	ADRENALINE_COOLDOWN = 10;

	ADRENALINE_SPEED = 45;
}