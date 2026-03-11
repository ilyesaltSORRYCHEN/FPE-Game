local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Actors			= ReplicatedStorage.Shared.Assets.Actors

---placeholder values



--Turns the instanecs in an array as returned by GetChildren() into an array containing the instance names as values
local function getChildrenToStringValueArray<T>(GetChildrenArray : {[number] : T}) : (Array)
	local Array = {}
	
	for _, instance : Instance in GetChildrenArray do 
		table.insert(Array, instance.name)
	end;
	return Array :: (Array);
end;

type Array<value = string> = {[number] : value}

return {
	CHARACTERS = {
		EXECUTIONERS = getChildrenToStringValueArray(Actors.Executioners:GetChildren());
		SURVIVORS	 = getChildrenToStringValueArray(Actors.Survivors:GetChildren());
		_special 	 = ...
	}
	
	
	
	
}
