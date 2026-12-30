ClassicMenu - "New Classic Menu" for Unreal Gold version 227k
=============================================================

Author: Jan Urbansky
URL: https://www.ego-creations.de

A main menu in a fresh new look of the original Unreal menu, for keyboard and mouse usage.

Install
  1. Extract the ZIP into the Unreal directory. The folders ClassicMenu, System and Help go
     next to (into) the existing folders: System gets ClassicMenu.ini, .int and .det,
     Help gets this file.
     Updating: delete the folder ClassicMenu\Classes before extracting.

Compile
  2. In System\Unreal.ini, section [Editor.EditorEngine], add after the other EditPackages lines:
       EditPackages=ClassicMenu
  3. Delete System\ClassicMenu.u if it exists, then run in the System folder:  ucc make

Activate
  4. In System\Unreal.ini, section [Engine.Engine]:  Console=ClassicMenu.CMConsole
     To go back:  Console=UMenu.UnrealConsole

Controls
  Keyboard: Up/Down select, Left/Right change, Enter or Space confirm, Esc back, Y/N in the quit question.
            Delete or Backspace on the Keys tab removes the keys of an action.
            Tab or PageUp/PageDown switch tabs; Up from the first item reaches the tab row.
  Mouse:    move to select, left click confirm, drag sliders, right click back, wheel scrolls or selects.
            Resolution: click the arrows to step, click the value or label to apply.

Customize (System\ClassicMenu.ini, no compiling needed)
  Pointer   Windows moves the menu pointer, MouseSpeed has no effect then.
            bUseTextureCursor=True: the menu draws its own pointer. CursorScale in
            [ClassicMenu.CMSkin] sets its size, 1.0 = original. In fullscreen it moves
            at the speed of MouseSpeed, in a window Windows still moves it.
  Fonts     TitleFontName, MainFontName, SmallMainFontName, ListFontName, HelpFontName
            written as Package.Name. The engine fonts are green, so colors only change their
            brightness. For other text colors use an own white font.
  Colors    TextColor, FocusColor, FrameColor, BorderColor, FocusBarColor, FillColor, WindowColor,
            ScrollColor (scroll bar and its arrows)
  Sizes     PanelWidth (minimum), SliderWidth, ItemGap (smallest space before a value),
            ButtonSize (arrow buttons), TextOffsetY, OpenTime, bShowFocusBar, bShowFrame (menu strip), bShowWindowFrame, bShowLogo, WindowWidth, bUpperCaseTitles
  Windows   WindowTextureName (empty = original menu background), WindowShade 0-255
            WindowTextureScale: 1.0 = original size, tiled; 0 = fit to the window width
  Graphics  PanelTextureName, LogoName, FlameName (empty = original), CursorName
            With an empty LogoName the menu shows the Na Pali logo in Return to Na Pali
            and the Unreal logo otherwise.
  Sounds    SelectSoundName, ModifySoundName, EnterSoundName
  Controls  MaxControlWidth (widest value control on a page)
  A package of your own has to be in one of the Paths of Unreal.ini (Textures or System).

Customize components
  Derive from CMSkin, override DrawCheckBox, DrawSlider, DrawSpinEdit, DrawChoice,
  DrawFocusBar, DrawScrollBar or DrawPanel, and set SkinName in [ClassicMenu.CMConsole].
  Example:
      class MySkin extends CMSkin;

      function DrawFocusBar(Canvas C, float X, float Y, float W, float H, float Open)
      {
          DrawOutline(C, X, Y + 0.5 * H * (1 - Open), W, H * Open, FillColor);
      }

Animation
  Off for everything: bAnimations=False in ClassicMenu.ini.
  Off for one menu:   bAnimated=False in its defaultproperties.
  Times:  OpenTime (strip), WindowOpenTime, FoldTime (selection bar)

Scrolling
  Pages that do not fit get a scroll bar (wheel, arrows, drag, click on the track).
  The window height follows the longest page, limited by WindowMaxHeight (part of the
  screen) and MaxRows (0 = no limit). To try it, set MaxRows=4.
  A menu or page takes up to 96 items.

Contents
  Main menu      Game, Multiplayer, Options, Tools, Help, Quit
  Game           New Game, Load Game, Save Game
                 (Save Game only while a single player game is played)
  New Game       window: Game Options, Player Setup, BotMatch, Mutators
                 campaigns, seven difficulties, classic balance, mirror mode.
                 Mutator selection: ClassicMenu.ini [ClassicMenu.CMMutatorsPage].
  Load / Save    window with all saved games of the game, their pictures and, where saved
                 with this menu, details (User.ini [ClassicMenu.CMSlotData], save
                 numbers below 20).
  Multiplayer    Player Setup (name, team, character, skin, face, spectator, preview),
                 Join Game (server browser: Internet, LAN, Favorites, Recent, Address),
                 Start Server (match, mutators, map cycle, bots, server information;
                 listen or dedicated), Disconnect and Reconnect.
  Server lists   master servers as in the game's browser, or an own list in
                 ClassicMenu.ini [ClassicMenu.CMServerStore]: Masters[0]=address:port
                 Needs the package IpDrv (EditPackages=IpDrv before ClassicMenu).
  Options        window: Game, Video, Audio, Controls, Keys, HUD
                 Video holds the screen settings and the detail settings.
                 GUI Scaling draws this menu in normal or double size (1280x720 or more),
                 ClassicMenu.ini [ClassicMenu.CMConsole]: bDoubleSize.
                 Background Dim darkens the game behind the menu (Off, Light, Medium,
                 Strong). In the ini file: BackgroundDim, 0 to 255.
                 HUD shows a preview of the HUD layout and the crosshair.
                 Game holds Weapon Auto Switch.
                 Keys lists the actions by category, as the game and mods define them.
  Tools          demos (record, play), music, admin (network games), TimeDemo, log.
                 Admin: join the server with the admin password.
  Mods           shown under Tools once a mod registers a class derived from CMModItem,
                 in its .int file, section [Public]:
                 Object=(Name=MyMod.MyItem,Class=Class,MetaClass=ClassicMenu.CMModItem,
                 Description="Caption,Help")   (one line)
                 Mods written for UMenu are not listed, they need UWindow.
  Help           menu controls, troubleshooting, credits.
  Quit           question


Activation in the game
  Once ClassicMenu is compiled, Options > Game > Console offers every installed console,
  ClassicMenu among them. Choosing another one replaces this menu.

Debug Mode
  Off by default. To switch it on, close the game and set bDebugMenu=True in
  ClassicMenu.ini, section [ClassicMenu.CMConsole].
  Tools, Debug Mode holds the settings of ClassicMenu.ini. Changes are applied and saved
  at once. Undo Changes restores a page. A new StartMenuName counts the next time the
  menu is opened.

Translation
  ClassicMenu.det holds the German texts. For another language, copy ClassicMenu.int to a
  file with the extension of that language and translate it.
  Save language files as UTF-8 without BOM.


Copyright (c) 2026, EGO-CREATIONS
