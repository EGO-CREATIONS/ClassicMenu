//=============================================================================
// CMModsPage: lists the registered mods.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMModsPage extends CMNamePage;

var string ModClasses[50], ModHelp[50];

function Collect()
{
	local string Entry, Description;
	local class<CMModItem> ModClass;
	local PlayerPawn P;
	local int i, Comma;

	P = GetPlayer();
	for ( i=0; i<50; i++ )
	{
		P.GetNextIntDesc("ClassicMenu.CMModItem", i, Entry, Description);
		if ( Entry == "" )
			break;
		ModClasses[i] = Entry;
		if ( Description == "" )
		{
			ModClass = class<CMModItem>(DynamicLoadObject(Entry, class'Class', true));
			if ( ModClass != None )
			{
				Description = ModClass.default.MenuCaption;
				ModHelp[i] = ModClass.default.MenuHelp;
			}
			if ( Description == "" )
				Description = Entry;
		}
		Comma = InStr(Description, ",");
		if ( Comma != -1 )
		{
			ModHelp[i] = Mid(Description, Comma + 1);
			Description = Left(Description, Comma);
		}
		Names[i] = Description;
	}
}

function string NameHelp(int Index)
{
	return ModHelp[Index];
}

function NameClicked(CMNameItem Item)
{
	local class<CMModItem> ModClass;

	ModClass = class<CMModItem>(DynamicLoadObject(ModClasses[Item.Index], class'Class', true));
	if ( ModClass != None )
		ModClass.static.Execute(Self, GetPlayer());
}

defaultproperties
{
	Title="Mods"
}
