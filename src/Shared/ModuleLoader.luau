--!strict
--[[
	Shitty module loader i put together in like 5 mins
	
	author: Bread

]]

---hash table of functions that modules usually contain for initialization
const INIT_FUNCTIONS = {
	"Init";
	"init";
	"Start";
	"start";
};


local ModuleLoader = {}


--[[
	Loads a folder of modules.
	@param Modules Folder - Folder of modules to load.
]]
function ModuleLoader.Load<T>(Modules : Folder)
	if Modules:IsA("ModuleScript") then 
		for key in require(Modules :: Instance) do 
			if table.find(INIT_FUNCTIONS, key) then 
				Modules[key](Modules)
			end;
		end;
		return;
	end;


	for _, Module : ModuleScript in Modules:GetDescendants()  do 
		if Module:IsA("ModuleScript") and not Module:GetAttribute("Disabled") then
			Debug(`Loading {Module.Parent.Name}/{Module.Name}...`, false)
			xpcall(function()
				local ModuleTable = require(Module)
				if type(ModuleTable) ~= "table" then
					return;
				end;

				for functionname, value in ModuleTable do 
					if type(value) ~= "function" then 
						continue;
					end;

					if table.find(INIT_FUNCTIONS, functionname) then
						ModuleTable[functionname](ModuleTable)
						Debug(`Finished Loading {Module.Name}!`, true)
					end;
				end;
			end, function()
				Debug(`Loaded {Module.Name} with Errors`, true)
				--print(debug.traceback(`Module {Module.Name},  :: `))
			end)
		end;
	end;

	ModuleLoader.Loaded = true
end;

function Debug(Message : string, Important : boolean)
	if Important then
		print(Message)
	else
		warn(Message)
	end
end

return ModuleLoader