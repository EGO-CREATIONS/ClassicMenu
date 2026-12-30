//=============================================================================
// CMSlotPage: the saved games of the game, with picture and details.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMSlotPage extends CMPage
	abstract;

var localized string SlotHelp;

var localized string LevelLabel, MapLabel, GameLabel, SkillLabel, DateLabel, HealthLabel, ArmorLabel;
var localized string WeaponLabel, KillsLabel, SecretsLabel, TimeLabel;
var localized string UnrealName, NaPaliName, SkillName[7];
var localized string NoPreviewText, EmptyText, NoDetailsText;

const DetailRows = 11;
const DetailSlots = 20;      // Numbers CMSlotData has room for.

// One row for every saved game, as many as there are.
var CMButton Slots[64];
var int Numbers[64];          // Number of the save game.
var string Captions[64], Stamps[64];
var Texture Shots[64];
var int SlotCount;

function AddSlot(int Number, string Caption, string Stamp, Texture Shot)
{
	local CMButton B;

	if ( SlotCount >= ArrayCount(Slots) )
		return;
	B = CMButton(AddItem(class'CMButton', Caption, SlotHelp));
	if ( B == None )
		return;
	Slots[SlotCount] = B;
	Numbers[SlotCount] = Number;
	Captions[SlotCount] = Caption;
	Stamps[SlotCount] = Stamp;
	Shots[SlotCount] = Shot;
	SlotCount++;
}

// The engine lists the saved games. Number 0 is the quick save.
function AddSaves(bool bSaving)
{
	local GameInfo.SavedGameInfo Info;
	local int Number;
	local string Caption;

	foreach class'GameInfo'.static.AllSavedGames(Info, Number)
	{
		if ( bSaving && (Number == 0) )
			continue;
		Caption = Info.MapTitle@Info.Timestamp;
		if ( Info.ExtraInfo != "" )
			Caption = "["$Info.ExtraInfo$"]"@Caption;
		AddSlot(Number, Caption, Info.MapTitle$"|"$Info.Timestamp, Info.Screenshot);
	}
}

function int SlotOf(CMItem Item)
{
	local int i;

	for ( i=0; i<SlotCount; i++ )
		if ( Slots[i] == Item )
			return i;
	return -1;
}

// The row for a new save has no date.
function bool IsEmpty(int Row)
{
	return Stamps[Row] == "";
}

// Only games saved with this menu have details.
function bool HasDetails(int Number)
{
	local int Row;

	for ( Row=0; Row<SlotCount; Row++ )
		if ( Numbers[Row] == Number )
			break;
	return (Row < SlotCount) && (Number < DetailSlots)
		&& (class'CMSlotData'.default.SlotName[Number] == Stamps[Row]);
}

function float DetailWidth(Canvas C)
{
	if ( SlotCount == 0 )
		return 0;
	return 260;
}

function float LineHeight(Canvas C)
{
	return Root.Skin.TextHeight(C, Root.Skin.HelpFont) + 3;
}

function float DetailHeight(Canvas C)
{
	return 100 + DetailRows * LineHeight(C);
}

// One line, cut off where the column ends. Returns the top of the next one.
function float DetailLine(Canvas C, float X, float Y, float W, string Caption, string Value)
{
	local float Column;

	Column = 80;
	while ( (Len(Value) > 0) && (Root.Skin.TextWidth(C, Root.Skin.HelpFont, Value) > W - Column) )
		Value = Left(Value, Len(Value) - 1);
	Root.Skin.DrawString(C, Root.Skin.HelpFont, X, Y, Caption, false);
	Root.Skin.DrawString(C, Root.Skin.HelpFont, X + Column, Y, Value, true);
	return Y + LineHeight(C);
}

function string FormatTime(int Seconds)
{
	local string S;
	local int Minutes;

	Minutes = (Seconds / 60) % 60;
	S = string(Seconds / 3600)$":";
	if ( Minutes < 10 )
		S = S$"0";
	S = S$Minutes$":";
	if ( Seconds % 60 < 10 )
		S = S$"0";
	return S$(Seconds % 60);
}

function DrawDetails(Canvas C, float X, float Y, float W, float H)
{
	local int Row, Nr;
	local float Picture;
	local string GameName, WeaponLine;

	if ( ItemCount == 0 )
		return;
	Row = SlotOf(Items[Selected]);
	if ( Row < 0 )
		return;
	Nr = Numbers[Row];

	// The picture gets what the lines leave.
	Picture = FMin(int(W * 0.75), H - DetailRows * LineHeight(C) - 6);
	if ( Picture >= 24 )
	{
		Root.Skin.DrawPreview(C, X, Y, W, Picture, Shots[Row], NoPreviewText);
		Y += Picture + 6;
	}

	if ( IsEmpty(Row) )
		Root.Skin.DrawString(C, Root.Skin.HelpFont, X, Y, EmptyText, false);
	else if ( !HasDetails(Nr) )
		Root.Skin.DrawTextBlock(C, Root.Skin.HelpFont, X, Y, W, NoDetailsText);
	else
	{
		if ( class'CMSlotData'.default.NaPali[Nr] != 0 )
			GameName = NaPaliName;
		else
			GameName = UnrealName;
		WeaponLine = class'CMSlotData'.default.WeaponName[Nr];
		if ( WeaponLine != "" )
			WeaponLine = WeaponLine@"("$class'CMSlotData'.default.AmmoCount[Nr]$")";
		Y = DetailLine(C, X, Y, W, LevelLabel, class'CMSlotData'.default.LevelTitle[Nr]);
		Y = DetailLine(C, X, Y, W, MapLabel, class'CMSlotData'.default.MapName[Nr]);
		Y = DetailLine(C, X, Y, W, GameLabel, GameName);
		Y = DetailLine(C, X, Y, W, SkillLabel, SkillName[Clamp(class'CMSlotData'.default.Skill[Nr], 0, 6)]);
		Y = DetailLine(C, X, Y, W, DateLabel, class'CMSlotData'.default.SavedOn[Nr]);
		Y = DetailLine(C, X, Y, W, HealthLabel, string(class'CMSlotData'.default.HitPoints[Nr]));
		Y = DetailLine(C, X, Y, W, ArmorLabel, string(class'CMSlotData'.default.ArmorPoints[Nr]));
		Y = DetailLine(C, X, Y, W, WeaponLabel, WeaponLine);
		Y = DetailLine(C, X, Y, W, KillsLabel, string(class'CMSlotData'.default.Kills[Nr]));
		Y = DetailLine(C, X, Y, W, SecretsLabel, string(class'CMSlotData'.default.Secrets[Nr]));
		Y = DetailLine(C, X, Y, W, TimeLabel, FormatTime(class'CMSlotData'.default.PlayTime[Nr]));
	}
}

// Remembers the state of the game for a save which is about to be made.
function RecordSlot(int Nr)
{
	local PlayerPawn P;
	local Inventory Inv;
	local string Map, Date, Minutes;
	local int i, Sum;
	local LevelInfo L;

	if ( Nr >= DetailSlots )
		return;
	P = GetPlayer();
	// Written the way the game writes its time stamp, to find it again.
	L = P.Level;
	if ( L.Minute < 10 )
		Minutes = "0"$L.Minute;
	else
		Minutes = string(L.Minute);
	Date = string(L.Year)$"-"$string(L.Month)$"-"$string(L.Day)@string(L.Hour)$":"$Minutes;
	Map = string(P.Level);
	i = InStr(Map, ".");
	if ( i != -1 )
		Map = Left(Map, i);
	i = 0;
	for ( Inv=P.Inventory; (Inv!=None) && (i<100); Inv=Inv.Inventory )
	{
		if ( Inv.bIsAnArmor )
			Sum += Inv.Charge;
		i++;
	}

	class'CMSlotData'.default.SlotName[Nr] = L.TitleOrName()$"|"$Date;
	class'CMSlotData'.default.LevelTitle[Nr] = P.Level.Title;
	class'CMSlotData'.default.MapName[Nr] = Map;
	class'CMSlotData'.default.SavedOn[Nr] = Date;
	if ( InStr(Caps(string(P.Level.Game.Class)), "UPAK.") == 0 )
		class'CMSlotData'.default.NaPali[Nr] = 1;
	else
		class'CMSlotData'.default.NaPali[Nr] = 0;
	class'CMSlotData'.default.Skill[Nr] = P.Level.Game.Difficulty;
	class'CMSlotData'.default.HitPoints[Nr] = P.Health;
	class'CMSlotData'.default.ArmorPoints[Nr] = Sum;
	class'CMSlotData'.default.WeaponName[Nr] = "";
	class'CMSlotData'.default.AmmoCount[Nr] = 0;
	if ( P.Weapon != None )
	{
		class'CMSlotData'.default.WeaponName[Nr] = P.Weapon.ItemName;
		if ( P.Weapon.AmmoType != None )
			class'CMSlotData'.default.AmmoCount[Nr] = P.Weapon.AmmoType.AmmoAmount;
	}
	class'CMSlotData'.default.Kills[Nr] = P.KillCount;
	class'CMSlotData'.default.Secrets[Nr] = P.SecretCount;
	class'CMSlotData'.default.PlayTime[Nr] = int(P.Level.TimeSeconds);
	class'CMSlotData'.static.StaticSaveConfig();
}

defaultproperties
{
	SlotHelp="Select a slot and press enter."
	LevelLabel="Level"
	MapLabel="Map"
	GameLabel="Game"
	SkillLabel="Difficulty"
	DateLabel="Saved"
	HealthLabel="Health"
	ArmorLabel="Armor"
	WeaponLabel="Weapon"
	KillsLabel="Kills"
	SecretsLabel="Secrets"
	TimeLabel="Level Time"
	UnrealName="Unreal"
	NaPaliName="Na Pali"
	SkillName(0)="Easy"
	SkillName(1)="Medium"
	SkillName(2)="Hard"
	SkillName(3)="Unreal"
	SkillName(4)="Extreme"
	SkillName(5)="Nightmare"
	SkillName(6)="Ultra-Unreal"
	NoPreviewText="No Preview"
	EmptyText="New saved game"
	NoDetailsText="No details. This game was not saved with this menu."
}
