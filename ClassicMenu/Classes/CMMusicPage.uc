//=============================================================================
// CMMusicPage: plays any music of the game.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMMusicPage extends CMNamePage;

var CMButton LevelButton, StopButton;
var localized string LevelText;
var localized string LevelHelp;
var localized string StopText;
var localized string StopHelp;
var localized string PlayHelp;
var localized string FailText;

function Setup()
{
	LevelButton = CMButton(AddItem(class'CMButton', LevelText, LevelHelp));
	StopButton = CMButton(AddItem(class'CMButton', StopText, StopHelp));
}

// All .umx files, sorted and without doubles.
function Collect()
{
	local string Found;
	local int i, j, N;

	foreach AllFiles("umx", "", Found)
	{
		if ( Right(Found, 4) ~= ".umx" )
			Found = Left(Found, Len(Found) - 4);
		N = Array_Size(Names);
		for ( i=0; i<N; i++ )
			if ( Caps(Names[i]) >= Caps(Found) )
				break;
		if ( (i < N) && (Names[i] ~= Found) )
			continue;
		Array_Size(Names, N + 1);
		for ( j=N; j>i; j-- )
			Names[j] = Names[j - 1];
		Names[i] = Found;
	}
}

function string NameHelp(int Index)
{
	return PlayHelp;
}

function NameClicked(CMNameItem Item)
{
	local array<Object> Found;
	local Music Song;
	local PlayerPawn P;

	if ( LoadPackageContents(Names[Item.Index], class'Music', Found) && (Array_Size(Found) > 0) )
		Song = Music(Found[0]);
	if ( Song == None )
	{
		Item.HelpText = FailText;
		return;
	}
	P = GetPlayer();
	P.ClientSetMusic(Song, 0, 255, MTRAN_Instant);
}

function ItemClicked(CMItem Item)
{
	local PlayerPawn P;

	P = GetPlayer();
	if ( Item == LevelButton )
		P.ClientSetMusic(P.Level.Song, P.Level.SongSection, 255, MTRAN_Fade);
	else if ( Item == StopButton )
		P.ClientSetMusic(None, 0, 255, MTRAN_Instant);
	else
		Super.ItemClicked(Item);
}

defaultproperties
{
	Title="Music"
	LevelText="Level Music"
	LevelHelp="Play the music of the level again."
	StopText="Stop Music"
	StopHelp="Turn the music off."
	PlayHelp="Play this piece."
	FailText="No music in this package."
}
