--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Types = require(Shared.Types)


return {
	---TODO: Object with binded methods in a configuration file,
	---non-idiomatic/not ideal.
	BLACKLISTED_CHARACTERS = {
		IsBlacklisted = function(self : any, characterName : Types.CharacterName) : (boolean)
			return (self[characterName])
		end;
	};
	
	STAFF = {
		[52055697]   = "Owner"; -- LightWhisp
		
		[79671089]   = "Lore"; -- Pyro
		
		[575329695]  = "Head | Modeler"; -- SuperStar
		[2741625430] = "Head | Composer"; -- Ilya
		[954667718]	 = "Head | Coder"; -- Sanshack
		[153671607]	 = "Head | Coder | Animator | Renderer"; -- Awsum
		
		[118482183]	 = "Coder"; -- Logic
		[10797680370]	 = "Coder"; -- Ilyes
		[424387848]  = "Coder"; -- memes02
		
		[3912068265] = "Composer"; -- Iveyy
		
		[5253047278] = "SFX Artist"; -- Normal
		
		[1468581395] = "Animator | Renderer"; -- Kristian
		[59568797]   = "Animator"; -- MAD
		[2435513324] = "Animator"; -- Sugarbomb
		
		[2543884574] = "Mapper"; -- Raky
		
		[465610074]  = "Modeler"; -- Joyeuse
		
		[1510566317] = "Artist | Modeler | Renderer"; -- Berry

		[164908390]  = "Composer | Modeler | Animator"; -- William

		[159218546]  = "Artist | Modeler | Animator | Renderer"; -- Yuki
	};
}
