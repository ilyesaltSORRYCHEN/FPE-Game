
export type PlayerDataInterface<T = number> = {
	ExeChance : number,
	Rings     : number  ,
	Milestone_Level : number
};

local PlayerDataTemplate: PlayerDataInterface = {
	ExeChance = 0,
	Rings = 0,
	Milestone_Level = 0
}

return PlayerDataTemplate