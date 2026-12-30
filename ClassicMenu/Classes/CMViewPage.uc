//=============================================================================
// CMViewPage: HUD and menu settings.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMViewPage extends CMPage;

var localized string HudText;
var localized string HudHelp;
var localized string HudScaleText;
var localized string HudScaleHelp;
var localized string CrosshairText;
var localized string CrosshairHelp;
var localized string CrossScaleText;
var localized string CrossScaleHelp;
var localized string FlashText;
var localized string FlashHelp;
var localized string AnimationText;
var localized string AnimationHelp;
var localized string PointerText;
var localized string PointerHelp;
var localized string OnText;
var localized string OffText;

var CMSpinEdit HudScaleEdit, CrossScaleEdit;
var CMSlider HudSlider, CrosshairSlider;
var CMCheckBox FlashBox, AnimationBox;
var CMSlider PointerSlider;
var Texture HudPictures[6];
var Texture CrossPictures[6];

function Texture Picture(string FullName)
{
	return Texture(DynamicLoadObject(FullName, class'Texture', true));
}

// The pictures of the game's own menus.
function LoadPictures()
{
	local int i;

	for ( i=0; i<6; i++ )
	{
		HudPictures[i] = Picture("UnrealShare.HD.HD_Hud"$(i + 1));
		if ( HudPictures[i] == None )
			HudPictures[i] = Picture("UnrealShare.Hud"$(i + 1));
		// The sixth crosshair is the seventh picture.
		if ( i < 5 )
			CrossPictures[i] = Picture("UnrealShare.Icons.Crosshair"$(i + 1));
		else
			CrossPictures[i] = Picture("UnrealShare.Icons.Crosshair7");
	}
}

function float DetailWidth(Canvas C)
{
	return 200;
}

function float DetailHeight(Canvas C)
{
	return 270;
}

// Layout above, crosshair in its chosen size below.
function DrawDetails(Canvas C, float X, float Y, float W, float H)
{
	local float Size, CrossSize, Room, Top, Factor;
	local Texture Cross;
	local int N;

	Size = FMin(W, 0.68 * H);
	N = Clamp(int(HudSlider.Value + 0.5), 0, 5);
	Root.Skin.DrawPreview(C, X + 0.5 * (W - Size), Y, Size, Size, HudPictures[N], "");

	Top = Y + Size + 8;
	Room = Y + H - Top;
	if ( Room < 16 )
		return;
	Root.Skin.DrawPreview(C, X + 0.5 * (W - Size), Top, Size, Room, None, "");
	N = int(CrosshairSlider.Value + 0.5);
	if ( (N < 0) || (N > 5) )
		return;
	Cross = CrossPictures[N];
	if ( Cross == None )
		return;
	Factor = float(CrossScaleEdit.GetValue());
	CrossSize = FMin(Cross.USize * Factor, Room - 4);
	C.DrawColor.R = 255;
	C.DrawColor.G = 255;
	C.DrawColor.B = 255;
	C.Style = 2;             // Masked.
	C.SetPos(int(X + 0.5 * (W - CrossSize)), int(Top + 0.5 * (Room - CrossSize)));
	C.DrawTile(Cross, CrossSize, CrossSize, 0, 0, Cross.USize, Cross.VSize);
	C.Style = 1;
}

function Setup()
{
	LoadPictures();
	HudSlider = AddSlider(HudText, HudHelp, 0, 5, 1);
	HudScaleEdit = AddList(HudScaleText, HudScaleHelp, "1 1.5 2 2.5 3 4 5 6");
	CrosshairSlider = AddSlider(CrosshairText, CrosshairHelp, 0, 6, 1);   // 6 = none
	CrossScaleEdit = AddList(CrossScaleText, CrossScaleHelp, "0.5 0.75 1 1.25 1.5 2 3 4");
	FlashBox = AddCheckBox(FlashText, FlashHelp, OnText, OffText);
	AnimationBox = AddCheckBox(AnimationText, AnimationHelp, OnText, OffText);
	// The speed only counts where Windows does not move the pointer.
	if ( !Root.SystemPointer() )
		PointerSlider = AddSlider(PointerText, PointerHelp, 0.2, 2.0, 0.1);
}

// Root.SavedHud is the HUD of the game, set aside while the menu is open.
function Refresh()
{
	FlashBox.bChecked = !GetPlayer().bNoFlash;
	AnimationBox.bChecked = Root.Skin.bAnimations;
	if ( PointerSlider != None )
		PointerSlider.Value = Root.MouseSpeed;
	HudScaleEdit.SelectNearest(class'HUD'.default.HudScaler);
	CrossScaleEdit.SelectNearest(class'HUD'.default.CrosshairScale);
	if ( Root.SavedHud != None )
	{
		CrosshairSlider.Value = Clamp(Root.SavedHud.Crosshair, 0, 6);
		HudSlider.Value = Clamp(Root.SavedHud.HudMode, 0, 5);
	}
}

function ItemChanged(CMItem Item)
{
	Super.ItemChanged(Item);

	if ( (Item == HudSlider) && (Root.SavedHud != None) )
		Root.SavedHud.HudMode = int(HudSlider.Value + 0.5);
	else if ( Item == HudScaleEdit )
	{
		class'HUD'.default.HudScaler = float(HudScaleEdit.GetValue());
		if ( Root.SavedHud != None )
			Root.SavedHud.HudScaler = class'HUD'.default.HudScaler;
		class'HUD'.static.StaticSaveConfig();
	}
	else if ( (Item == CrosshairSlider) && (Root.SavedHud != None) )
		Root.SavedHud.Crosshair = int(CrosshairSlider.Value + 0.5);
	else if ( Item == CrossScaleEdit )
	{
		class'HUD'.default.CrosshairScale = float(CrossScaleEdit.GetValue());
		if ( Root.SavedHud != None )
			Root.SavedHud.CrosshairScale = class'HUD'.default.CrosshairScale;
		class'HUD'.static.StaticSaveConfig();
	}
	else if ( Item == FlashBox )
		GetPlayer().bNoFlash = !FlashBox.bChecked;
	else if ( Item == AnimationBox )
	{
		Root.Skin.bAnimations = AnimationBox.bChecked;
		Root.Skin.default.bAnimations = Root.Skin.bAnimations;
		Root.Skin.SaveConfig();
	}
	else if ( (PointerSlider != None) && (Item == PointerSlider) )
	{
		Root.MouseSpeed = PointerSlider.Value;
		Root.SaveConfig();
	}
}

function SaveSettings()
{
	GetPlayer().SaveConfig();
	if ( Root.SavedHud != None )
		Root.SavedHud.SaveConfig();
}

defaultproperties
{
	Title="HUD"
	HudText="HUD Layout"
	HudHelp="Arrangement of the status display."
	HudScaleText="HUD Scaling"
	HudScaleHelp="Size of the status display."
	CrosshairText="Crosshair"
	CrosshairHelp="Shape of the crosshair."
	CrossScaleText="Crosshair Scale"
	CrossScaleHelp="Size of the crosshair."
	FlashText="Weapon Flash"
	FlashHelp="Flashes the screen when you fire, are hit or pick up items."
	AnimationText="Menu Animations"
	AnimationHelp="Animates the windows and the selection bar."
	PointerText="Menu Mouse Speed"
	PointerHelp="Speed of the pointer in the menu."
	OnText="On"
	OffText="Off"
}
