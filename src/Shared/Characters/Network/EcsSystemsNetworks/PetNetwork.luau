local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Bytenet = require(ReplicatedStorage.Shared.Packages["ByteNet-Max"].Bytenet)

local Success, Packets = pcall(function()
	return Bytenet.defineNamespace("Pet System", function()
		return {
			packets = {
				["CreatePet"] = Bytenet.definePacket({
					value = Bytenet.struct({
						PetId = Bytenet.uint16,
						PetModel = Bytenet.inst :: Model,
						InitialCf = Bytenet.cframe
					})
				}),

				["DestroyPet"] = Bytenet.definePacket({
					value = Bytenet.uint16
				}),

				["StartIdle"] = Bytenet.definePacket({
					value = Bytenet.struct({
						PetId = Bytenet.uint16,
						OwnerModel = Bytenet.inst :: Model,
						CFrameOffset = Bytenet.cframe,
						Speed = Bytenet.int8,
                        BobbingSpeed = Bytenet.float32,
                        BobbingRange = Bytenet.float32,
					})
				});
				["StopMovement"] = Bytenet.definePacket({
					value = Bytenet.uint16
				}),

				["SetPetCFrame"] = Bytenet.definePacket({
					value = Bytenet.struct({
						PetId = Bytenet.uint16,
						NewCFrame = Bytenet.cframe
					})
				}),

				["MovePet"] = Bytenet.definePacket({
					value = Bytenet.struct({
						PetId = Bytenet.uint16,
						NewCFrame = Bytenet.cframe,
						Speed = Bytenet.int8
					})
				}),

				["MovePetCFrameOwnerOffset"] = Bytenet.definePacket({
					value = Bytenet.struct({
						PetId = Bytenet.uint16,
						OwnerModel = Bytenet.inst :: Model,
						CFrameOFfset = Bytenet.cframe,
						Speed = Bytenet.int8
					})
				}),
			}
		};
	end)
end)

if not Success then
	warn(Packets)
end

return Packets
