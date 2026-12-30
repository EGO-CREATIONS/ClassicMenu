//=============================================================================
// CMLoadMenu: window with the saved games to load.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMLoadMenu extends CMWindow;

function Setup()
{
	AddPage(class'CMLoadPage');
}

defaultproperties
{
	Title="LOAD GAME"
}
