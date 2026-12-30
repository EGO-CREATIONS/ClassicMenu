//=============================================================================
// CMServerPage: game type, map and rules of a server.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMServerPage extends CMBotMatchPage;

function bool Allowed(class<GameInfo> GameType)
{
	return ClassIsChildOf(GameType, class'DeathMatchGame') || ClassIsChildOf(GameType, class'CoopGame');
}

function ItemClicked(CMItem Item)
{
	local class<GameInfo> GameFound;
	local PlayerPawn P;
	local string URL, LanOption;

	if ( (Item != StartButton) || (MapItem.CurrentMap == "") )
		return;
	GameFound = class<GameInfo>(DynamicLoadObject(GameTypes[GameEdit.Index], class'Class', true));
	if ( GameFound == None )
		return;
	P = GetPlayer();
	SaveSettings();
	URL = MapItem.CurrentMap$"?Game="$GameTypes[GameEdit.Index]$"?Difficulty="$SkillEdit.Index;
	if ( class'CMMutatorsPage'.default.MutatorList != "" )
		URL = URL$"?Mutator="$class'CMMutatorsPage'.default.MutatorList;
	URL = URL$"?Listen";
	GameFound.static.ResetGame();
	Root.Manager.RequestClose();
	Log("ClassicMenu server: "$URL);
	if ( class'CMHostPage'.default.bDedicated )
	{
		if ( class'CMHostPage'.default.bLanPlay )
			LanOption = " -lanplay";
		P.ConsoleCommand("RELAUNCH "$URL$LanOption$" -server log="$GameFound.default.ServerLogName);
	}
	else
		P.ClientTravel(URL, TRAVEL_Absolute, false);
}

defaultproperties
{
	Title="Match"
	StartText="Start Server"
	StartHelp="Start the server with these settings."
}
