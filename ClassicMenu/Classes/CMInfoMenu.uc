//=============================================================================
// CMInfoMenu: help and credits.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMInfoMenu extends CMListMenu;

var localized string HelpItemText;
var localized string HelpItemHelp;
var localized string CreditsText;
var localized string CreditsHelp;

function Setup()
{
	AddSubMenu(HelpItemText, HelpItemHelp, class'CMHelpWindow');
	AddSubMenu(CreditsText, CreditsHelp, class'CMCreditsWindow');
}

defaultproperties
{
	Title="HELP"
	HelpItemText="HELP"
	HelpItemHelp="How to use the menu."
	CreditsText="CREDITS"
	CreditsHelp="Who made this game."
}
