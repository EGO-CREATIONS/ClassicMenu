//=============================================================================
// CMHelpWindow: window of CMHelpPage.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMHelpWindow extends CMWindow;

function Setup()
{
	AddPage(class'CMHelpPage');
}

defaultproperties
{
	Title="HELP"
}
