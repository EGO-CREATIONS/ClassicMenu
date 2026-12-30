//=============================================================================
// CMComponent: anything with a screen area that can draw itself.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMComponent extends CMObject
	abstract;

var float X, Y, W, H;

function SetBounds(float InX, float InY, float InW, float InH)
{
	X = InX;
	Y = InY;
	W = InW;
	H = InH;
}

function bool Contains(float MX, float MY)
{
	return (MX >= X) && (MX < X + W) && (MY >= Y) && (MY < Y + H);
}
