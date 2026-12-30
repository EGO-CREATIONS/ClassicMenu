//=============================================================================
// CMServerMenu: window to host a game.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMServerMenu extends CMWindow;

function Setup()
{
	AddPage(class'CMServerPage');
	AddPage(class'CMMutatorsPage');
	AddPage(class'CMMapListPage');
	AddPage(class'CMBotsPage');
	AddPage(class'CMHostPage');
	// Both pages work on the same bot settings.
	CMBotsPage(Pages[3]).MatchPage = CMBotMatchPage(Pages[0]);
}

defaultproperties
{
	Title="START SERVER"
}
