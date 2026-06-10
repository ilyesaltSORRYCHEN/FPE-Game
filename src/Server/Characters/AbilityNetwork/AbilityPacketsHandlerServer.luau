local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local CharacterService = require(ServerScriptService.Server.ServerSystems.CharacterService.CharacterService)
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

function Handler.CreateAbilityListener<T>(ActorName: Types.CharacterName, AbilityPacket: types.Packet<Ability<T>>, AbilityConfig: ServerTypes.AbilityConfig)

    local function CallbackPasser(StartAbilityCallback: (AbilityData: T) -> (), StopAbilityCallback: ((AbilityData: T) -> ())?, ValidateAbilityCallback: ((AbilityData: T) -> (boolean))?)

        -- This function is passed to the "StartCallback" if it is needed to manually stop the ability from inside the "StartCallback"
        local function StopAbility(AbilityData: T, CharacterObject: ServerTypes.RuntimeCharacterObject)
            local stateMachine = CharacterObject.StateMachine
            stateMachine:Switch("Idle")

            if StopAbilityCallback then
                StopAbilityCallback(AbilityData)
            end
        end

        local function OnEvent(AbilityStruct: Ability<T>, Player: Player)
            local timeNow = workspace:GetServerTimeNow()
            local abilityName = AbilityConfig.AbilityName
            local abilityCooldown = AbilityConfig.Cooldown
            local abilityDuration = AbilityConfig.Duration
            local abilityData = AbilityStruct.AbilityData

            -- Do some basic validation which are required for every move
            if Player.Character == nil then return end
            local CharacterObject = CharacterService:GetCharacterFromPlayer(Player)
            if not CharacterObject then return end
            
            -- Check if the actor can actually perform the ability
            if CharacterObject.CharacterName ~= ActorName then return end

            -- Check if the validation provided is true
            if ValidateAbilityCallback then
                local isValid = ValidateAbilityCallback(abilityData)
                if not isValid then return end
            end

            -- Check if the ability state can be entered
            local enterSuccess = CharacterObject.StateMachine:Switch("Ability")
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
            HurtboxService:Update(AbilityStruct.ClientData)

            -- Execute the call back
            StartAbilityCallback(abilityData, StopAbility)

            -- If the duration is provided, stop the ability after the given time
            if not abilityDuration then return end
            task.delay(abilityDuration, StopAbility, abilityData, CharacterObject)
        end

        AbilityPacket.listen(OnEvent)
    end

    return CallbackPasser 
end

return Handler