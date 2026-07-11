local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Shared = ReplicatedStorage.Shared
local Types = require(Shared.Types)

const CONFIG = {
	MAX_HEALTH = 100;
	WALK_SPEED = 8;
	RUN_SPEED = 34;
	JUMP_POWER = 100;
	ANIMATION_SPEED = {
		RUN = 1.05;
	};
	CheeseHp = 50;
	CheeseNbLife = 1;
	CheeseHealCD = 25;
	CheeseReturnCD = 10;

	HEALING_PRAYER_AMOUNT = 5;
	HEALING_PRAYER_RANGE = 50;
	HEALING_PRAYER_CD = 10;
	HEALING_PRAYER_EXCLUDED_CHARS = {
		"MetalSonic";
	};

	GLIDE_SPEED = 40;
	GLIDE_DESCENT = 10;

	ADRENALINE_DURATION = 3;
	ADRENALINE_COOLDOWN = 10;
	ADRENALINE_NB_CHARGE = 10;
	ADRENALINE_RECOVERY_DURATION = 1.5;
}
CONFIG.ADRENALINE_SPEED = CONFIG.RUN_SPEED * 3; -- for 300% as in the doc
CONFIG.ADRENALINE_RECOVERY_SPEED = CONFIG.WALK_SPEED;

return CONFIG