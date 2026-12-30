//=============================================================================
// CMDebugPage: rows bound to settings. Changes are applied and saved at once.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMDebugPage extends CMPage
	abstract;

const FromConsole = 1;
const FromSkin = 2;
const FromStore = 3;         // Values remembered by other pages.
const FromColor = 4;         // One channel of a color of the skin.
const FromList = 5;          // One line of a server list.

var byte Sources[96], Parts[96]; // Parts: color channel or line of a list.
var string Names[96];
var string Initial[96];      // Values when the menu was opened.
var localized string UndoText, UndoHelp;

function AddGroup(string Caption)
{
	AddItem(class'CMGroupItem', Caption, "");
}

function string HelpFor(int Source, string PropName)
{
	if ( Source == FromConsole )
		return "[ClassicMenu.CMConsole] "$PropName;
	if ( (Source == FromSkin) || (Source == FromColor) )
		return "["$string(Root.Skin.Class)$"] "$PropName;
	return PropName;
}

// Remembers what the next row is bound to.
function Bind(int Source, string PropName, int Part)
{
	if ( ItemCount >= ArrayCount(Items) )
		return;
	Sources[ItemCount] = Source;
	Names[ItemCount] = PropName;
	Parts[ItemCount] = Part;
	Initial[ItemCount] = ReadValue(ItemCount);
}

function AddText(int Source, string Caption, string PropName, int Part)
{
	Bind(Source, PropName, Part);
	AddEdit(Caption, HelpFor(Source, PropName), "", 200);
}

function AddFlag(int Source, string PropName)
{
	Bind(Source, PropName, 0);
	AddCheckBox(PropName, HelpFor(Source, PropName), "True", "False");
}

function AddValue(int Source, string Caption, string PropName, int Part, int Low, int High, int Step, optional bool bHundredths)
{
	local CMDebugNumber N;

	Bind(Source, PropName, Part);
	N = CMDebugNumber(AddItem(class'CMDebugNumber', Caption, HelpFor(Source, PropName)));
	if ( N == None )
		return;
	N.MinNumber = Low;
	N.MaxNumber = High;
	N.NumberStep = Step;
	N.bHundredths = bHundredths;
	N.ActiveIndex = -1;
}

// Call at the end of Setup.
function FinishSetup()
{
	Selected = FirstActive();
	BarRow = Selected;
	SetFootButton(UndoText, UndoHelp);
	Refresh();
}

function string ReadValue(int i)
{
	switch ( Sources[i] )
	{
		case FromConsole:
			return Root.GetPropertyText(Names[i]);
		case FromSkin:
			return Root.Skin.GetPropertyText(Names[i]);
		case FromStore:
			return ReadStored(Names[i]);
		case FromColor:
			return string(ChannelOf(ReadColor(Names[i]), Parts[i]));
		case FromList:
			return ReadLine(Names[i], Parts[i]);
	}
	return "";
}

function WriteValue(int i, string Value)
{
	local color NewColor;

	switch ( Sources[i] )
	{
		case FromConsole:
			Root.SetPropertyText(Names[i], Value);
			Root.SaveConfig();
			break;
		case FromSkin:
			Root.Skin.SetPropertyText(Names[i], Value);
			Root.Skin.SaveConfig();
			// Fonts, textures and sounds are loaded again.
			if ( Right(Names[i], 4) ~= "Name" )
				Root.Skin.Init(Root);
			break;
		case FromStore:
			WriteStored(Names[i], Value);
			break;
		case FromColor:
			NewColor = ReadColor(Names[i]);
			if ( Parts[i] == 0 )
				NewColor.R = int(Value);
			else if ( Parts[i] == 1 )
				NewColor.G = int(Value);
			else
				NewColor.B = int(Value);
			WriteColor(Names[i], NewColor);
			Root.Skin.SaveConfig();
			break;
		case FromList:
			WriteLine(Names[i], Parts[i], Value);
			break;
	}
	// Another skin takes over at once.
	if ( Names[i] ~= "SkinName" )
		Root.ReloadSkin();
}

function int ChannelOf(color Shade, int Part)
{
	if ( Part == 0 )
		return Shade.R;
	if ( Part == 1 )
		return Shade.G;
	return Shade.B;
}

// Implemented by the pages which need them.
function color ReadColor(string PropName);
function WriteColor(string PropName, color Shade);
function string ReadStored(string PropName);
function WriteStored(string PropName, string Value);
function string ReadLine(string ListName, int Line);
function WriteLine(string ListName, int Line, string Value);

// Shows the values in use.
function Refresh()
{
	local int i;
	local CMEditBox E;
	local CMCheckBox Box;
	local CMDebugNumber N;

	for ( i=0; i<ItemCount; i++ )
	{
		E = CMEditBox(Items[i]);
		Box = CMCheckBox(Items[i]);
		N = CMDebugNumber(Items[i]);
		if ( (E != None) && (Root.Editing != E) )
		{
			E.Value = ReadValue(i);
			E.OldValue = E.Value;
		}
		else if ( Box != None )
			Box.bChecked = bool(ReadValue(i));
		else if ( N != None )
		{
			if ( N.bHundredths )
				N.SetNumber(int(100 * float(ReadValue(i)) + 0.5));
			else
				N.SetNumber(int(ReadValue(i)));
		}
	}
}

function ItemChanged(CMItem Item)
{
	local int i;
	local CMDebugNumber N;

	for ( i=0; i<ItemCount; i++ )
		if ( Items[i] == Item )
			break;
	if ( i >= ItemCount )
		return;
	N = CMDebugNumber(Item);
	if ( CMEditBox(Item) != None )
		WriteValue(i, CMEditBox(Item).Value);
	else if ( CMCheckBox(Item) != None )
		WriteValue(i, string(CMCheckBox(Item).bChecked));
	else if ( N != None )
	{
		if ( N.bHundredths )
			WriteValue(i, string(0.01 * N.Number));
		else
			WriteValue(i, string(N.Number));
	}
}

function ItemClicked(CMItem Item)
{
	local int i;

	if ( Item != FootButton )
		return;
	for ( i=0; i<ItemCount; i++ )
		if ( !Items[i].bSkipped && (ReadValue(i) != Initial[i]) )
			WriteValue(i, Initial[i]);
	Refresh();
}

defaultproperties
{
	UndoText="Undo Changes"
	UndoHelp="Restore the values this page had when the menu was opened."
}
