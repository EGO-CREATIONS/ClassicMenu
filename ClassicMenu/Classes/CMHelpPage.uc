//=============================================================================
// CMHelpPage: how to use the menu.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMHelpPage extends CMPage;

var CMButton TroubleButton;
var localized string SelectText;
var localized string ChangeText;
var localized string EnterText;
var localized string BackText;
var localized string DeleteText;
var localized string MouseText;
var localized string TroubleText;
var localized string TroubleHelp;

function Setup()
{
	AddItem(class'CMTextLine', SelectText, "");
	AddItem(class'CMTextLine', ChangeText, "");
	AddItem(class'CMTextLine', EnterText, "");
	AddItem(class'CMTextLine', BackText, "");
	AddItem(class'CMTextLine', DeleteText, "");
	AddItem(class'CMTextLine', MouseText, "");
	TroubleButton = SetFootButton(TroubleText, TroubleHelp);
}

function ItemClicked(CMItem Item)
{
	if ( Item == TroubleButton )
		RunCommand("start ..\\help\\trouble.htm");
}

defaultproperties
{
	Title="Help"
	SelectText="Up / Down: choose an entry"
	ChangeText="Left / Right: change a value or the page"
	EnterText="Enter: activate"
	BackText="Escape: go back"
	DeleteText="Delete: clear a key binding"
	MouseText="Mouse: click, drag the bars, use the wheel"
	TroubleText="Troubleshooting"
	TroubleHelp="Open the help document of the game."
}
