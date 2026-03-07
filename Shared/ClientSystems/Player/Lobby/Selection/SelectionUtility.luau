local Config = require(script.Parent.SelectionConfig)
local SelectionUtils = {}


function SelectionUtils.SetSelectionColors(SelectHandler : Frame, IsExe : boolean)
	SelectHandler.Buttons.Next.ImageColor3 	   = Config["Is Exe Selection Colors"][IsExe]
	SelectHandler.Buttons.Previous.ImageColor3 = Config["Is Exe Selection Colors"][IsExe]
	SelectHandler.Keys.Left.TextColor3		   = Config["Is Exe Selection Colors"][IsExe]
	SelectHandler.Keys.Right.TextColor3 	   = Config["Is Exe Selection Colors"][IsExe]
	SelectHandler.Character.TextColor3 		   = Config["Is Exe Selection Colors"][IsExe]
end;


return SelectionUtils
