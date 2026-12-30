//=============================================================================
// CMOptionsMenu: window with the options pages.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMOptionsMenu extends CMWindow;

function Setup()
{
	AddPage(class'CMPlayPage');
	AddPage(class'CMVideoPage');
	AddPage(class'CMAudioPage');
	AddPage(class'CMControlsPage');
	AddPage(class'CMKeysPage');
	AddPage(class'CMViewPage');
}

defaultproperties
{
	Title="OPTIONS"
}
