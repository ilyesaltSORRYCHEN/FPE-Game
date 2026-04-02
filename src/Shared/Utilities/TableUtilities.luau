--!strict
local TableUtils = {}


--[[
    Returns a deep copy of the given table.
]]
local function DeepCloneTable<T>(t : {T}) : ({T})
    local clone = {}

    for key, data in t  do 
        if type(data) == "table" then 
            clone[key] = DeepCloneTable(data)
        else
            ---pretty much every other primitive that matters in this case is immutable 
            clone[key] = data
        end;
    end;

    return clone :: (T);
end;


---Helper function used by the sanitizetable util functions.
local function SanitizeTableSrc(t : {[any] : any}, types : {LUAU_PRIMITIVE}) : ({[any] : any})

    for key, data in t do 
        if table.find(types, type(data) :: LUAU_PRIMITIVE) then 
            t[key] = nil;
        end;
    end;
    return t :: ({[any] : any})
end;


--[[
    Removes a given datatype from a table but clones the input argument
    table. (as if the table were immutable)
]]
function TableUtils.SanitizeTableImmut<T>(t : T, dataType1 : LP, dataType2 : LP, dataType3 : LP) : (T)
    t = DeepCloneTable(t)
    const types = {dataType1, dataType2, dataType3}

    return SanitizeTableSrc(t, types);
end;


--[[
    Removes a given datatype from a table by mutating the input argument
    table.
]]
function TableUtils.SanitizeTable<T>(t : T, dataType1 : LP, dataType2 : LP, dataType3 : LP) : (T)
    const types = {dataType1, dataType2, dataType3}

    return SanitizeTableSrc(t, types);
end;


type LP = LUAU_PRIMITIVE
type LUAU_PRIMITIVE = "string" | "boolean" | "nil" | "number" | "function" | "table" | "userdata" | "thread" | "buffer" | "vector"

return TableUtils