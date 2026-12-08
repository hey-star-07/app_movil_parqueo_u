import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ===== Paleta Institucional UMSA =====
  static const Color primary = Color(0xFF0F2D56);       // Azul institucional UMSA
  static const Color primaryDark = Color(0xFF091B36);   // Navy profundo
  static const Color primaryLight = Color(0xFF255799);  // Azul medio
  static const Color secondary = Color(0xFF0284C7);     // Azul cielo operativo
  static const Color accent = Color(0xFFC81E1E);        // Rojo institucional UMSA

  // ===== Estados =====
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF0EA5E9);

  // ===== Semáforo de disponibilidad =====
  static const Color disponible = Color(0xFF10B981);
  static const Color porLlenarse = Color(0xFFF59E0B);
  static const Color sinCupo = Color(0xFFEF4444);

  // ===== Neutros =====
  static const Color background = Color(0xFFF4F7FB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFEEF2F7);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color divider = Color(0xFFE2E8F0);

  // ===== Bordes sutiles =====
  static const Color border = Color(0xFFCBD5E1);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color borderFocused = Color(0xFF0F2D56);

  // ===== Dark mode =====
  static const Color backgroundDark = Color(0xFF0B1120);
  static const Color surfaceDark = Color(0xFF1E293B);
  static const Color textPrimaryDark = Color(0xFFF1F5F9);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
}
