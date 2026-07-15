local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Shared = ReplicatedStorage.Shared
local Types = require(Shared.Types)

return {
	["Fancy"] = {
		DisplayName = "Fancy Style";
		Price = 500;
		Properties = {
			Looped = true;
		};
	};
} :: {Types.EmoteConfig}


