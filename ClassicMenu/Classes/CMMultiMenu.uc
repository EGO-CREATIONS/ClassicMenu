//=============================================================================
// CMMultiMenu: player setup, joining and hosting games.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMMultiMenu extends CMListMenu;

var localized string PlayerText, PlayerHelp;
var localized string JoinText, JoinHelp;
var localized string ServerText, ServerHelp;
var localized string DisconnectText, DisconnectHelp;
var localized string ReconnectText, ReconnectHelp;

var CMButton DisconnectButton, ReconnectButton;

function Setup()
{
	local PlayerPawn P;

	P = GetPlayer();
	AddSubMenu(PlayerText, PlayerHelp, class'CMPlayerMenu');
	AddSubMenu(JoinText, JoinHelp, class'CMJoinMenu');
	AddSubMenu(ServerText, ServerHelp, class'CMServerMenu');
	if ( P.Level.NetMode == NM_Client )
		DisconnectButton = CMButton(AddItem(class'CMButton', DisconnectText, DisconnectHelp));
	if ( (P.Level.NetMode == NM_Client) || (P.Level == P.GetEntryLevel()) )
		ReconnectButton = CMButton(AddItem(class'CMButton', ReconnectText, ReconnectHelp));
}

function ItemClicked(CMItem Item)
{
	local PlayerPawn P;

	P = GetPlayer();
	Root.Manager.RequestClose();
	if ( Item == DisconnectButton )
		P.ConsoleCommand("disconnect");
	else if ( Item == ReconnectButton )
	{
		if ( P.Level.NetMode == NM_Client )
			P.ConsoleCommand("disconnect");
		P.ConsoleCommand("reconnect");
	}
}

defaultproperties
{
	Title="MULTIPLAYER"
	PlayerText="PLAYER SETUP"
	PlayerHelp="Change your name, team and appearance."
	JoinText="JOIN GAME"
	JoinHelp="Find a server or connect by its address."
	ServerText="START SERVER"
	ServerHelp="Host a game for other players."
	DisconnectText="DISCONNECT"
	DisconnectHelp="Leave the server."
	ReconnectText="RECONNECT"
	ReconnectHelp="Connect to the last server again."
}
