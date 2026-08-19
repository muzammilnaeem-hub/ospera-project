import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_dotenv/flutter_dotenv.dart';

// ============= MODERN COLOR PALETTE =============
// Light theme - Premium, elegant, and professional

// Primary Colors
const Color kPrimary = Color(0xFF4F46E5); // Indigo
const Color kPrimaryLight = Color(0xFFF5F3FF); // Light indigo
const Color kPrimaryDark = Color(0xFF3730A3); // Dark indigo

// Secondary Colors
const Color kSecondary = Color(0xFF64748B); // Slate gray
const Color kSecondaryLight = Color(0xFFF1F5F9); // Light slate
const Color kSecondaryDark = Color(0xFF1E293B); // Dark slate

// Semantic Colors
const Color kSuccess = Color(0xFF10B981); // Emerald
const Color kSuccessLight = Color(0xECF5EE); // Light emerald
const Color kError = Color(0xFEF2F2); // Very light red
const Color kErrorBorder = Color(0xFFFECACA); // Light red border
const Color kErrorText = Color(0xFFDC2626); // Red text
const Color kWarning = Color(0xFFFCD34D); // Amber
const Color kInfo = Color(0xFF3B82F6); // Blue

// Backgrounds
const Color kBackground = Color(0xFFFAFAFA); // Soft off-white
const Color kSurface = Color(0xFFFFFFFF); // White
const Color kSurfaceHover = Color(0xFFF9FAFB); // Very light gray
const Color kSurfaceVariant = Color(0xFFF3F4F6); // Light gray

// Text Colors
const Color kTextPrimary = Color(0xFF111827); // Dark gray (almost black)
const Color kTextSecondary = Color(0xFF6B7280); // Gray
const Color kTextTertiary = Color(0xFF9CA3AF); // Light gray
const Color kTextInverse = Color(0xFFFFFFFF); // White (for dark backgrounds)

// Borders & Dividers
const Color kBorder = Color(0xFFE5E7EB); // Light gray
const Color kBorderLight = Color(0xFFF3F4F6); // Very light gray
const Color kDivider = Color(0xFFD1D5DB); // Gray divider

// Deprecated - kept for backward compatibility
const Color kBackground_OLD = Color(0xFF1A2536);
const Color kGradientStart = Color(0xFF4F46E5);
const Color kGradientEnd = Color(0xFF10B981);
const Color kTextPrimary_OLD = Colors.white;
const Color kTextSecondary_OLD = Color(0xFFC4C9D1);
const Color kAccentHighlight = Color(0xFF2DE1FC);
const Color kNeutralDivider = Color(0xFF2E3A50);

// ============= SHADOWS =============
const BoxShadow kShadowSmall = BoxShadow(
  color: Color(0x0A000000), // 10% black
  blurRadius: 2,
  offset: Offset(0, 1),
);

const BoxShadow kShadowMedium = BoxShadow(
  color: Color(0x0F000000), // 15% black
  blurRadius: 8,
  offset: Offset(0, 2),
);

const BoxShadow kShadowLarge = BoxShadow(
  color: Color(0x14000000), // 20% black
  blurRadius: 12,
  offset: Offset(0, 4),
);

// ============= BORDER RADIUS =============
const double kBorderRadiusSmall = 6.0;
const double kBorderRadiusMedium = 10.0;
const double kBorderRadiusLarge = 14.0;
const double kBorderRadiusXL = 20.0;

// ============= SPACING =============
const double kSpacingXS = 4.0;
const double kSpacingS = 8.0;
const double kSpacingM = 12.0;
const double kSpacingL = 16.0;
const double kSpacingXL = 24.0;
const double kSpacingXXL = 32.0;

// ============= BASE URL =============
String getBaseUrl() {
  // For web (Chrome): ALWAYS use localhost regardless of .env
  if (kIsWeb) {
    return 'http://localhost:5000';
  }

  // For mobile: check .env first, then use Android emulator IP as fallback
  final envUrl = dotenv.env['API_BASE_URL'];
  if (envUrl != null && envUrl.isNotEmpty) {
    return envUrl;
  }

  // Default for Android emulator
  return 'http://10.0.2.2:5000';
}

const String baseUrl = "http://localhost:5000";
