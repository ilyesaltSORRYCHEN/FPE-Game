type MenuStrings = "MainMenu" | "Shop" | "Inventory" | "Lobby" | "Settings" | "Loading" | "InGame"

type LastMenu = {
	Name : string;
	Location : {};
}

export type ScreenGui = {
	[ScreenGui] : Menus
}


export type Menus = {
	[MenuStrings] : Frame;
}


export type ModuleMenus = {
	[MenuStrings] : ModuleMenuDetails;
}

export type ModuleMenuDetails = {
	OpenMenu : () -> ();
	LastMenu : LastMenu;
	Frame : Frame;
	Debounce : boolean;
	Loaded : boolean?;
}

return 0