//=============================================================================
// CMNewGamePage: options of a single player game.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMNewGamePage extends CMStartPage
	config(ClassicMenu);

var config bool bUseMutators, bClassicMode, bMirrorMode;
var config int LastSkill;
var config string LastCampaign;

var localized string CampaignText;
var localized string CampaignHelp;
var localized string UnrealText;
var localized string DifficultyText;
var localized string DifficultyHelp;
var localized string EasyText;
var localized string MediumText;
var localized string HardText;
var localized string UnrealSkillText;
var localized string ExtremeText, NightmareText, UltraText;
var localized string SkillHelps[7];
var localized string MutatorsText, MutatorsHelp;
var localized string ClassicModeText, ClassicModeHelp;
var localized string MirrorText, MirrorHelp;
var localized string SpeedText;
var localized string SpeedHelp;
var localized string GoreText;
var localized string GoreHelp;
var localized string OnText;
var localized string OffText;

var CMSpinEdit CampaignEdit, DifficultyEdit;
var CMSlider SpeedSlider;
var CMCheckBox GoreBox, MutatorsBox, ClassicBox, MirrorBox;
var CMButton StartButton;
var string StartMaps[16], CampaignTypes[16];

function AddCampaign(string TypeName, string StartMap, string Caption)
{
	if ( CampaignEdit.OptionCount >= ArrayCount(StartMaps) )
		return;
	CampaignTypes[CampaignEdit.OptionCount] = TypeName;
	StartMaps[CampaignEdit.OptionCount] = StartMap;
	if ( TypeName ~= LastCampaign )
		CampaignEdit.Index = CampaignEdit.OptionCount;
	CampaignEdit.AddOption(Caption);
}

// The installed games describe themselves as "start map;picture;name".
function AddCampaigns()
{
	local string Entry, Desc, Map;
	local int p;

	foreach GetPlayer().IntDescIterator(string(class'SinglePlayer'), Entry, Desc)
	{
		p = InStr(Desc, ";");
		if ( p == -1 )
			continue;
		Map = Left(Desc, p);
		Desc = Mid(Desc, p + 1);
		p = InStr(Desc, ";");
		if ( p != -1 )
			Desc = Mid(Desc, p + 1);
		AddCampaign(Entry, Map, Desc);
	}
	if ( CampaignEdit.OptionCount == 0 )
		AddCampaign("UnrealShare.SinglePlayer", class'SinglePlayer'.default.StartMap, UnrealText);
}

function Setup()
{
	local PlayerPawn P;

	P = GetPlayer();
	CampaignEdit = AddSpin(CampaignText, CampaignHelp);
	AddCampaigns();

	DifficultyEdit = AddSpin(DifficultyText, DifficultyHelp);
	DifficultyEdit.AddOption(EasyText);
	DifficultyEdit.AddOption(MediumText);
	DifficultyEdit.AddOption(HardText);
	DifficultyEdit.AddOption(UnrealSkillText);
	DifficultyEdit.AddOption(ExtremeText);
	DifficultyEdit.AddOption(NightmareText);
	DifficultyEdit.AddOption(UltraText);
	DifficultyEdit.Index = Clamp(LastSkill, 0, 6);

	bSinglePlayerOnly = true;

	SpeedSlider = AddSlider(SpeedText, SpeedHelp, 0.5, 2.0, 0.1);
	SpeedSlider.Value = 1.0;
	if ( P.Level.Game != None )
	{
		if ( P.Level.Game.IsA('SinglePlayer') )
			DifficultyEdit.Index = Clamp(P.Level.Game.Difficulty, 0, 6);
		SpeedSlider.Value = P.Level.Game.GameSpeed;
	}
	if ( class'UnrealGameOptionsMenu'.default.bCanModifyGore )
	{
		GoreBox = AddCheckBox(GoreText, GoreHelp, OnText, OffText);
		GoreBox.bChecked = class'SinglePlayer'.default.bLowGore;
	}
	MutatorsBox = AddCheckBox(MutatorsText, MutatorsHelp, OnText, OffText);
	MutatorsBox.bChecked = bUseMutators;
	ClassicBox = AddCheckBox(ClassicModeText, ClassicModeHelp, OnText, OffText);
	ClassicBox.bChecked = bClassicMode;
	MirrorBox = AddCheckBox(MirrorText, MirrorHelp, OnText, OffText);
	MirrorBox.bChecked = bMirrorMode;
	DifficultyEdit.HelpText = SkillHelps[DifficultyEdit.Index];
	StartButton = SetFootButton(StartText, StartHelp);
}

function ItemChanged(CMItem Item)
{
	local PlayerPawn P;

	Super.ItemChanged(Item);
	P = GetPlayer();
	ClearPending();
	DifficultyEdit.HelpText = SkillHelps[DifficultyEdit.Index];
	if ( (Item == SpeedSlider) && (P.Level.Game != None) )
		P.Level.Game.SetGameSpeed(SpeedSlider.Value);
	else if ( (GoreBox != None) && (Item == GoreBox) )
	{
		class'SinglePlayer'.default.bLowGore = GoreBox.bChecked;
		if ( P.Level.Game != None )
		{
			P.Level.Game.bLowGore = GoreBox.bChecked;
			P.Level.Game.SaveConfig();
		}
	}
}

function SaveSettings()
{
	GetPlayer().UpdateURL("GameSpeed", string(SpeedSlider.Value), false);
	bUseMutators = MutatorsBox.bChecked;
	bClassicMode = ClassicBox.bChecked;
	bMirrorMode = MirrorBox.bChecked;
	LastSkill = DifficultyEdit.Index;
	if ( CampaignEdit.OptionCount > 0 )
		LastCampaign = CampaignTypes[CampaignEdit.Index];
	// The next window of this session starts with the same choices.
	class'CMNewGamePage'.default.bUseMutators = bUseMutators;
	class'CMNewGamePage'.default.bClassicMode = bClassicMode;
	class'CMNewGamePage'.default.bMirrorMode = bMirrorMode;
	class'CMNewGamePage'.default.LastSkill = LastSkill;
	class'CMNewGamePage'.default.LastCampaign = LastCampaign;
	SaveConfig();
}

function ItemClicked(CMItem Item)
{
	local string URL;

	if ( (Item != StartButton) || (CampaignEdit.OptionCount == 0) )
		return;
	// The hardest settings ask once more.
	if ( (DifficultyEdit.Index > 3) && !Confirmed(StartButton) )
		return;
	SaveSettings();
	GetPlayer().UpdateURL("Game", "", false);
	URL = StartMaps[CampaignEdit.Index]$"?Difficulty="$DifficultyEdit.Index$"?GameSpeed="$SpeedSlider.Value;
	if ( !(CampaignTypes[CampaignEdit.Index] ~= "Game.Game") )
		URL = URL$"?Game="$CampaignTypes[CampaignEdit.Index];
	if ( bUseMutators && (class'CMMutatorsPage'.default.MutatorList != "") )
		URL = URL$"?Mutator="$class'CMMutatorsPage'.default.MutatorList;
	URL = URL$"?ClassicMode="$string(bClassicMode);
	if ( bMirrorMode )
		URL = URL$"?MirrorMode=1";
	LaunchGame(URL);
}

// The question stays while the start button is used.
function CheckPending()
{
	if ( PendingItem != StartButton )
		Super.CheckPending();
}

defaultproperties
{
	CampaignText="Game"
	CampaignHelp="Which game to play."
	UnrealText="Unreal"
	DifficultyText="Difficulty"
	DifficultyHelp="How hard the enemies fight."
	EasyText="Easy"
	MediumText="Medium"
	HardText="Hard"
	UnrealSkillText="Unreal"
	ExtremeText="Extreme"
	NightmareText="Nightmare"
	UltraText="Ultra-Unreal"
	SkillHelps(0)="Tourist mode."
	SkillHelps(1)="Ready for some action!"
	SkillHelps(2)="Not for the faint of heart."
	SkillHelps(3)="Death wish."
	SkillHelps(4)="For players who want an extra difficulty."
	SkillHelps(5)="For the hardcore gamers."
	SkillHelps(6)="Far beyond the standard settings."
	MutatorsText="Use Mutators"
	MutatorsHelp="Play with the mutators chosen on their page."
	ClassicModeText="Classic Balance"
	ClassicModeHelp="The game balance of the original release."
	MirrorText="Mirror Mode"
	MirrorHelp="Play the levels mirrored."
	ConfirmText="Very hard! Press again"
	LastSkill=1
	SpeedText="Game Speed"
	SpeedHelp="Adjust the speed at which time passes in the game."
	GoreText="Reduced Gore"
	GoreHelp="Reduces the gore in the game."
	OnText="On"
	OffText="Off"
	Title="Game Options"
}
