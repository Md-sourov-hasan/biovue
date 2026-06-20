import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand Colors
  static const Color primary =
      Color(0xF4FBFA); // Darker primary for a more professional look
  static const Color secondary =
      Color(0xFFFEC601); // Bright yellow for highlights and accents
  static const Color accent =
      Color(0xFF89A7FF); // Softer blue for a modern touch
  static const Color primarybutton =
      Color(0xFF0D9D9D); // Softer blue for a modern touch

  // Gradient Colors
  static const Gradient linearGradient = LinearGradient(
    begin: Alignment(0.0, 0.0),
    end: Alignment(0.707, -0.707),
    colors: [
      Color(0xFFFFF9A9E),
      Color(0xFFFAD0C4),
      Color(0xFFFAD0C4),
    ],
  );
  // Text Colors
  static const Color textPrimary =
      Color(0xFF212121); // Darker shade for better readability
  static const Color textSecondary =
      Color(0xFF757575); // Neutral grey for secondary text
  static const Color textWhite = Colors.white;

  // Background Colors
  static const Color backgroundLight =
      Color(0xFFF9FAFB); // Light neutral for clean look
  static const Color backgroundMint =
      Color(0xFFF4FBFA); // Requested mint background
  static const Color backgroundDark =
      Color(0xFF121212); // Dark background for contrast in dark mode
  static const Color primaryBackground =
      Color(0xFFFFFFFF); // Pure white for primary content areas

  // Surface Colors
  static const Color surfaceLight =
      Color(0xFFE0E0E0); // Light grey for elevated surfaces
  static const Color surfaceDark =
      Color(0xFF2C2C2C); // Dark grey for elevated surfaces in dark mode

  // Container Colors
  static const Color lightContainer =
      Color(0xFFF1F8E9); // Soft green for a subtle highlight

  // Utility Colors
  static const Color success = Color(0xFF4CAF50); // Green for success messages
  static const Color warning = Color(0xFFFFA726); // Orange for warnings
  static const Color error = Color(0xFFF44336); // Red for error messages
  static const Color info =
      Color(0xFF29B6F6); // Blue for informational messages
  static const Color assentmint =
      const Color(0x3F00C8B3); // Blue for informational messages
  static const Color asentmintdart = const Color(0x3F0D9488);
  static const cameraIcon = Color(0xFF6B7FD4);
  // Subscription Card Colors
  static const Color subscriptionBorder = Color(0xFFD7E2F2);
  static const Color subscriptionTitle = Color(0xFF3B6BFF);
  static const Color subscriptionPrice = Color(0xFF0F172A);
  static const Color subscriptionBodyText = Color(0xFF253041);
  static const Color subscriptionMutedText = Color(0xFF7C8A9A);
  static const Color subscriptionDivider = Color(0xFFE6EDF5);
  static const Color subscriptionTrialNote = Color(0xFF15A38E);
  static const Color subscriptionButton = Color(0xFF0FA1A6);
  static const Color subscriptionButtonText = Colors.white;
  static const Color subscriptionCheckBackground = Color(0xFFDCE9FF);
  static const Color subscriptionCheckIcon = Color(0xFF3B6BFF);
  static const Color subscriptionLockedBackground = Color(0xFFEAF1FF);
  static const Color subscriptionLockedIcon = Color(0xFF8FA4BF);
  static const Color subscriptionExcludedIcon = Color(0xFF9AA6B2);
  static const Color subscriptionExcludedText = Color(0xFF9AA6B2);
  static const Color subscriptionHighlightIcon = Color(0xFF3B6BFF);
// sourov color
  static const scaffoldBg = Color(0xFFE9F5F6);
  static const primaryBlue = Color(0xFF3A6FE8);
  static const teal = Color(0xFF1DB8A4);
  static const subtitleGrey = Color(0xFF8A96A8);
  static const quoteGrey = Color(0xFF9BA8B8);
  static const sliderTrack = Color(0xFFCDD6E4);
  static const badgeBg = Colors.white;
  static const badgeText = Color(0xFF1A2340);
  static const rightLabel = Color(0xFF1A2340);
  static const cardShadow = Color(0x0A000000);
  static const logoNavy = Color(0xFF1A3461);
    static const cardBg       = Color(0xFFFFFFFF);
      static const titleColor = Color(0xFF14213D);
  static const cardGroupBg      = Color(0xFFF4F7FB);
  static const cardBorder       = Color(0xFFDDE3EF);
  static const cardBorderActive = Color(0xFF4A7DE8);
  static const cardTitle        = Color(0xFF14213D);
  static const cardSubtitle     = Color(0xFF8A96A8);
  static const checkboxBorder   = Color(0xFFCDD6E4);
  static const checkboxActive   = Color(0xFF4A7DE8);
  static const iconBg            = Color(0xFFE8EEF8);
  static const iconColor         = Color(0xFF4A7DE8);
  static const dividerColor     = Color(0xFFE4EAF2);
  static const progressBlue     = Color(0xFF4A7DE8);
  static const progressTrack    = Color(0xFFD4DCE8);
  static const stepLabelClr     = Color(0xFF8A96A8);
    static const white             = Color(0xFFFFFFFF);
      static const stepLabel     = Color(0xFF8A96A8);
  static const heading       = Color(0xFF14213D);
  static const sectionTitle  = Color(0xFF14213D);
  static const bodyText      = Color(0xFF6B7890);
  static const bulletIconBg  = Color(0xFFE8EEF8);
  static const bulletIcon    = Color(0xFF4A7DE8);
  static const checkBorder   = Color(0xFFCDD6E4);
  static const checkActive   = Color(0xFF19B5A0);
  static const agreementTitle= Color(0xFF14213D);
  static const agreementSub  = Color(0xFF8A96A8);
  static const labelColor    = Color(0xFF14213D);
  static const fieldBorder   = Color(0xFFDDE3EF);
  static const fieldHint     = Color(0xFFB0BAC8);
  static const fieldText     = Color(0xFF14213D);
  static const requiredRed   = Color(0xFFE53935);
   static const cardCategory     = Color(0xFF8A96A8);
     static const emailColor   = Color(0xFF14213D);
       static const checkCircleBg = Color(0xFFE8EEF8);
  static const checkIcon    = Color(0xFF4A7DE8);
  
// sourov color



  // Overview / Clients UI
  static const Color uiTitle = Color(0xFF0F172A);
  static const Color uiSubtitle = Color(0xFF7C8A9A);
  static const Color uiBody = Color(0xFF1F2D2E);
  static const Color uiMuted = Color(0xFF6B7280);
  static const Color uiRowText = Color(0xFF4B5563);
  static const Color uiBorder = Color(0xFFE3EAF3);
  static const Color uiSurface = Color(0xFFF1F4F6);
  static const Color uiHighlightBg = Color(0xFFFFF7E6);
  static const Color uiHighlightBorder = Color(0xFFF4D58D);
  static const Color uiHighlightText = Color(0xFFB7791F);
  static const Color uiBulletMuted = Color(0xFF9AA6B2);
  static const Color uiActionIcon = Color(0xFF6B7280);
  static const Color uiModalSurface = Color(0xFFFFFFFF);
  static const Color uiModalShadow = Color(0x1A1F2A37);
  static const Color uiStatusWarning = Color(0xFFE0B84E);
  static const Color uiSuccessBg = Color(0xFFE7F7EE);
  static const Color uiSuccessText = Color(0xFF2EAD6B);
  static const Color uiCardShadow = Color(0x0F1F2A37);
  static const Color shimmerBase = uiSurface;
  static const Color shimmerHighlight = backgroundMint;

  // Support Hub UI Colors
  static const Color supportExploreHeader = Color(0xFF1E60FF);
  static const Color supportExploreSubtext = Color(0xFF64748B);
  static const Color supportAvatarIcon = Color(0xFF94A3B8);
  static const Color supportTabBackground = Color(0xFFF1F5F9);
  static const Color supportTabSelected = Color(0xFF08B2C2);
  static const Color supportScaffoldBg = Color(0xFFF4F6F9);
  static const Color supportCardBorder = Color(0xFFBED2FF);
  static const Color supportPrimaryTeal = Color(0xFF18A8AA);
  static const Color supportEmptyBg = Color(0xFFE8F2FF);
  static const Color supportEmptyIcon = Color(0xFF6B9CFF);
  static const Color supportTrendBg = Color(0xFFEAF3F5);
  static const Color supportTrendBorder = Color(0xFFC4E6F1);
  static const Color supportTrendText = Color(0xFF3C4A5F);
  static const Color supportBadgeConnectedBg = Color(0xFFD6E3E7);
  static const Color supportBadgeHighBg = Color(0xFFFFE2E2);
  static const Color supportBadgeNormalBg = Color(0xFFFFE8CE);
  static const Color supportBadgeConnectedText = Color(0xFF5B6B73);
  static const Color supportBadgeHighText = Color(0xFFE53935);
  static const Color supportBadgeNormalText = Color(0xFFCE7A06);
  static const Color supportButtonConnected = Color(0xFF62737A);
  static const Color supportVerifiedBadgeBg = Color(0xFF0EB2C8);
  static const Color supportVerifiedBoxBg = Color(0xFFDDF4FA);
  static const Color supportVerifiedBoxIcon = Color(0xFF03A9C9);
  static const Color supportVerifiedBoxText = Color(0xFF0199B8);
  static const Color supportFrameBg = Color(0xFFE5E9F0);
  static const Color supportFrameIcon = Color(0xFF8A95A9);
  static const Color supportOnlineDot = Color(0xFF22C55E);
  static const Color supportActiveStatusText = Color(0xFF16A34A);
  static const Color supportBrowseButtonBg = Color(0xFF6B8CAD);
}
