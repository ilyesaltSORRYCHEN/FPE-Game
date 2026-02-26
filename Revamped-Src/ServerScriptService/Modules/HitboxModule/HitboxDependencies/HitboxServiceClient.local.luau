local HitboxService 	 = require("../HitboxService")
local Remote:RemoteEvent = workspace:WaitForChild("HitboxService Folder"):WaitForChild("HitboxService Remote")






Remote.OnClientEvent:Connect(function(Packet : {})
	
end)