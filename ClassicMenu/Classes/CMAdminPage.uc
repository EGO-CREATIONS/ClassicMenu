//=============================================================================
// CMAdminPage: commands of an administrator.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMAdminPage extends CMPage;

var CMEditBox MapBox, CommandBox;
var CMButton SwitchButton, RunButton;
var localized string MapText;
var localized string MapHelp;
var localized string SwitchText;
var localized string SwitchHelp;
var localized string CommandText;
var localized string CommandHelp;
var localized string RunText;
var localized string RunHelp;
var localized string LoginText;

function Setup()
{
	MapBox = AddEdit(MapText, MapHelp, "", 60);
	SwitchButton = CMButton(AddItem(class'CMButton', SwitchText, SwitchHelp));
	CommandBox = AddEdit(CommandText, CommandHelp, "", 120);
	RunButton = CMButton(AddItem(class'CMButton', RunText, RunHelp));
	AddItem(class'CMTextLine', LoginText, "");
}

function ItemClicked(CMItem Item)
{
	local PlayerPawn P;

	P = GetPlayer();
	if ( (Item == SwitchButton) && (MapBox.Value != "") )
		P.Admin("SwitchLevel"@MapBox.Value);
	else if ( (Item == RunButton) && (CommandBox.Value != "") )
		P.Admin(CommandBox.Value);
}

defaultproperties
{
	Title="Server"
	MapText="Map"
	MapHelp="Name of the map the server should change to."
	SwitchText="Switch Level"
	SwitchHelp="Change the map of the server."
	CommandText="Command"
	CommandHelp="Any command to be run on the server."
	RunText="Run Command"
	RunHelp="Send the command to the server."
	LoginText="Join with the admin password to log in."
}
