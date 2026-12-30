//=============================================================================
// CMDebugMenu: every setting of the ini file, applied at once.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMDebugMenu extends CMWindow;

function Setup()
{
	AddPage(class'CMDebugConsolePage');
	AddPage(class'CMDebugLayoutPage');
	AddPage(class'CMDebugColorPage');
	AddPage(class'CMDebugFilePage');
	AddPage(class'CMDebugStorePage');
}

defaultproperties
{
	Title="DEBUG MODE"
}
