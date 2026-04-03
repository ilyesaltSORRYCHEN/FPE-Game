local ReplicatedStr = game:GetService('ReplicatedStorage')
local Shared		= ReplicatedStr.Shared
local Packages		= Shared.Packages

local Bytenet		= require(Packages["ByteNet-Max"].Bytenet)
local Types			= require(Shared.Types)





local Network = {
	Character = Bytenet.defineNamespace("Character", function()
		return {
			packets = {	
				---When the server approves a switch to 
				---a character.
				["Switch Approved"] = Bytenet.definePacket({
					---The struct used for the switchapproved
					---packet.
					value = Bytenet.struct({
						Name = Bytenet.string :: Types.CharacterName;
						Type = Bytenet.string :: Types.ChararacterType;
						
					})
				});
				---Packet for when a client requests
				---to switch characters.
				["Request Switch"]  = Bytenet.definePacket({
					value = Bytenet.string :: Types.CharacterName

				})
			}
		};
	end);
	Panel = Bytenet.defineNamespace("Panel", function()
		return {
			packets = {	
				["Set Character"]  = Bytenet.definePacket({
					value = Bytenet.struct({
						Victim   = Bytenet.string;
						CharName = Bytenet.string :: Types.CharacterName
					})
				});
				["Stun"]  = Bytenet.definePacket({
					value = Bytenet.struct({
						StunDuration = Bytenet.float64;
						StunName 	 = Bytenet.string
					})
				});
				["Heal"] = Bytenet.definePacket({
					value = Bytenet.struct({
						Amount = Bytenet.float64
					})
				})

			}
		};
	end)

	---TODO: The ability packets shouldn't actually be here :>
	--[[Abilities = Bytenet.defineNamespace("Abilities", function()
		return {
			-["Cream Heal"] = Bytenet.definePacket({
				value = Bytenet.struct({
					message = packetString
					
				})
			})
			
		}
	end)]]
};
--[[
	Adds the packets from all server character data modules 
	to the network
	
]]
function Network.Init(self : Network)
	
	
end;


--[[
	Appends a packet to the ability network hash table
]]
function Network:AddPackets(packet : Packet)
	
end;


type Packet  = typeof(Network.Character.packets["Switch Approved"])
type Network = typeof(Network)


return Network
