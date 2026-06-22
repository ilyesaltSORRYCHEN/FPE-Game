--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage") :: {Maps: any}

local DamageTypes = require(ServerScriptService.Server.ServerSystems.DamagaService.Dependencies.DamageTypes)
local Chrono = require(ReplicatedStorage.Shared.Packages.Chrono)
local Types = require(ReplicatedStorage.Shared.Types)
local StateMachineTypes = require(ReplicatedStorage.Shared.Packages.StateMachine.Components.Types)
local Janitor = require(ReplicatedStorage.Shared.Packages.Janitor)
local jecs = require(ReplicatedStorage.Shared.Packages.Jecs.jecs)
local bool = require(ReplicatedStorage.Shared.Packages["ByteNet-Max"].Bytenet.dataTypes.bool)

export type CharacterData<SkinNames = "Default"> = {
	---Ok; skin packs are just a table holding references
	---to some folders
	---we'll make use of this in another module in the future
	Skins: {
		[SkinNames]: SkinPack;
	};
	---Type as in - Survivor or Executioner.
	Type: Types.CharacterType;
}

export type DefaultCharacterData = {
	MaxHealth : number;
	Type: Types.CharacterType;
	
	Skins: {
		[string]: SkinPack;
	};
}

export type DefaultCharacter = {
	Data: DefaultCharacterData?,

	GetData: () -> (DefaultCharacterData),
	GetStates: () -> ({StateMachineTypes.State}),
	GetAbilityModules: () -> ({ModuleScript}),

	InitActor: (jecs.World) -> (jecs.Entity)
}

export type SkinPack = {
	Model: Model?;
	Animations: Folder?;
	Sounds: Folder?;
	Price: number?;
}

export type MapInfo = {
	DISPLAY_NAME : string?;
	SUB_NAME : string?;
	DESCRIPTION : string?;
	RENDER : string?;

	OVERTIME : number?;

	EVENTS : {
		HAZARDS : {() -> ()}?;
		ESCAPE : () -> ()?;
	}?;
}


export type MapData = {
	Map : typeof(ServerStorage.Maps.Current.Testing.Map);
	Info : MapInfo;
	LoadDuration : number?;
	Audio : AudioFolder;
	Lighting : Lighting;
}



export type RuntimeCharacterObject = {
	---PUBLIC: 
	Player 	  : Player;
	Character : Model;
	CharacterName : Types.CharacterName;
	StateMachine  : StateMachineTypes.StateMachine;
	Cooldowns     : {[string]: number};

	Multipliers : Folder;
	
	Type 	 	  : Types.CharacterType;
	ActorEntity         : jecs.Entity?; -- temporary
	DamagableComponent     : DamageTypes.DamagableObject;
	-- Health 		  : number;
	---PRIVATE: 
	-- _connections  : {RBXScriptConnection};
	-- _now 		  : number
	Janitor         : Janitor.Janitor;

	SetNetworkOwner : (Player?) -> (),
	Destroy         : (RuntimeCharacterObject) -> ();

	_chronoPlayerEntity : Chrono.Entity,
	_hurtboxId          : number,
	_isDestroyed        : boolean
};

export type AbilityConfig = {
	AbilityName: string,           -- Name of the ability
	Cooldown: number,              -- Cooldown after the ability has been used
	Duration: number?              -- How long the ability lasts 
}

export type LightingProperties = {
	--// APPEARANCE
	Ambient : Color3?;
	OutdoorAmbient : Color3?;
	Brightness : number?;
	ColorShift_Top : Color3?;
	ColorShift_Bottom : Color3?;
	EnvironmentDiffuseScale : number?;
	EnvironmentSpecularScale : number?;
	GlobalShadows : boolean?;
	ShadowSoftness : number?;
	PriorityLightingQuality : boolean?;

	--// DATA
	ClockTime : number?;
	GeographicLatitude : number?;

	--// EXPOSURE
	ExposureCompensation : number?;

	--//FOG (Only if Atmosphere is not present in the Lighting Assets.)
	FogColor : Color3?;
	FogEnd : number?;
	FogStart : number?;
}


type Lighting = {
	Main : LightingAssets;
	Escape : LightingAssets;
}

type LightingAssets = {
	Atmosphere : Atmosphere?;
	ColorCorrection : ColorCorrectionEffect?;
	SunRays : SunRaysEffect;
	Bloom : BloomEffect?;
	DepthOfField : DepthOfFieldEffect?;
	Blur : BlurEffect?;
	ColorGrading : ColorGradingEffect?;
	
	Properties : LightingProperties?;
}

type AudioFolder = {
	Ambience : Sound;
	Escape : Sound;
}


return 0
