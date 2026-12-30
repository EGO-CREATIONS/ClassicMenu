//=============================================================================
// CMBotMatchPage: settings of a match against bots.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMBotMatchPage extends CMStartPage;

var localized string GameText;
var localized string GameHelp;
var localized string MapText;
var localized string MapHelp;
var localized string BotsText;
var localized string BotsHelp;
var localized string SkillText;
var localized string SkillHelp;
var localized string EasyText;
var localized string MediumText;
var localized string HardText;
var localized string UnrealSkillText;
var localized string AdjustText;
var localized string AdjustHelp;
var localized string OrderText;
var localized string OrderHelp;
var localized string FragText;
var localized string FragHelp;
var localized string TimeText;
var localized string TimeHelp;
var localized string NoLimitText;
var localized string PlayersText;
var localized string PlayersHelp;
var localized string StayText;
var localized string StayHelp;
var localized string StyleText;
var localized string StyleHelp;
var localized string ClassicText;
var localized string HardcoreText;
var localized string TurboText;
var localized string MessageText;
var localized string MessageHelp;
var localized string WeaponText;
var localized string FireText;
var localized string FireHelp;
var localized string OnText;
var localized string OffText;

var CMSpinEdit GameEdit, SkillEdit, StyleEdit, MessageEdit;
var CMMapSelect MapItem;
var CMNumberEdit BotsEdit, FragEdit, TimeEdit, PlayersEdit, FireEdit;
var CMCheckBox AdjustBox, OrderBox, StayBox;
var CMButton StartButton;

var string GameTypes[32];
var DeathMatchGame Rules;    // Holds the settings of the chosen game type.
var BotInfo Bots;
var bool bOwnRules, bOwnBots;

// Which game types the page offers.
function bool Allowed(class<GameInfo> GameType)
{
	return ClassIsChildOf(GameType, class'DeathMatchGame');
}

function Setup()
{
	local class<GameInfo> Found;
	local string Entry, Wanted;
	local int i;

	GameEdit = AddSpin(GameText, GameHelp);
	// Game type and map are shared with the server menu of the game.
	Wanted = class'UnrealServerMenu'.default.GameType;
	Entry = GetNextInt("GameInfo", 0);
	while ( (Entry != "") && (i < 128) && (GameEdit.OptionCount < 32) )
	{
		Found = class<GameInfo>(DynamicLoadObject(Entry, class'Class', true));
		if ( (Found != None) && Allowed(Found) )
		{
			GameTypes[GameEdit.OptionCount] = Entry;
			if ( Entry ~= Wanted )
				GameEdit.Index = GameEdit.OptionCount;
			GameEdit.AddOption(Found.Default.GameName);
		}
		i++;
		Entry = GetNextInt("GameInfo", i);
	}
	if ( GameEdit.OptionCount == 0 )
	{
		GameTypes[0] = "UnrealShare.DeathMatchGame";
		GameEdit.AddOption(class'DeathMatchGame'.default.GameName);
	}

	MapItem = CMMapSelect(AddItem(class'CMMapSelect', MapText, MapHelp));
	StartButton = SetFootButton(StartText, StartHelp);

	BotsEdit = AddNumber(BotsText, BotsHelp, 0, 15, 1);
	SkillEdit = AddSpin(SkillText, SkillHelp);
	SkillEdit.AddOption(EasyText);
	SkillEdit.AddOption(MediumText);
	SkillEdit.AddOption(HardText);
	SkillEdit.AddOption(UnrealSkillText);
	AdjustBox = AddCheckBox(AdjustText, AdjustHelp, OnText, OffText);
	OrderBox = AddCheckBox(OrderText, OrderHelp, OnText, OffText);
	FragEdit = AddNumber(FragText, FragHelp, 0, 200, 5);
	FragEdit.ZeroText = NoLimitText;
	TimeEdit = AddNumber(TimeText, TimeHelp, 0, 120, 5);
	TimeEdit.ZeroText = NoLimitText;
	PlayersEdit = AddNumber(PlayersText, PlayersHelp, 1, 16, 1);
	StayBox = AddCheckBox(StayText, StayHelp, OnText, OffText);
	StyleEdit = AddSpin(StyleText, StyleHelp);
	StyleEdit.AddOption(ClassicText);
	StyleEdit.AddOption(HardcoreText);
	StyleEdit.AddOption(TurboText);
	MessageEdit = AddSpin(MessageText, MessageHelp);
	MessageEdit.AddOption(ClassicText);
	MessageEdit.AddOption(WeaponText);
	FireEdit = AddNumber(FireText, FireHelp, 0, 100, 10);
	FireEdit.Suffix = "%";

	LoadRules(class'UnrealServerMenu'.default.Map);
}

function ReleaseRules()
{
	if ( bOwnBots && (Bots != None) )
		Bots.Destroy();
	if ( bOwnRules && (Rules != None) )
		Rules.Destroy();
	Bots = None;
	Rules = None;
	bOwnBots = false;
	bOwnRules = false;
}

// Reads the settings of the chosen game type, like the original menu does.
function LoadRules(string WantedMap)
{
	local class<GameInfo> GameFound;
	local class<DeathMatchGame> RulesType;
	local PlayerPawn P;

	ReleaseRules();
	P = GetPlayer();
	GameFound = class<GameInfo>(DynamicLoadObject(GameTypes[GameEdit.Index], class'Class', true));
	if ( GameFound == None )
		return;
	MapItem.SetPrefix(GameFound.Default.MapPrefix, WantedMap);
	RulesType = class<DeathMatchGame>(GameFound);
	// Cooperative games have none of these rules.
	BotsEdit.bUnavailable = RulesType == None;
	FragEdit.bUnavailable = RulesType == None;
	TimeEdit.bUnavailable = RulesType == None;
	PlayersEdit.bUnavailable = RulesType == None;
	if ( RulesType == None )
	{
		BotsEdit.ShowNumber();
		FragEdit.ShowNumber();
		TimeEdit.ShowNumber();
		PlayersEdit.ShowNumber();
		FireEdit.bUnavailable = true;
		FireEdit.ShowNumber();
		return;
	}

	if ( (P.Level.Game != None) && (P.Level.Game.Class == RulesType) )
		Rules = DeathMatchGame(P.Level.Game);
	else
	{
		Rules = P.Spawn(RulesType);
		bOwnRules = true;
	}
	if ( Rules == None )
		return;
	Bots = Rules.BotConfig;
	if ( Bots == None )
	{
		Bots = P.Spawn(Rules.BotConfigType);
		bOwnBots = true;
	}
	else
		bOwnBots = bOwnRules;
	ShowRules();
}

function ShowRules()
{
	BotsEdit.SetNumber(Rules.InitialBots);
	if ( Bots != None )
	{
		SkillEdit.Index = Clamp(Bots.Difficulty, 0, 3);
		AdjustBox.bChecked = Bots.bAdjustSkill;
		OrderBox.bChecked = Bots.bRandomOrder;
	}
	FragEdit.SetNumber(Rules.FragLimit);
	TimeEdit.SetNumber(Rules.TimeLimit);
	PlayersEdit.SetNumber(Rules.MaxPlayers);
	StayBox.bChecked = Rules.bCoopWeaponMode;
	if ( Rules.bMegaSpeed )
		StyleEdit.Index = 2;
	else if ( Rules.bHardCoreMode )
		StyleEdit.Index = 1;
	else
		StyleEdit.Index = 0;
	if ( Rules.bClassicDeathmessages )
		MessageEdit.Index = 0;
	else
		MessageEdit.Index = 1;
	FireEdit.bUnavailable = TeamGame(Rules) == None;
	if ( TeamGame(Rules) != None )
		FireEdit.SetNumber(int(TeamGame(Rules).FriendlyFireScale * 100 + 0.5));
	else
		FireEdit.SetNumber(0);
}

function ApplyRules()
{
	if ( Rules == None )
		return;
	Rules.InitialBots = BotsEdit.Number;
	if ( Bots != None )
	{
		Bots.Difficulty = SkillEdit.Index;
		Bots.bAdjustSkill = AdjustBox.bChecked;
		Bots.bRandomOrder = OrderBox.bChecked;
	}
	Rules.FragLimit = FragEdit.Number;
	Rules.TimeLimit = TimeEdit.Number;
	Rules.MaxPlayers = PlayersEdit.Number;
	Rules.bCoopWeaponMode = StayBox.bChecked;
	Rules.bHardCoreMode = StyleEdit.Index > 0;
	Rules.bMegaSpeed = StyleEdit.Index == 2;
	Rules.bClassicDeathmessages = MessageEdit.Index == 0;
	if ( TeamGame(Rules) != None )
		TeamGame(Rules).FriendlyFireScale = FireEdit.Number / 100.0;
}

function ItemChanged(CMItem Item)
{
	Super.ItemChanged(Item);
	if ( Item == GameEdit )
	{
		LoadRules(MapItem.CurrentMap);
		SaveSettings();
	}
	else
	{
		ApplyRules();
		if ( Rules != None )
			Rules.SaveConfig();
		if ( Bots != None )
			Bots.SaveConfig();
	}
}

function SaveSettings()
{
	class'UnrealServerMenu'.default.GameType = GameTypes[GameEdit.Index];
	class'UnrealServerMenu'.default.Map = MapItem.CurrentMap;
	class'UnrealServerMenu'.static.StaticSaveConfig();
}

function ItemClicked(CMItem Item)
{
	local PlayerPawn P;
	local string URL;

	if ( (Item != StartButton) || (MapItem.CurrentMap == "") )
		return;
	P = GetPlayer();
	SaveSettings();
	URL = MapItem.CurrentMap$"?Game="$GameTypes[GameEdit.Index]$"?Difficulty="$SkillEdit.Index;
	if ( P.Level.Game != None )
		URL = URL$"?GameSpeed="$P.Level.Game.GameSpeed;
	if ( class'CMMutatorsPage'.default.MutatorList != "" )
		URL = URL$"?Mutator="$class'CMMutatorsPage'.default.MutatorList;
	LaunchGame(URL);
}

function Dispose()
{
	ReleaseRules();
	Super.Dispose();
}

defaultproperties
{
	GameText="Game Type"
	GameHelp="Which kind of match to play."
	MapText="Map"
	MapHelp="Where the match takes place."
	BotsText="Number of Bots"
	BotsHelp="Number of bots at the start of the match."
	SkillText="Base Skill"
	SkillHelp="Skill level of the bots."
	EasyText="Easy"
	MediumText="Medium"
	HardText="Hard"
	UnrealSkillText="Unreal"
	AdjustText="Auto-Adjust Skills"
	AdjustHelp="Bots adjust their skill to how they do against players."
	OrderText="Random Order"
	OrderHelp="Bots enter the game in random order."
	FragText="Frag Limit"
	FragHelp="Frags of the leading player which end the match."
	TimeText="Time Limit"
	TimeHelp="Time limit of the match in minutes."
	NoLimitText="None"
	PlayersText="Max Players"
	PlayersHelp="Maximum number of players in the match."
	StayText="Weapons Stay"
	StayHelp="Weapons respawn instantly, but each player can only pick them up once."
	StyleText="Game Style"
	StyleHelp="Hardcore is faster with more damage. Turbo adds really fast movement."
	ClassicText="Classic"
	HardcoreText="Hardcore"
	TurboText="Turbo"
	MessageText="Death Messages"
	MessageHelp="Classic or weapon based death messages."
	WeaponText="Weapon Based"
	FireText="Friendly Fire"
	FireHelp="Damage taken from team mates. Team games only."
	OnText="On"
	OffText="Off"
	Title="BotMatch"
}
