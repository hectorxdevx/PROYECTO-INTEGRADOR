import 'package:flutter/material.dart';

/// Paleta Minimalist Blue (Claro / Oscuro) y utilidades compartidas de SysMonitor IoT.
class AppColors {
  final bool isDark;
  final Color bg;
  final Color card;
  final Color softBg;
  final Color text;
  final Color muted;
  final Color primaryBlue;
  final Color border;

  const AppColors._({
    required this.isDark,
    required this.bg,
    required this.card,
    required this.softBg,
    required this.text,
    required this.muted,
    required this.primaryBlue,
    required this.border,
  });

  factory AppColors.of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppColors._(
      isDark: isDark,
      bg: isDark ? const Color(0xFF090D16) : const Color(0xFFF8FAFC),
      card: isDark ? const Color(0xFF111827) : Colors.white,
      softBg: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
      text: isDark ? Colors.white : const Color(0xFF0F172A),
      muted: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
      primaryBlue: isDark ? const Color(0xFF3B82F6) : const Color(0xFF1D4ED8),
      border: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
    );
  }
}

int parseInt(dynamic v, [int fallback = 0]) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v?.toString() ?? '') ?? fallback;
}

double parseDouble(dynamic v, [double fallback = 0.0]) {
  if (v is double) return v;
  if (v is num) return v.toDouble();
  return double.tryParse(v?.toString() ?? '') ?? fallback;
}

String stripHtmlTags(String html) {
  return html
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'</(p|div|tr|li|h[1-6])>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'<[^>]*>'), '')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();
}

String initialsFromName(String? rawName) {
  final name = (rawName ?? '').trim();
  if (name.isEmpty) return 'SM';
  final parts = name.split(RegExp(r'\s+'));
  if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
  return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
}

String roleLabelFromId(int idRol) {
  switch (idRol) {
    case 2:
      return 'SuperAdmin';
    case 3:
      return 'Representante';
    case 4:
      return 'Jefe de TI';
    default:
      return 'Operador IoT';
  }
}
