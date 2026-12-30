//=============================================================================
// CMChoiceButton: a framed button for the answer of a question.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMChoiceButton extends CMButton;

function Draw(Canvas C, bool bFocus)
{
	Root.Skin.DrawChoice(C, X, Y, W, H, Text, bFocus);
}
