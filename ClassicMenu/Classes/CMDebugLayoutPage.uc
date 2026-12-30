//=============================================================================
// CMDebugLayoutPage: sizes, timing and switches of the skin.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMDebugLayoutPage extends CMDebugPage;

function Setup()
{
	AddSize("PanelWidth", 150, 800, 10);
	AddSize("WindowWidth", 320, 1600, 10);
	AddValue(FromSkin, "WindowMaxHeight", "WindowMaxHeight", 0, 30, 100, 5, true);
	AddSize("MaxRows", 0, 50, 1);
	AddSize("MaxControlWidth", 100, 600, 10);
	AddSize("SliderWidth", 40, 400, 5);
	AddSize("ItemGap", 0, 200, 5);
	AddSize("TextOffsetY", -10, 10, 1);
	AddSize("ScrollBarWidth", 6, 32, 1);
	AddValue(FromSkin, "ButtonSize", "ButtonSize", 0, 8, 32, 1);
	AddScale("CursorScale", 25, 400, 25);
	AddSize("WindowShade", 0, 255, 5);
	AddScale("WindowTextureScale", 0, 400, 10);
	AddTime("OpenTime");
	AddTime("WindowOpenTime");
	AddTime("FoldTime");
	AddFlag(FromSkin, "bAnimations");
	AddFlag(FromSkin, "bShowFocusBar");
	AddFlag(FromSkin, "bShowFrame");
	AddFlag(FromSkin, "bShowWindowFrame");
	AddFlag(FromSkin, "bShowLogo");
	AddFlag(FromSkin, "bUpperCaseTitles");
	FinishSetup();
}

function AddSize(string PropName, int Low, int High, int Step)
{
	AddValue(FromSkin, PropName, PropName, 0, Low, High, Step);
}

// Factors, 1.0 = original size. Limits and step count hundredths.
function AddScale(string PropName, int Low, int High, int Step)
{
	AddValue(FromSkin, PropName, PropName, 0, Low, High, Step, true);
}

// Seconds.
function AddTime(string PropName)
{
	AddValue(FromSkin, PropName, PropName, 0, 0, 200, 1, true);
}

defaultproperties
{
	Title="Layout"
}
