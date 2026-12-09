import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

// colors
const Color richBlack = Color(0xFF000814);
const Color prussianBlue = Color(0xFF003566);
const Color mikadoYellow = Color(0xFFffc300);

// text style
final TextStyle heading5 = GoogleFonts.poppins(
  fontSize: 23,
  fontWeight: FontWeight.w400,
);
final TextStyle heading6 = GoogleFonts.poppins(
  fontSize: 19,
  fontWeight: FontWeight.w500,
  letterSpacing: 0.15,
);
final TextStyle subtitleStyle = GoogleFonts.poppins(
  fontSize: 15,
  fontWeight: FontWeight.w400,
  letterSpacing: 0.15,
);
final TextStyle bodyTextStyle = GoogleFonts.poppins(
  fontSize: 13,
  fontWeight: FontWeight.w400,
  letterSpacing: 0.25,
);

// text theme
final appTextTheme = TextTheme(
  headlineMedium: heading5,
  headlineSmall: heading6,
  labelMedium: subtitleStyle,
  bodyMedium: bodyTextStyle,
);

final appDrawerTheme = DrawerThemeData(backgroundColor: Colors.grey.shade700);

const appColorScheme = ColorScheme(
  primary: mikadoYellow,
  secondary: prussianBlue,
  secondaryContainer: prussianBlue,
  surface: richBlack,
  error: Colors.red,
  onPrimary: richBlack,
  onSecondary: Colors.white,
  onSurface: Colors.white,
  onError: Colors.white,
  brightness: Brightness.dark,
);

final ThemeData appTheme = ThemeData.dark().copyWith(
  colorScheme: appColorScheme,
  primaryColor: richBlack,
  scaffoldBackgroundColor: richBlack,
  textTheme: appTextTheme,
  drawerTheme: appDrawerTheme,
);
