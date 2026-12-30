//=============================================================================
// CMControlsPage: mouse, joystick and movement settings.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMControlsPage extends CMPage;

var localized string AimText;
var localized string AimHelp;
var localized string SensitivityText;
var localized string SensitivityHelp;
var localized string InvertText;
var localized string InvertHelp;
var localized string LookText;
var localized string LookHelp;
var localized string SpringText;
var localized string SpringHelp;
var localized string SlopeText;
var localized string SlopeHelp;
var localized string SmoothText;
var localized string SmoothHelp;
var localized string MaxSmoothText;
var localized string MaxSmoothHelp;
var localized string RawText;
var localized string RawHelp;
var localized string DirectText;
var localized string DirectHelp;
var localized string DodgeText;
var localized string DodgeHelp;
var localized string ClickText;
var localized string ClickHelp;
var localized string JoystickText;
var localized string JoystickHelp;
var localized string AxisXText;
var localized string AxisYText;
var localized string AxisHelp;
var localized string StrafeText;
var localized string TurnText;
var localized string MoveText;
var localized string LookUpText;
var localized string CustomText;
var localized string OnText;
var localized string OffText;

var CMCheckBox AimBox, InvertBox, LookBox, SpringBox, SlopeBox, SmoothBox, MaxSmoothBox, RawBox, DirectBox, DodgeBox, JoystickBox;
var CMSlider SensitivitySlider;
var CMSpinEdit ClickEdit, AxisXEdit, AxisYEdit;

function Setup()
{
	AimBox = AddCheckBox(AimText, AimHelp, OnText, OffText);
	SensitivitySlider = AddSlider(SensitivityText, SensitivityHelp, 1, 20, 1);
	InvertBox = AddCheckBox(InvertText, InvertHelp, OnText, OffText);
	LookBox = AddCheckBox(LookText, LookHelp, OnText, OffText);
	SpringBox = AddCheckBox(SpringText, SpringHelp, OnText, OffText);
	SlopeBox = AddCheckBox(SlopeText, SlopeHelp, OnText, OffText);
	SmoothBox = AddCheckBox(SmoothText, SmoothHelp, OnText, OffText);
	MaxSmoothBox = AddCheckBox(MaxSmoothText, MaxSmoothHelp, OnText, OffText);
	if ( Known(Ini("ViewportManager", "UseRawHIDInput")) )
		RawBox = AddCheckBox(RawText, RawHelp, OnText, OffText);
	if ( Known(Ini("ViewportManager", "UseDirectInput")) )
		DirectBox = AddCheckBox(DirectText, DirectHelp, OnText, OffText);
	DodgeBox = AddCheckBox(DodgeText, DodgeHelp, OnText, OffText);
	ClickEdit = AddList(ClickText, ClickHelp, "0.15 0.2 0.25 0.3");
	JoystickBox = AddCheckBox(JoystickText, JoystickHelp, OnText, OffText);
	AxisXEdit = AddSpin(AxisXText, AxisHelp);
	AxisXEdit.AddOption(StrafeText);
	AxisXEdit.AddOption(TurnText);
	AxisXEdit.AddOption(CustomText);
	AxisYEdit = AddSpin(AxisYText, AxisHelp);
	AxisYEdit.AddOption(MoveText);
	AxisYEdit.AddOption(LookUpText);
	AxisYEdit.AddOption(CustomText);
}

function Refresh()
{
	local PlayerPawn P;

	P = GetPlayer();
	AimBox.bChecked = P.MyAutoAim < 1;
	SensitivitySlider.Value = P.MouseSensitivity;
	InvertBox.bChecked = P.bInvertMouse;
	LookBox.bChecked = P.bAlwaysMouseLook;
	SpringBox.bChecked = P.bSnapToLevel;
	SlopeBox.bChecked = P.bLookUpStairs;
	SmoothBox.bChecked = P.bMouseSmoothing;
	MaxSmoothBox.bChecked = P.bMaxMouseSmoothing;
	if ( (RawBox != None) && (PendingItem != RawBox) )
		RawBox.bChecked = bool(Ini("ViewportManager", "UseRawHIDInput"));
	if ( DirectBox != None )
		DirectBox.bChecked = bool(Ini("ViewportManager", "UseDirectInput"));
	DodgeBox.bChecked = P.DodgeClickTime > 0;
	// While dodging is off, the chosen time stays.
	if ( P.DodgeClickTime > 0 )
		ClickEdit.SelectNearest(P.DodgeClickTime);
	JoystickBox.bChecked = bool(Ini("ViewportManager", "UseJoystick"));
	AxisXEdit.Index = AxisIndex("JoyX", "Axis aStrafe speed=2", "Axis aBaseX speed=0.7");
	AxisYEdit.Index = AxisIndex("JoyY", "Axis aBaseY speed=2", "Axis aLookup speed=-0.4");
}

// Which of the two usual bindings a joystick axis has, 2 = something else.
function int AxisIndex(string Axis, string First, string Second)
{
	local string Bound;

	Bound = RunCommand("KEYBINDING "$Axis);
	if ( Bound ~= First )
		return 0;
	if ( Bound ~= Second )
		return 1;
	return 2;
}

function ItemChanged(CMItem Item)
{
	local PlayerPawn P;

	Super.ItemChanged(Item);
	P = GetPlayer();

	if ( Item == AimBox )
	{
		if ( AimBox.bChecked )
			P.ChangeAutoAim(0.93);
		else
			P.ChangeAutoAim(1);
	}
	else if ( Item == SensitivitySlider )
		P.UpdateSensitivity(SensitivitySlider.Value);
	else if ( Item == InvertBox )
		P.bInvertMouse = InvertBox.bChecked;
	else if ( Item == LookBox )
		P.ChangeAlwaysMouseLook(LookBox.bChecked);
	else if ( Item == SpringBox )
		P.ChangeSnapView(SpringBox.bChecked);
	else if ( Item == SlopeBox )
		P.ChangeStairLook(SlopeBox.bChecked);
	else if ( Item == SmoothBox )
		P.bMouseSmoothing = SmoothBox.bChecked;
	else if ( Item == MaxSmoothBox )
		P.SetMaxMouseSmoothing(MaxSmoothBox.bChecked);
	else if ( (RawBox != None) && (Item == RawBox) )
	{
		// Every press toggles the box, so the second one restores the wish.
		if ( Confirmed(Item) )
		{
			RawBox.bChecked = !RawBox.bChecked;
			SetIni("ViewportManager", "UseRawHIDInput", RawBox.bChecked);
			Restart();
		}
	}
	else if ( (DirectBox != None) && (Item == DirectBox) )
		SetIni("ViewportManager", "UseDirectInput", DirectBox.bChecked);
	else if ( Item == DodgeBox )
	{
		if ( DodgeBox.bChecked )
			P.ChangeDodgeClickTime(float(ClickEdit.GetValue()));
		else
			P.ChangeDodgeClickTime(-1);
	}
	else if ( (Item == ClickEdit) && DodgeBox.bChecked )
		P.ChangeDodgeClickTime(float(ClickEdit.GetValue()));
	else if ( Item == JoystickBox )
		SetIni("ViewportManager", "UseJoystick", JoystickBox.bChecked);
	else if ( Item == AxisXEdit )
	{
		if ( AxisXEdit.Index == 0 )
			RunCommand("SET Input JoyX Axis aStrafe speed=2");
		else if ( AxisXEdit.Index == 1 )
			RunCommand("SET Input JoyX Axis aBaseX speed=0.7");
	}
	else if ( Item == AxisYEdit )
	{
		if ( AxisYEdit.Index == 0 )
			RunCommand("SET Input JoyY Axis aBaseY speed=2");
		else if ( AxisYEdit.Index == 1 )
			RunCommand("SET Input JoyY Axis aLookup speed=-0.4");
	}
}

function SaveSettings()
{
	GetPlayer().SaveConfig();
}

defaultproperties
{
	Title="Controls"
	AimText="Auto Aim"
	AimHelp="Aims slightly toward enemies for you."
	SensitivityText="Mouse Sensitivity"
	SensitivityHelp="How far the view turns when the mouse moves."
	InvertText="Invert Mouse"
	InvertHelp="Moving the mouse forward looks down."
	LookText="Always Mouselook"
	LookHelp="The mouse always looks around without holding a key."
	SpringText="Look Spring"
	SpringHelp="The view levels itself when you stop looking up or down."
	SlopeText="Auto Slope"
	SlopeHelp="The view follows stairs and slopes when mouselook is off."
	SmoothText="Mouse Smoothing"
	SmoothHelp="Smooths the mouse movement while looking around."
	MaxSmoothText="Max Smoothing"
	MaxSmoothHelp="The strongest form of mouse smoothing."
	RawText="RawHIDInput"
	RawHelp="Reads the mouse directly. The game restarts."
	DirectText="DirectInput"
	DirectHelp="Reads the mouse with DirectInput. Takes effect after a restart."
	DodgeText="Dodging"
	DodgeHelp="Double tap a movement key to dodge."
	ClickText="Dodge Click Time"
	ClickHelp="Time in seconds for the double tap."
	JoystickText="Joystick"
	JoystickHelp="Enables a joystick or gamepad."
	AxisXText="Joystick X Axis"
	AxisYText="Joystick Y Axis"
	AxisHelp="What this joystick axis does."
	StrafeText="Strafe"
	TurnText="Turn"
	MoveText="Move"
	LookUpText="Look"
	CustomText="Custom"
	OnText="On"
	OffText="Off"
}
