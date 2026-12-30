//=============================================================================
// CMSlider: a value within a range.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMSlider extends CMValueItem;

var float Value, MinValue, MaxValue, StepSize;

function SetRange(float InMin, float InMax, float InStep)
{
	MinValue = InMin;
	MaxValue = InMax;
	StepSize = InStep;
}

function float TrackWidth()
{
	return ControlW - 2 * Root.Skin.ButtonSize - 12;
}

function DrawValue(Canvas C, bool bFocus)
{
	Root.Skin.DrawSlider(C, TextX + ValueOffset, TextY(C), TrackWidth(), FClamp((Value - MinValue) / (MaxValue - MinValue), 0, 1), bFocus);
}

function float ValueWidth(Canvas C)
{
	return Root.Skin.ControlWidth(0);
}

function SetValue(float NewValue)
{
	NewValue = FClamp(NewValue, MinValue, MaxValue);
	if ( NewValue != Value )
	{
		Value = NewValue;
		Changed();
	}
}

function bool Change(int Dir)
{
	SetValue(Value + Dir * StepSize);
	return true;
}

// Left edge of the track, behind the left button.
function float TrackLeft()
{
	return TextX + ValueOffset + Root.Skin.ButtonSize + 6;
}

// The buttons step, the track sets the value. Elsewhere a click only selects.
function bool Click(float MX, float MY)
{
	local float Left, Size;

	Left = TextX + ValueOffset;
	Size = Root.Skin.ButtonSize;
	if ( (MX >= Left) && (MX < Left + Size) )
		Change(-1);
	else if ( (MX >= Left + ControlW - Size) && (MX < Left + ControlW) )
		Change(1);
	else if ( (MX >= TrackLeft() - 5) && (MX <= TrackLeft() + TrackWidth() + 5) )
	{
		Drag(MX, MY);
		Root.Skin.PlayModify();
		return true;
	}
	else
		return false;
	Root.Skin.PlayModify();
	return false;
}

// Snaps to the nearest step.
function Drag(float MX, float MY)
{
	local float Fraction;
	local int Steps;

	Fraction = FClamp((MX - TrackLeft()) / TrackWidth(), 0, 1);
	if ( Fraction >= 1 )
		SetValue(MaxValue);
	else
	{
		Steps = int(Fraction * (MaxValue - MinValue) / StepSize + 0.5);
		SetValue(MinValue + Steps * StepSize);
	}
}
