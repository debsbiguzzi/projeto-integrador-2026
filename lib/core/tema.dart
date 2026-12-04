import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class Paleta {
  const Paleta({
    required this.pri,
    required this.priInk,
    required this.nav,
    required this.navInk,
    required this.sec,
    required this.sage,
    required this.acc,
    required this.bg,
    required this.soft,
    required this.line,
    required this.ink,
    required this.mute,
    required this.ok,
    required this.warn,
    required this.bad,
  });

  final Color pri, priInk, nav, navInk, sec, sage, acc, bg, soft, line, ink, mute, ok, warn, bad;

  static const claro = Paleta(
    pri: Color(0xFFB8602E),
    priInk: Color(0xFFFFFFFF),
    nav: Color(0xFFA5C1B1),
    navInk: Color(0xFF3B2A20),
    sec: Color(0xFFF6D3C9),
    sage: Color(0xFFCFDFD5),
    acc: Color(0xFFD67D45),
    bg: Color(0xFFFFFDF6),
    soft: Color(0xFFF3F0DF),
    line: Color(0xFFE6DCC6),
    ink: Color(0xFF4A3328),
    mute: Color(0xFF8A6D5E),
    ok: Color(0xFF4F7D64),
    warn: Color(0xFFA8661C),
    bad: Color(0xFFB9412F),
  );

  static const escuro = Paleta(
    pri: Color(0xFFE8935E),
    priInk: Color(0xFF2A160B),
    nav: Color(0xFF2C3B34),
    navInk: Color(0xFFE7EFE9),
    sec: Color(0xFF4A2C26),
    sage: Color(0xFF33463D),
    acc: Color(0xFFF0A070),
    bg: Color(0xFF1C1714),
    soft: Color(0xFF2A231E),
    line: Color(0xFF433830),
    ink: Color(0xFFF3EBE1),
    mute: Color(0xFFBBA796),
    ok: Color(0xFF8FC2A4),
    warn: Color(0xFFF2C46B),
    bad: Color(0xFFFF8A7D),
  );

  static Paleta of(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark ? escuro : claro;
}

ThemeData tema(Brightness b) {
  final p = b == Brightness.dark ? Paleta.escuro : Paleta.claro;
  final cs = ColorScheme.fromSeed(seedColor: p.pri, brightness: b).copyWith(
    primary: p.pri,
    onPrimary: p.priInk,
    secondary: p.acc,
    surface: p.bg,
    onSurface: p.ink,
    error: p.bad,
    outline: p.line,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: cs, scaffoldBackgroundColor: p.bg);
  OutlineInputBorder borda(Color c, [double w = 1.5]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: c, width: w),
      );
  return base.copyWith(
    textTheme: GoogleFonts.nunitoTextTheme(base.textTheme)
        .apply(bodyColor: p.ink, displayColor: p.ink),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.bg,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      hintStyle: TextStyle(color: p.mute),
      border: borda(p.line),
      enabledBorder: borda(p.line),
      focusedBorder: borda(p.acc, 3),
      errorBorder: borda(p.bad),
      focusedErrorBorder: borda(p.bad, 3),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: p.ink,
      contentTextStyle: GoogleFonts.nunito(color: p.bg, fontWeight: FontWeight.w700, fontSize: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

TextStyle fredoka(BuildContext c, double size, {Color? cor}) => GoogleFonts.fredoka(
      fontSize: size,
      fontWeight: FontWeight.w600,
      height: 1.1,
      color: cor ?? Paleta.of(c).ink,
    );

TextStyle nunito(BuildContext c,
        {double size = 16, FontWeight peso = FontWeight.w400, Color? cor}) =>
    GoogleFonts.nunito(fontSize: size, fontWeight: peso, color: cor ?? Paleta.of(c).ink);

TextStyle pequenoMudo(BuildContext c) => nunito(c, size: 14, cor: Paleta.of(c).mute);
