local RunService = game:GetService("RunService")

local process = script.process
local dataTypes = script.dataTypes
local namespaces = script.namespaces
local packets = script.packets
local queries = script.queries
local replicated = script.replicated

local types = require(script.types)

local clientProcess = require(process.client)
local serverProcess = require(process.server)

local auto = require(dataTypes.auto)
local array = require(dataTypes.array)
local bool = require(dataTypes.bool)
local buff = require(dataTypes.buff)
local color3 = require(dataTypes.color3)
local cframe = require(dataTypes.cframe)
local float32 = require(dataTypes.float32)
local float64 = require(dataTypes.float64)
local inst = require(dataTypes.inst)
local int16 = require(dataTypes.int16)
local int32 = require(dataTypes.int32)
local int8 = require(dataTypes.int8)
local map = require(dataTypes.map)
local nothing = require(dataTypes.nothing)
local optional = require(dataTypes.optional)
local string = require(dataTypes.string)
local struct = require(dataTypes.struct)
local uint16 = require(dataTypes.uint16)
local uint32 = require(dataTypes.uint32)
local uint8 = require(dataTypes.uint8)
local unknown = require(dataTypes.unknown)
local vec2 = require(dataTypes.vec2)
local vec3 = require(dataTypes.vec3)

local namespace = require(namespaces.namespace)

local definePacket = require(packets.definePacket)

local defineQuery = require(queries.defineQuery)

local values = require(replicated.values)

values.start()

if RunService:IsServer() then
	serverProcess.start()
else
	clientProcess.start()
end

local t = {
	definePacket = definePacket,
	defineQuery = defineQuery,
	defineNamespace = namespace,

	auto = auto(),
	array = array,
	bool = bool(),
	optional = optional,
	uint8 = uint8(),
	uint16 = uint16(),
	uint32 = uint32(),
	int8 = int8(),
	int16 = int16(),
	int32 = int32(),
	float32 = float32(),
	float64 = float64(),
	color3 = color3(),
	cframe = cframe(),
	string = string(),
	vec2 = vec2(),
	vec3 = vec3(),
	buff = buff(),
	struct = struct,
	map = map,
	inst = inst(),
	unknown = unknown(),
	nothing = nothing(),

	-- MASK TYPES
	playerName = string(),
	playerIdentifier = uint8(),
}

return (table.freeze(t) :: any) :: types.ByteNet
