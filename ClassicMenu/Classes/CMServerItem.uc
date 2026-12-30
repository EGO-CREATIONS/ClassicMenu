//=============================================================================
// CMServerItem: one server in a list.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMServerItem extends CMButton;

var int Row;

function float LabelWidth(Canvas C)
{
	return 320;
}

function Draw(Canvas C, bool bFocus)
{
	CMServerListPage(ParentMenu).DrawRow(C, Self, Row, bFocus);
}
