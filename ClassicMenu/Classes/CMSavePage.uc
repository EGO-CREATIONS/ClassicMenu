//=============================================================================
// CMSavePage: save the running game, new or over an old one.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMSavePage extends CMSlotPage;

var localized string CantSaveText;
var localized string CantSaveHelp;
var localized string NewSaveText;

function Setup()
{
	if ( !CanSaveGame() )
	{
		AddItem(class'CMButton', CantSaveText, CantSaveHelp);
		return;
	}
	AddSlot(FreeNumber(), NewSaveText, "", None);
	AddSaves(true);
}

// The lowest number not taken by a saved game.
function int FreeNumber()
{
	local GameInfo.SavedGameInfo Info;
	local int Number, Free;

	Free = 1;
	foreach class'GameInfo'.static.AllSavedGames(Info, Number)
		if ( Number == Free )
			Free++;
	return Free;
}

function ItemClicked(CMItem Item)
{
	local PlayerPawn P;
	local int Row;

	Row = SlotOf(Item);
	if ( (Row < 0) || !CanSaveGame() )
	{
		Root.Manager.Back();
		return;
	}
	P = GetPlayer();
	RecordSlot(Numbers[Row]);

	// The game is saved by the player after the menu has gone.
	P.ClientMessage(" ");
	P.bDelayedCommand = true;
	P.DelayedCommand = "SaveGame "$Numbers[Row];
	Root.Manager.RequestClose();
}

defaultproperties
{
	NewSaveText="New saved game..."
	CantSaveText="Saving is not possible now"
	CantSaveHelp="You can only save a single player game while you are alive."
	Title="Save Slots"
}
