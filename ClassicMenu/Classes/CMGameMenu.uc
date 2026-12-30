//=============================================================================
// CMGameMenu: start, load and save games.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMGameMenu extends CMListMenu;

var localized string NewText;
var localized string NewHelp;
var localized string LoadText;
var localized string LoadHelp;
var localized string SaveText;
var localized string SaveHelp;

function Setup()
{
	AddSubMenu(NewText, NewHelp, class'CMNewGameMenu');
	AddSubMenu(LoadText, LoadHelp, class'CMLoadMenu');
	if ( CanSaveGame() )
		AddSubMenu(SaveText, SaveHelp, class'CMSaveMenu');
}

defaultproperties
{
	NewText="NEW GAME"
	NewHelp="Start a new game or a BotMatch."
	LoadText="LOAD GAME"
	LoadHelp="Continue a saved game."
	SaveText="SAVE GAME"
	SaveHelp="Save the game you are playing."
}
