local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Shared			= ReplicatedStorage.Shared
local Packages			= Shared.Packages


return {
	Bytenet = require(Packages["ByteNet-Max"].Bytenet)
	
}
