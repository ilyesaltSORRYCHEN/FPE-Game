--!strict
--!optimize 2

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Dependencies = script.Parent

local AbilityPacketsHandler = require(ReplicatedStorage.Shared.Characters.Network.AbilityPacketsHandler)
local Types = require(game.ReplicatedStorage.Shared.Types)
local MetalData	   = require(Dependencies["MetalSonic.Data"])
local Network      = require(Dependencies["MetalSonic.Network"])
const CONFIG 	   = require(Dependencies["MetalSonic.Config"])


--[[
	Abstract away some of the semantics.
]]
local MetalSonicUtilities = {}


--[[

]]
function MetalSonicUtilities.chargeHitHandle(victim : Model) : (number, boolean)
	print("player :", victim.Name)
	return 0, true;
end;


--[[
	Logic for charge hitting walls.
]]
function MetalSonicUtilities.wallHitHandler<T>(metalSonic : T, chargeState : AbilState, result : RaycastResult, animationTracks : MetalAnims, rootPart : BasePart)
	print("metal hit a wall:", result.Instance.Name)
	local movesetAnims = animationTracks.Moveset
	local chargeLoop   = movesetAnims.ChargeLoop
	local repairEnd    = movesetAnims.RepairEnd

	if result.Instance:HasTag("CantTouch") then
		return
	end
				
	--- hitWall = true
	chargeLoop:Stop()
	--- hitSomeone = false
	--- TurningToMouse = false
	 -- it stops the charge when they touch a wall
	 AbilityPacketsHandler.FireAbility(Network.packets.AbilityPacket_Charge, metalSonic)
	rootPart.AssemblyLinearVelocity = -rootPart.CFrame.LookVector * CONFIG.CHARGE_ENDLAG_KNOCKBACK ---TODO: Just integrate into the StunStateData
	repairEnd:Play()			
end;

--[[
	Track the input for charge to be cancelled
]]
function MetalSonicUtilities.trackChargeCancel(gamePadBinds : Binds, keyBoardBinds : Binds, runConnection : RBXScriptConnection)
	local _cancelCharge : RBXScriptConnection
	_cancelCharge = UserInputService.InputEnded:Connect(function(input, gpe)
		if gpe then return end

		if input.KeyCode == keyBoardBinds[2] or input.KeyCode == gamePadBinds[2] then
			_cancelCharge:Disconnect()
			runConnection:Disconnect()
		end
	end)
	return _cancelCharge
end;


type AbilState  = Types.AbilityStateData
type MetalAnims = MetalData.MetalSonicAnimationTracks
type Binds 		= {Enum.KeyCode} ---implicitly {[number] : Enum.KeyCode}

return MetalSonicUtilities
