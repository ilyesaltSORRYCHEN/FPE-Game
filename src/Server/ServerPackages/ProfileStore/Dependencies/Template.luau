return {
	["RINGS"] = 0;
	["LEVEL"] = 1;
	["XP"] = 0;
	["SETTINGS"] = {
		["KEYBINDS"] = {
			
			--[[
				Main Ability Keybinds for both PC and Console.
			]]
			["ABILITY1"] = {
				["Keyboard"] = Enum.KeyCode.Q;
				["Gamepad"] = Enum.KeyCode.ButtonL1;
			};
			["ABILITY2"] = {
				["Keyboard"] = Enum.KeyCode.E;
				["Gamepad"] = Enum.KeyCode.ButtonR1;
			};
			["ABILITY3"] = {
				["Keyboard"] = Enum.KeyCode.R;
				["Gamepad"] = Enum.KeyCode.ButtonX;
			};
			["ABILITY4"] = {
				["Keyboard"] = Enum.KeyCode.T;
				["Gamepad"] = Enum.KeyCode.ButtonX;
			};
			["ABILITY5"] = {
				["Keyboard"] = Enum.KeyCode.Z;
				["Gamepad"] = Enum.KeyCode.ButtonX;
			};
			
			--[[
				The Keybinds for the Sprint and Emote buttons.
			]]
			["SPRINT"] = {
				["Keyboard"] = Enum.KeyCode.LeftShift;
				["Gamepad"] = Enum.KeyCode.ButtonL2;
			};
			["EMOTE"] = {
				["Keyboard"] = Enum.KeyCode.B;
				["Gamepad"] = Enum.KeyCode.DPadDown;
			};
			
			
			--[[
				The Keybinds for the Main In-Game Interactions.
			]]
			["INTERACTION"] = {
				["Keyboard"] = Enum.KeyCode.X;
				["Gamepad"] = Enum.KeyCode.DPadUp;
			};
			["SONIC_PEELOUT"] = { -- Can only use when Sonic is in-game and he activated his Peelout ability.
				["Keyboard"] = Enum.KeyCode.C;
				["Gamepad"] = Enum.KeyCode.DPadRight;
			};
		};
		
		["MUSIC_vOLUME"] = 100;
		["SFX_vOLUME"] = 100;
		["VOICES_vOLUME"] = 100;
		
		
		["HOLD_SPRINT"] = true;
		
		
		["EPILEPSY_MODE"] = false; -- Can be Auto-Enabled through the Game's loading screen
		["COLORBLIND_MODE"] = false; -- It might be on by default for everyone, not too sure tho
		
		
		["LOW_QUALITY"] = false;
		
		
		["SHOW_HITBOXES"] = false;
		["SHOW_CHARACTER_HITBOX"] = false;
	}
}