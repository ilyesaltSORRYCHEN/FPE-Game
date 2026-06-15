--!strict

--- table of functions that modules usually contain for initialization
local INIT_FUNCTIONS = {
	"Init";
	"init";
}

local ModuleLoader = {}

ModuleLoader.Debug = false

--[[
	Loads a folder of modules.
	@param Modules Folder - Folder of modules to load.
]]
function ModuleLoader.Load(Modules: Folder)
	if Modules:IsA("ModuleScript") then
		for key in require(Modules) :: any do
			if table.find(INIT_FUNCTIONS, key) then
				Modules[key](Modules)
			end
		end
		return
	end

	for _, Module: ModuleScript in Modules:QueryDescendants("ModuleScript") do
		if not Module:GetAttribute("Disabled") and not Module:GetAttribute("Loaded") then
			Debug(`Loading {(Module.Parent :: Instance).Name}/{Module.Name}...`, false)

			xpcall(function()
				local ModuleTable = require(Module) :: any
				if type(ModuleTable) ~= "table" then
					return
				end

				for _, functionname in INIT_FUNCTIONS do
					local moduleInitFunc = ModuleTable[functionname]
					if moduleInitFunc then
						moduleInitFunc(ModuleTable)
						Debug(`Finished Loading {Module.Name}!`, true)
						break
					end
				end
				
				Module:SetAttribute("Loaded", true)
			end, function(err: string)
				Debug(`!!! Loaded {Module.Name} with Errors !!!`, true)
				Debug(err, true)
			end)

		end
	end

	ModuleLoader.Loaded = true
end

function Debug(Message: string, Important: boolean)
	if ModuleLoader.Debug then
		if not Important then
			print(Message)
		else
			warn(Message)
		end
	end
end

return ModuleLoader
