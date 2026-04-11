--!strict
local ClassUtils = {}

--[[
	A classes default constructor.
]]
function ClassUtils.DefaultConstructor<module>(module : module)
	return {
		new = function()
			if not getmetatable(module) then 
				local self = setmetatable({}, module)
				
				return self :: (setmetatable<module, {__index : module}>)
			end;
			return table.clone(module);
		end,
		
	}
end;

--[[
	Inherits the properties of a given class.
	Superclass will inherit the values and references of Class.
]]
function ClassUtils.InheritClass<Class, SuperClass>(baseClass : Class,
	superClass : SuperClass
) : (setmetatable<Class, {__index : SuperClass, __newindex : SuperClass}>)
	
	return setmetatable(table.clone(baseClass), {
		__index = superClass;
		__newindex = function(self, index, value)
			if typeof(index) ~= "function" then
				rawset(superClass, index, value)
			end
			rawset(self, index, value)
		end,
		
	}) :: (setmetatable<Class,  {__index : SuperClass, __newindex : SuperClass}>)
end;



return ClassUtils
