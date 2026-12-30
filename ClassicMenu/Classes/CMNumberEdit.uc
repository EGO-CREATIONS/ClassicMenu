//=============================================================================
// CMNumberEdit: a spin edit for numbers within a range.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMNumberEdit extends CMSpinEdit;

var int Number, MinNumber, MaxNumber, NumberStep;
var string ZeroText, Suffix; // Shown for 0 and behind the number.
var bool bUnavailable;       // The setting does not apply at the moment.

function string Format(int N)
{
	if ( (N == 0) && (ZeroText != "") )
		return ZeroText;
	return string(N)$Suffix;
}

function ShowNumber()
{
	if ( bUnavailable )
		Options[0] = "-";
	else
		Options[0] = Format(Number);
	OptionCount = 1;
	Index = 0;
	ActiveIndex = -1;
}

function SetNumber(int N)
{
	Number = Clamp(N, MinNumber, MaxNumber);
	ShowNumber();
}

function float ValueWidth(Canvas C)
{
	BoxWidth = Root.Skin.ControlWidth(FMax(Root.Skin.TextWidth(C, ParentMenu.ListFont, Format(MaxNumber)),
		Root.Skin.TextWidth(C, ParentMenu.ListFont, Format(MinNumber))));
	return BoxWidth;
}

function bool Change(int Dir)
{
	if ( bUnavailable )
		return false;
	SetNumber(Number + Dir * NumberStep);
	Changed();
	return true;
}
