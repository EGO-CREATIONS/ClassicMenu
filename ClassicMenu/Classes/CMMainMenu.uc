//=============================================================================
// CMMainMenu
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMMainMenu extends CMListMenu;

var localized string GameText, GameHelp;
var localized string MultiplayerText, MultiplayerHelp;
var localized string OptionsText, OptionsHelp;
var localized string QuitText, QuitHelp;
var localized string ToolsText, ToolsHelp;
var localized string InfoText, InfoHelp;

function Setup()
{
	AddSubMenu(GameText, GameHelp, class'CMGameMenu');
	AddSubMenu(MultiplayerText, MultiplayerHelp, class'CMMultiMenu');
	AddSubMenu(OptionsText, OptionsHelp, class'CMOptionsMenu');
	AddSubMenu(ToolsText, ToolsHelp, class'CMToolsMenu');
	AddSubMenu(InfoText, InfoHelp, class'CMInfoMenu');
	AddSubMenu(QuitText, QuitHelp, class'CMQuitMenu');
}

defaultproperties
{
	GameText="GAME"
	GameHelp="Hit enter to modify game options, including loading and saving games, changing difficulty level, and starting a BotMatch."
	MultiplayerText="MULTIPLAYER"
	MultiplayerHelp="Hit enter to modify Multiplayer setup options, including starting or joining a network game, and changing your appearance, name, or team."
	OptionsText="OPTIONS"
	OptionsHelp="Controls, keys, weapons, sound and display options."
	ToolsText="TOOLS"
	ToolsHelp="Demos, music, administration and more."
	InfoText="HELP"
	InfoHelp="Help, credits and the web."
	QuitText="QUIT"
	QuitHelp="Hit enter to quit game."
}
