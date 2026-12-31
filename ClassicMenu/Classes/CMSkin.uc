//=============================================================================
// CMSkin: everything about the look. Settings are read from the ini file of the package.
// For components that look different, derive from it, override the Draw
// functions and set SkinName of the console to the new skin.
// Declare it transient as well, or it ends up in saved games.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMSkin extends CMObject
	transient
	config(ClassicMenu);

#exec TEXTURE IMPORT NAME=CMWhite FILE=Textures\CMWhite.pcx MIPS=OFF
#exec TEXTURE IMPORT NAME=CMShade FILE=Textures\CMShade.pcx MIPS=OFF
#exec TEXTURE IMPORT NAME=CMCursor FILE=Textures\CMCursor.pcx MIPS=OFF FLAGS=2

// Fonts, written as Package.Name.
var config string TitleFontName, MainFontName, SmallMainFontName, ListFontName, HelpFontName;

// Colors.
var config color TextColor, FocusColor, FrameColor, BorderColor, FocusBarColor, FillColor, WindowColor;
var config float ButtonSize;  // Arrow buttons of sliders and spin edits.
var config color ScrollColor; // Thumb and arrows of the scroll bar.

// Sizes and behaviour.
var config int MaxControlWidth;     // Longer option texts are cut off.
var config int PanelWidth, SliderWidth, ItemGap, WindowWidth, ScrollBarWidth;
var config int TextOffsetY;         // Fine tuning of the text position in a row.
var config float OpenTime;          // Seconds the panel takes to open and close, 0 = off.
var config float WindowOpenTime;    // The same for windows.
var config float FoldTime;          // Seconds the selection bar takes to fold or unfold, 0 = off.
var config float WindowMaxHeight;   // Largest window, as a part of the screen height.
var config int MaxRows;             // Most rows shown at once, 0 = as many as fit.
var config bool bAnimations;
var config bool bShowFocusBar, bShowFrame, bShowLogo, bUpperCaseTitles;
var config bool bShowWindowFrame;    // Line around windows.

// Graphics and sounds, written as Package.Name. Empty = none or built in.
var config string WindowTextureName;  // Background of windows, empty = original menu.
var config float CursorScale;         // Size of the pointer drawn by the menu, 1.0 = original.
var config int WindowShade;           // Brightness of that background, 0 to 255.
var config float WindowTextureScale;  // Its size, 1.0 = original, tiled. 0: fits the window width.
var config string PanelTextureName, LogoName, FlameName, CursorName;
var config string SelectSoundName, ModifySoundName, EnterSoundName;

var Font TitleFont, MainFont, SmallMainFont, ListFont, HelpFont;
var Texture PanelTexture, LogoTexture, FlameTexture, CursorTexture;
var Texture WindowTexture;
var Texture NaPaliLogo;      // Logo of Return to Na Pali, None if not installed.
var Sound SelectSnd, ModifySnd, EnterSnd;

function Init(CMConsole InRoot)
{
	Super.Init(InRoot);
	TitleFont = LoadFont(TitleFontName);
	MainFont = LoadFont(MainFontName);
	SmallMainFont = LoadFont(SmallMainFontName);
	ListFont = LoadFont(ListFontName);
	HelpFont = LoadFont(HelpFontName);
	PanelTexture = LoadTexture(PanelTextureName);
	WindowTexture = LoadTexture(WindowTextureName);
	if ( WindowTexture == None )
		WindowTexture = Texture'Menu2';          // Background of the original menu.
	LogoTexture = LoadTexture(LogoName);
	NaPaliLogo = LoadTexture("UPak.Logo.Return");
	if ( NaPaliLogo == None )
		NaPaliLogo = LoadTexture("UPak.Return");
	FlameTexture = LoadTexture(FlameName);
	if ( FlameTexture == None )
		FlameTexture = Texture'MenuBarrier';     // The flames behind it.
	CursorTexture = LoadTexture(CursorName);
	if ( CursorTexture == None )
		CursorTexture = Texture'CMCursor';
	SelectSnd = LoadSound(SelectSoundName);
	ModifySnd = LoadSound(ModifySoundName);
	EnterSnd = LoadSound(EnterSoundName);
}

function Font LoadFont(string FullName)
{
	if ( FullName == "" )
		return None;
	return Font(DynamicLoadObject(FullName, class'Font', true));
}

function Texture LoadTexture(string FullName)
{
	if ( FullName == "" )
		return None;
	return Texture(DynamicLoadObject(FullName, class'Texture', true));
}

function Sound LoadSound(string FullName)
{
	if ( FullName == "" )
		return None;
	return Sound(DynamicLoadObject(FullName, class'Sound', true));
}

// Uses the engine font if a configured one could not be loaded.
function SetFont(Canvas C, Font F)
{
	if ( F != None )
		C.Font = F;
	else
		C.Font = C.MedFont;
}

function float TextWidth(Canvas C, Font F, string Text)
{
	local float XL, YL;

	SetFont(C, F);
	C.StrLen(Text, XL, YL);
	return XL;
}

function float TextHeight(Canvas C, Font F)
{
	local float XL, YL;

	SetFont(C, F);
	C.StrLen("Ay", XL, YL);
	return YL;
}

// Top of a line of text centered in a row of height H.
function float TextTop(Canvas C, Font F, float Y, float H)
{
	return int(Y + 0.5 * (H - TextHeight(C, F))) + TextOffsetY;
}

// Basic drawing.
function DrawString(Canvas C, Font F, float X, float Y, string Text, bool bFocus)
{
	SetFont(C, F);
	if ( bFocus )
		C.DrawColor = FocusColor;
	else
		C.DrawColor = TextColor;
	C.Style = 1;
	C.SetPos(X, Y);
	C.DrawText(Text, false);
}

// A see through black over the whole screen.
function DrawDim(Canvas C, int Amount)
{
	C.DrawColor.R = 0;
	C.DrawColor.G = 0;
	C.DrawColor.B = 0;
	C.DrawColor.A = Clamp(Amount, 0, 255);
	C.Style = 5;             // Alpha blended: DrawColor.A counts.
	C.SetPos(0, 0);
	C.DrawTile(Texture'CMWhite', C.ClipX, C.ClipY, 0, 0, 4, 4);
	C.DrawColor.A = 255;
	C.Style = 1;
}

function DrawBox(Canvas C, float X, float Y, float W, float H, color BoxColor)
{
	C.DrawColor = BoxColor;
	C.Style = 1;
	C.SetPos(X, Y);
	C.DrawTile(Texture'CMWhite', W, H, 0, 0, 4, 4);
}

function DrawOutline(Canvas C, float X, float Y, float W, float H, color LineColor)
{
	DrawBox(C, X, Y, W, 1, LineColor);
	DrawBox(C, X, Y + H - 1, W, 1, LineColor);
	DrawBox(C, X, Y, 1, H, LineColor);
	DrawBox(C, X + W - 1, Y, 1, H, LineColor);
}

// The strip in the middle of the screen. Returns false while it is still opening.
function bool DrawPanel(Canvas C, float Width, float Part)
{
	local float X, Top, Y, H;

	X = 0.5 * (C.ClipX - Width);
	Top = 0.5 * C.ClipY * (1.0 - Part);
	H = C.ClipY - 2 * Top;

	C.DrawColor.R = 255;
	C.DrawColor.G = 255;
	C.DrawColor.B = 255;
	if ( PanelTexture != None )
	{
		C.Style = 1;
		for ( Y=Top; Y<Top+H; Y+=PanelTexture.VSize )
		{
			C.SetPos(X, Y);
			C.DrawTile(PanelTexture, Width, FMin(PanelTexture.VSize, Top + H - Y), 0, 0, PanelTexture.USize, FMin(PanelTexture.VSize, Top + H - Y));
		}
	}
	else
	{
		C.Style = 4;             // Modulated: darkens what is behind it.
		C.SetPos(X, Top);
		C.DrawTile(Texture'CMShade', Width, H, 0, 0, 4, 4);
	}
	C.Style = 1;

	if ( bShowFrame )
	{
		DrawBox(C, X, Top, 2, H, BorderColor);
		DrawBox(C, X + Width - 2, Top, 2, H, BorderColor);
	}
	return (Part >= 1.0);
}

// A logo set in the ini file wins. Otherwise the running game decides: the HUDs of
// Return to Na Pali come from the package UPak, as do their intro and menus.
function Texture CurrentLogo()
{
	local PlayerPawn P;

	if ( LogoTexture != None )
		return LogoTexture;
	P = GetPlayer();
	if ( (NaPaliLogo != None) && (P.HUDType != None) && (InStr(Caps(string(P.HUDType)), "UPAK.") == 0) )
		return NaPaliLogo;
	return Texture'Logo2';
}

// Flames and logo at the very bottom, placed like in the original menu.
function DrawLogo(Canvas C)
{
	local Texture Shown;

	if ( !bShowLogo )
		return;
	C.DrawColor.R = 255;
	C.DrawColor.G = 255;
	C.DrawColor.B = 255;
	Shown = CurrentLogo();
	C.Style = 3;
	C.SetPos(0.5 * (C.ClipX - FlameTexture.USize), C.ClipY - FlameTexture.VSize + 6);
	C.DrawTile(FlameTexture, FlameTexture.USize, FlameTexture.VSize, 0, 0, FlameTexture.USize, FlameTexture.VSize);
	C.Style = 2;
	C.SetPos(0.5 * (C.ClipX - Shown.USize), C.ClipY - Shown.VSize + 12);
	C.DrawIcon(Shown, 1.0);
	C.Style = 1;
}

// The large engine font has capital letters only.
function string Heading(string Title)
{
	if ( bUpperCaseTitles )
		return Caps(Title);
	return Title;
}

// Wrapped text in a block of the given width.
function DrawTextBlock(Canvas C, Font F, float X, float Y, float Width, string Text)
{
	local float OldClipX, OldClipY;

	OldClipX = C.ClipX;
	OldClipY = C.ClipY;
	C.SetOrigin(X, Y);
	C.SetClip(Width, OldClipY - Y);
	DrawString(C, F, 0, 0, Text, false);
	C.SetOrigin(0, 0);
	C.SetClip(OldClipX, OldClipY);
}

// A frame with a line of text. While it is typed into, a cursor follows the text.
function DrawEditBox(Canvas C, float X, float Y, float W, string Text, bool bFocus, bool bTyping)
{
	local float High;

	High = TextHeight(C, ListFont) + 4;
	DrawBox(C, X, Y - 2, W, High, WindowColor);
	if ( bTyping )
		DrawOutline(C, X, Y - 2, W, High, FillColor);
	else
		DrawOutline(C, X, Y - 2, W, High, FrameColor);
	if ( bTyping )
		Text = Text$"_";
	// The end of a long text stays visible.
	while ( (Len(Text) > 1) && (TextWidth(C, ListFont, Text) > W - 12) )
		Text = Mid(Text, 1);
	DrawString(C, ListFont, X + 6, Y, Text, bFocus || bTyping);
}

// The inside of a window. The texture is scaled to the width of the window,
// keeping its proportions, and repeats downwards if the window is taller.
function DrawWindowBack(Canvas C, float X, float Y, float W, float H)
{
	local float Zoom;

	DrawBox(C, X, Y, W, H, WindowColor);
	if ( WindowTexture == None )
		return;
	C.DrawColor.R = Clamp(WindowShade, 0, 255);
	C.DrawColor.G = C.DrawColor.R;
	C.DrawColor.B = C.DrawColor.R;
	C.Style = 1;
	C.bNoSmooth = false;
	C.SetPos(X, Y);
	// Screen pixels for one pixel of the texture.
	if ( WindowTextureScale > 0 )
		Zoom = FClamp(WindowTextureScale, 0.1, 4.0);
	else
		Zoom = FMax(W, 1) / FMax(WindowTexture.USize, 1);
	C.DrawTile(WindowTexture, W, H, 0, 0, W / Zoom, H / Zoom);
}

function DrawWindow(Canvas C, float X, float Y, float W, float H, float TitleH, string Title)
{
	DrawWindowBack(C, X, Y, W, H);
	DrawBox(C, X + 2, Y + 2, W - 4, TitleH - 2, FocusBarColor);
	if ( bShowWindowFrame )
		DrawOutline(C, X, Y, W, H, FrameColor);
	DrawBox(C, X, Y + TitleH, W, 1, FrameColor);
	DrawString(C, TitleFont, X + 12, TextTop(C, TitleFont, Y, TitleH), Heading(Title), true);
}

function DrawTab(Canvas C, float X, float Y, float W, float H, string Text, bool bActive, bool bFocus)
{
	if ( bActive )
		DrawBox(C, X, Y, W, H, FocusBarColor);
	DrawOutline(C, X, Y, W, H, FrameColor);
	if ( bFocus )
		DrawBox(C, X + 1, Y + H - 3, W - 2, 3, FillColor);
	DrawString(C, ListFont, X + 12, TextTop(C, ListFont, Y, H), Text, bActive);
}

function DrawTitle(Canvas C, string Title, float Width)
{
	Title = Heading(Title);
	DrawString(C, TitleFont, 0.5 * (C.ClipX - TextWidth(C, TitleFont, Title)), 8, Title, true);
	DrawBox(C, 0.5 * (C.ClipX - Width) + 16, 12 + TextHeight(C, TitleFont), Width - 32, 1, FrameColor);
}

// Wrapped text near the bottom. Left out if it would cover the list.
function DrawHelp(Canvas C, float ListBottom, float Width, string Text)
{
	local float OldClipX, OldClipY, XL, YL, Y, Bottom;

	if ( Text == "" )
		return;
	OldClipX = C.ClipX;
	OldClipY = C.ClipY;
	Bottom = 24;
	if ( bShowLogo )
		Bottom += CurrentLogo().VSize;

	SetFont(C, HelpFont);
	C.SetOrigin(0.5 * (OldClipX - Width) + 16, 0);
	C.SetClip(Width - 32, OldClipY);
	C.SetPos(0, 0);
	C.StrLen(Text, XL, YL);
	Y = OldClipY - Bottom - YL;
	if ( Y >= ListBottom + 8 )
		DrawString(C, HelpFont, 0, Y, Text, false);
	C.SetOrigin(0, 0);
	C.SetClip(OldClipX, OldClipY);
}

// Components. Override these for a different look.
// Open runs from 0 to 1: the bar unfolds from the middle of its row.
function DrawFocusBar(Canvas C, float X, float Y, float W, float H, float Open)
{
	local float High;

	High = H * Open;
	if ( !bShowFocusBar || (High < 1) )
		return;
	C.DrawColor = FocusBarColor;
	C.Style = 3;                 // Translucent.
	C.SetPos(X, Y + 0.5 * (H - High));
	C.DrawTile(Texture'CMWhite', W, High, 0, 0, 4, 4);
	C.Style = 1;
}

// The empty frame shown while a window opens or closes.
function DrawWindowFrame(Canvas C, float X, float Y, float W, float H)
{
	DrawWindowBack(C, X, Y, W, H);
	if ( bShowWindowFrame )
		DrawOutline(C, X, Y, W, H, FrameColor);
}

function DrawScrollBar(Canvas C, float X, float Y, float W, float H, float ThumbY, float ThumbH, bool bLit)
{
	local int Shift;
	local color Paint;

	// Brighter while the mouse scrolls.
	Paint = ScrollColor;
	if ( bLit )
		Paint = FillColor;

	DrawOutline(C, X, Y, W, H, BorderColor);
	Shift = DrawButtonFace(C, X, Y, W, W, BorderColor);
	DrawArrow(C, X + Shift, Y + Shift, W, true, Paint);
	Shift = DrawButtonFace(C, X, Y + H - W, W, W, BorderColor);
	DrawArrow(C, X + Shift, Y + H - W + Shift, W, false, Paint);
	DrawBox(C, X + 2, ThumbY, W - 4, ThumbH, Paint);
}

// The preview picture of a saved game. Without one, a placeholder is shown.
function DrawPreview(Canvas C, float X, float Y, float W, float H, Texture Picture, string Missing)
{
	DrawBox(C, X, Y, W, H, BorderColor);
	if ( Picture != None )
	{
		C.DrawColor.R = 255;
		C.DrawColor.G = 255;
		C.DrawColor.B = 255;
		C.Style = 1;
		C.SetPos(X, Y);
		C.DrawTile(Picture, W, H, 0, 0, Picture.USize, Picture.VSize);
	}
	else
		DrawString(C, HelpFont, X + 0.5 * (W - TextWidth(C, HelpFont, Missing)), TextTop(C, HelpFont, Y, H), Missing, false);
	DrawOutline(C, X, Y, W, H, FrameColor);
}

// A small triangle made of lines.
function DrawArrow(Canvas C, float X, float Y, float Size, bool bUp, color ArrowColor)
{
	local int i, Rows;

	Rows = int(Size / 3);
	for ( i=0; i<Rows; i++ )
	{
		if ( bUp )
			DrawBox(C, X + 0.5 * Size - i - 1, Y + 0.3 * Size + i, 2 * i + 2, 1, ArrowColor);
		else
			DrawBox(C, X + 0.5 * Size - i - 1, Y + 0.7 * Size - i, 2 * i + 2, 1, ArrowColor);
	}
}

function float CheckBoxSize(float H)
{
	return FClamp(H - 6, 8, 16);
}

function DrawCheckBox(Canvas C, float X, float Y, float H, bool bChecked, string Text, bool bFocus)
{
	local float Size, Top;

	Size = CheckBoxSize(H);
	Top = Y + 0.5 * (TextHeight(C, ListFont) - Size);
	DrawOutline(C, X, Top, Size, Size, FrameColor);
	if ( bChecked )
		DrawBox(C, X + 3, Top + 3, Size - 6, Size - 6, FillColor);
	DrawString(C, ListFont, X + Size + 8, Y, Text, bFocus);
}

// A button is down while the left mouse button, pressed on it, is still over it.
function bool Pressed(float X, float Y, float W, float H)
{
	if ( !Root.bMouseDown )
		return false;
	if ( (Root.PressX < X) || (Root.PressX >= X + W) || (Root.PressY < Y) || (Root.PressY >= Y + H) )
		return false;
	return (Root.MouseX >= X) && (Root.MouseX < X + W) && (Root.MouseY >= Y) && (Root.MouseY < Y + H);
}

// Back and frame of a button. Returns how far its content moves down and right.
function int DrawButtonFace(Canvas C, float X, float Y, float W, float H, color LineColor)
{
	if ( !Pressed(X, Y, W, H) )
	{
		DrawOutline(C, X, Y, W, H, LineColor);
		return 0;
	}
	DrawBox(C, X, Y, W, H, FrameColor);
	DrawOutline(C, X, Y, W, H, FillColor);
	return 1;
}

// A framed button with a triangle pointing to the left or right. Y is the top of
// the line of text the button belongs to.
function DrawSideButton(Canvas C, float X, float Y, bool bLeft)
{
	local int i, Columns, Shift;
	local float Top;
	local color ArrowColor;

	Top = int(Y + 0.5 * (TextHeight(C, ListFont) - ButtonSize));
	Shift = DrawButtonFace(C, X, Top, ButtonSize, ButtonSize, FrameColor);
	ArrowColor = FillColor;
	if ( Shift > 0 )
		ArrowColor = FocusColor;
	X += Shift;
	Top += Shift;
	Columns = int(ButtonSize / 3);
	for ( i=0; i<Columns; i++ )
	{
		if ( bLeft )
			DrawBox(C, X + 0.3 * ButtonSize + i, Top + 0.5 * ButtonSize - i - 1, 1, 2 * i + 2, ArrowColor);
		else
			DrawBox(C, X + 0.7 * ButtonSize - i, Top + 0.5 * ButtonSize - i - 1, 1, 2 * i + 2, ArrowColor);
	}
}

// Width from the left to the right button, the same for sliders and spin edits.
// A text too long for the room between the buttons widens its control.
function float ControlWidth(float TextW)
{
	return FMax(SliderWidth + 2 * ButtonSize + 12, FMin(TextW + 2 * ButtonSize + 8, MaxControlWidth));
}

// X is the left button. The track of width W starts behind it.
function DrawSlider(Canvas C, float X, float Y, float W, float Fraction, bool bFocus)
{
	local float Mid;
	local color KnobColor;

	Mid = Y + 0.5 * TextHeight(C, ListFont);
	DrawSideButton(C, X, Y, true);
	DrawSideButton(C, X + ButtonSize + 12 + W, Y, false);
	X += ButtonSize + 6;
	DrawOutline(C, X, Mid - 3, W, 6, FrameColor);
	DrawBox(C, X + 1, Mid - 2, (W - 2) * Fraction, 4, FillColor);
	if ( bFocus )
		KnobColor = FocusColor;
	else
		KnobColor = TextColor;
	DrawBox(C, X + (W - 6) * Fraction, Mid - 7, 6, 14, KnobColor);
}

function DrawSpinEdit(Canvas C, float X, float Y, float W, string Text, bool bFocus)
{
	while ( (Len(Text) > 3) && (TextWidth(C, ListFont, Text) > W - 2 * ButtonSize - 6) )
		Text = Left(Text, Len(Text) - 3)$"..";
	DrawSideButton(C, X, Y, true);
	DrawString(C, ListFont, X + 0.5 * (W - TextWidth(C, ListFont, Text)), Y, Text, bFocus);
	DrawSideButton(C, X + W - ButtonSize, Y, false);
}

function DrawChoice(Canvas C, float X, float Y, float W, float H, string Text, bool bFocus)
{
	local int Shift;

	if ( bFocus )
		Shift = DrawButtonFace(C, X, Y, W, H, FillColor);
	else
		Shift = DrawButtonFace(C, X, Y, W, H, FrameColor);
	DrawString(C, ListFont, X + 0.5 * (W - TextWidth(C, ListFont, Text)) + Shift, Y + 0.5 * (H - TextHeight(C, ListFont)) + Shift, Text, bFocus);
}

function DrawCursor(Canvas C, float X, float Y)
{
	C.DrawColor.R = 255;
	C.DrawColor.G = 255;
	C.DrawColor.B = 255;
	C.Style = 2;
	C.SetPos(X, Y);
	C.DrawIcon(CursorTexture, FClamp(CursorScale, 0.25, 4.0));
	C.Style = 1;
}

// Sounds.
function Play(Sound S)
{
	if ( S != None )
		GetPlayer().PlaySound(S,, 2.0);
}

function PlaySelect()
{
	Play(SelectSnd);
}

function PlayModify()
{
	Play(ModifySnd);
}

function PlayEnter()
{
	Play(EnterSnd);
}

defaultproperties
{
	TitleFontName="Engine.LargeFont"
	MainFontName="Engine.LargeFont"
	SmallMainFontName="Engine.BigFont"
	ListFontName="Engine.MedFont"
	HelpFontName="Engine.MedFont"
	TextColor=(R=140,G=140,B=140)
	FocusColor=(R=255,G=255,B=255)
	FrameColor=(R=40,G=110,B=40)
	BorderColor=(R=16,G=44,B=16)
	FocusBarColor=(R=10,G=45,B=10)
	FillColor=(R=80,G=220,B=80)
	ScrollColor=(R=30,G=90,B=30)
	PanelWidth=300
	SliderWidth=120
	MaxControlWidth=260
	ItemGap=40
	TextOffsetY=0
	OpenTime=0.150000
	bShowFocusBar=True
	bShowFrame=True
	bShowWindowFrame=True
	bShowLogo=True
	bUpperCaseTitles=True
	bAnimations=True
	WindowOpenTime=0.120000
	FoldTime=0.060000
	WindowMaxHeight=0.800000
	MaxRows=0
	ScrollBarWidth=12
	ButtonSize=16
	WindowColor=(R=5,G=12,B=5)
	WindowWidth=540
	CursorScale=1.000000
	WindowShade=255
	WindowTextureScale=2.110000
	WindowTextureName="UnrealShare.MenuGfx.Menu2"
	FlameName="UnrealShare.MenuGfx.MenuBarrier"
	CursorName="ClassicMenu.CMCursor"
	PanelTextureName=""
	LogoName=""
	SelectSoundName="UnrealShare.Menu.Updown3"
	ModifySoundName="UnrealShare.Menu.Select4"
	EnterSoundName="UnrealShare.Menu.Select4"
}
