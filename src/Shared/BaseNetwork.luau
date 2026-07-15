--!strict

local ReplicatedStorage = game:GetService('ReplicatedStorage')
local ServerScriptService = game:GetService('ServerScriptService')

local Shared		= ReplicatedStorage.Shared
local Packages		= Shared.Packages

--local ServerTypes = require(ServerScriptService.Server.Types)

local Bytenet		= require(Packages["ByteNet-Max"].Bytenet)
local Types			= require(Shared.Types)





local Network = {}

Network.Players = Bytenet.defineNamespace("Players", function()
	return {
		packets = {
			["Status"] = Bytenet.definePacket({
				value = Bytenet.string :: "Playing" | "AFK";
			});
		};
	};
end)

Network.Character = Bytenet.defineNamespace("Character", function()
	return {
		packets = {	
			---When the server approves a switch to 
			---a character.
			["Switch Approved"] = Bytenet.definePacket({
				---The struct used for the switchapproved
				---packet.
				value = Bytenet.struct({
					Name = Bytenet.string :: Types.CharacterName;
					Type = Bytenet.string :: Types.CharacterType;
				})
			});
			
			["DestroyClientCharacter"] = Bytenet.definePacket({
				value = Bytenet.nothing
			}),

			-- Server-to-client packet to cancel the ability if it's ongoing
			["CancelAbility"] = Bytenet.definePacket({
				value = Bytenet.struct({
					AbilityName = Bytenet.string,
					CancelReason = Bytenet.optional(Bytenet.string)
				})
			});

			---Packet for when a client requests
			---to switch characters.
			["Request Switch"]  = Bytenet.definePacket({
				value = Bytenet.string :: Types.CharacterName;
			});
			
			["Request Emote"]  = Bytenet.definePacket({
				value = Bytenet.string;
			});
		}
	};
end);

Network.Settings = Bytenet.defineNamespace("Player_Settings", function()
	return {
		packets = {	
			["Changed"]  = Bytenet.definePacket({
				value = Bytenet.struct({
					Name = Bytenet.string;
					NewValue = Bytenet.unknown :: string | number | boolean;
				});
			});
		}
	};
end)

Network.Panel = Bytenet.defineNamespace("Panel", function()
	return {
		packets = {	
			["Set Character"]  = Bytenet.definePacket({
				value = Bytenet.struct({
					Victim   = Bytenet.string;
					CharName = Bytenet.string :: Types.CharacterName;
				})
			});
			
			["Set Map"]  = Bytenet.definePacket({
				value = Bytenet.string;
			});
			
			["Time"]  = Bytenet.definePacket({
				value = Bytenet.string;
			});
			
			["Spawn Dummy"] = Bytenet.definePacket({
				value = Bytenet.string :: Types.CharacterType;
			});
		}
	};
end)


Network.Map = Bytenet.defineNamespace("Map", function()
	return {
		packets = {
			["Lighting"] = Bytenet.definePacket({
				value = Bytenet.struct({
					Lighting = Bytenet.optional(Bytenet.inst);
					Properties = Bytenet.optional(Bytenet.map(Bytenet.string, Bytenet.float64));
				})
			});
			["Springs"] = Bytenet.definePacket({
				
				value = Bytenet.array(Bytenet.struct({
					CFrame = Bytenet.cframe,
					Power = Bytenet.optional(Bytenet.vec3),
					Cooldown = Bytenet.optional(Bytenet.float32),
					LandingSpot = Bytenet.optional(Bytenet.vec3)
				}))

			});
		}
	};
end)


Network.UI = Bytenet.defineNamespace("UserInterface", function()
	return {
		packets = {	
			["Loading"]  = Bytenet.definePacket({
				value = Bytenet.unknown--[[ :: ServerTypes.MapData]];
			});
			
			["Spectate"]  = Bytenet.definePacket({
				value = Bytenet.optional(Bytenet.float64);
			});
		}
	};
end)

Network.Selection = Bytenet.defineNamespace("CharacterSelection", function()
	return {
		packets = {	
			["Start"]  = Bytenet.definePacket({
				value = Bytenet.string :: Types.CharacterType;
			});
			
			["Screen"]  = Bytenet.definePacket({
				value = Bytenet.nothing;
			});

			["UpdatePlayer"]  = Bytenet.definePacket({
				value = Bytenet.struct({
					Player = Bytenet.inst :: Player;
					Character = Bytenet.optional(Bytenet.string) :: Types.CharacterName;
					Type = Bytenet.optional(Bytenet.string) :: Types.CharacterType;
				});
			});
			
			["SelectCharacter"]  = Bytenet.definePacket({
				value = Bytenet.struct({
					Player = Bytenet.inst :: Player;
					Character = Bytenet.optional(Bytenet.string) :: Types.CharacterName;
					Type = Bytenet.optional(Bytenet.string) :: Types.CharacterType;
				});
			});
			
			["RemovePlayer"]  = Bytenet.definePacket({
				value = Bytenet.inst :: Player;
			});
		}
	};
end)

Network.Utilities = Bytenet.defineNamespace("Utilities", function()
	return {
		packets = {	
			["Sound"]  = Bytenet.definePacket({
				value = Bytenet.struct({
					Origin = Bytenet.inst :: BasePart | Attachment;
					Sound = Bytenet.inst :: Folder | Sound;
					Play = Bytenet.bool;
					Cache = Bytenet.optional(Bytenet.bool);
				})
			});
			
			["VFX"]  = Bytenet.definePacket({
				value = Bytenet.struct({
					Origin = Bytenet.inst :: BasePart | Attachment;
					EmitAmount = Bytenet.float64;
				})
			});
		}
	};
end)

type Packet  = typeof(Network.Character.packets["Switch Approved"])
type Network = typeof(Network)


return Network
