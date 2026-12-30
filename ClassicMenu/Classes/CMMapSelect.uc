//=============================================================================
// CMMapSelect: steps through the installed maps of one game type.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMMapSelect extends CMSpinEdit;

var string Prefix, CurrentMap;
var float LongestName;       // Widest name shown so far.

function ShowMap()
{
	local int p;

	p = InStr(Caps(CurrentMap), ".UNR");
	if ( p == -1 )
		Options[0] = CurrentMap;
	else
		Options[0] = Left(CurrentMap, p);
	OptionCount = 1;
	Index = 0;
	ActiveIndex = -1;
}

function SetPrefix(string NewPrefix, string Wanted)
{
	Prefix = NewPrefix;
	CurrentMap = GetMapName(Prefix, Wanted, 0);
	ShowMap();
}

// A fixed minimum, so the window does not change size with every map.
function float ValueWidth(Canvas C)
{
	LongestName = FMax(LongestName, FMax(Root.Skin.TextWidth(C, ParentMenu.ListFont, "DM-Morbias Extended"),
		Root.Skin.TextWidth(C, ParentMenu.ListFont, Options[0])));
	BoxWidth = Root.Skin.ControlWidth(LongestName);
	return BoxWidth;
}

function bool Change(int Dir)
{
	CurrentMap = GetMapName(Prefix, CurrentMap, Dir);
	ShowMap();
	Changed();
	return true;
}
