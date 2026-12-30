//=============================================================================
// CMText: splits the backslash separated texts of server queries.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMText extends Info
	abstract;

// Takes the text up to the next backslash from the front of S.
static final function string Token(out string S)
{
	local int p;
	local string Result;

	p = InStr(S, "\\");
	if ( p == -1 )
	{
		Result = S;
		S = "";
	}
	else
	{
		Result = Left(S, p);
		S = Mid(S, p + 1);
	}
	return Result;
}

// The value of a key in "\\key\\value\\key\\value".
static final function string Field(string Text, string Key)
{
	local string K, V;

	if ( Left(Text, 1) == "\\" )
		Text = Mid(Text, 1);
	while ( Text != "" )
	{
		K = Token(Text);
		V = Token(Text);
		if ( K ~= Key )
			return V;
	}
	return "";
}
