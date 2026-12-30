//=============================================================================
// CMNewGameMenu: window to start a game.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMNewGameMenu extends CMWindow;

function Setup()
{
	AddPage(class'CMNewGamePage');
	AddPage(class'CMPlayerPage');
	AddPage(class'CMBotMatchPage');
	AddPage(class'CMMutatorsPage');
}

defaultproperties
{
	Title="NEW GAME"
}
