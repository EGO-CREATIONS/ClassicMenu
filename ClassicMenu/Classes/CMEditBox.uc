//=============================================================================
// CMEditBox: a line of text which can be typed into.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMEditBox extends CMValueItem;

var string Value, OldValue;
var int MaxLength;
var bool bMasked;            // Shown as stars, for passwords.

function float ValueWidth(Canvas C)
{
	return Root.Skin.ControlWidth(0);
}

function DrawValue(Canvas C, bool bFocus)
{
	local string Shown;
	local int i;

	if ( bMasked )
		for ( i=0; i<Len(Value); i++ )
			Shown = Shown$"*";
	else
		Shown = Value;
	Root.Skin.DrawEditBox(C, TextX + ValueOffset, TextY(C), ControlW, Shown, bFocus, Root.Editing == Self);
}

function bool Activate()
{
	if ( Root.Editing == Self )
		return true;
	if ( Root.Editing != None )
		Root.Editing.Commit();
	OldValue = Value;
	Root.Editing = Self;
	return true;
}

function TypeChar(int Code)
{
	if ( (MaxLength <= 0) || (Len(Value) < MaxLength) )
		Value = Value$Chr(Code);
}

function BackSpace()
{
	Value = Left(Value, Max(0, Len(Value) - 1));
}

function Commit()
{
	if ( Root.Editing == Self )
		Root.Editing = None;
	if ( Value != OldValue )
	{
		OldValue = Value;
		Changed();
	}
}

function Cancel()
{
	Value = OldValue;
	if ( Root.Editing == Self )
		Root.Editing = None;
}

defaultproperties
{
	MaxLength=60
}
