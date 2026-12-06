import 'package:flutter/material.dart';

// ---- Warna mode terang ----
const gold = Color(0xFF07834F);
const goldDark = Color(0xFF006B40);
const ink = Color(0xFF17251F);
const muted = Color(0xFF68756F);
const pageColor = Color(0xFFF2F7F4);

// ---- Warna mode gelap ----
const darkPage = Color(0xFF0E1511);
const darkSurface = Color(0xFF18231E);
const darkSurfaceAlt = Color(0xFF21302A);
const darkText = Color(0xFFE8F1EC);
const darkOutline = Color(0xFF2C3D35);
const darkMint = Color(0xFF1E3A2D);
const darkAccent = Color(0xFF45C98B);

/// Warna yang otomatis menyesuaikan mode terang/gelap.
/// Pakai: `context.appSurface`, `context.appText`, dst.
extension AppThemeColors on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  /// Latar kartu / panel.
  Color get appSurface => isDark ? darkSurface : Colors.white;

  /// Latar kartu sekunder (anggota kelompok, kotak info).
  Color get appSurfaceAlt =>
      isDark ? darkSurfaceAlt : const Color(0xFFF1F8F4);

  /// Latar kolom input.
  Color get appFill => isDark ? darkSurfaceAlt : const Color(0xFFF2F7F4);

  /// Latar halaman.
  Color get appBg => isDark ? darkPage : pageColor;

  /// Latar mint (ikon, placeholder gambar, tab terpilih).
  Color get appMint => isDark ? darkMint : const Color(0xFFDDF3E7);

  /// Teks utama.
  Color get appText => isDark ? darkText : ink;

  /// Hijau aksen untuk ikon/teks kecil agar tetap terbaca.
  Color get appAccent => isDark ? darkAccent : goldDark;

  /// Hijau tua untuk judul pada kartu mint.
  Color get appDeep => isDark ? const Color(0xFFB7E8CF) : const Color(0xFF075C3B);

  /// Garis tepi tipis.
  Color get appOutline => isDark ? darkOutline : const Color(0xFFE6EEE9);
}
