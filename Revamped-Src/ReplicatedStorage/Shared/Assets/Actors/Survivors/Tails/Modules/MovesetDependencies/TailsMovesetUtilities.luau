export type EnergyBar = {
	Energy : number,
	DrainRate : number,
	UiObject  : Frame
	
	
}


local TailsUtils = {}





function TailsUtils.InitEnergyBar(EnergyBarUi : Frame) : (EnergyBar)
	
	
	return {
		Energy	  = 100;
		DrainRate = 1;
		UiObject  = EnergyBarUi
		
	} :: (EnergyBar);
end;


return TailsUtils



