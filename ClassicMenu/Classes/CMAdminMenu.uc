//=============================================================================
// CMAdminMenu: window of the administration.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMAdminMenu extends CMWindow;

function Setup()
{
	AddPage(class'CMAdminPage');
	AddPage(class'CMAdminPlayersPage');
}

defaultproperties
{
	Title="ADMIN"
}
