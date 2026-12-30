//=============================================================================
// CMJoinMenu: window of CMJoinPage.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMJoinMenu extends CMWindow;

function Setup()
{
	AddPage(class'CMInternetPage');
	AddPage(class'CMLanPage');
	AddPage(class'CMFavoritesPage');
	AddPage(class'CMRecentPage');
	AddPage(class'CMJoinPage');
}

defaultproperties
{
	Title="JOIN GAME"
}
