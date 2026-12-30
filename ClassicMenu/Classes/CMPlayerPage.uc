//=============================================================================
// CMPlayerPage: name, team and appearance of the player.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMPlayerPage extends CMPage;

var localized string NameText, NameHelp;
var localized string CharacterText, CharacterHelp;
var localized string SkinText, SkinHelp;
var localized string FaceText, FaceHelp;
var localized string TeamText, TeamHelp;
var localized string NoTeamText, RedText, BlueText, GreenText, GoldText;
var localized string SpectatorText, SpectatorHelp;
var localized string OnText, OffText;

var CMEditBox NameBox;
var CMSpinEdit TeamEdit;
var CMCheckBox SpectatorBox;
var CMMeshActor Figure;
var string ModelKey;         // What the model shows.
var float Turn;

var CMSpinEdit CharacterEdit, SkinEdit, FaceEdit;
var string PlayerTypes[64], SkinNames[64], FaceNames[64];

var UnrealUserManager Users;  // Player settings of the game.
var array<PlayerClassManager> Managers;

function AddCharacterItems()
{
	local class<PlayerPawn> PlayerType;
	local PlayerClassManager M;
	local string Entry, Wanted, Caption;
	local int i;

	CharacterEdit = AddSpin(CharacterText, CharacterHelp);
	SkinEdit = AddSpin(SkinText, SkinHelp);
	FaceEdit = AddSpin(FaceText, FaceHelp);

	Users = class'UnrealUserManager'.static.GetManager();
	Users.Refresh();
	foreach GetPlayer().AllActors(class'PlayerClassManager', M)
		Managers.Add(M);
	Users.GetMeshList(Managers);

	// The choice is shared with the player setup of the game.
	Wanted = Users.GetCurrentClass();
	if ( Wanted == "" )
		Wanted = string(GetPlayer().Class);

	for ( i=0; (i<Users.MeshList.Size()) && (CharacterEdit.OptionCount<64); i++ )
	{
		Entry = Users.MeshList[i].Value;
		PlayerType = class<PlayerPawn>(DynamicLoadObject(Entry, class'Class', true));
		if ( PlayerType == None )
			continue;
		Caption = Users.MeshList[i].Desc;
		if ( Caption == "" )
			Caption = Entry;
		PlayerTypes[CharacterEdit.OptionCount] = Entry;
		if ( Entry ~= Wanted )
			CharacterEdit.Index = CharacterEdit.OptionCount;
		CharacterEdit.AddOption(Caption);
	}
	FillSkins();
}

function class<PlayerPawn> ChosenType()
{
	if ( CharacterEdit.OptionCount == 0 )
		return GetPlayer().Class;
	return class<PlayerPawn>(DynamicLoadObject(PlayerTypes[CharacterEdit.Index], class'Class', true));
}

function FillSkins()
{
	local class<PlayerPawn> PlayerType;
	local string Preferred;
	local int i;

	SkinEdit.Clear();
	PlayerType = ChosenType();
	if ( PlayerType != None )
	{
		Users.GetMeshSkins(PlayerType, Managers);
		Preferred = Users.GetCurrentSkin();
		for ( i=0; (i<Users.SkinList.Size()) && (SkinEdit.OptionCount<64); i++ )
		{
			SkinNames[SkinEdit.OptionCount] = Users.SkinList[i].Value;
			if ( Users.SkinList[i].Value ~= Preferred )
				SkinEdit.Index = SkinEdit.OptionCount;
			SkinEdit.AddOption(Users.SkinList[i].Desc);
		}
	}
	FillFaces();
}

// Only characters with several skin parts have faces.
function FillFaces()
{
	local class<PlayerPawn> PlayerType;
	local string Preferred;
	local int i;

	FaceEdit.Clear();
	PlayerType = ChosenType();
	if ( (PlayerType != None) && (SkinEdit.OptionCount > 0) )
	{
		Users.GetMeshFaces(PlayerType, SkinNames[SkinEdit.Index], Managers);
		Preferred = Users.GetCurrentFace();
		for ( i=0; (i<Users.FaceList.Size()) && (FaceEdit.OptionCount<64); i++ )
		{
			FaceNames[FaceEdit.OptionCount] = Users.FaceList[i].Value;
			if ( Users.FaceList[i].Value ~= Preferred )
				FaceEdit.Index = FaceEdit.OptionCount;
			FaceEdit.AddOption(Users.FaceList[i].Desc);
		}
	}
	if ( FaceEdit.OptionCount == 0 )
		FaceEdit.AddOption("-");
}

// Saved at once: a game can be started from another page of the window.
function ItemChanged(CMItem Item)
{
	Super.ItemChanged(Item);
	if ( Item == CharacterEdit )
		FillSkins();
	else if ( Item == SkinEdit )
		FillFaces();
	SaveSettings();
}

function Setup()
{
	local int Team;

	NameBox = AddEdit(NameText, NameHelp, class'PlayerPawn'.static.GetDefaultURL("Name", "Player"), 20);
	TeamEdit = AddSpin(TeamText, TeamHelp);
	TeamEdit.AddOption(NoTeamText);
	TeamEdit.AddOption(RedText);
	TeamEdit.AddOption(BlueText);
	TeamEdit.AddOption(GreenText);
	TeamEdit.AddOption(GoldText);
	Team = int(class'PlayerPawn'.static.GetDefaultURL("Team", "255"));
	if ( (Team >= 0) && (Team < 4) )
		TeamEdit.Index = Team + 1;
	AddCharacterItems();
	SpectatorBox = AddCheckBox(SpectatorText, SpectatorHelp, OnText, OffText);
	SpectatorBox.bChecked = class'PlayerPawn'.static.GetDefaultURL("Class") ~= "UnrealShare.UnrealSpectator";
}

function int ChosenTeam()
{
	if ( TeamEdit.Index == 0 )
		return 255;
	return TeamEdit.Index - 1;
}

function SaveSettings()
{
	local string PlayerName, TypeName, SkinName, FaceName;

	PlayerName = NameBox.Value;
	if ( PlayerName == "" )
		PlayerName = "Player";
	if ( CharacterEdit.OptionCount > 0 )
		TypeName = PlayerTypes[CharacterEdit.Index];
	else
		TypeName = string(GetPlayer().Class);
	if ( SkinEdit.OptionCount > 0 )
		SkinName = SkinNames[SkinEdit.Index];
	if ( FaceEdit.GetValue() != "-" )
		FaceName = FaceNames[FaceEdit.Index];
	Users.Save(PlayerName, TypeName, SkinName, FaceName, byte(ChosenTeam()), SpectatorBox.bChecked);
	GetPlayer().SaveConfig();
}

function Update(float Delta)
{
	Super.Update(Delta);
	Turn = (Turn + Delta * 4000) % 65536;
}

// Next to the preview the text box is as wide as the other controls.
function float EditWidth()
{
	return 0;
}

function float DetailWidth(Canvas C)
{
	return 180;
}

function float DetailHeight(Canvas C)
{
	return 240;
}

// Gives the model the chosen character.
function ShowModel()
{
	local class<PlayerPawn> PlayerType;
	local string SkinName, FaceName, Key;

	if ( (Figure == None) || Figure.bDeleteMe )
	{
		Figure = GetPlayer().Spawn(class'CMMeshActor');
		ModelKey = "";
	}
	if ( Figure == None )
		return;
	if ( SkinEdit.OptionCount > 0 )
		SkinName = SkinNames[SkinEdit.Index];
	if ( FaceEdit.GetValue() != "-" )
		FaceName = FaceNames[FaceEdit.Index];
	PlayerType = ChosenType();
	if ( PlayerType == None )
		return;
	Key = string(PlayerType)$SkinName$FaceName$TeamEdit.Index;
	if ( Key == ModelKey )
		return;
	ModelKey = Key;
	Figure.Mesh = PlayerType.default.Mesh;
	PlayerType.static.SetMultiSkin(Figure, SkinName, FaceName, byte(ChosenTeam()));
	if ( Figure.HasAnim('Breath1') )
		Figure.LoopAnim('Breath1', 0.5);
	else if ( Figure.HasAnim('Breath') )
		Figure.LoopAnim('Breath', 0.5);
}

function DrawDetails(Canvas C, float X, float Y, float W, float H)
{
	local PlayerPawn P;
	local float OldView;
	local vector Spot;
	local rotator Facing;

	ShowModel();
	if ( (Figure == None) || (Figure.Mesh == None) )
		return;
	Root.Skin.DrawOutline(C, X, Y, W, H, Root.Skin.FrameColor);
	P = GetPlayer();
	OldView = P.FOVAngle;
	P.FOVAngle = 30;
	Spot.X = 4 / Tan(30 * Pi / 360);
	Facing.Yaw = 32768 + int(Turn);
	Figure.SetLocation(Spot);
	Figure.SetRotation(Facing);
	C.Style = 1;
	C.DrawClippedActor(Figure, false, W, H, X, Y, true);
	P.FOVAngle = OldView;
}

function Dispose()
{
	if ( Figure != None )
		Figure.Destroy();
	Super.Dispose();
}

defaultproperties
{
	Title="Player Setup"
	CharacterText="Character"
	CharacterHelp="Who you play."
	SkinText="Skin"
	SkinHelp="How your character looks."
	FaceText="Face"
	FaceHelp="Face of your character, where it has several."
	NameText="Name"
	NameHelp="Your name in the game."
	TeamText="Team"
	TeamHelp="Your team in team games."
	NoTeamText="None"
	RedText="Red"
	BlueText="Blue"
	GreenText="Green"
	GoldText="Gold"
	SpectatorText="Spectator"
	SpectatorHelp="Watch games without playing."
	OnText="On"
	OffText="Off"
}
