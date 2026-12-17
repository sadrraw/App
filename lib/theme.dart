import 'package:flutter/material.dart';

abstract final class Ui {
  static const background = Color(0xFFFFF5F7);
  static const light = Color(0xFFFDE6EE);
  static const soft = Color(0xFFF5C8D4);
  static const pink = Color(0xFFFEE2EC);
  static const primary = Color(0xFFA81A40);
  static const center = Color(0xFFA20F31);
  static const ink = Color(0xFF2B1A22);
  static const white = Color(0xFFFFFFFF);
  static const muted = Color(0xFF79636D);
  static const ruby = Color(0xFFDE2757);
  static const wine = Color(0xFF840C34);
  static const rose = Color(0xFFF1829F);
  static const blush = Color(0xFFFFB8C7);
  static const pearl = Color(0xFFFFF1EE);
  static const shine = Color(0x88FFFFFF);
  static const stroke = Color(0x32B35573);
  static const shade = Color(0x44970C39);
  static const clear = Color(0x00FFFFFF);

  static const xs = 4.0, sm = 8.0, md = 12.0, lg = 16.0, xl = 24.0;
  static const gap = SizedBox(height: sm);
  static const space = SizedBox(height: md);
  static const across = SizedBox(width: sm);
  static const inset = EdgeInsets.all(lg);
  static const compact = EdgeInsets.all(md);
  static const sides = EdgeInsets.symmetric(horizontal: sm);
  static const page = EdgeInsets.fromLTRB(md, sm, md, xl);
  static const navInset = EdgeInsets.fromLTRB(sm, xs, sm, 6);
  static const round = BorderRadius.all(Radius.circular(24));
  static const small = BorderRadius.all(Radius.circular(16));
  static const heroRadius = BorderRadius.vertical(bottom: Radius.circular(20));
  static const navRadius = BorderRadius.all(Radius.circular(27));
  static const circle = 56.0, lift = 12.0;
  static const shadow = [
    BoxShadow(color: Color(0x147B2341), blurRadius: 18, offset: Offset(0, 7)),
    BoxShadow(color: Color(0x0AA81A40), blurRadius: 3, offset: Offset(0, 2)),
  ];
  static const raised = [
    BoxShadow(color: Color(0x28751A3A), blurRadius: 20, offset: Offset(0, 7)),
    BoxShadow(color: Color(0x18AB294F), blurRadius: 8, offset: Offset(0, -2)),
  ];
  static const glow = [
    BoxShadow(color: shade, blurRadius: 12, offset: Offset(0, 5)),
  ];
  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [pearl, pink, blush],
  );
  static const banner = LinearGradient(colors: [blush, soft, pink]);
  static const accent = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [ruby, primary, center],
  );
  static const tile = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [background, light],
  );
  static const botTile = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [pink, blush, rose],
  );
  static const redBall = RadialGradient(
    center: Alignment(.34, -.64), radius: .9,
    colors: [blush, ruby, primary, wine], stops: [0, .28, .75, 1],
  );
  static const pinkBall = RadialGradient(
    center: Alignment(.35, -.68), radius: .95,
    colors: [white, pink, blush, rose],
  );
  static const halo = RadialGradient(colors: [shade, clear]);
  static const highlight = RadialGradient(colors: [shine, clear]);

  static const hero = TextStyle(fontSize: 27, fontWeight: FontWeight.w700,
      color: ink, height: 1.5);
  static const heading = TextStyle(fontSize: 18, fontWeight: FontWeight.w700,
      color: ink, height: 1.55);
  static const title = TextStyle(fontSize: 15, fontWeight: FontWeight.w700,
      color: ink, height: 1.55);
  static const body = TextStyle(fontSize: 14, fontWeight: FontWeight.w400,
      color: ink, height: 1.7);
  static const note = TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500,
      color: muted, height: 1.6);
  static const label = TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700,
      color: ink, height: 1.6);
  static const action = TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
      color: primary, height: 1.5);
  static const button = TextStyle(fontSize: 14, fontWeight: FontWeight.w700,
      color: white, height: 1.6);

  static BoxDecoration panel({Gradient? gradient, bool mini = false}) {
    return BoxDecoration(
      color: white,
      gradient: gradient,
      borderRadius: mini ? small : round,
      border: Border.all(color: gradient == null ? stroke : shine),
      boxShadow: shadow,
    );
  }

  static ThemeData get theme => ThemeData(
    fontFamily: 'Vazirmatn',
    scaffoldBackgroundColor: background,
    colorScheme: ColorScheme.fromSeed(seedColor: primary).copyWith(
      primary: primary, onPrimary: white, surface: white, onSurface: ink,
      secondaryContainer: pink, onSecondaryContainer: center,
    ),
    dividerColor: stroke,
    inputDecorationTheme: const InputDecorationThemeData(
      filled: true,
      fillColor: background,
      hintStyle: note,
      labelStyle: note,
      contentPadding: inset,
      border: OutlineInputBorder(borderRadius: small),
      enabledBorder: OutlineInputBorder(
        borderRadius: small, borderSide: BorderSide(color: soft),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: small, borderSide: BorderSide(color: primary, width: 1.5),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: ink,
      contentTextStyle: button,
      shape: RoundedRectangleBorder(borderRadius: small),
    ),
  );
}
