//=============================================================================
// CMDebugStorePage: values the menu remembers, and the server lists.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMDebugStorePage extends CMDebugPage;

const MaxLines = 24;         // Lines shown of each list.

var bool bListChanged;       // Only then the lists are written again.

function Setup()
{
	AddFlag(FromStore, "bDedicated");
	AddFlag(FromStore, "bLanPlay");
	AddText(FromStore, "LastAddress", "LastAddress", 0);
	AddFlag(FromStore, "bUseMutators");
	AddFlag(FromStore, "bClassicMode");
	AddFlag(FromStore, "bMirrorMode");
	AddValue(FromStore, "LastSkill", "LastSkill", 0, 0, 6, 1);
	AddText(FromStore, "LastCampaign", "LastCampaign", 0);
	AddText(FromStore, "MutatorList", "MutatorList", 0);
	AddServerList("Masters");
	AddServerList("Favorites");
	AddServerList("Recent");
	FinishSetup();
}

// The lines of a list and an empty one to add to it.
function AddServerList(string ListName)
{
	local int i, N;

	AddGroup(ListName);
	N = Min(ListSize(ListName) + 1, MaxLines);
	for ( i=0; i<N; i++ )
		AddText(FromList, string(i + 1), ListName, i);
}

function int ListSize(string ListName)
{
	switch ( ListName )
	{
		case "Masters":
			return Array_Size(class'CMServerStore'.default.Masters);
		case "Favorites":
			return Array_Size(class'CMServerStore'.default.Favorites);
		case "Recent":
			return Array_Size(class'CMServerStore'.default.Recent);
	}
	return 0;
}

function string ReadLine(string ListName, int Line)
{
	if ( Line >= ListSize(ListName) )
		return "";
	switch ( ListName )
	{
		case "Masters":
			return class'CMServerStore'.default.Masters[Line];
		case "Favorites":
			return class'CMServerStore'.default.Favorites[Line];
		case "Recent":
			return class'CMServerStore'.default.Recent[Line];
	}
	return "";
}

function WriteLine(string ListName, int Line, string Value)
{
	if ( (Value == "") && (Line >= ListSize(ListName)) )
		return;
	switch ( ListName )
	{
		case "Masters":
			class'CMServerStore'.default.Masters[Line] = Value;
			break;
		case "Favorites":
			class'CMServerStore'.default.Favorites[Line] = Value;
			break;
		case "Recent":
			class'CMServerStore'.default.Recent[Line] = Value;
			break;
	}
	bListChanged = true;
	class'CMServerStore'.static.StaticSaveConfig();
}

// Emptied lines leave their list when the menu is closed.
function Closed()
{
	if ( bListChanged )
	{
		PackMasters();
		PackFavorites();
		PackRecent();
		class'CMServerStore'.static.StaticSaveConfig();
	}
	Super.Closed();
}

function PackMasters()
{
	local int i, Kept;

	for ( i=0; i<Array_Size(class'CMServerStore'.default.Masters); i++ )
		if ( class'CMServerStore'.default.Masters[i] != "" )
			class'CMServerStore'.default.Masters[Kept++] = class'CMServerStore'.default.Masters[i];
	Array_Size(class'CMServerStore'.default.Masters, Kept);
}

function PackFavorites()
{
	local int i, Kept;

	for ( i=0; i<Array_Size(class'CMServerStore'.default.Favorites); i++ )
		if ( class'CMServerStore'.default.Favorites[i] != "" )
			class'CMServerStore'.default.Favorites[Kept++] = class'CMServerStore'.default.Favorites[i];
	Array_Size(class'CMServerStore'.default.Favorites, Kept);
}

function PackRecent()
{
	local int i, Kept;

	for ( i=0; i<Array_Size(class'CMServerStore'.default.Recent); i++ )
		if ( class'CMServerStore'.default.Recent[i] != "" )
			class'CMServerStore'.default.Recent[Kept++] = class'CMServerStore'.default.Recent[i];
	Array_Size(class'CMServerStore'.default.Recent, Kept);
}

function string ReadStored(string PropName)
{
	switch ( PropName )
	{
		case "bDedicated":
			return string(class'CMHostPage'.default.bDedicated);
		case "bLanPlay":
			return string(class'CMHostPage'.default.bLanPlay);
		case "LastAddress":
			return class'CMJoinPage'.default.LastAddress;
		case "bUseMutators":
			return string(class'CMNewGamePage'.default.bUseMutators);
		case "bClassicMode":
			return string(class'CMNewGamePage'.default.bClassicMode);
		case "bMirrorMode":
			return string(class'CMNewGamePage'.default.bMirrorMode);
		case "LastSkill":
			return string(class'CMNewGamePage'.default.LastSkill);
		case "LastCampaign":
			return class'CMNewGamePage'.default.LastCampaign;
		case "MutatorList":
			return class'CMMutatorsPage'.default.MutatorList;
	}
	return "";
}

function WriteStored(string PropName, string Value)
{
	switch ( PropName )
	{
		case "bDedicated":
			class'CMHostPage'.default.bDedicated = bool(Value);
			class'CMHostPage'.static.StaticSaveConfig();
			break;
		case "bLanPlay":
			class'CMHostPage'.default.bLanPlay = bool(Value);
			class'CMHostPage'.static.StaticSaveConfig();
			break;
		case "LastAddress":
			class'CMJoinPage'.default.LastAddress = Value;
			class'CMJoinPage'.static.StaticSaveConfig();
			break;
		case "bUseMutators":
			class'CMNewGamePage'.default.bUseMutators = bool(Value);
			class'CMNewGamePage'.static.StaticSaveConfig();
			break;
		case "bClassicMode":
			class'CMNewGamePage'.default.bClassicMode = bool(Value);
			class'CMNewGamePage'.static.StaticSaveConfig();
			break;
		case "bMirrorMode":
			class'CMNewGamePage'.default.bMirrorMode = bool(Value);
			class'CMNewGamePage'.static.StaticSaveConfig();
			break;
		case "LastSkill":
			class'CMNewGamePage'.default.LastSkill = int(Value);
			class'CMNewGamePage'.static.StaticSaveConfig();
			break;
		case "LastCampaign":
			class'CMNewGamePage'.default.LastCampaign = Value;
			class'CMNewGamePage'.static.StaticSaveConfig();
			break;
		case "MutatorList":
			class'CMMutatorsPage'.default.MutatorList = Value;
			class'CMMutatorsPage'.static.StaticSaveConfig();
			break;
	}
}

defaultproperties
{
	Title="Stored"
}
