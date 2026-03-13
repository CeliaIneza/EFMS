import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─── Brand Colors ──────────────────────────────────────────────────────────
const brandIndigo = Color(0xFF6366F1);
const brandBlue = Color(0xFF3B82F6);
const brandSlate900 = Color(0xFF0F172A); // Background
const brandSlate800 = Color(0xFF1E293B); // Surface
const brandSlate700 = Color(0xFF334155); // Border/Divider
const brandSlateText = Color(0xFF94A3B8);
const brandWhite = Color(0xFFF8FAFC);

// ─── Dark Theme ────────────────────────────────────────────────────────────
final ThemeData darkTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: brandSlate900,
  colorScheme: const ColorScheme.dark(
    primary: brandIndigo,
    secondary: brandBlue,
    surface: brandSlate800,
    onSurface: brandWhite,
    error: Color(0xFFEF4444),
    onPrimary: brandWhite,
    surfaceContainerLowest: brandSlate900,
  ),
  textTheme: GoogleFonts.interTextTheme(
    const TextTheme(
      displayLarge: TextStyle(color: brandWhite, fontWeight: FontWeight.w800, letterSpacing: -1),
      displayMedium: TextStyle(color: brandWhite, fontWeight: FontWeight.w800, letterSpacing: -0.5),
      headlineLarge: TextStyle(color: brandWhite, fontWeight: FontWeight.w700),
      headlineMedium: TextStyle(color: brandWhite, fontWeight: FontWeight.w600),
      headlineSmall: TextStyle(color: brandWhite, fontWeight: FontWeight.w600),
      titleLarge: TextStyle(color: brandWhite, fontWeight: FontWeight.w600, fontSize: 18),
      titleMedium: TextStyle(color: brandWhite, fontWeight: FontWeight.w500, fontSize: 16),
      titleSmall: TextStyle(color: brandSlateText, fontWeight: FontWeight.w500, fontSize: 14),
      bodyLarge: TextStyle(color: brandWhite, fontSize: 15),
      bodyMedium: TextStyle(color: brandSlateText, fontSize: 14),
      bodySmall: TextStyle(color: brandSlateText, fontSize: 12),
      labelLarge: TextStyle(color: brandWhite, fontWeight: FontWeight.w600, fontSize: 14),
    ),
  ),
  appBarTheme: AppBarTheme(
    backgroundColor: brandSlate800,
    foregroundColor: brandWhite,
    elevation: 0,
    centerTitle: false,
    titleTextStyle: GoogleFonts.inter(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: brandWhite,
    ),
    iconTheme: const IconThemeData(color: brandWhite),
  ),
  cardTheme: CardThemeData(
    color: brandSlate800,
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  ),
  drawerTheme: const DrawerThemeData(
    backgroundColor: brandSlate800,
    surfaceTintColor: Colors.transparent,
  ),
  navigationBarTheme: NavigationBarThemeData(
    backgroundColor: brandSlate800,
    indicatorColor: brandIndigo.withOpacity(0.2),
    iconTheme: WidgetStateProperty.resolveWith((s) {
      if (s.contains(WidgetState.selected)) {
        return const IconThemeData(color: brandIndigo);
      }
      return const IconThemeData(color: brandSlateText);
    }),
    labelTextStyle: WidgetStateProperty.resolveWith((s) {
      if (s.contains(WidgetState.selected)) {
        return GoogleFonts.inter(fontSize: 12, color: brandIndigo, fontWeight: FontWeight.w600);
      }
      return GoogleFonts.inter(fontSize: 12, color: brandSlateText);
    }),
  ),
  dividerTheme: const DividerThemeData(color: brandSlate700, thickness: 1),
  snackBarTheme: SnackBarThemeData(
    backgroundColor: brandSlate800,
    contentTextStyle: GoogleFonts.inter(color: brandWhite),
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: brandSlate900,
    labelStyle: GoogleFonts.inter(color: brandSlateText),
    hintStyle: GoogleFonts.inter(color: brandSlateText),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: brandSlate700),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: brandSlate700),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: brandIndigo, width: 2),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Color(0xFFEF4444)),
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: brandIndigo,
      foregroundColor: brandWhite,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 15),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: brandIndigo,
      foregroundColor: brandWhite,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 15),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
    ),
  ),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: brandIndigo,
    foregroundColor: brandWhite,
  ),
  chipTheme: ChipThemeData(
    backgroundColor: brandSlate800,
    labelStyle: GoogleFonts.inter(color: brandWhite, fontSize: 12),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    side: BorderSide.none,
  ),
  listTileTheme: const ListTileThemeData(
    tileColor: Colors.transparent,
    iconColor: brandSlateText,
    textColor: brandWhite,
  ),
  popupMenuTheme: PopupMenuThemeData(
    color: brandSlate800,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
      side: const BorderSide(color: brandSlate700),
    ),
    textStyle: GoogleFonts.inter(color: brandWhite),
  ),
  dialogTheme: DialogThemeData(
    backgroundColor: brandSlate800,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    titleTextStyle: GoogleFonts.inter(color: brandWhite, fontWeight: FontWeight.w700, fontSize: 18),
    contentTextStyle: GoogleFonts.inter(color: brandSlateText, fontSize: 14),
  ),
);

// ─── Light Theme ───────────────────────────────────────────────────────────
final ThemeData lightTheme = ThemeData(
  brightness: Brightness.light,
  colorScheme: const ColorScheme.light(
    primary: brandBlue,
    secondary: brandIndigo,
    surface: Colors.white,
    onSurface: Color(0xFF1E293B),
    error: Color(0xFFEF4444),
  ),
  scaffoldBackgroundColor: const Color(0xFFF1F5F9),
  textTheme: GoogleFonts.interTextTheme(ThemeData.light().textTheme),
  appBarTheme: AppBarTheme(
    backgroundColor: Colors.white,
    foregroundColor: const Color(0xFF1E293B),
    elevation: 0,
    shadowColor: const Color(0x10000000),
    centerTitle: false,
    titleTextStyle: GoogleFonts.inter(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: const Color(0xFF1E293B),
    ),
    iconTheme: const IconThemeData(color: Color(0xFF1E293B)),
  ),
  cardTheme: CardThemeData(
    color: Colors.white,
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: const Color(0xFFF8FAFC),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: brandBlue, width: 2)),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: brandBlue,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
    ),
  ),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: brandBlue,
    foregroundColor: Colors.white,
  ),
);

// ─── Glassmorphism Helper ──────────────────────────────────────────────────
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final Color? borderColor;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        borderRadius: borderRadius ?? BorderRadius.circular(16),
        border: Border.all(
          color: borderColor ?? (isDark ? brandSlate700 : const Color(0xFFE2E8F0)),
        ),
        boxShadow: isDark ? [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ] : null,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [const Color(0xFF1E2D45), const Color(0xFF16253D), const Color(0xFF0F172A)]
              : [Colors.white.withOpacity(0.9), Colors.white.withOpacity(0.7)],
        ),
      ),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(16),
        child: child,
      ),
    );
  }
}

// ─── Stat Card ─────────────────────────────────────────────────────────────
class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: color)),
                const SizedBox(height: 2),
                Text(label, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Action Badge ──────────────────────────────────────────────────────────
class ActionBadge extends StatelessWidget {
  final String action;

  const ActionBadge({super.key, required this.action});

  static Color _color(String a) {
    switch (a.toUpperCase()) {
      case 'LOGIN':
        return const Color(0xFF3B82F6);
      case 'UPLOAD':
        return const Color(0xFF22C55E);
      case 'DOWNLOAD':
        return const Color(0xFF8B5CF6);
      case 'DELETE':
        return const Color(0xFFEF4444);
      case 'RESTORE':
        return const Color(0xFFF97316);
      case 'VIEW':
        return const Color(0xFF06B6D4);
      case 'UPDATE':
        return const Color(0xFFF59E0B);
      case 'LOGIN_FAILED':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF6B7280);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _color(action);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        action.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

// ─── File Type Icon ─────────────────────────────────────────────────────────
class FileTypeIcon extends StatelessWidget {
  final String fileType;
  final double size;

  const FileTypeIcon({super.key, required this.fileType, this.size = 40});

  static Color _color(String t) {
    switch (t.toLowerCase()) {
      case 'pdf': return const Color(0xFFEF4444);
      case 'doc': case 'docx': return const Color(0xFF3B82F6);
      case 'xls': case 'xlsx': return const Color(0xFF22C55E);
      case 'csv': return const Color(0xFF10B981);
      case 'jpg': case 'jpeg': case 'png': case 'webp': return const Color(0xFFF97316);
      case 'txt': return const Color(0xFF94A3B8);
      default: return const Color(0xFF6B7280);
    }
  }

  static IconData _icon(String t) {
    switch (t.toLowerCase()) {
      case 'pdf': return Icons.picture_as_pdf;
      case 'doc': case 'docx': return Icons.description;
      case 'xls': case 'xlsx': case 'csv': return Icons.table_chart;
      case 'jpg': case 'jpeg': case 'png': case 'webp': return Icons.image;
      default: return Icons.insert_drive_file;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _color(fileType);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(_icon(fileType), color: color, size: size * 0.55),
    );
  }
}
// ─── Extensions ───────────────────────────────────────────────────────────
extension StringExtensions on String {
  String toCapitalized() => length > 0 ? '${this[0].toUpperCase()}${substring(1)}' : '';
}
