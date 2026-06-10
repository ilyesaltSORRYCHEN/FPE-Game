local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Bytenet = require(ReplicatedStorage.Shared.Packages["ByteNet-Max"].Bytenet)

local Success, Packets = pcall(function()
	return Bytenet.defineNamespace("Pet System", function()
		return {
			packets = {	
				["MovePet"] = Bytenet.definePacket({
					value = Bytenet.struct({
						PetModel = Bytenet.inst,
						CFrameOffset = Bytenet.cframe,
						Speed = Bytenet.int8,
                        BobbingSpeed = Bytenet.float32,
                        BobbingRange = Bytenet.float32,
                        PetMotor6D = Bytenet.inst
					})
				});
			}
		};
	end)
end)

if not Success then
	warn(Packets)
end

return Packets
