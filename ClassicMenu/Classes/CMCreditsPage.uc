//=============================================================================
// CMCreditsPage: the people who made the game.
// Copyright (c) 2026, EGO-CREATIONS
//=============================================================================
class CMCreditsPage extends CMPage;

var localized string ProgrammingText;
var localized string DesignText;
var localized string ArtText;
var localized string MusicText;
var localized string BizText;
var localized string PatchText;

function Heading(string Text)
{
	local CMTextLine L;

	L = CMTextLine(AddItem(class'CMTextLine', Text, ""));
	if ( L != None )
		L.bHeading = true;
}

function Line(string Text)
{
	AddItem(class'CMTextLine', "  "$Text, "");
}

function Setup()
{
	Heading(ProgrammingText);
	Line("Erik de Neve");
	Line("Steve Polge");
	Line("Jack Porter");
	Line("Brandon Reinhart");
	Line("Tim Sweeney");
	Line("Carlo Vogelsang");
	Line("227: Jochen Goernitz");
	Line("Jan Urbansky (New Classic Menu)");
	Heading(DesignText);
	Line("Cliff Bleszinski");
	Line("Elliot Cannon");
	Line("Shane Caudle");
	Line("Pancho Eekels");
	Line("Dave Ewing");
	Line("Cedric Fiorentino");
	Line("Alan Willard");
	Heading(ArtText);
	Line("Dave Carter");
	Line("Shane Caudle");
	Line("Pancho Eekels");
	Line("Steve Garofalo");
	Line("Mike Leatham");
	Line("Everton Richards");
	Line("Dan Sarkar");
	Line("James Schmalz");
	Heading(MusicText);
	Line("Alexander Brandon");
	Line("Sascha Dikiciyan");
	Line("Dave Ewing");
	Line("Lani Minella");
	Line("Shannon Newans");
	Line("Michiel van den Bos");
	Heading(BizText);
	Line("Mark Rein");
	Line("Jay Wilbur");
	Heading(PatchText);
	Line("www.oldunreal.com and Community");
}

defaultproperties
{
	Title="Credits"
	ProgrammingText="Programming"
	DesignText="Level Design"
	ArtText="Art & Models"
	MusicText="Music & Sound"
	BizText="Biz"
	PatchText="Updates"
}
