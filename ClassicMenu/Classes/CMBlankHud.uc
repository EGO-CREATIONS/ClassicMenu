//=============================================================================
// CMBlankHud: draws nothing. Used while the menu is open.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMBlankHud extends HUD;

// Tells the console that messages are taken care of, so none are drawn.
simulated function bool DisplayMessages(canvas Canvas)
{
	return true;
}

defaultproperties
{
	bGameRelevant=True
	RemoteRole=ROLE_None
}
