//=============================================================================
// CMDebugNumber: a number of the debug menu, whole or with two decimals.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMDebugNumber extends CMNumberEdit;

var bool bHundredths;        // Number counts hundredths.

function string Format(int N)
{
	if ( !bHundredths )
		return string(N);
	return string(N / 100)$"."$Right("0"$string(N - 100 * (N / 100)), 2);
}
