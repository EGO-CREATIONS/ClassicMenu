//=============================================================================
// CMAudioPage: sound settings.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMAudioPage extends CMPage;

var localized string DriverText;
var localized string DriverHelp;
var localized string QualityText;
var localized string QualityHelp;
var localized string MusicText;
var localized string MusicHelp;
var localized string SoundText;
var localized string SoundHelp;
var localized string SpeechText;
var localized string SpeechHelp;
var localized string VoiceText;
var localized string VoiceHelp;
var localized string BeepText;
var localized string BeepHelp;
var localized string LowText;
var localized string HighText;
var localized string OnText;
var localized string OffText;

var CMSpinEdit DriverEdit;
var CMSlider MusicSlider, SoundSlider, SpeechSlider;
var CMCheckBox QualityBox, VoiceBox, BeepBox;
var string DriverClass[32];
var int DriverCount;

function Setup()
{
	AddDrivers();
	QualityBox = AddCheckBox(QualityText, QualityHelp, HighText, LowText);
	MusicSlider = AddSlider(MusicText, MusicHelp, 0, 255, 16);
	SoundSlider = AddSlider(SoundText, SoundHelp, 0, 255, 16);
	if ( Known(Ini("AudioDevice", "SpeechVolume")) )
		SpeechSlider = AddSlider(SpeechText, SpeechHelp, 0, 255, 16);
	VoiceBox = AddCheckBox(VoiceText, VoiceHelp, OnText, OffText);
	BeepBox = AddCheckBox(BeepText, BeepHelp, OnText, OffText);
}

function AddDrivers()
{
	local string Entry, Desc, PackageName, ShortName, Current, Quoted;

	DriverEdit = AddSpin(DriverText, DriverHelp);
	DriverEdit.bNeedsConfirm = true;
	Current = Ini("AudioDevice", "Class");
	if ( Divide(Current, "'", PackageName, Quoted) )
		Divide(Quoted, "'", Current, ShortName);
	foreach GetPlayer().IntDescIterator(string(class'Engine.AudioSubsystem'), Entry, Desc, true)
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

function Refresh()
{
	QualityBox.bChecked = !bool(Ini("AudioDevice", "LowSoundQuality"));
	MusicSlider.Value = int(Ini("AudioDevice", "MusicVolume"));
	SoundSlider.Value = int(Ini("AudioDevice", "SoundVolume"));
	if ( SpeechSlider != None )
		SpeechSlider.Value = int(Ini("AudioDevice", "SpeechVolume"));
	VoiceBox.bChecked = !GetPlayer().bNoVoices;
	BeepBox.bChecked = GetPlayer().bMessageBeep;
}

function ItemChanged(CMItem Item)
{
	Super.ItemChanged(Item);

	if ( Item == QualityBox )
		SetIni("AudioDevice", "LowSoundQuality", !QualityBox.bChecked);
	else if ( Item == MusicSlider )
		SetIni("AudioDevice", "MusicVolume", int(MusicSlider.Value));
	else if ( Item == SoundSlider )
		SetIni("AudioDevice", "SoundVolume", int(SoundSlider.Value));
	else if ( (SpeechSlider != None) && (Item == SpeechSlider) )
		SetIni("AudioDevice", "SpeechVolume", int(SpeechSlider.Value));
	else if ( Item == VoiceBox )
		GetPlayer().bNoVoices = !VoiceBox.bChecked;
	else if ( Item == BeepBox )
		GetPlayer().bMessageBeep = BeepBox.bChecked;
}

function ItemClicked(CMItem Item)
{
	if ( (Item == DriverEdit) && (DriverCount > 0) && Confirmed(Item) )
	{
		RunCommand("SETAUDIODEVICE "$DriverClass[DriverEdit.Index]);
		Restart();
	}
}

function SaveSettings()
{
	GetPlayer().SaveConfig();
}

defaultproperties
{
	Title="Audio"
	DriverText="Audio Driver"
	DriverHelp="Choose with left and right, then press enter. The game restarts."
	QualityText="Sound Quality"
	QualityHelp="Low quality is faster. Takes effect on the next level."
	MusicText="Music Volume"
	MusicHelp="Volume of the music."
	SoundText="Sound Volume"
	SoundHelp="Volume of the sound effects."
	SpeechText="Voice Volume"
	SpeechHelp="Volume of spoken messages."
	VoiceText="Voice Messages"
	VoiceHelp="Voice messages in game types that use them."
	BeepText="Message Beep"
	BeepHelp="A beep when you receive a message."
	LowText="Low"
	HighText="High"
	OnText="On"
	OffText="Off"
}
