//=============================================================================
// CMJoinPage: connect to a server by its address.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMJoinPage extends CMPage
	config(ClassicMenu);

var config string LastAddress;
var string SessionPassword;  // Also used by the server lists, never written to disk.

var localized string AddressText, AddressHelp;
var localized string PasswordText, PasswordHelp;
var localized string NetText, NetHelp;
var localized string ConnectText, ConnectHelp;

var CMEditBox AddressBox, PasswordBox;
var CMNumberEdit NetEdit;
var CMButton ConnectButton;

function Setup()
{
	AddressBox = AddEdit(AddressText, AddressHelp, LastAddress, 100);
	PasswordBox = AddEdit(PasswordText, PasswordHelp, class'CMJoinPage'.default.SessionPassword, 30);
	PasswordBox.bMasked = true;
	NetEdit = AddNumber(NetText, NetHelp, 1000, 100000, 500);
	NetEdit.SetNumber(class'PlayerPawn'.default.NetSpeed);
	ConnectButton = SetFootButton(ConnectText, ConnectHelp);
}

function ItemChanged(CMItem Item)
{
	Super.ItemChanged(Item);
	if ( Item == PasswordBox )
		class'CMJoinPage'.default.SessionPassword = PasswordBox.Value;
	if ( Item == NetEdit )
		RunCommand("NETSPEED "$NetEdit.Number);
}

function SaveSettings()
{
	LastAddress = AddressBox.Value;
	class'CMJoinPage'.default.LastAddress = LastAddress;
	SaveConfig();
}

function ItemClicked(CMItem Item)
{
	local PlayerPawn P;
	local string URL;

	if ( (Item != ConnectButton) || (AddressBox.Value == "") )
		return;
	P = GetPlayer();
	SaveSettings();
	URL = AddressBox.Value;
	if ( PasswordBox.Value != "" )
		URL = URL$"?password="$PasswordBox.Value;
	Root.Manager.RequestClose();
	P.ClientTravel(URL, TRAVEL_Absolute, false);
}

defaultproperties
{
	Title="Address"
	AddressText="Server Address"
	AddressHelp="Name or IP address of the server, with a port if needed."
	PasswordText="Password"
	PasswordHelp="Only for protected servers, also used by the server lists."
	NetText="Net Speed"
	NetHelp="Speed of your connection in bytes per second."
	ConnectText="Connect"
	ConnectHelp="Join the server."
}
