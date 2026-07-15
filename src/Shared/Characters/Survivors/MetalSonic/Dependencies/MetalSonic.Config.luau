local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Shared = ReplicatedStorage.Shared
local Types = require(Shared.Types)

return {
	DISPLAY_ORDER = 3;
	
	MAX_HEALTH = 175;
	WALK_SPEED = 8;
	RUN_SPEED = 34;
	JUMP_POWER = 70;
	
	CHARGE_DURATION = 8;
	CHARGE_DELAY = 1.5;
	CHARGE_SPEED 		  = 68;
	CHARGE_OVERDRIVE_TIME = 1; -- how long charge must be wound up for
	-- to trigger overdrive
	CHARGE_ENDLAG_KNOCKBACK = 100; -- knockback taken when hitting a wall during charge.
	
	ODC_SPEED_Y = 50;
	ODC_ACCELERATE = 40;
	
	ORBSTARTUP = 3;
	
	REPAIR_INTERVAL = 2;
	REPAIR_MAX = 7;
	HEAL_AMOUNT = 7;
}