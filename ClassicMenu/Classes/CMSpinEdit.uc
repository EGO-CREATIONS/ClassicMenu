//=============================================================================
// CMSpinEdit: steps through a list of options.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMSpinEdit extends CMValueItem;

var string Options[64];
var int OptionCount, Index;
var int ActiveIndex;         // Option in use, shown in brackets. -1 = none.
var bool bNeedsConfirm;      // Enter applies the option instead of stepping.
var float BoxWidth;

function Clear()
{
	OptionCount = 0;
	Index = 0;
}

function AddOption(string S)
{
	if ( (S != "") && (OptionCount < ArrayCount(Options)) )
		Options[OptionCount++] = S;
}

// Adds the words of a list separated by blanks.
function AddWords(string List)
{
	local int p;

	p = InStr(List, " ");
	while ( p != -1 )
	{
		AddOption(Left(List, p));
		List = Mid(List, p + 1);
		p = InStr(List, " ");
	}
	AddOption(List);
}

// For lists of numbers: the option closest to the value.
function SelectNearest(float Wanted)
{
	local int i;
	local float Best;

	Index = 0;
	Best = Abs(float(Options[0]) - Wanted);
	for ( i=1; i<OptionCount; i++ )
		if ( Abs(float(Options[i]) - Wanted) < Best )
		{
			Index = i;
			Best = Abs(float(Options[i]) - Wanted);
		}
}

// Selects an option by its text and marks it as the one in use.
function SelectActive(string S)
{
	local int i;

	ActiveIndex = -1;
	for ( i=0; i<OptionCount; i++ )
		if ( Options[i] ~= S )
		{
			Index = i;
			ActiveIndex = i;
		}
}

function string GetValue()
{
	return Options[Index];
}

function DrawValue(Canvas C, bool bFocus)
{
	if ( Index == ActiveIndex )
		Root.Skin.DrawSpinEdit(C, TextX + ValueOffset, TextY(C), BoxWidth, "["$Options[Index]$"]", bFocus);
	else
		Root.Skin.DrawSpinEdit(C, TextX + ValueOffset, TextY(C), BoxWidth, Options[Index], bFocus);
}

function float ValueWidth(Canvas C)
{
	local int i;
	local float Widest;

	for ( i=0; i<OptionCount; i++ )
		Widest = FMax(Widest, Root.Skin.TextWidth(C, ParentMenu.ListFont, "["$Options[i]$"]"));
	BoxWidth = Root.Skin.ControlWidth(Widest);
	return BoxWidth;
}

function bool Change(int Dir)
{
	if ( OptionCount == 0 )
		return false;
	Index = (Index + Dir + OptionCount) % OptionCount;
	if ( !bNeedsConfirm )
		Changed();
	return true;
}

function bool Activate()
{
	if ( !bNeedsConfirm )
		return Change(1);
	ParentMenu.ItemClicked(Self);
	return true;
}

// The buttons step, the label and the value in between act like Enter.
function bool Click(float MX, float MY)
{
	local float Size, Left;

	Left = TextX + ValueOffset;
	Size = Root.Skin.ButtonSize;
	if ( (MX >= Left) && (MX < Left + Size) )
	{
		if ( Change(-1) )
			Root.Skin.PlayModify();
	}
	else if ( (MX >= Left + BoxWidth - Size) && (MX < Left + BoxWidth) )
	{
		if ( Change(1) )
			Root.Skin.PlayModify();
	}
	else
		return Super.Click(MX, MY);
	return false;
}
