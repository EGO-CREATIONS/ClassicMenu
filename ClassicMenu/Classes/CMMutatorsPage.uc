//=============================================================================
// CMMutatorsPage: mutators which change the rules of a game.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMMutatorsPage extends CMPage
	config(ClassicMenu);

var config string MutatorList;   // Separated by commas, used by all ways to start a game.

var localized string NoneFoundText, NoneFoundHelp;
var localized string OnText, OffText;

var string Types[96];
var CMCheckBox Boxes[96];
var int TypeCount;

function Setup()
{
	local string Entry, Desc, Caption, Help;
	local int p;

	foreach GetPlayer().IntDescIterator("Engine.Mutator", Entry, Desc, true)
	{
		if ( TypeCount >= ArrayCount(Types) )
			break;
		Caption = Desc;
		Help = "";
		p = InStr(Desc, ",");
		if ( p != -1 )
		{
			Caption = Left(Desc, p);
			Help = Mid(Desc, p + 1);
		}
		if ( Caption == "" )
			Caption = Entry;
		Types[TypeCount] = Entry;
		Boxes[TypeCount] = AddCheckBox(Caption, Help, OnText, OffText);
		Boxes[TypeCount].bChecked = Listed(MutatorList, Entry);
		TypeCount++;
	}
	if ( TypeCount == 0 )
		AddItem(class'CMButton', NoneFoundText, NoneFoundHelp);
}

function bool Listed(string List, string Entry)
{
	return InStr(","$Caps(List)$",", ","$Caps(Entry)$",") != -1;
}

// The list may have been changed in another window.
function Refresh()
{
	local int i;

	for ( i=0; i<TypeCount; i++ )
		Boxes[i].bChecked = Listed(class'CMMutatorsPage'.default.MutatorList, Types[i]);
}

// The order of the mutators matters: known ones keep it, new ones go to the end.
function ItemChanged(CMItem Item)
{
	local string Rest, Entry, Result;
	local int i, p;
	local bool bKeep;

	Super.ItemChanged(Item);
	Rest = class'CMMutatorsPage'.default.MutatorList;
	while ( Rest != "" )
	{
		p = InStr(Rest, ",");
		if ( p == -1 )
		{
			Entry = Rest;
			Rest = "";
		}
		else
		{
			Entry = Left(Rest, p);
			Rest = Mid(Rest, p + 1);
		}
		bKeep = true;
		for ( i=0; i<TypeCount; i++ )
			if ( Types[i] ~= Entry )
				bKeep = Boxes[i].bChecked;
		if ( bKeep && (Entry != "") && !Listed(Result, Entry) )
		{
			if ( Result != "" )
				Result = Result$",";
			Result = Result$Entry;
		}
	}
	for ( i=0; i<TypeCount; i++ )
		if ( Boxes[i].bChecked && !Listed(Result, Types[i]) )
		{
			if ( Result != "" )
				Result = Result$",";
			Result = Result$Types[i];
		}
	class'CMMutatorsPage'.default.MutatorList = Result;
	class'CMMutatorsPage'.static.StaticSaveConfig();
}

defaultproperties
{
	Title="Mutators"
	NoneFoundText="No mutators installed"
	NoneFoundHelp="Mutators of mods appear here."
	OnText="On"
	OffText="Off"
}
