//=============================================================================
// CMConsole: opens the menu, feeds it with input and draws it.
// See README.txt for how to activate it.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMConsole extends Console
	transient
	config(ClassicMenu);

// Fully transparent, hides the Windows pointer behind the pointer of the menu.
#exec TEXTURE IMPORT NAME=CMNoCursor FILE=Textures\CMNoCursor.pcx MIPS=OFF FLAGS=2

var config string SkinName, StartMenuName;
var CMSkin Skin;
var CMManager Manager;
var CMKeyItem Capture;       // Item waiting for the key to bind.
var CMEditBox Editing;       // Text which is being typed.
var bool bSkipSpace;         // The space which started the typing.
var HUD SavedHud;            // The HUD of the game while the menu is open.
var bool bCheckHand;         // A level was loaded: see to the weapon hand.
var bool bWindowed;          // The game runs in a window or borderless.
var UnrealCursor HiddenCursor;

var config float MouseSpeed;
var config bool bUseTextureCursor;  // Draws the cursor texture. MouseSpeed counts in fullscreen.
var config bool bDebugMenu;  // Shows the debug menu under Tools. Only set in the ini file.
var config bool bDoubleSize; // Draws the menu twice as large.
var float GuiScale;          // Factor in use. Mouse positions are given in menu pixels.
var config int BackgroundDim; // Darkens the game behind the menu, 0 = off, up to 255.
var float MouseX, MouseY, OldMouseX, OldMouseY;
var bool bCursorPlaced;
var bool bMouseDown;         // The left button is held.
var float PressX, PressY;    // Where it went down.

// The menu objects live in the level and are created again after a level change.
function CreateObjects()
{
	local class<CMSkin> SkinType;

	if ( (Manager != None) && !Manager.bDeleteMe )
		return;
	SkinType = class<CMSkin>(DynamicLoadObject(SkinName, class'Class', true));
	if ( SkinType == None )
		SkinType = class'CMSkin';
	Skin = Viewport.Actor.Spawn(SkinType);
	Skin.Init(Self);
	Manager = Viewport.Actor.Spawn(class'CMManager');
	Manager.Init(Self);
}

// Used when another skin has been chosen.
function ReloadSkin()
{
	local class<CMSkin> SkinType;

	SkinType = class<CMSkin>(DynamicLoadObject(SkinName, class'Class', true));
	if ( SkinType == None )
		SkinType = class'CMSkin';
	if ( SkinType == Skin.Class )
		return;
	Skin.Destroy();
	Skin = Viewport.Actor.Spawn(SkinType);
	Skin.Init(Self);
}

function StartMenu()
{
	local class<CMMenu> MenuType;

	MenuType = class<CMMenu>(DynamicLoadObject(StartMenuName, class'Class', true));
	if ( MenuType == None )
		MenuType = class'CMMainMenu';
	Manager.Open(MenuType);
}

// While the menu is open an empty HUD takes the place of the one of the game.
// That also hides overlays which ignore open menus, such as the intro logos.
function HideHud()
{
	local PlayerPawn P;
	local CMBlankHud Blank;

	P = Viewport.Actor;
	if ( P == None )
		return;
	P.bShowMenu = false;
	if ( CMBlankHud(P.myHUD) != None )
		return;
	Blank = P.Spawn(class'CMBlankHud', P);
	if ( Blank == None )
		return;
	SavedHud = P.myHUD;
	P.myHUD = Blank;
}

function RestoreHud()
{
	local PlayerPawn P;

	P = Viewport.Actor;
	if ( (P != None) && (CMBlankHud(P.myHUD) != None) )
	{
		P.myHUD.Destroy();
		P.myHUD = SavedHud;      // None makes the player create a new one.
	}
	SavedHud = None;
}

// A saved game brings back the weapon hand of the time it was saved, and the
// engine does not apply the setting of the player again. Done here instead.
function ApplyWeaponHand()
{
	local PlayerPawn P;

	P = Viewport.Actor;
	if ( (P.Level.NetMode != NM_Standalone) || (P.Level.Game == None) || !P.Level.Game.bIsSavedGame )
		return;
	P.ChangeSetHand(HandName(class'PlayerPawn'.default.Handedness));
}

function string HandName(float Hand)
{
	if ( Hand == 1 )
		return "Left";
	if ( Hand == 0 )
		return "Center";
	if ( Hand == 2 )
		return "Hidden";
	return "Right";
}

function bool MenuIsOpen()
{
	return (Manager != None) && Manager.IsOpen();
}

function OpenMenus()
{
	local PlayerPawn P;

	P = Viewport.Actor;
	if ( P == None )
		return;
	CreateObjects();
	HideHud();
	P.WalkBob = vect(0,0,0);
	if ( P.Level.NetMode == NM_Standalone )
		P.SetPause(true);
	ConsoleDest = 0.0;
	Viewport.bShowWindowsMouse = true;   // PostRender decides.
	bCursorPlaced = false;
	if ( !Manager.IsOpen() )
	{
		StartMenu();
		Skin.PlayEnter();
	}
}

function CloseMenus()
{
	bMouseDown = false;
	Capture = None;
	if ( Editing != None )
		Editing.Commit();
	Editing = None;
	Manager.CloseAll();
	RestoreHud();
	Viewport.bShowWindowsMouse = false;
	Viewport.CustomCursor = None;
	if ( (Viewport.Actor != None) && (Viewport.Actor.Level.NetMode == NM_Standalone) )
		Viewport.Actor.SetPause(false);
}

event bool KeyEvent( EInputKey Key, EInputAction Action, FLOAT Delta )
{
	local byte Code;

	// While a console command is typed, the console owns the keyboard.
	if ( bTyping )
		return Super.KeyEvent(Key, Action, Delta);

	if ( !MenuIsOpen() )
	{
		if ( (Action == IST_Press) && (Key == IK_Escape) )
		{
			OpenMenus();
			return true;
		}
		return Super.KeyEvent(Key, Action, Delta);
	}

	if ( Action == IST_Axis )
	{
		if ( Key == IK_MouseX )
			MouseX += MouseSpeed * Delta / GuiScale;
		else if ( Key == IK_MouseY )
			MouseY -= MouseSpeed * Delta / GuiScale;
		return true;
	}

	// Releases go on to the game, so that no key stays pressed.
	if ( Action == IST_Release )
	{
		if ( Key == IK_LeftMouse )
		{
			UpdateMouse();
			// Buttons act here, while they still count as pressed.
			if ( bMouseDown && !Manager.Busy() )
				Manager.Top().MouseUp();
			bMouseDown = false;
			if ( Manager.IsOpen() )
				Manager.Top().MouseRelease();
		}
		return false;
	}

	if ( Action != IST_Press )
		return true;

	if ( Capture != None )
	{
		Code = Key;
		Capture.KeyPressed(Code);
		return true;
	}

	// Screenshots work in the menu too: the game handles the key.
	if ( IsShotKey(Key) )
		return false;

	if ( Editing != None )
	{
		switch ( Key )
		{
			case IK_Enter:
				Editing.Commit();
				Skin.PlayEnter();
				return true;
			case IK_Escape:
			case IK_RightMouse:
				Editing.Cancel();
				return true;
			case IK_Backspace:
			case IK_Delete:
				Editing.BackSpace();
				return true;
			case IK_LeftMouse:
				UpdateMouse();
				if ( !Editing.Contains(MouseX, MouseY) )
					Editing.Commit();
				break;
			case IK_Up:
			case IK_Down:
			case IK_Tab:
			case IK_PageUp:
			case IK_PageDown:
			case IK_MouseWheelUp:
			case IK_MouseWheelDown:
				Editing.Commit();
				break;
			default:
				return true;     // The characters arrive in KeyType.
		}
		MenuKey(Key);
		return true;
	}

	if ( Super.KeyEvent(Key, Action, Delta) )    // Console key.
		return true;

	MenuKey(Key);
	return true;
}

// Is the key bound to a command such as SHOT?
function bool IsShotKey(EInputKey Key)
{
	local byte Code;
	local string KeyName, Binding;

	Code = Key;
	KeyName = Viewport.Actor.ConsoleCommand("KEYNAME "$Code);
	if ( KeyName == "" )
		return false;
	Binding = Viewport.Actor.ConsoleCommand("KEYBINDING "$KeyName);
	return InStr(Caps(Binding), "SHOT") != -1;
}

// Typed characters.
event bool KeyType(EInputKey Key)
{
	local int Code;

	if ( bTyping || !MenuIsOpen() )
		return Super.KeyType(Key);
	Code = Key;
	if ( bSkipSpace && (Code == 32) )
	{
		bSkipSpace = false;
		return true;
	}
	bSkipSpace = false;
	if ( (Editing != None) && (Code >= 32) && (Code != 127) )
		Editing.TypeChar(Code);
	return true;
}

function MenuKey(EInputKey Key)
{
	local CMMenu M;
	local byte Code;

	if ( Manager.Busy() )
		return;
	M = Manager.Top();
	switch ( Key )
	{
		case IK_Up:
			M.Navigate(-1);
			break;
		case IK_Down:
			M.Navigate(1);
			break;
		case IK_MouseWheelUp:
			M.Wheel(-1);
			break;
		case IK_MouseWheelDown:
			M.Wheel(1);
			break;
		case IK_Left:
			M.Adjust(-1);
			break;
		case IK_Right:
			M.Adjust(1);
			break;
		case IK_Tab:
		case IK_PageDown:
			M.SwitchPage(1);
			break;
		case IK_PageUp:
			M.SwitchPage(-1);
			break;
		case IK_Enter:
		case IK_Space:
			M.Accept();
			bSkipSpace = (Key == IK_Space) && (Editing != None);
			break;
		case IK_Delete:
		case IK_Backspace:
			M.EraseSelected();
			break;
		case IK_Escape:
		case IK_RightMouse:
			Skin.PlayEnter();
			Manager.Back();
			break;
		case IK_LeftMouse:
			UpdateMouse();
			if ( M.OpenAmount >= 1 )
			{
				bMouseDown = true;
				PressX = MouseX;
				PressY = MouseY;
				M.MousePress(MouseX, MouseY);
			}
			break;
		default:
			Code = Key;
			M.KeyChar(Chr(Code));
	}
}

// Does Windows move the pointer? MouseSpeed has no say then.
// In a window the game gets no mouse movement while the menu is open,
// so only the position of Windows is left there.
function bool SystemPointer()
{
	return (!bUseTextureCursor || bWindowed) && Viewport.bWindowsMouseAvailable;
}

// The window driver tells the mode: Fullscreen, Borderless or Windowed. Only
// fullscreen captures the mouse, the others leave it to Windows.
function bool IsWindowed()
{
	local string Mode;

	Mode = Viewport.Actor.ConsoleCommand("GetScreenMode");
	return (Mode ~= "Windowed") || (Mode ~= "Borderless");
}

function UpdateMouse()
{
	if ( SystemPointer() )
	{
		MouseX = Viewport.WindowsMouseX / GuiScale;
		MouseY = Viewport.WindowsMouseY / GuiScale;
	}
}

event Tick( float Delta )
{
	Super.Tick(Delta);

	if ( (Viewport == None) || (Viewport.Actor == None) )
		return;

	if ( bCheckHand )
	{
		bCheckHand = false;
		ApplyWeaponHand();
	}

	if ( MenuIsOpen() )
	{
		// Something else asked for the old menu: stay in charge.
		if ( IsInState('Menuing') )
			GotoState('');
		HideHud();
		Manager.Update(Delta);
	}
	else if ( Viewport.Actor.bShowMenu )
	{
		GotoState('');
		OpenMenus();
	}
}

function DrawLevelAction( canvas C )
{
	// No "paused" message over the menu.
	if ( !MenuIsOpen() )
		Super.DrawLevelAction(C);
}

event PostRender( canvas C )
{
	local bool bOpen;

	bOpen = MenuIsOpen();
	if ( bOpen )
	{
		if ( BackgroundDim > 0 )
			Skin.DrawDim(C, BackgroundDim);
		// Double size needs room: below 1280x720 the menu stays as it is.
		GuiScale = 1;
		if ( bDoubleSize && (C.ClipX >= 1280) && (C.ClipY >= 720) )
			GuiScale = 2;
		if ( GuiScale > 1 )
			C.PushCanvasScale(GuiScale, true);
		// The setting and the window mode may change while the menu is open.
		bWindowed = bUseTextureCursor && IsWindowed();
		Viewport.bShowWindowsMouse = !bUseTextureCursor || bWindowed;
		// In a window Windows still has to report the position, so its
		// pointer stays switched on and only gets an empty picture.
		if ( bWindowed )
			Viewport.CustomCursor = HiddenCursor;
		else
			Viewport.CustomCursor = None;
		UpdateMouse();
		if ( !bCursorPlaced )
		{
			if ( !SystemPointer() )
			{
				MouseX = 0.5 * C.ClipX + 140;
				MouseY = 0.5 * C.ClipY;
			}
			OldMouseX = MouseX;
			OldMouseY = MouseY;
			bCursorPlaced = true;
		}
		MouseX = FClamp(MouseX, 0, C.ClipX - 1);
		MouseY = FClamp(MouseY, 0, C.ClipY - 1);

		// Only a moving mouse changes the selection.
		if ( (MouseX != OldMouseX) || (MouseY != OldMouseY) )
		{
			if ( !Manager.Busy() && (Capture == None) )
				Manager.Top().MouseMove(MouseX, MouseY);
			OldMouseX = MouseX;
			OldMouseY = MouseY;
		}
		Manager.Top().Draw(C);
		if ( GuiScale > 1 )
			C.PopCanvasScale();
		C.Reset();
	}

	Super.PostRender(C);

	if ( bOpen && (bWindowed || !SystemPointer()) )
	{
		if ( GuiScale > 1 )
			C.PushCanvasScale(GuiScale, true);
		Skin.DrawCursor(C, MouseX, MouseY);
		if ( GuiScale > 1 )
			C.PopCanvasScale();
	}
}

event NotifyLevelChange()
{
	Super.NotifyLevelChange();
	bCheckHand = true;
	if ( MenuIsOpen() )
	{
		RestoreHud();
		Viewport.bShowWindowsMouse = false;
		Viewport.CustomCursor = None;
	}
	Manager = None;
	Skin = None;
	Capture = None;
	bMouseDown = false;
}

defaultproperties
{
	Begin Object Class=UnrealCursor Name=CMHiddenCursor
		Frames(0)=Texture'CMNoCursor'
		FallbackCursor=0
	End Object
	HiddenCursor=CMHiddenCursor
	SkinName="ClassicMenu.CMSkin"
	StartMenuName="ClassicMenu.CMMainMenu"
	MouseSpeed=0.600000
	GuiScale=1.000000
}
