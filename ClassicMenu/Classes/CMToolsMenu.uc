//=============================================================================
// CMToolsMenu: demos, music, administration and other tools.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMToolsMenu extends CMListMenu;

var CMButton TimeButton, LogButton;
var bool bTimeDemo;
var localized string DemoText;
var localized string DemoHelp;
var localized string MusicText;
var localized string MusicHelp;
var localized string AdminText;
var localized string AdminHelp;
var localized string ModsText;
var localized string ModsHelp;
var localized string TimeOnText;
var localized string TimeOffText;
var localized string TimeHelp;
var localized string LogText;
var localized string LogHelp;
var localized string DebugText;
var localized string DebugHelp;

function Setup()
{
	local PlayerPawn P;
	local string Entry, Description;

	P = GetPlayer();
	AddSubMenu(DemoText, DemoHelp, class'CMDemoMenu');
	AddSubMenu(MusicText, MusicHelp, class'CMMusicMenu');
	if ( P.Level.NetMode != NM_Standalone )
		AddSubMenu(AdminText, AdminHelp, class'CMAdminMenu');
	// Mods only, if there are some, and never while joined to a server.
	P.GetNextIntDesc("ClassicMenu.CMModItem", 0, Entry, Description);
	if ( (Entry != "") && (P.Level.NetMode != NM_Client) )
		AddSubMenu(ModsText, ModsHelp, class'CMModsMenu');
	bTimeDemo = (P.Player.Console != None) && (P.Player.Console.TimeDemo != None);
	TimeButton = CMButton(AddItem(class'CMButton', TimeOffText, TimeHelp));
	if ( bTimeDemo )
		TimeButton.Text = TimeOnText;
	LogButton = CMButton(AddItem(class'CMButton', LogText, LogHelp));
	if ( Root.bDebugMenu )
		AddSubMenu(DebugText, DebugHelp, class'CMDebugMenu');
}

function ItemClicked(CMItem Item)
{
	if ( Item == TimeButton )
	{
		bTimeDemo = !bTimeDemo;
		if ( bTimeDemo )
		{
			RunCommand("TIMEDEMO 1");
			TimeButton.Text = TimeOnText;
		}
		else
		{
			RunCommand("TIMEDEMO 0");
			TimeButton.Text = TimeOffText;
		}
	}
	else if ( Item == LogButton )
		RunCommand("SHOWLOG");
}

defaultproperties
{
	Title="TOOLS"
	DemoText="DEMOS"
	DemoHelp="Record a game or watch a recording."
	MusicText="MUSIC"
	MusicHelp="Choose the music you hear."
	AdminText="ADMIN"
	AdminHelp="Manage the server you are playing on."
	ModsText="MODS"
	ModsHelp="Menus of installed mods."
	TimeOnText="TIMEDEMO: ON"
	TimeOffText="TIMEDEMO: OFF"
	TimeHelp="Frame rate statistics on the screen."
	LogText="SHOW LOG"
	LogHelp="Open the log window of the game."
	DebugText="DEBUG MODE"
	DebugHelp="All settings of ClassicMenu.ini, applied at once."
}
