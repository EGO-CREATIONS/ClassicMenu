//=============================================================================
// CMDebugConsolePage: the console section of the ini file.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMDebugConsolePage extends CMDebugPage;

function Setup()
{
	AddText(FromConsole, "SkinName", "SkinName", 0);
	AddText(FromConsole, "StartMenuName", "StartMenuName", 0);
	AddFlag(FromConsole, "bUseTextureCursor");
	AddValue(FromConsole, "MouseSpeed", "MouseSpeed", 0, 5, 300, 5, true);
	AddFlag(FromConsole, "bDoubleSize");
	AddValue(FromConsole, "BackgroundDim", "BackgroundDim", 0, 0, 255, 5);
	FinishSetup();
}

defaultproperties
{
	Title="General"
}
