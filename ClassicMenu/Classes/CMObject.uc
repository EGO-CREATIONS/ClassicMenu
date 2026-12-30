//=============================================================================
// CMObject: common base of everything in this package.
// Spawned as hidden actors, so the engine removes them together with the level.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMObject extends Info
	abstract;

var CMConsole Root;

function Init(CMConsole InRoot)
{
	Root = InRoot;
}

function PlayerPawn GetPlayer()
{
	return Root.Viewport.Actor;
}

// True while a single player game is being played: not in the intro, in the
// scenes between or after the levels, in a match, or when the player is dead.
function bool CanSaveGame()
{
	local PlayerPawn P;
	local GameInfo G;

	P = GetPlayer();
	G = P.Level.Game;
	if ( (G == None) || (P.Level.NetMode != NM_Standalone) || (P.Health <= 0) )
		return false;
	if ( G.IsA('DeathMatchGame') || G.IsA('Intro') || G.IsA('EntryGameInfo') || G.IsA('EndGame')
		|| G.IsA('UPakTransitionInfo') || G.IsA('CreditsGame') )
		return false;
	// The HUD of the game has been set aside by the console.
	if ( (Root.SavedHud != None) && (Root.SavedHud.IsA('IntroNullHud') || Root.SavedHud.IsA('EndgameHud')
		|| Root.SavedHud.IsA('TransitionNullHUD')) )
		return false;
	return true;
}

function string RunCommand(string Command)
{
	return GetPlayer().ConsoleCommand(Command);
}

defaultproperties
{
	bHidden=True
	RemoteRole=ROLE_None
	bGameRelevant=True
}
