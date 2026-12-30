//=============================================================================
// CMStartPage: base of the pages which start a game.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMStartPage extends CMPage
	abstract;

var localized string StartText;
var localized string StartHelp;

var bool bSinglePlayerOnly;

// Closes the menu and travels to the new game with the player of the player setup.
function LaunchGame(string URL)
{
	local PlayerPawn P;
	local class<PlayerPawn> PlayerType;
	local string TypeName, SkinName, FaceName;

	P = GetPlayer();
	TypeName = class'PlayerPawn'.static.GetDefaultURL("Class", string(P.Class));
	SkinName = class'PlayerPawn'.static.GetDefaultURL("Skin");
	FaceName = class'PlayerPawn'.static.GetDefaultURL("Face");
	if ( bSinglePlayerOnly )
	{
		// Spectators and some characters cannot play alone.
		PlayerType = class<PlayerPawn>(DynamicLoadObject(TypeName, class'Class', true));
		if ( (PlayerType == None) || !PlayerType.default.bSinglePlayer )
		{
			TypeName = "UnrealShare.FemaleOne";
			SkinName = "";
			FaceName = "";
		}
	}
	P.SaveConfig();

	URL = URL$"?Class="$TypeName$"?Skin="$SkinName$"?Face="$FaceName
		$"?Name="$class'PlayerPawn'.static.GetDefaultURL("Name", "Player")
		$"?Team="$class'PlayerPawn'.static.GetDefaultURL("Team", "255")
		$"?Rate="$P.NetSpeed;
	Log("ClassicMenu start: "$URL);
	Root.Manager.RequestClose();
	P.ClientTravel(URL, TRAVEL_Absolute, false);
}

defaultproperties
{
	StartText="Start Game"
	StartHelp="Press enter to start."
}
