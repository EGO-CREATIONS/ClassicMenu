//=============================================================================
// CMPlayPage: game, language and network settings.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMPlayPage extends CMPage;

var localized string HandText;
var localized string HandHelp;
var localized string SwitchText;
var localized string SwitchHelp;
var localized string GoreText;
var localized string GoreHelp;
var localized string BobText;
var localized string BobHelp;
var localized string SpeedText;
var localized string SpeedHelp;
var localized string LogText;
var localized string LogHelp;
var localized string LanguageText;
var localized string LanguageHelp;
var localized string ConsoleText;
var localized string ConsoleHelp;
var localized string NetText;
var localized string NetHelp;
var localized string CustomText;
var localized string CustomHelp;
var localized string AdvancedText;
var localized string AdvancedHelp;
var localized string LeftText;
var localized string CenterText;
var localized string RightText;
var localized string HiddenText;
var localized string FullText;
var localized string ReducedText;
var localized string MinimalText;
var localized string OwnText;
var localized string OnText;
var localized string OffText;

var CMSpinEdit HandEdit, GoreEdit, LanguageEdit, ConsoleEdit, NetEdit;
var CMSlider BobSlider;
var CMNumberEdit SpeedEdit, CustomEdit;
var CMCheckBox LogBox, SwitchBox;
var CMButton AdvancedButton;
var string LanguageCode[32], ConsoleName[32];
var int LanguageCount, ConsoleCount;
var bool bCustomSpeed;

function Setup()
{
	AddLanguages();
	AddConsoles();
	HandEdit = AddSpin(HandText, HandHelp);
	HandEdit.AddOption(LeftText);
	HandEdit.AddOption(CenterText);
	HandEdit.AddOption(RightText);
	HandEdit.AddOption(HiddenText);
	SwitchBox = AddCheckBox(SwitchText, SwitchHelp, OnText, OffText);
	GoreEdit = AddSpin(GoreText, GoreHelp);
	GoreEdit.AddOption(FullText);
	GoreEdit.AddOption(ReducedText);
	GoreEdit.AddOption(MinimalText);
	BobSlider = AddSlider(BobText, BobHelp, 0, 0.032, 0.004);
	SpeedEdit = AddNumber(SpeedText, SpeedHelp, 50, 200, 5);
	SpeedEdit.Suffix = "%";
	LogBox = AddCheckBox(LogText, LogHelp, OnText, OffText);
	NetEdit = AddList(NetText, NetHelp, "2600 5000 10000 20000 50000");
	NetEdit.AddOption(OwnText);
	CustomEdit = AddNumber(CustomText, CustomHelp, 1000, 100000, 500);
	AdvancedButton = CMButton(AddItem(class'CMButton', AdvancedText, AdvancedHelp));
}

function AddLanguages()
{
	local string Code, Desc, Current;

	LanguageEdit = AddSpin(LanguageText, LanguageHelp);
	LanguageEdit.bNeedsConfirm = true;
	Current = class'Locale'.static.GetLanguage();
	foreach GetPlayer().IntDescIterator(string(class'Engine.Language'), Code, Desc)
	{
		if ( LanguageCount >= ArrayCount(LanguageCode) )
			break;
		if ( Desc == "" )
			Desc = class'Locale'.static.GetDisplayLanguage(Code);
		if ( Desc == "" )
			Desc = Code;
		LanguageCode[LanguageCount++] = Code;
		LanguageEdit.AddOption(Desc);
		if ( Code ~= Current )
		{
			LanguageEdit.Index = LanguageCount - 1;
			LanguageEdit.ActiveIndex = LanguageCount - 1;
		}
	}
	if ( LanguageCount == 0 )
		LanguageEdit.AddOption(Current);
}

function AddConsoles()
{
	local string Entry, Desc, PackageName, ShortName, Current;

	ConsoleEdit = AddSpin(ConsoleText, ConsoleHelp);
	ConsoleEdit.bNeedsConfirm = true;
	Current = string(Root.Class);
	foreach GetPlayer().IntDescIterator("Engine.Console", Entry, Desc)
	{
		if ( (ConsoleCount >= ArrayCount(ConsoleName)) || !Divide(Entry, ".", PackageName, ShortName) )
			continue;
		Desc = Localize(ShortName, "ClassCaption", PackageName);
		if ( Left(Desc, 2) == "<?" )
			Desc = Entry;
		ConsoleName[ConsoleCount++] = Entry;
		ConsoleEdit.AddOption(Desc);
		if ( Entry ~= Current )
		{
			ConsoleEdit.Index = ConsoleCount - 1;
			ConsoleEdit.ActiveIndex = ConsoleCount - 1;
		}
	}
	if ( ConsoleCount == 0 )
		ConsoleEdit.AddOption(Current);
}

function Refresh()
{
	local PlayerPawn P;
	local GameInfo Game;
	local int i, Speed;

	P = GetPlayer();
	if ( P.Handedness == 1 )
		HandEdit.Index = 0;
	else if ( P.Handedness == 0 )
		HandEdit.Index = 1;
	else if ( P.Handedness == -1 )
		HandEdit.Index = 2;
	else
		HandEdit.Index = 3;
	SwitchBox.bChecked = !P.bNeverAutoSwitch;
	if ( class'GameInfo'.default.bVeryLowGore )
		GoreEdit.Index = 2;
	else if ( class'GameInfo'.default.bLowGore )
		GoreEdit.Index = 1;
	else
		GoreEdit.Index = 0;
	BobSlider.Value = P.Bob;
	Game = P.Level.Game;
	SpeedEdit.bUnavailable = Game == None;
	if ( Game != None )
		SpeedEdit.SetNumber(int(Game.GameSpeed * 100 + 0.5));
	else
		SpeedEdit.ShowNumber();
	LogBox.bChecked = class'GameInfo'.default.bLocalLog;

	Speed = class'PlayerPawn'.default.NetSpeed;
	NetEdit.SelectNearest(Speed);
	// The last option stands for every other value.
	i = NetEdit.Index;
	if ( bCustomSpeed || ((Speed != 2600) && (Speed != 5000) && (Speed != 10000) && (Speed != 20000) && (Speed != 50000)) )
		i = 5;
	NetEdit.Index = i;
	CustomEdit.bUnavailable = i != 5;
	CustomEdit.SetNumber(Speed);
}

function ItemChanged(CMItem Item)
{
	local PlayerPawn P;
	local GameInfo Game;
	local bool bLow, bVeryLow;

	Super.ItemChanged(Item);
	P = GetPlayer();
	Game = P.Level.Game;

	if ( Item == HandEdit )
	{
		if ( HandEdit.Index == 0 )
			P.ChangeSetHand("Left");
		else if ( HandEdit.Index == 1 )
			P.ChangeSetHand("Center");
		else if ( HandEdit.Index == 2 )
			P.ChangeSetHand("Right");
		else
			P.ChangeSetHand("Hidden");
		// Also the choice which counts after loading a saved game.
		class'PlayerPawn'.default.Handedness = P.Handedness;
	}
	else if ( Item == SwitchBox )
	{
		// The setting is saved, the call tells the pawn (and the server).
		P.bNeverAutoSwitch = !SwitchBox.bChecked;
		P.NeverSwitchOnPickup(P.bNeverAutoSwitch);
	}
	else if ( Item == GoreEdit )
	{
		bLow = GoreEdit.Index > 0;
		bVeryLow = GoreEdit.Index == 2;
		class'GameInfo'.default.bLowGore = bLow;
		class'GameInfo'.default.bVeryLowGore = bVeryLow;
		if ( Game != None )
		{
			Game.bLowGore = bLow;
			Game.bVeryLowGore = bVeryLow;
		}
	}
	else if ( Item == BobSlider )
		P.UpdateBob(BobSlider.Value);
	else if ( (Item == SpeedEdit) && (Game != None) )
		Game.SetGameSpeed(SpeedEdit.Number / 100.0);
	else if ( Item == LogBox )
	{
		class'GameInfo'.default.bLocalLog = LogBox.bChecked;
		if ( Game != None )
			Game.bLocalLog = LogBox.bChecked;
	}
	else if ( Item == NetEdit )
	{
		bCustomSpeed = NetEdit.Index == 5;
		if ( !bCustomSpeed )
			RunCommand("NETSPEED "$NetEdit.GetValue());
	}
	else if ( Item == CustomEdit )
		RunCommand("NETSPEED "$CustomEdit.Number);
}

function ItemClicked(CMItem Item)
{
	if ( Item == AdvancedButton )
		RunCommand("PREFERENCES");
	else if ( (Item == LanguageEdit) && (LanguageCount > 0) && Confirmed(Item) )
	{
		class'Locale'.static.SetLanguage(LanguageCode[LanguageEdit.Index]);
		Restart();
	}
	else if ( (Item == ConsoleEdit) && (ConsoleCount > 0) && Confirmed(Item) )
	{
		RunCommand("SetGameConsole "$ConsoleName[ConsoleEdit.Index]);
		Restart();
	}
}

function SaveSettings()
{
	GetPlayer().SaveConfig();
	if ( GetPlayer().Level.Game != None )
		GetPlayer().Level.Game.SaveConfig();
	class'GameInfo'.static.StaticSaveConfig();
}

defaultproperties
{
	Title="Game"
	HandText="Weapon Hand"
	HandHelp="Where your weapon is shown."
	SwitchText="Weapon Auto Switch"
	SwitchHelp="Switches to a better weapon when you pick it up."
	GoreText="Gore Level"
	GoreHelp="How much blood and how many body parts you see."
	BobText="View Bob"
	BobHelp="How much the view moves while you walk."
	SpeedText="Game Speed"
	SpeedHelp="Speed of the running game. Only in your own games."
	LogText="Local Logging"
	LogHelp="Writes a statistics log of your games."
	LanguageText="Language"
	LanguageHelp="Choose with left and right, then press enter. The game restarts."
	ConsoleText="Console"
	ConsoleHelp="The console provides this menu. Another one replaces it. The game restarts."
	NetText="Net Speed"
	NetHelp="Speed of your connection in bytes per second."
	CustomText="Custom Net Speed"
	CustomHelp="Your own value, used with Custom."
	AdvancedText="Advanced Options"
	AdvancedHelp="Open the advanced preferences window."
	LeftText="Left"
	CenterText="Center"
	RightText="Right"
	HiddenText="Hidden"
	FullText="Full"
	ReducedText="Reduced"
	MinimalText="Minimal"
	OwnText="Custom"
	OnText="On"
	OffText="Off"
}
