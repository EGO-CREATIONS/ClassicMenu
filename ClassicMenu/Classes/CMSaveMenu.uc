//=============================================================================
// CMSaveMenu: window with the slots to save into.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMSaveMenu extends CMWindow;

function Setup()
{
	AddPage(class'CMSavePage');
}

defaultproperties
{
	Title="SAVE GAME"
}
