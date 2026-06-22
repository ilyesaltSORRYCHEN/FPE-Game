local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local CharacterManager = require(ServerScriptService.Server.ServerSystems.CharacterService.CharacterManager)
local HurtboxService = require(ServerScriptService.Server.ServerSystems.HurtboxService.HurtboxService)
local types = require(ReplicatedStorage.Shared.Packages["ByteNet-Max"].Bytenet.types)
local Types = require(ReplicatedStorage.Shared.Types)
local ServerTypes = require(ServerScriptService.Server.Types)

type Ability<T> = {
    ClientData: Types.ClientData,
    AbilityData: T
}

local Handler = {}

--[[
    Attaches an ability listener to the packet to the given callback.
    Now it uses currying (which I've done for the type solver to work), and this means to assign a callback to a packet, you gotta do something like the following
    
    Utility.CreateAbilityListenerFunc(Network.packets.ABILITYNAME)(StartCallback)
    
    where the Callback is the function which is given the AbilityData struct, and the player.
    
    @method CreateAbilityPacket
	@within AbilityPacketsUtility

    @param AbilityData: T -- The struct containing relative data from the client to be used by the server for the ability e.g. mouse position
    @param AbilityConfig Types.AbilityData -- Contains data relevant to an ability such as the cooldown when it begins, and how long it lasts
]]

function Handler.CreateAbilityListener<T>(CharacterObject: ServerTypes.RuntimeCharacterObject, AbilityPacket: types.Packet<Ability<T>>, AbilityConfig: ServerTypes.AbilityConfig)

    local function CallbackPasser(StartAbilityCallback: (AbilityData: T) -> (), StopAbilityCallback: ((AbilityData: T) -> ())?, ValidateAbilityCallback: ((AbilityData: T) -> (boolean))?)

        local function OnEvent(AbilityStruct: Ability<T>, Player: Player)
            local timeNow = workspace:GetServerTimeNow()
            local abilityName = AbilityConfig.AbilityName
            local abilityCooldown = AbilityConfig.Cooldown
            local abilityData = AbilityStruct.AbilityData

            -- Do some basic validation which are required for every move
            if Player.Character == nil then return end
            local charObj = CharacterManager.GetCharacterFromPlayer(Player) :: ServerTypes.RuntimeCharacterObject
            if charObj ~= CharacterObject then return end
            -- Check if the validation provided is true
            if ValidateAbilityCallback then
                local isValid = ValidateAbilityCallback(abilityData)
                if not isValid then
                    print(`Validation failed for {charObj.CharacterName}, {charObj.Character.Name}`)
                    return
                end
            end
            -- Check if the ability state can be entered
            local enterSuccess = CharacterObject.StateMachine:Switch("Ability", AbilityConfig)
            if not enterSuccess then return end
			
			-- Check if the ability isn't on cooldown
            local cooldownTable = CharacterObject.Cooldowns
            if cooldownTable[abilityName] ~= nil then
                -- If the ability is still on cooldown, END
                if timeNow < cooldownTable[abilityName] then
                    print("On cooldown")
                    return;
                end
                -- Otherwise start the cooldown
                cooldownTable[abilityName] = timeNow + abilityCooldown
            else
                cooldownTable[abilityName] = timeNow + abilityCooldown
            end

            print("Starting ability", abilityName)

            -- Update the hurtboxes based on the caller's data
            HurtboxService:Update(CharacterObject._hurtboxId, AbilityStruct.ClientData)

            -- Execute the call back
            StartAbilityCallback(abilityData)

            -- If the state changes while ability is ongoing, stop the ability
            if not StopAbilityCallback then return end
            CharacterObject.StateMachine.OnSwitched:Once(function(nextState: Types.State)
                StopAbilityCallback(abilityData)
            end)
        end
		local disconnectFunc = AbilityPacket.listen(OnEvent)
        CharacterObject.Janitor:Add(disconnectFunc)
    end

    return CallbackPasser 
end

return Handler