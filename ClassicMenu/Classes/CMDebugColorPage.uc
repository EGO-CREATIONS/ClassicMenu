//=============================================================================
// CMDebugColorPage: the colors of the skin, one row for each channel.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMDebugColorPage extends CMDebugPage;

var localized string SampleTitle, SampleText, SampleFocus;

function Setup()
{
	AddShade("TextColor");
	AddShade("FocusColor");
	AddShade("FrameColor");
	AddShade("BorderColor");
	AddShade("FocusBarColor");
	AddShade("FillColor");
	AddShade("ScrollColor");
	AddShade("WindowColor");
	FinishSetup();
}

function AddShade(string PropName)
{
	AddGroup(PropName);
	AddValue(FromColor, "R", PropName, 0, 0, 255, 5);
	AddValue(FromColor, "G", PropName, 1, 0, 255, 5);
	AddValue(FromColor, "B", PropName, 2, 0, 255, 5);
}

function color ReadColor(string PropName)
{
	switch ( PropName )
	{
		case "TextColor":
			return Root.Skin.TextColor;
		case "FocusColor":
			return Root.Skin.FocusColor;
		case "FrameColor":
			return Root.Skin.FrameColor;
		case "BorderColor":
			return Root.Skin.BorderColor;
		case "FocusBarColor":
			return Root.Skin.FocusBarColor;
		case "FillColor":
			return Root.Skin.FillColor;
		case "ScrollColor":
			return Root.Skin.ScrollColor;
	}
	return Root.Skin.WindowColor;
}

function WriteColor(string PropName, color Shade)
{
	switch ( PropName )
	{
		case "TextColor":
			Root.Skin.TextColor = Shade;
			break;
		case "FocusColor":
			Root.Skin.FocusColor = Shade;
			break;
		case "FrameColor":
			Root.Skin.FrameColor = Shade;
			break;
		case "BorderColor":
			Root.Skin.BorderColor = Shade;
			break;
		case "FocusBarColor":
			Root.Skin.FocusBarColor = Shade;
			break;
		case "FillColor":
			Root.Skin.FillColor = Shade;
			break;
		case "ScrollColor":
			Root.Skin.ScrollColor = Shade;
			break;
		case "WindowColor":
			Root.Skin.WindowColor = Shade;
			break;
	}
}

// The preview stands to the right of the rows.
function float DetailWidth(Canvas C)
{
	return 220;
}

function float DetailHeight(Canvas C)
{
	return 320;
}

// A small window made of all colors, below it each color with its name.
// The color of the selected row is framed.
function DrawDetails(Canvas C, float X, float Y, float W, float H)
{
	local float Line, High, Top;

	Line = int(Root.Skin.TextHeight(C, Root.Skin.ListFont)) + 6;
	High = FMax(5 * Line, 80);
	if ( High > H )
		return;
	DrawSample(C, X, Y, W, High, Line);
	Top = Y + High + 8;
	Top = DrawSwatch(C, X, Top, W, Y + H, "TextColor");
	Top = DrawSwatch(C, X, Top, W, Y + H, "FocusColor");
	Top = DrawSwatch(C, X, Top, W, Y + H, "FrameColor");
	Top = DrawSwatch(C, X, Top, W, Y + H, "BorderColor");
	Top = DrawSwatch(C, X, Top, W, Y + H, "FocusBarColor");
	Top = DrawSwatch(C, X, Top, W, Y + H, "FillColor");
	Top = DrawSwatch(C, X, Top, W, Y + H, "ScrollColor");
	Top = DrawSwatch(C, X, Top, W, Y + H, "WindowColor");
}

function DrawSample(Canvas C, float X, float Y, float W, float H, float Line)
{
	local float Inner, Bar, Track;

	Bar = Root.Skin.ScrollBarWidth;
	Inner = W - Bar - 8;
	Root.Skin.DrawWindowFrame(C, X, Y, W, H);
	Root.Skin.DrawBox(C, X + 2, Y + 2, W - 4, Line - 2, Root.Skin.FocusBarColor);
	Root.Skin.DrawBox(C, X, Y + Line, W, 1, Root.Skin.FrameColor);
	Root.Skin.DrawString(C, Root.Skin.ListFont, X + 8, Y + 3, SampleTitle, true);
	Root.Skin.DrawString(C, Root.Skin.ListFont, X + 8, Y + Line + 4, SampleText, false);
	Root.Skin.DrawFocusBar(C, X + 4, Y + 2 * Line + 2, Inner, Line, 1);
	Root.Skin.DrawString(C, Root.Skin.ListFont, X + 8, Y + 2 * Line + 5, SampleFocus, true);
	Track = Inner - 2 * Root.Skin.ButtonSize - 16;
	if ( Track > 20 )
		Root.Skin.DrawSlider(C, X + 6, Y + 3 * Line + 8, Track, 0.6, false);
	Root.Skin.DrawScrollBar(C, X + W - Bar - 3, Y + Line + 3, Bar, H - Line - 6,
		Y + Line + Bar + 8, FMax(8, 0.3 * (H - Line - 2 * Bar)), false);
}

// One color with its name. Returns the top of the next one.
function float DrawSwatch(Canvas C, float X, float Y, float W, float Bottom, string PropName)
{
	local float High;
	local bool bCurrent;

	High = int(Root.Skin.TextHeight(C, Root.Skin.ListFont)) + 2;
	if ( Y + High > Bottom )
		return Y;
	bCurrent = Names[Selected] == PropName;
	Root.Skin.DrawBox(C, X, Y + 1, 40, High - 2, ReadColor(PropName));
	if ( bCurrent )
		Root.Skin.DrawOutline(C, X - 2, Y - 1, 44, High + 2, Root.Skin.FocusColor);
	else
		Root.Skin.DrawOutline(C, X, Y + 1, 40, High - 2, Root.Skin.TextColor);
	Root.Skin.DrawString(C, Root.Skin.ListFont, X + 48, Y + 1, PropName, bCurrent);
	return Y + High + 2;
}

defaultproperties
{
	SampleTitle="Title"
	SampleText="Text"
	SampleFocus="Selected Text"
	Title="Colors"
}
