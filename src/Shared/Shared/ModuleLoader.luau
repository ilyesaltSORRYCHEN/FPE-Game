--!strict

--- table of function names that modules usually contain for initialization
local INIT_FUNCTIONS = {
	"Init";
	"init";
}


local function errorHandler(module : ModuleScript, err: string)
	Debug(`!!! Loaded {module.Name} with Errors !!!`, true)
	Debug(err, true)
end;

--[[
	Loads a module, should be executed concurrently to avoid blocking/yielding the main thread.
]]
local function handleModule(module : ModuleScript)
	local moduleData = require(module) :: any
	if type(moduleData) ~= "table" then
		return
	end

	for _, functionname in INIT_FUNCTIONS do
		local moduleInitFunc = moduleData[functionname]
		if moduleInitFunc then
			moduleInitFunc(moduleData)
			Debug(`Finished Loading {module.Name}!`, true)
			break
		end
	end
				
	module:SetAttribute("Loaded", true)
end;


local ModuleLoader = {}

ModuleLoader.Debug = false

--[[
	Loads a folder of modules.
	@param Modules Folder - Folder of modules to load.
]]
function ModuleLoader.Load(target: Folder)

	pcall(function()
			if target:IsA("ModuleScript") then
				local moduleData = require(target) :: any
				for key in moduleData :: any do
					if INIT_FUNCTIONS[key] then
						moduleData[key](target)
					end
				end
			end
	end, errorHandler, target)

	for _, module : ModuleScript in target:QueryDescendants("ModuleScript") do
		if not module:GetAttribute("Disabled") and not module:GetAttribute("Loaded") then
			Debug(`Loading {(module.Parent :: Instance).Name}/{module.Name}...`, false)
			pcall(function()
				handleModule(module)
			end, errorHandler, module)
		end;
	end;

	ModuleLoader.Loaded = true
end;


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
