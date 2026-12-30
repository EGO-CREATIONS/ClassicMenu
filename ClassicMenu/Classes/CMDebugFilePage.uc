//=============================================================================
// CMDebugFilePage: fonts, textures and sounds, written as Package.Name.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMDebugFilePage extends CMDebugPage;

function Setup()
{
	AddText(FromSkin, "TitleFontName", "TitleFontName", 0);
	AddText(FromSkin, "MainFontName", "MainFontName", 0);
	AddText(FromSkin, "SmallMainFontName", "SmallMainFontName", 0);
	AddText(FromSkin, "ListFontName", "ListFontName", 0);
	AddText(FromSkin, "HelpFontName", "HelpFontName", 0);
	AddText(FromSkin, "WindowTextureName", "WindowTextureName", 0);
	AddText(FromSkin, "PanelTextureName", "PanelTextureName", 0);
	AddText(FromSkin, "LogoName", "LogoName", 0);
	AddText(FromSkin, "FlameName", "FlameName", 0);
	AddText(FromSkin, "CursorName", "CursorName", 0);
	AddText(FromSkin, "SelectSoundName", "SelectSoundName", 0);
	AddText(FromSkin, "ModifySoundName", "ModifySoundName", 0);
	AddText(FromSkin, "EnterSoundName", "EnterSoundName", 0);
	FinishSetup();
}

defaultproperties
{
	Title="Files"
}
