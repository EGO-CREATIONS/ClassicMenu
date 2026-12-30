//=============================================================================
// CMLoadPage: restart the level or load a saved game.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMLoadPage extends CMSlotPage;

var localized string RestartText;
var localized string RestartHelp;
var localized string NoSavesText;
var localized string NoSavesHelp;

var CMButton RestartButton;

function Setup()
{
	AddSaves(false);
	if ( SlotCount == 0 )
		AddItem(class'CMButton', NoSavesText, NoSavesHelp);
	RestartButton = SetFootButton(RestartText, RestartHelp@GetPlayer().Level.Title);
}

function ItemClicked(CMItem Item)
{
	local PlayerPawn P;
	local int Row;

	P = GetPlayer();
	if ( Item == RestartButton )
	{
		Root.Manager.RequestClose();
		P.RestartLevel();
		return;
	}
	Row = SlotOf(Item);
	if ( Row < 0 )
		return;
	Root.Manager.RequestClose();
	P.ClientMessage("");
	if ( P.Level.NetMode == NM_ListenServer )
		P.Level.ServerTravel("?load="$Numbers[Row], false);
	else
		P.ClientTravel("?load="$Numbers[Row], TRAVEL_Absolute, false);
}

defaultproperties
{
	NoSavesText="No saved games"
	NoSavesHelp="Save a game first."
	RestartText="Restart Level"
	RestartHelp="Start the current level again:"
	Title="Saved Games"
}
