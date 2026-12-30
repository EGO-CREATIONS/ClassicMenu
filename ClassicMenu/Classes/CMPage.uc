//=============================================================================
// CMPage: one tab of a window. Derive from it and add items in Setup.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMPage extends CMMenu
	abstract;

var CMFootButton FootButton; // Optional, shown below the list.
var CMItem PendingItem;      // Restarting the game has to be confirmed.
var string PendingText;
var localized string ConfirmText;

// Settings of the ini file of the game.
function string Ini(string Section, string Key)
{
	return RunCommand("get ini:Engine.Engine."$Section@Key);
}

function SetIni(string Section, string Key, coerce string Value)
{
	RunCommand("set ini:Engine.Engine."$Section@Key@Value);
}

// Not every driver knows every setting.
function bool Known(string Value)
{
	return (Value != "") && !(Left(Value, 12) ~= "Unrecognized");
}

// The first press asks, the second one returns true.
function bool Confirmed(CMItem Item)
{
	if ( PendingItem == Item )
		return true;
	ClearPending();
	PendingItem = Item;
	PendingText = Item.Text;
	Item.Text = ConfirmText;
	return false;
}

function ClearPending()
{
	if ( PendingItem != None )
		PendingItem.Text = PendingText;
	PendingItem = None;
}

// Moving on takes the question back.
function CheckPending()
{
	if ( (PendingItem != None) && (Items[Selected] != PendingItem) )
		ClearPending();
}

function Restart()
{
	// The program ends, so save what was changed on any page.
	Root.Manager.Top().Closed();
	GetPlayer().SaveConfig();
	RunCommand("RELAUNCH");
}

// Optional column to the right of the list. A width of 0 means none.
function float DetailWidth(Canvas C)
{
	return 0;
}

function float DetailHeight(Canvas C)
{
	return 0;
}

function DrawDetails(Canvas C, float X, float Y, float W, float H);

function CMButton SetFootButton(string InText, string InHelp)
{
	FootButton = Spawn(class'CMFootButton');
	FootButton.Init(Root);
	FootButton.ParentMenu = Self;
	FootButton.Text = InText;
	FootButton.HelpText = InHelp;
	return FootButton;
}

function CMSpinEdit AddList(string InText, string InHelp, string List)
{
	local CMSpinEdit E;

	E = AddSpin(InText, InHelp);
	E.AddWords(List);
	return E;
}

function Dispose()
{
	if ( FootButton != None )
		FootButton.Destroy();
	Super.Dispose();
}

function CMSlider AddSlider(string InText, string InHelp, float InMin, float InMax, float InStep)
{
	local CMSlider S;

	S = CMSlider(AddItem(class'CMSlider', InText, InHelp));
	S.SetRange(InMin, InMax, InStep);
	return S;
}

function CMSpinEdit AddSpin(string InText, string InHelp)
{
	local CMSpinEdit E;

	E = CMSpinEdit(AddItem(class'CMSpinEdit', InText, InHelp));
	E.ActiveIndex = -1;
	return E;
}

function CMNumberEdit AddNumber(string InText, string InHelp, int InMin, int InMax, int InStep)
{
	local CMNumberEdit N;

	N = CMNumberEdit(AddItem(class'CMNumberEdit', InText, InHelp));
	N.MinNumber = InMin;
	N.MaxNumber = InMax;
	N.NumberStep = InStep;
	N.ActiveIndex = -1;
	return N;
}

function CMEditBox AddEdit(string InText, string InHelp, string InValue, int InMax)
{
	local CMEditBox E;

	E = CMEditBox(AddItem(class'CMEditBox', InText, InHelp));
	E.Value = InValue;
	E.OldValue = InValue;
	E.MaxLength = InMax;
	return E;
}

function CMCheckBox AddCheckBox(string InText, string InHelp, string InOn, string InOff)
{
	local CMCheckBox B;

	B = CMCheckBox(AddItem(class'CMCheckBox', InText, InHelp));
	B.OnText = InOn;
	B.OffText = InOff;
	return B;
}

defaultproperties
{
	ConfirmText="Press again to restart"
}
