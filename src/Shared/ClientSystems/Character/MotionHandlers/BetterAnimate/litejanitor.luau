--!strict
--[[
	By bread
	made this in like 5 mins just needed a quick object constructor to store connections
	for betteranimate class.
	
	Just gonna use closure oop cba.
]]


type Insert<T>  = ((self : {T}, value : T) -> ()) & ((self : {T}, pos : number, value : T) -> ())

type Connections = {RBXScriptConnection}

export type JanitorLiteInstance = {
	Add 		 : (self : JanitorLiteInstance, Conn : RBXScriptConnection) -> ();
	DisconnectAll: (self : JanitorLiteInstance) -> ();
	_connections : Connections;
};


local Insert : Insert<RBXScriptConnection> = table.insert


local JanitorLite = {
	
}


local function Add(self : JanitorLiteInstance, Reference : RBXScriptConnection)
	Insert(self._connections, Reference)
end;


local function DisconnectAll(self : JanitorLiteInstance)
	for intkey : number, conn in self._connections do 
		conn:Disconnect()
		self._connections[intkey] = nil
	end;
end;

--[[
	@within JanitorLite
	Returns a new JanitorLiteInstance
]]
function JanitorLite.new() : (JanitorLiteInstance)
	return {
		_connections = {};
		Add = Add;
		DisconnectAll = DisconnectAll
	} :: (JanitorLiteInstance);
end;




return JanitorLite
