import 'package:flutter/material.dart';

/// Bảng màu “full” dùng toàn app.
/// - Theo style Tailwind (50..950) + Material
/// - Có brand, semantic, neutral, surface, text, border, overlay alpha
class AppColors {
  const AppColors._();

  // ========= BASIC =========
  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);

  // Alpha (ARGB: AA RRGGBB)
  static const blackA04 = Color(0x0A000000); // 4%
  static const blackA08 = Color(0x14000000); // 8%
  static const blackA12 = Color(0x1F000000); // 12%
  static const blackA16 = Color(0x29000000); // 16%
  static const blackA24 = Color(0x3D000000); // 24%
  static const blackA32 = Color(0x52000000); // 32%
  static const blackA40 = Color(0x66000000); // 40%
  static const blackA50 = Color(0x80000000); // 50%
  static const whiteA08 = Color(0x14FFFFFF);
  static const whiteA12 = Color(0x1FFFFFFF);
  static const whiteA16 = Color(0x29FFFFFF);
  static const whiteA24 = Color(0x3DFFFFFF);
  static const whiteA40 = Color(0x66FFFFFF);

  // ========= BRAND / CHANNEL =========
  // Brand chính (violet 600)
  static const primary = Color(0xFF407BFF); // custom blue
  // Kênh hành động/nhận mã
  static const sms   = Color(0xFF2563EB); // blue 600
  static const email = Color(0xFFF59E0B); // amber 500
  static const totp  = Color(0xFF10B981); // emerald 500

  // ========= NEUTRAL / GRAY (Tailwind Gray) =========
  static const gray50  = Color(0xFFF9FAFB);
  static const gray100 = Color(0xFFF3F4F6);
  static const gray200 = Color(0xFFE5E7EB);
  static const gray300 = Color(0xFFD1D5DB);
  static const gray400 = Color(0xFF9CA3AF);
  static const gray500 = Color(0xFF6B7280);
  static const gray600 = Color(0xFF4B5563);
  static const gray700 = Color(0xFF374151);
  static const gray800 = Color(0xFF1F2937);
  static const gray900 = Color(0xFF111827);

  // ========= VIOLET (brand scale) =========
  static const violet50  = Color(0xFFF5F3FF);
  static const violet100 = Color(0xFFEDE9FE);
  static const violet200 = Color(0xFFDDD6FE);
  static const violet300 = Color(0xFFC4B5FD);
  static const violet400 = Color(0xFFA78BFA);
  static const violet500 = Color(0xFF8B5CF6);
  static const violet600 = Color(0xFF7C3AED); // primary
  static const violet700 = Color(0xFF6D28D9);
  static const violet800 = Color(0xFF5B21B6);
  static const violet900 = Color(0xFF4C1D95);
  static const violet950 = Color(0xFF2E1065);

  // ========= BLUE =========
  static const blue50  = Color(0xFFEFF6FF);
  static const blue100 = Color(0xFFDBEAFE);
  static const blue200 = Color(0xFFBFDBFE);
  static const blue300 = Color(0xFF93C5FD);
  static const blue400 = Color(0xFF60A5FA);
  static const blue500 = Color(0xFF3B82F6);
  static const blue600 = Color(0xFF2563EB); // sms
  static const blue700 = Color(0xFF1D4ED8);
  static const blue800 = Color(0xFF1E40AF);
  static const blue900 = Color(0xFF1E3A8A);

  // ========= EMERALD (success) =========
  static const emerald50  = Color(0xFFECFDF5);
  static const emerald100 = Color(0xFFD1FAE5);
  static const emerald200 = Color(0xFFA7F3D0);
  static const emerald300 = Color(0xFF6EE7B7);
  static const emerald400 = Color(0xFF34D399);
  static const emerald500 = Color(0xFF10B981); // totp / success500
  static const emerald600 = Color(0xFF059669);
  static const emerald700 = Color(0xFF047857);
  static const emerald800 = Color(0xFF065F46);
  static const emerald900 = Color(0xFF064E3B);

  // ========= AMBER (warning) =========
  static const amber50  = Color(0xFFFFFBEB);
  static const amber100 = Color(0xFFFEF3C7);
  static const amber200 = Color(0xFFFDE68A);
  static const amber300 = Color(0xFFFCD34D);
  static const amber400 = Color(0xFFFBBF24);
  static const amber500 = Color(0xFFF59E0B); // email / warning500
  static const amber600 = Color(0xFFD97706);
  static const amber700 = Color(0xFFB45309);
  static const amber800 = Color(0xFF92400E);
  static const amber900 = Color(0xFF78350F);

  // ========= RED (danger) =========
  static const red50  = Color(0xFFFEF2F2);
  static const red100 = Color(0xFFFEE2E2);
  static const red200 = Color(0xFFFECACA);
  static const red300 = Color(0xFFFCA5A5);
  static const red400 = Color(0xFFF87171);
  static const red500 = Color(0xFFEF4444); // danger
  static const red600 = Color(0xFFDC2626);
  static const red700 = Color(0xFFB91C1C);
  static const red800 = Color(0xFF991B1B);
  static const red900 = Color(0xFF7F1D1D);

  // ========= SKY (info) =========
  static const sky50  = Color(0xFFF0F9FF);
  static const sky100 = Color(0xFFE0F2FE);
  static const sky200 = Color(0xFFBAE6FD);
  static const sky300 = Color(0xFF7DD3FC);
  static const sky400 = Color(0xFF38BDF8);
  static const sky500 = Color(0xFF0EA5E9); // info
  static const sky600 = Color(0xFF0284C7);
  static const sky700 = Color(0xFF0369A1);
  static const sky800 = Color(0xFF075985);
  static const sky900 = Color(0xFF0C4A6E);

  // ========= SEMANTIC SHORTCUTS =========
  static const success = emerald500;
  static const warning = amber500;
  static const danger  = red500;
  static const info    = sky500;

  // ========= SURFACE / BACKGROUND =========
  // Light
  static const bg        = Color(0xFFF8FAFC); // slate-50 vibe
  static const surface   = white;
  static const surface2  = Color(0xFFF1F5F9); // slate-100
  static const surface3  = Color(0xFFE2E8F0); // slate-200
  static const divider   = gray200;

  // Dark
  static const bgDark       = Color(0xFF0B1220); // custom deep navy
  static const surfaceDark  = Color(0xFF111827); // gray-900
  static const surface2Dark = Color(0xFF1F2937); // gray-800
  static const dividerDark  = Color(0xFF374151); // gray-700

  // ========= TEXT =========
  // Light text
  static const textPrimary   = gray900;
  static const textSecondary = gray600;
  static const textTertiary  = gray500;
  static const textInverse   = white;

  // Dark text
  static const textPrimaryDark   = white;
  static const textSecondaryDark = Color(0xFFC7D2FE); // nhẹ tím nhạt
  static const textTertiaryDark  = Color(0xFFA7B4D6);

  // Link
  static const link       = blue600;
  static const linkHover  = blue700;
  static const linkVisited= Color(0xFF7C3AED);

  // ========= BORDER / OUTLINE =========
  static const outline        = gray200;
  static const outlineStrong  = gray300;
  static const outlineDark    = gray700;
  static const outlineDark2   = gray600;

  // ========= STATES OVERLAY (ripple/pressed/hover) =========
  static const hoverOverlayLight   = blackA04;
  static const pressedOverlayLight = blackA08;
  static const hoverOverlayDark    = whiteA12;
  static const pressedOverlayDark  = whiteA16;

  // ========= GRADIENTS (ví dụ) =========
  static const primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [violet500, violet700],
  );

  static const blueGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [blue400, blue700],
  );

  static const successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [emerald400, emerald700],
  );

  // ========= MATERIAL SWATCH (cho ThemeData.primarySwatch) =========
  static const MaterialColor primarySwatch = MaterialColor(
    0xFF7C3AED,
    <int, Color>{
      50:  violet50,
      100: violet100,
      200: violet200,
      300: violet300,
      400: violet400,
      500: violet500,
      600: violet600,
      700: violet700,
      800: violet800,
      900: violet900,
    },
  );
}
