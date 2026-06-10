local ServerScriptService = game:GetService("ServerScriptService")
local ServerTypes = require(ServerScriptService.Server.Types)

local System = {}

function System.DealDamage(CharacterClassObject: ServerTypes.RuntimeCharacterObject, Damage: number)
    local char = CharacterClassObject.Character
    if not char then
        warn(`Tried to deal damage on non-existent character {char.Name}`)
        return
    end
    local hum: Humanoid = char:FindFirstChild("Humanoid")
    if not hum then 
        warn(`Character {char.Name} does not possess a humanoid`)
        return
    end

	hum:TakeDamage(Damage)
	
	--I'm assuming that the Execution will be here aswell
end

return System