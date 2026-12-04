import 'package:flutter/material.dart';

class C {
  static const bg = Color(0xFF0B0F1F);
  static const card = Color(0xFF121733);
  static const line = Color(0xFF232A52);
  static const violet = Color(0xFF7C5CFF);
  static const gold = Color(0xFFE8B84A);
  static const muted = Color(0xFFA7AECB);
  static const text = Color(0xFFF4F5FB);
}

ThemeData buildTheme() => ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: C.bg,
      colorScheme: const ColorScheme.dark(primary: C.violet, secondary: C.gold, surface: C.card),
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(backgroundColor: C.bg, elevation: 0, scrolledUnderElevation: 0),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: C.card,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: C.line)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: C.line)),
      ),
    );

class Avatar extends StatelessWidget {
  final String name;
  final double size;
  const Avatar(this.name, {super.key, this.size = 48});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(colors: [C.violet, C.gold]),
        ),
        child: Text(name.isEmpty ? '?' : name[0].toUpperCase(),
            style: TextStyle(color: C.bg, fontWeight: FontWeight.w700, fontSize: size * .38)),
      );
}
