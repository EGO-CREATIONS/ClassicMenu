//=============================================================================
// CMBotsPage: settings of the single bots.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMBotsPage extends CMPage;

var localized string BotText, BotHelp;
var localized string NameText, NameHelp;
var localized string TypeText, TypeHelp;
var localized string SkinText, SkinHelp;
var localized string TeamText, TeamHelp;
var localized string SkillText, SkillHelp;
var localized string AccuracyText, AccuracyHelp;
var localized string StyleText, StyleHelp;
var localized string AlertText, AlertHelp;
var localized string CampText, CampHelp;
var localized string NoTeamText, RedText, BlueText, GreenText, GoldText;
var localized string DefaultText;

var CMBotMatchPage MatchPage; // Owns the settings.
var BotInfo Shown;
var CMSpinEdit BotEdit, TypeEdit, BotSkinEdit, TeamEdit;
var CMEditBox NameBox;
var CMSlider SkillSlider, AccuracySlider, StyleSlider, AlertSlider, CampSlider;
var string TypeNames[64], BotSkinNames[64];
var bool bFilling;

function Setup()
{
	local string Entry, Desc;
	local int i;

	BotEdit = AddSpin(BotText, BotHelp);
	for ( i=1; i<=32; i++ )
		BotEdit.AddOption(string(i));
	NameBox = AddEdit(NameText, NameHelp, "", 20);
	TypeEdit = AddSpin(TypeText, TypeHelp);
	foreach GetPlayer().IntDescIterator(string(class'Bots'), Entry, Desc, true)
	{
		if ( TypeEdit.OptionCount >= ArrayCount(TypeNames) )
			break;
		if ( Desc == "" )
			Desc = GetItemName(Entry);
		TypeNames[TypeEdit.OptionCount] = Entry;
		TypeEdit.AddOption(Desc);
	}
	BotSkinEdit = AddSpin(SkinText, SkinHelp);
	TeamEdit = AddSpin(TeamText, TeamHelp);
	TeamEdit.AddOption(NoTeamText);
	TeamEdit.AddOption(RedText);
	TeamEdit.AddOption(BlueText);
	TeamEdit.AddOption(GreenText);
	TeamEdit.AddOption(GoldText);
	SkillSlider = AddSlider(SkillText, SkillHelp, 0, 3, 0.2);
	AccuracySlider = AddSlider(AccuracyText, AccuracyHelp, -1, 1, 0.2);
	StyleSlider = AddSlider(StyleText, StyleHelp, -1, 1, 0.2);
	AlertSlider = AddSlider(AlertText, AlertHelp, -1, 1, 0.2);
	CampSlider = AddSlider(CampText, CampHelp, 0, 1, 0.1);
}

function Refresh()
{
	if ( (MatchPage != None) && (MatchPage.Bots != Shown) )
	{
		Shown = MatchPage.Bots;
		ShowBot();
	}
}

function ShowBot()
{
	local int i, N, Team;
	local string Wanted;

	if ( Shown == None )
		return;
	bFilling = true;
	N = BotEdit.Index;
	NameBox.Value = Shown.GetBotName(N);
	NameBox.OldValue = NameBox.Value;
	Wanted = Shown.GetBotClassName(N);
	TypeEdit.Index = 0;
	for ( i=0; i<TypeEdit.OptionCount; i++ )
		if ( TypeNames[i] ~= Wanted )
			TypeEdit.Index = i;
	FillSkins(Shown.GetBotSkin(N));
	Team = Shown.GetBotTeam(N);
	if ( (Team >= 0) && (Team < 4) )
		TeamEdit.Index = Team + 1;
	else
		TeamEdit.Index = 0;
	SkillSlider.Value = Shown.BotSkills[N];
	AccuracySlider.Value = Shown.BotAccuracy[N];
	StyleSlider.Value = Shown.CombatStyle[N];
	AlertSlider.Value = Shown.Alertness[N];
	CampSlider.Value = Shown.Camping[N];
	bFilling = false;
}

function FillSkins(string Wanted)
{
	local class<Pawn> BotType;
	local string Current, Next, First, Desc;
	local int i;

	BotSkinEdit.Clear();
	BotSkinNames[0] = "";
	BotSkinEdit.AddOption(DefaultText);
	if ( TypeEdit.OptionCount == 0 )
		return;
	BotType = class<Pawn>(DynamicLoadObject(TypeNames[TypeEdit.Index], class'Class', true));
	if ( (BotType == None) || (BotType.default.Mesh == None) )
		return;
	for ( i=1; i<ArrayCount(BotSkinNames); i++ )
	{
		GetNextSkin(GetItemName(string(BotType.default.Mesh)), Current, 1, Next, Desc);
		if ( (Next == "") || (Next ~= First) )
			break;
		if ( First == "" )
			First = Next;
		BotSkinNames[BotSkinEdit.OptionCount] = Next;
		if ( Next ~= Wanted )
			BotSkinEdit.Index = BotSkinEdit.OptionCount;
		if ( Desc == "" )
			Desc = GetItemName(Next);
		BotSkinEdit.AddOption(Desc);
		Current = Next;
	}
}

function ItemChanged(CMItem Item)
{
	local int N;

	Super.ItemChanged(Item);
	if ( bFilling || (Shown == None) )
		return;
	if ( Item == BotEdit )
	{
		ShowBot();
		return;
	}
	N = BotEdit.Index;
	if ( Item == NameBox )
		Shown.SetBotName(NameBox.Value, N);
	else if ( (Item == TypeEdit) && (TypeEdit.OptionCount > 0) )
	{
		Shown.SetBotClass(TypeNames[TypeEdit.Index], N);
		Shown.SetBotSkin("", N);
		FillSkins("");
	}
	else if ( Item == BotSkinEdit )
		Shown.SetBotSkin(BotSkinNames[BotSkinEdit.Index], N);
	else if ( Item == TeamEdit )
	{
		if ( TeamEdit.Index == 0 )
			Shown.SetBotTeam(255, N);
		else
			Shown.SetBotTeam(TeamEdit.Index - 1, N);
	}
	else if ( Item == SkillSlider )
		Shown.BotSkills[N] = SkillSlider.Value;
	else if ( Item == AccuracySlider )
		Shown.BotAccuracy[N] = AccuracySlider.Value;
	else if ( Item == StyleSlider )
		Shown.CombatStyle[N] = StyleSlider.Value;
	else if ( Item == AlertSlider )
		Shown.Alertness[N] = AlertSlider.Value;
	else if ( Item == CampSlider )
		Shown.Camping[N] = CampSlider.Value;
	Shown.SaveConfig();
}

defaultproperties
{
	Title="Bots"
	BotText="Bot Number"
	BotHelp="Which bot to set up."
	NameText="Name"
	NameHelp="Name of the bot."
	TypeText="Character"
	TypeHelp="How the bot looks."
	SkinText="Skin"
	SkinHelp="Skin of the bot."
	TeamText="Team"
	TeamHelp="Team of the bot in team games."
	SkillText="Skill Bonus"
	SkillHelp="Added to the base skill."
	AccuracyText="Accuracy"
	AccuracyHelp="How well the bot aims."
	StyleText="Combat Style"
	StyleHelp="Cautious to the left, aggressive to the right."
	AlertText="Alertness"
	AlertHelp="How quickly the bot notices players."
	CampText="Camping"
	CampHelp="How likely the bot waits for players."
	NoTeamText="None"
	RedText="Red"
	BlueText="Blue"
	GreenText="Green"
	GoldText="Gold"
	DefaultText="Default"
}
