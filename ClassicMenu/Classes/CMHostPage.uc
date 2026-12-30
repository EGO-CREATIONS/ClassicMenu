//=============================================================================
// CMHostPage: information about a server and how it runs.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMHostPage extends CMPage
	config(ClassicMenu);

var config bool bDedicated, bLanPlay;

var localized string ServerNameText, ServerNameHelp;
var localized string AdminNameText, AdminNameHelp;
var localized string AdminMailText, AdminMailHelp;
var localized string MotdText, MotdHelp;
var localized string DedicatedText, DedicatedHelp;
var localized string LanText, LanHelp;
var localized string UplinkText, UplinkHelp;
var localized string StatsText, StatsHelp;
var localized string OnText, OffText;

var CMEditBox ServerNameBox, AdminNameBox, AdminMailBox, Motd1Box, Motd2Box, Motd3Box, Motd4Box;
var CMCheckBox DedicatedBox, LanBox, UplinkBox, StatsBox;

function Setup()
{
	ServerNameBox = AddEdit(ServerNameText, ServerNameHelp, class'GameReplicationInfo'.default.ServerName, 60);
	AdminNameBox = AddEdit(AdminNameText, AdminNameHelp, class'GameReplicationInfo'.default.AdminName, 30);
	AdminMailBox = AddEdit(AdminMailText, AdminMailHelp, class'GameReplicationInfo'.default.AdminEmail, 60);
	Motd1Box = AddEdit(MotdText@"1", MotdHelp, class'GameReplicationInfo'.default.MOTDLine1, 80);
	Motd2Box = AddEdit(MotdText@"2", MotdHelp, class'GameReplicationInfo'.default.MOTDLine2, 80);
	Motd3Box = AddEdit(MotdText@"3", MotdHelp, class'GameReplicationInfo'.default.MOTDLine3, 80);
	Motd4Box = AddEdit(MotdText@"4", MotdHelp, class'GameReplicationInfo'.default.MOTDLine4, 80);
	DedicatedBox = AddCheckBox(DedicatedText, DedicatedHelp, OnText, OffText);
	DedicatedBox.bChecked = bDedicated;
	LanBox = AddCheckBox(LanText, LanHelp, OnText, OffText);
	LanBox.bChecked = bLanPlay;
	UplinkBox = AddCheckBox(UplinkText, UplinkHelp, OnText, OffText);
	UplinkBox.bChecked = bool(RunCommand("get IpServer.UdpServerUplink DoUplink"));
	StatsBox = AddCheckBox(StatsText, StatsHelp, OnText, OffText);
	StatsBox.bChecked = class'GameInfo'.default.bWorldLog;
}

function ItemChanged(CMItem Item)
{
	local class<Actor> Uplink;

	Super.ItemChanged(Item);
	if ( (Item == DedicatedBox) || (Item == LanBox) )
	{
		class'CMHostPage'.default.bDedicated = DedicatedBox.bChecked;
		class'CMHostPage'.default.bLanPlay = LanBox.bChecked;
		class'CMHostPage'.static.StaticSaveConfig();
	}
	else if ( Item == UplinkBox )
	{
		Uplink = class<Actor>(DynamicLoadObject("IpServer.UdpServerUplink", class'Class', true));
		RunCommand("set IpServer.UdpServerUplink DoUplink"@UplinkBox.bChecked);
		if ( Uplink != None )
			Uplink.static.StaticSaveConfig();
	}
	else if ( Item == StatsBox )
	{
		class'GameInfo'.default.bWorldLog = StatsBox.bChecked;
		class'GameInfo'.static.StaticSaveConfig();
	}
	else
	{
		class'GameReplicationInfo'.default.ServerName = ServerNameBox.Value;
		class'GameReplicationInfo'.default.AdminName = AdminNameBox.Value;
		class'GameReplicationInfo'.default.AdminEmail = AdminMailBox.Value;
		class'GameReplicationInfo'.default.MOTDLine1 = Motd1Box.Value;
		class'GameReplicationInfo'.default.MOTDLine2 = Motd2Box.Value;
		class'GameReplicationInfo'.default.MOTDLine3 = Motd3Box.Value;
		class'GameReplicationInfo'.default.MOTDLine4 = Motd4Box.Value;
		class'GameReplicationInfo'.static.StaticSaveConfig();
	}
}

defaultproperties
{
	Title="Server"
	ServerNameText="Server Name"
	ServerNameHelp="Name shown in server lists."
	AdminNameText="Admin Name"
	AdminNameHelp="Name of the person who runs the server."
	AdminMailText="Admin E-Mail"
	AdminMailHelp="Contact address of the admin."
	MotdText="Message"
	MotdHelp="Message of the day, shown to players who join."
	DedicatedText="Dedicated Server"
	DedicatedHelp="The game restarts as a server without playing on it."
	LanText="LAN Play"
	LanHelp="Optimizes a dedicated server for a local network."
	UplinkText="Advertise Server"
	UplinkHelp="Lists the server on the internet."
	StatsText="ngWorldStats"
	StatsHelp="Sends statistics of the games to ngWorldStats."
	OnText="On"
	OffText="Off"
}
