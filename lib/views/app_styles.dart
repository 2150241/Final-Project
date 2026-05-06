import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const heading1 = TextStyle(fontSize: 24, fontWeight: FontWeight.bold);
const heading2 = TextStyle(fontSize: 20, fontWeight: FontWeight.bold);
const cardTitleStyle = TextStyle(fontSize: 16, fontWeight: FontWeight.bold);

const Color appBackgroundColour = Color(0xFFFCFCFC);
const Color cardBackgroundColour = Color(0xFFF4F4F4);
const Color subtleGrey = Color(0xFFA8A8A8);
const Color starColour = Colors.black;
const Color ratingTextColour = Colors.black;

final ButtonStyle tagButtonStyle = OutlinedButton.styleFrom(
  backgroundColor: const Color(0xFFD0D0D0),
  foregroundColor: Colors.black,
  side: BorderSide.none,
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
  // Together these make the button shrink to its content rather than the Material minimum tap target.
  minimumSize: Size.zero,
  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  textStyle: GoogleFonts.workSans(fontSize: 12, fontWeight: FontWeight.w500),
);

final ButtonStyle filterButtonStyle = OutlinedButton.styleFrom(
  backgroundColor: Colors.white,
  foregroundColor: subtleGrey,
  side: const BorderSide(color: subtleGrey),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  padding: const EdgeInsets.symmetric(horizontal: 14),
  minimumSize: Size.zero,
);

const List<BoxShadow> searchBarShadow = [
  BoxShadow(color: Color(0x1A000000), blurRadius: 4, offset: Offset(0, 1)),
];
const Color appBarColour = Color(0xFFFFFFFF);
const Color appBarShadowColour = Color(0xFFD7D7D7);

const TextStyle seeAllStyle = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w500,
  color: subtleGrey,
  decoration: TextDecoration.underline,
  decorationColor: subtleGrey,
);

final ThemeData appTheme = ThemeData(
  // Material 2 keeps the component visuals the design was built against.
  useMaterial3: false,
  scaffoldBackgroundColor: appBackgroundColour,
  appBarTheme: const AppBarTheme(
    backgroundColor: appBarColour,
    foregroundColor: Colors.black,
    surfaceTintColor: Colors.transparent,
    shadowColor: appBarShadowColour,
    centerTitle: false,
    elevation: 2,
    scrolledUnderElevation: 4,
  ),
  textTheme: GoogleFonts.workSansTextTheme().copyWith(
    bodyMedium: GoogleFonts.workSans(fontWeight: FontWeight.w400),
    bodyLarge: GoogleFonts.workSans(fontWeight: FontWeight.w400),
    bodySmall: GoogleFonts.workSans(fontWeight: FontWeight.w400),
    titleLarge: GoogleFonts.workSans(fontWeight: FontWeight.w500),
    titleMedium: GoogleFonts.workSans(fontWeight: FontWeight.w500),
    titleSmall: GoogleFonts.workSans(fontWeight: FontWeight.w500),
    labelLarge: GoogleFonts.workSans(fontWeight: FontWeight.w500),
  ),
);
