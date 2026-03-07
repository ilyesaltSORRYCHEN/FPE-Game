local RemoteFuncs = {}
local Players	  : Players = game:GetService("Players")

function RemoteFuncs.FireAllWithException<T...>(Remote : RemoteEvent, Exception : Player?, ...: T...): ()

	for _ : number, Player : Player in Players:GetPlayers() do 
		if (Player == Exception) :: boolean then continue else
			Remote:FireClient(Player, ...)
		end
	end	
end

return RemoteFuncs
