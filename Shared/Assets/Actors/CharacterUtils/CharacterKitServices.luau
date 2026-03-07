local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Shared		    = ReplicatedStorage.Shared
local Actors		    = Shared.Assets.Actors

local ClientSystems	    = Shared.ClientSystems
local PlayerClientSystems =  ClientSystems.Player
local CharClientSystems   =  ClientSystems.Character


local Remotes = Shared.Remotes

return {	
	--remotes
	Action 			   = Remotes.Action;
	Replicator 		   = Remotes.Replicator;
	State 	  		   = Remotes.State;
	
	--types
	SharedTypes 	   = require(Shared.SharedTypes);
	
	--idfk TODO: categorize
	StateObjectHelpers = require(script.Parent.StateHelpers);
	
	--Player Client Systems.
	CameraShaker	   = require(PlayerClientSystems.Camera.CameraShaker);
	CameraFunctions	   = require(PlayerClientSystems.Camera.CameraFuncs);
	
	--Character Client Systems.
	BetterAnimate	   = require(CharClientSystems.MotionHandlers.BetterAnimate);
	Movement 		   = require(CharClientSystems.MotionHandlers.Movement);
	HumanoidSounds 	   = require(CharClientSystems.MotionHandlers.HumStateSoundsAndAnims);

	
	--Moveset helpers.
	AbilityUtilities  = require(Actors.CharacterUtils.AbilityControllers["Ability.Utilities"]);
	Utilities 		  = require(Shared.Utilities.Utilities);
	SoundUtilities	  = require(Shared.Utilities.SoundUtilities);

	--Misc/Packages
	Signal 		        = require(Shared.Packages.Signal);
	DefaultStatesFolder = Actors.CharacterUtils.DefaultStates


}
