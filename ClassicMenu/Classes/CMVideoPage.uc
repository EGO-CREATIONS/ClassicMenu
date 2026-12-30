//=============================================================================
// CMVideoPage: screen settings and detail of the world and the models.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMVideoPage extends CMPage;

var localized string DriverText;
var localized string DriverHelp;
var localized string FullscreenText;
var localized string FullscreenHelp;
var localized string BorderlessText;
var localized string BorderlessHelp;
var localized string ResolutionText;
var localized string ResolutionHelp;
var localized string DepthText;
var localized string DepthHelp;
var localized string VSyncText;
var localized string VSyncHelp;
var localized string AAText;
var localized string AAHelp;
var localized string AnisoText;
var localized string AnisoHelp;
var localized string BrightnessText;
var localized string BrightnessHelp;
var localized string ViewText;
var localized string ViewHelp;
var localized string OnText;
var localized string OffText;
var localized string AdaptiveText;
var localized string ScaleText;
var localized string ScaleHelp;
var localized string DoubleText;
var localized string DimText;
var localized string DimHelp;
var localized string DimLightText;
var localized string DimStrongText;
var localized string TextureText;
var localized string TextureHelp;
var localized string SkinText;
var localized string SkinHelp;
var localized string LightText;
var localized string LightHelp;
var localized string SpecularText;
var localized string SpecularHelp;
var localized string LightsText;
var localized string LightsHelp;
var localized string ShadowText;
var localized string ShadowHelp;
var localized string DecoText;
var localized string DecoHelp;
var localized string DistanceText;
var localized string DistanceHelp;
var localized string FogText;
var localized string FogHelp;
var localized string RateText;
var localized string RateHelp;
var localized string DetailText;
var localized string DetailHelp;
var localized string DecalsText;
var localized string DecalsHelp;
var localized string FlatText;
var localized string FlatHelp;
var localized string NoSmoothText;
var localized string NoSmoothHelp;
var localized string HDText;
var localized string HDHelp;
var localized string PrecacheText;
var localized string PrecacheHelp;
var localized string TrilinearText;
var localized string TrilinearHelp;
var localized string HighText;
var localized string MediumText;
var localized string LowText;
var localized string NoneText;
var localized string BlobText;
var localized string LowResText;
var localized string MedResText;
var localized string HighResText;
var localized string UltraResText;
var localized string ShortText;
var localized string NormalText;
var localized string LongText;
var localized string FarText;
var localized string VeryFarText;
var localized string EndlessText;

var CMSpinEdit DriverEdit, ResolutionEdit, DepthEdit, VSyncEdit, AAEdit, AnisoEdit;
var CMCheckBox FullscreenBox, BorderlessBox;
var CMSpinEdit ScaleEdit, DimEdit;
var CMSlider BrightnessSlider;
var CMNumberEdit ViewEdit;
var string DriverClass[32];
var int DriverCount;
var bool bSyncIsBool;        // Some drivers only know on and off.

var CMSpinEdit TextureEdit, SkinEdit, ShadowEdit, DistanceEdit, FogEdit;
var CMNumberEdit LightEdit, RateEdit;
var CMCheckBox SpecularBox, LightsBox, DecoBox;
var CMCheckBox DetailBox, DecalsBox, FlatBox, NoSmoothBox, HDBox, PrecacheBox, TrilinearBox;

function Setup()
{
	AddDrivers();
	FullscreenBox = AddCheckBox(FullscreenText, FullscreenHelp, OnText, OffText);
	if ( Known(Ini("ViewportManager", "UseDesktopFullScreen")) )
		BorderlessBox = AddCheckBox(BorderlessText, BorderlessHelp, OnText, OffText);
	ResolutionEdit = AddSpin(ResolutionText, ResolutionHelp);
	ResolutionEdit.bNeedsConfirm = true;
	DepthEdit = AddSpin(DepthText, DepthHelp);
	DepthEdit.bNeedsConfirm = true;
	AddVSync();
	if ( Known(Ini("GameRenderDevice", "NumAASamples")) )
	{
		AAEdit = AddSpin(AAText, AAHelp);
		AAEdit.AddOption(OffText);
		AAEdit.AddWords("2x 4x 8x");
	}
	if ( Known(Ini("GameRenderDevice", "MaxAnisotropy")) )
	{
		AnisoEdit = AddSpin(AnisoText, AnisoHelp);
		AnisoEdit.AddOption(OffText);
		AnisoEdit.AddWords("2x 4x 8x 16x");
	}
	BrightnessSlider = AddSlider(BrightnessText, BrightnessHelp, 0.1, 1.0, 0.1);
	ViewEdit = AddNumber(ViewText, ViewHelp, 80, 170, 5);
	ReadResolutions();
	ScaleEdit = AddSpin(ScaleText, ScaleHelp);
	ScaleEdit.AddOption(NormalText);
	ScaleEdit.AddOption(DoubleText);
	// Applied on enter, so that the menu does not jump away under the pointer.
	ScaleEdit.bNeedsConfirm = true;
	ScaleEdit.Index = int(Root.bDoubleSize);
	ScaleEdit.ActiveIndex = ScaleEdit.Index;
	DimEdit = AddSpin(DimText, DimHelp);
	DimEdit.AddOption(OffText);
	DimEdit.AddOption(DimLightText);
	DimEdit.AddOption(MediumText);
	DimEdit.AddOption(DimStrongText);
	TextureEdit = AddDetail(TextureText, TextureHelp);
	SkinEdit = AddDetail(SkinText, SkinHelp);
	LightEdit = AddNumber(LightText, LightHelp, 0, 8, 1);
	SpecularBox = AddCheckBox(SpecularText, SpecularHelp, OnText, OffText);
	LightsBox = AddCheckBox(LightsText, LightsHelp, OnText, OffText);
	ShadowEdit = AddSpin(ShadowText, ShadowHelp);
	ShadowEdit.AddOption(NoneText);
	ShadowEdit.AddOption(BlobText);
	ShadowEdit.AddOption(LowResText);
	ShadowEdit.AddOption(MedResText);
	ShadowEdit.AddOption(HighResText);
	ShadowEdit.AddOption(UltraResText);
	DecoBox = AddCheckBox(DecoText, DecoHelp, OnText, OffText);
	DistanceEdit = AddSpin(DistanceText, DistanceHelp);
	DistanceEdit.AddOption(ShortText);
	DistanceEdit.AddOption(NormalText);
	DistanceEdit.AddOption(LongText);
	DistanceEdit.AddOption(FarText);
	DistanceEdit.AddOption(VeryFarText);
	DistanceEdit.AddOption(EndlessText);
	FogEdit = AddSpin(FogText, FogHelp);
	FogEdit.AddOption(HighText);
	FogEdit.AddOption(LowText);
	FogEdit.AddOption(NoneText);
	RateEdit = AddNumber(RateText, RateHelp, 0, 200, 5);
	RateEdit.ZeroText = OffText;
	DetailBox = AddSetting(DetailText, DetailHelp, "GameRenderDevice", "DetailTextures");
	DecalsBox = AddSetting(DecalsText, DecalsHelp, "ViewportManager", "Decals");
	FlatBox = AddSetting(FlatText, FlatHelp, "ViewportManager", "FlatShading");
	NoSmoothBox = AddSetting(NoSmoothText, NoSmoothHelp, "ViewportManager", "UseNoSmoothWorld");
	HDBox = AddSetting(HDText, HDHelp, "ViewportManager", "UseHDTextures");
	PrecacheBox = AddSetting(PrecacheText, PrecacheHelp, "GameRenderDevice", "UsePrecache");
	TrilinearBox = AddSetting(TrilinearText, TrilinearHelp, "GameRenderDevice", "UseTrilinear");
}

function AddDrivers()
{
	local string Entry, Desc, PackageName, ShortName, Current, Quoted;

	DriverEdit = AddSpin(DriverText, DriverHelp);
	DriverEdit.bNeedsConfirm = true;
	// The answer is quoted, with a word in front of the quotes.
	Current = Ini("GameRenderDevice", "Class");
	if ( Divide(Current, "'", PackageName, Quoted) )
		Divide(Quoted, "'", Current, ShortName);
	foreach GetPlayer().IntDescIterator(string(class'Engine.RenderDevice'), Entry, Desc, true)
	{
		if ( DriverCount >= ArrayCount(DriverClass) )
			break;
		if ( (Desc == "") && Divide(Entry, ".", PackageName, ShortName) )
			Desc = Localize(ShortName, "ClassCaption", PackageName);
		if ( (Desc == "") || (Left(Desc, 2) == "<?") )
			Desc = Entry;
		DriverClass[DriverCount++] = Entry;
		DriverEdit.AddOption(Desc);
		if ( Entry ~= Current )
		{
			DriverEdit.Index = DriverCount - 1;
			DriverEdit.ActiveIndex = DriverCount - 1;
		}
	}
	if ( DriverCount == 0 )
		DriverEdit.AddOption(Current);
}

function AddVSync()
{
	local string Value;

	Value = Ini("GameRenderDevice", "UseVSync");
	if ( !Known(Value) )
		return;
	bSyncIsBool = (Value ~= "True") || (Value ~= "False");
	VSyncEdit = AddSpin(VSyncText, VSyncHelp);
	VSyncEdit.AddOption(OffText);
	VSyncEdit.AddOption(OnText);
	if ( !bSyncIsBool )
		VSyncEdit.AddOption(AdaptiveText);
}

function ReadResolutions()
{
	ResolutionEdit.Clear();
	ResolutionEdit.AddWords(RunCommand("GetRes"));
	ResolutionEdit.SelectActive(RunCommand("GetCurrentRes"));
	DepthEdit.Clear();
	DepthEdit.AddWords(RunCommand("GetColorDepths"));
	DepthEdit.SelectActive(RunCommand("GetCurrentColorDepth"));
}

// 0 = off, then 2x, 4x, 8x, 16x.
function int Power(int Samples)
{
	local int i;

	while ( (Samples > 1) && (i < 4) )
	{
		Samples = Samples / 2;
		i++;
	}
	return i;
}

function CMSpinEdit AddDetail(string InText, string InHelp)
{
	local CMSpinEdit E;

	E = AddSpin(InText, InHelp);
	E.AddOption(HighText);
	E.AddOption(MediumText);
	E.AddOption(LowText);
	return E;
}

// Leaves out what the driver does not know.
function CMCheckBox AddSetting(string InText, string InHelp, string Section, string Key)
{
	if ( !Known(Ini(Section, Key)) )
		return None;
	return AddCheckBox(InText, InHelp, OnText, OffText);
}

function ShowSetting(CMCheckBox Box, string Section, string Key)
{
	if ( Box != None )
		Box.bChecked = bool(Ini(Section, Key));
}

// The ini files hold these words, whatever the language of the menu.
function string DetailWord(int Level3)
{
	if ( Level3 == 0 )
		return "High";
	if ( Level3 == 1 )
		return "Medium";
	return "Low";
}

function int DetailIndex(string Word)
{
	if ( Word ~= "Medium" )
		return 1;
	if ( Word ~= "Low" )
		return 2;
	return 0;
}

function int ShadowIndex()
{
	local int Res;

	if ( !class'GameInfo'.default.bCastShadow )
		return 0;
	if ( !class'GameInfo'.default.bUseRealtimeShadow )
		return 1;
	Res = class'PawnShadow'.default.ShadowDetailRes;
	if ( Res >= 1024 )
		return 5;
	if ( Res >= 512 )
		return 4;
	if ( Res >= 256 )
		return 3;
	return 2;
}

function int DistanceIndex()
{
	local float D;

	D = class'ObjectShadow'.default.OcclusionDistance;
	if ( D <= 0.01 )
		return 5;
	if ( D <= 0.75 )
		return 0;
	if ( D <= 1.5 )
		return 1;
	if ( D <= 2.5 )
		return 2;
	if ( D <= 4.5 )
		return 3;
	return 4;
}

function ChangeShadows()
{
	local int i;

	i = ShadowEdit.Index;
	if ( i == 0 )
		RunCommand("set Engine.GameInfo bCastShadow false");
	else
	{
		RunCommand("set Engine.GameInfo bCastShadow true");
		RunCommand("set Engine.GameInfo bUseRealtimeShadow "$(i >= 2));
		if ( i >= 2 )
		{
			class'PawnShadow'.default.ShadowDetailRes = 128 << (i - 2);
			class'PawnShadow'.static.StaticSaveConfig();
		}
	}
	class'ObjectShadow'.static.UpdateAllShadows(GetPlayer().Level, true);
}

function ChangeDistance()
{
	local float D;

	if ( DistanceEdit.Index == 0 )
		D = 0.5;
	else if ( DistanceEdit.Index < 5 )
		D = 1 << (DistanceEdit.Index - 1);
	class'ObjectShadow'.default.OcclusionDistance = D;
	class'ObjectShadow'.static.StaticSaveConfig();
	class'ObjectShadow'.static.UpdateAllShadows(GetPlayer().Level, true);
}

function Refresh()
{
	local string Value;

	FullscreenBox.bChecked = bool(Ini("ViewportManager", "StartupFullscreen"));
	if ( BorderlessBox != None )
		BorderlessBox.bChecked = bool(Ini("ViewportManager", "UseDesktopFullScreen"));
	if ( VSyncEdit != None )
	{
		Value = Ini("GameRenderDevice", "UseVSync");
		if ( (Value ~= "True") || (Value ~= "On") )
			VSyncEdit.Index = 1;
		else if ( Value ~= "Adaptive" )
			VSyncEdit.Index = 2;
		else
			VSyncEdit.Index = 0;
	}
	if ( AAEdit != None )
	{
		Value = Ini("GameRenderDevice", "UseAA");
		if ( Value ~= "False" )
			AAEdit.Index = 0;
		else
			AAEdit.Index = Min(3, Power(int(Ini("GameRenderDevice", "NumAASamples"))));
	}
	if ( AnisoEdit != None )
		AnisoEdit.Index = Power(int(Ini("GameRenderDevice", "MaxAnisotropy")));
	// A value typed into the ini file shows as the nearest step.
	DimEdit.Index = Clamp((Root.BackgroundDim + 35) / 70, 0, 3);
	BrightnessSlider.Value = float(Ini("ViewportManager", "Brightness"));
	ViewEdit.SetNumber(int(GetPlayer().MainFOV + 0.5));
	TextureEdit.Index = DetailIndex(Ini("ViewportManager", "TextureDetail"));
	SkinEdit.Index = DetailIndex(Ini("ViewportManager", "SkinDetail"));
	LightEdit.SetNumber(int(Ini("ViewportManager", "LightMapLOD")));
	SpecularBox.bChecked = !GetPlayer().Level.bDisableSpeclarLight;
	LightsBox.bChecked = !bool(Ini("ViewportManager", "NoDynamicLights"));
	ShadowEdit.Index = ShadowIndex();
	DecoBox.bChecked = class'GameInfo'.default.bDecoShadows;
	DistanceEdit.Index = DistanceIndex();
	Value = Ini("ViewportManager", "SkyBoxFogMode");
	if ( Value ~= "FOGDETAIL_Low" )
		FogEdit.Index = 1;
	else if ( Value ~= "FOGDETAIL_None" )
		FogEdit.Index = 2;
	else
		FogEdit.Index = 0;
	RateEdit.SetNumber(int(Ini("ViewportManager", "MinDesiredFrameRate")));
	ShowSetting(DetailBox, "GameRenderDevice", "DetailTextures");
	ShowSetting(DecalsBox, "ViewportManager", "Decals");
	ShowSetting(FlatBox, "ViewportManager", "FlatShading");
	ShowSetting(NoSmoothBox, "ViewportManager", "UseNoSmoothWorld");
	ShowSetting(HDBox, "ViewportManager", "UseHDTextures");
	ShowSetting(PrecacheBox, "GameRenderDevice", "UsePrecache");
	ShowSetting(TrilinearBox, "GameRenderDevice", "UseTrilinear");
}

function ItemChanged(CMItem Item)
{
	local int Samples;

	Super.ItemChanged(Item);

	if ( Item == DimEdit )
	{
		Root.BackgroundDim = 70 * DimEdit.Index;
		Root.SaveConfig();
	}
	else if ( Item == FullscreenBox )
	{
		RunCommand("ENDFULLSCREEN");
		if ( FullscreenBox.bChecked )
			RunCommand("TOGGLEFULLSCREEN");
		SetIni("ViewportManager", "StartupFullscreen", FullscreenBox.bChecked);
	}
	else if ( (BorderlessBox != None) && (Item == BorderlessBox) )
		SetIni("ViewportManager", "UseDesktopFullScreen", BorderlessBox.bChecked);
	else if ( (VSyncEdit != None) && (Item == VSyncEdit) )
	{
		if ( bSyncIsBool )
			SetIni("GameRenderDevice", "UseVSync", VSyncEdit.Index == 1);
		else if ( VSyncEdit.Index == 0 )
			SetIni("GameRenderDevice", "UseVSync", "Off");
		else if ( VSyncEdit.Index == 1 )
			SetIni("GameRenderDevice", "UseVSync", "On");
		else
			SetIni("GameRenderDevice", "UseVSync", "Adaptive");
		RunCommand("FLUSH");
	}
	else if ( (AAEdit != None) && (Item == AAEdit) )
	{
		if ( Known(Ini("GameRenderDevice", "UseAA")) )
			SetIni("GameRenderDevice", "UseAA", AAEdit.Index > 0);
		Samples = 0;
		if ( AAEdit.Index > 0 )
			Samples = 1 << AAEdit.Index;
		SetIni("GameRenderDevice", "NumAASamples", Samples);
		RunCommand("FLUSH");
	}
	else if ( (AnisoEdit != None) && (Item == AnisoEdit) )
	{
		Samples = 0;
		if ( AnisoEdit.Index > 0 )
		{
			Samples = 1 << AnisoEdit.Index;
			if ( Known(Ini("GameRenderDevice", "NoFiltering")) )
				SetIni("GameRenderDevice", "NoFiltering", "False");
		}
		SetIni("GameRenderDevice", "MaxAnisotropy", Samples);
		RunCommand("FLUSH");
	}
	else if ( Item == BrightnessSlider )
	{
		SetIni("ViewportManager", "Brightness", BrightnessSlider.Value);
		RunCommand("FLUSH");
	}
	else if ( Item == ViewEdit )
		GetPlayer().UpdateWideScreen(ViewEdit.Number);
	else if ( Item == TextureEdit )
		SetIni("ViewportManager", "TextureDetail", DetailWord(TextureEdit.Index));
	else if ( Item == SkinEdit )
		SetIni("ViewportManager", "SkinDetail", DetailWord(SkinEdit.Index));
	else if ( Item == LightEdit )
		SetIni("ViewportManager", "LightMapLOD", LightEdit.Number);
	else if ( Item == SpecularBox )
	{
		GetPlayer().Level.bDisableSpeclarLight = !SpecularBox.bChecked;
		GetPlayer().Level.SaveConfig();
	}
	else if ( Item == LightsBox )
		SetIni("ViewportManager", "NoDynamicLights", !LightsBox.bChecked);
	else if ( Item == ShadowEdit )
		ChangeShadows();
	else if ( Item == DecoBox )
	{
		RunCommand("set Engine.GameInfo bDecoShadows "$DecoBox.bChecked);
		class'ObjectShadow'.static.UpdateAllShadows(GetPlayer().Level, true);
	}
	else if ( Item == DistanceEdit )
		ChangeDistance();
	else if ( Item == FogEdit )
	{
		if ( FogEdit.Index == 0 )
			SetIni("ViewportManager", "SkyBoxFogMode", "FOGDETAIL_High");
		else if ( FogEdit.Index == 1 )
			SetIni("ViewportManager", "SkyBoxFogMode", "FOGDETAIL_Low");
		else
			SetIni("ViewportManager", "SkyBoxFogMode", "FOGDETAIL_None");
	}
	else if ( Item == RateEdit )
		SetIni("ViewportManager", "MinDesiredFrameRate", RateEdit.Number);
	else if ( (DetailBox != None) && (Item == DetailBox) )
		SetIni("GameRenderDevice", "DetailTextures", DetailBox.bChecked);
	else if ( (DecalsBox != None) && (Item == DecalsBox) )
		SetIni("ViewportManager", "Decals", DecalsBox.bChecked);
	else if ( (FlatBox != None) && (Item == FlatBox) )
		SetIni("ViewportManager", "FlatShading", FlatBox.bChecked);
	else if ( (NoSmoothBox != None) && (Item == NoSmoothBox) )
		SetIni("ViewportManager", "UseNoSmoothWorld", NoSmoothBox.bChecked);
	else if ( (HDBox != None) && (Item == HDBox) )
		SetIni("ViewportManager", "UseHDTextures", HDBox.bChecked);
	else if ( (PrecacheBox != None) && (Item == PrecacheBox) )
		SetIni("GameRenderDevice", "UsePrecache", PrecacheBox.bChecked);
	else if ( (TrilinearBox != None) && (Item == TrilinearBox) )
		SetIni("GameRenderDevice", "UseTrilinear", TrilinearBox.bChecked);
}

function ItemClicked(CMItem Item)
{
	if ( Item == ScaleEdit )
	{
		Root.bDoubleSize = (ScaleEdit.Index == 1);
		Root.SaveConfig();
		ScaleEdit.ActiveIndex = ScaleEdit.Index;
	}
	else if ( Item == ResolutionEdit )
	{
		RunCommand("SetRes "$ResolutionEdit.GetValue());
		ReadResolutions();
	}
	else if ( Item == DepthEdit )
	{
		RunCommand("SetRes "$RunCommand("GetCurrentRes")$"x"$DepthEdit.GetValue());
		ReadResolutions();
	}
	else if ( (Item == DriverEdit) && (DriverCount > 0) && Confirmed(Item) )
	{
		RunCommand("SETGAMERENDERDEVICE "$DriverClass[DriverEdit.Index]);
		Restart();
	}
}

defaultproperties
{
	Title="Video"
	DriverText="Video Driver"
	DriverHelp="Choose with left and right, then press enter. The game restarts."
	FullscreenText="Show Fullscreen"
	FullscreenHelp="Fullscreen mode instead of a window."
	BorderlessText="Fake Fullscreen"
	BorderlessHelp="A borderless window of the size of the screen."
	ResolutionText="Resolution"
	ResolutionHelp="Choose with left and right, then press enter."
	DepthText="Color Depth"
	DepthHelp="Bits per pixel. Choose with left and right, then press enter."
	VSyncText="Vertical Sync"
	VSyncHelp="Synchronizes the picture with the screen."
	AAText="Antialiasing"
	AAHelp="Smooths the edges."
	AnisoText="Anisotropic Filtering"
	AnisoHelp="Sharper textures seen at an angle."
	BrightnessText="Brightness"
	BrightnessHelp="Brightness of the display."
	ViewText="Field of View"
	ViewHelp="Angle of the view. Wide screens look better with more."
	OnText="On"
	OffText="Off"
	AdaptiveText="Adaptive"
	ScaleText="GUI Scaling"
	ScaleHelp="Size of the menu, choose with left and right, then press enter. Double needs 1280x720 or more."
	DoubleText="Double"
	DimText="Background Dim"
	DimHelp="Darkens the game behind the menu."
	DimLightText="Light"
	DimStrongText="Strong"
	TextureText="World Texture Detail"
	TextureHelp="Lower detail is faster. Takes effect on the next level."
	SkinText="Skin Detail"
	SkinHelp="Detail of player skins. Takes effect on the next level."
	LightText="Lightmap LOD"
	LightHelp="Lower values cut down moving lights in large scenes."
	SpecularText="Specular Lights"
	SpecularHelp="Old style lighting of models."
	LightsText="Dynamic Lighting"
	LightsHelp="Lights of shots and explosions."
	ShadowText="Pawn Shadows"
	ShadowHelp="Shadows below players and monsters. Takes effect on the next level."
	DecoText="Decoration Shadows"
	DecoHelp="Shadows below decorations."
	DistanceText="Shadow Distance"
	DistanceHelp="How far realtime shadows are drawn."
	FogText="Sky Fog Mode"
	FogHelp="How volumetric fog is drawn on the sky."
	RateText="Min Desired Framerate"
	RateHelp="Below this frame rate the game reduces detail."
	DetailText="Detail Textures"
	DetailHelp="Fine structure on surfaces seen from close up."
	DecalsText="Show Decals"
	DecalsHelp="Bullet holes, scorch marks and blood."
	FlatText="Mesh Flat Shading"
	FlatHelp="Lets some models use flat shading."
	NoSmoothText="NoSmooth View Filtering"
	NoSmoothHelp="No texture smoothing in the world, for a retro look."
	HDText="Use HD Textures"
	HDHelp="Uses the high resolution textures where present."
	PrecacheText="Precache Content"
	PrecacheHelp="Loads textures and sounds of a level in advance."
	TrilinearText="Trilinear Filtering"
	TrilinearHelp="Softer transitions between texture levels."
	HighText="High"
	MediumText="Medium"
	LowText="Low"
	NoneText="None"
	BlobText="Blob"
	LowResText="Low Res"
	MedResText="Med Res"
	HighResText="High Res"
	UltraResText="Ultra Res"
	ShortText="Short"
	NormalText="Normal"
	LongText="Long"
	FarText="Far"
	VeryFarText="Very Far"
	EndlessText="Unlimited"
}
