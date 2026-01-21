import 'package:flutter/material.dart';

class AppColors {
  // Dari globals.css & Tailwind Emerald Palette
  static const Color primary = Color(0xFF1A6B41);      // --primary
  static const Color background = Color(0xFFE7F5EC);   // --background (#E9F8EF di login page sedikit beda, kita pakai yg di login page)
  static const Color loginBackground = Color(0xFFE9F8EF); // Sesuai login/page.tsx

  static const Color textMain = Color(0xFF1F2937);     // Gray-800
  static const Color textMuted = Color(0xFF6B7280);    // Gray-500
  static const Color border = Color(0xFFD1D5DB);       // Gray-300

  static const Color emerald700 = Color(0xFF047857);   // Tombol Login
  static const Color emerald800 = Color(0xFF065F46);   // Text Logo
  static const Color emerald600 = Color(0xFF059669);   // Link Daftar

  static const Color white = Colors.white;
  static const Color error = Color(0xFFDC2626);
}