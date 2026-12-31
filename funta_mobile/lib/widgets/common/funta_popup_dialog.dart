import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/funta_theme.dart';
import '../funta_smart_image.dart';

/// Unified reusable popup dialog system for FUNTA app.
///
/// Covers all 8 approved popup models:
/// - [FuntaPopupVariant.permission] — Soft lavender radar header (location/access)
/// - [FuntaPopupVariant.success] — Emerald-teal-indigo celebration header
/// - [FuntaPopupVariant.offline] — Warm amber cream header (no connection)
/// - [FuntaPopupVariant.warning] — Soft rose header (destructive / delete)
/// - [FuntaPopupVariant.defaultInfo] — Indigo route header (general confirmation)
/// - [FuntaPopupVariant.manualCheckIn] — Photo scrim header + optional note input
/// - [FuntaPopupVariant.checkInConfirmation] — Photo scrim header + pulsing proximity dot
/// - [FuntaPopupVariant.switchRoute] — Photo scrim header + rich route preview card
enum FuntaPopupVariant {
  permission,
  success,
  offline,
  warning,
  defaultInfo,
  manualCheckIn,
  checkInConfirmation,
  switchRoute,
}

/// Benefit checklist item rendered inside a soft surface card (e.g. permission popup).
class FuntaPopupBenefitItem {
  final IconData icon;
  final String label;

  const FuntaPopupBenefitItem({
    required this.icon,
    required this.label,
  });
}

/// Compact context summary card shown below description across popup variants.
class FuntaPopupContextCard {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? pillText;
  final IconData? pillIcon;
  final Color? iconBgColor;
  final Color? iconColor;
  final Color? pillBgColor;
  final Color? pillTextColor;

  const FuntaPopupContextCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.pillText,
    this.pillIcon,
    this.iconBgColor,
    this.iconColor,
    this.pillBgColor,
    this.pillTextColor,
  });
}

/// Rich route preview summary card used by [FuntaPopupVariant.switchRoute].
class FuntaPopupRoutePreview {
  final IconData icon;
  final String modeLabel;
  final String durationLabel;
  final String stopsLabel;
  final String distanceLabel;
  final String? ratingLabel;

  const FuntaPopupRoutePreview({
    required this.icon,
    required this.modeLabel,
    required this.durationLabel,
    required this.stopsLabel,
    required this.distanceLabel,
    this.ratingLabel,
  });
}

/// Result returned from [FuntaPopupDialog.showManualCheckIn].
class FuntaManualCheckInResult {
  final bool confirmed;
  final String note;

  const FuntaManualCheckInResult({
    required this.confirmed,
    this.note = '',
  });
}

class FuntaPopupDialog extends StatefulWidget {
  final FuntaPopupVariant variant;
  final String title;
  final String description;
  final List<InlineSpan>? descriptionSpans;
  final String? headerBadgeText;
  final IconData? headerBadgeIcon;
  final bool showPulsingHeaderDot;
  final String? statusPillText;
  final IconData? statusPillIcon;
  final String? imageAsset;
  final String? primaryButtonText;
  final IconData? primaryButtonIcon;
  final bool primaryIconTrailing;
  final VoidCallback? onPrimaryPressed;
  final String? secondaryButtonText;
  final VoidCallback? onSecondaryPressed;
  final IconData? customIcon;
  final Color? customIconColor;
  final Color? customIconBgColor;
  final List<FuntaPopupBenefitItem>? benefits;
  final FuntaPopupContextCard? contextCard;
  final FuntaPopupRoutePreview? routePreview;
  final bool showNoteInput;
  final String noteHintText;
  final String initialNote;
  final Widget? customContent;

  const FuntaPopupDialog({
    super.key,
    required this.variant,
    required this.title,
    required this.description,
    this.descriptionSpans,
    this.headerBadgeText,
    this.headerBadgeIcon,
    this.showPulsingHeaderDot = false,
    this.statusPillText,
    this.statusPillIcon,
    this.imageAsset,
    this.primaryButtonText,
    this.primaryButtonIcon,
    this.primaryIconTrailing = false,
    this.onPrimaryPressed,
    this.secondaryButtonText,
    this.onSecondaryPressed,
    this.customIcon,
    this.customIconColor,
    this.customIconBgColor,
    this.benefits,
    this.contextCard,
    this.routePreview,
    this.showNoteInput = false,
    this.noteHintText = 'Add a quick note (optional)...',
    this.initialNote = '',
    this.customContent,
  });

  /// Helper to show a success popup dialog.
  static Future<bool?> showSuccess(
    BuildContext context, {
    required String title,
    required String description,
    String primaryButtonText = 'OK',
    IconData? primaryButtonIcon = Icons.arrow_forward_rounded,
    bool primaryIconTrailing = true,
    String? secondaryButtonText,
    String? headerBadgeText,
    String? statusPillText,
    FuntaPopupContextCard? contextCard,
    VoidCallback? onPressed,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierColor: FuntaColors.inverseSurface.withValues(alpha: 0.55),
      builder: (ctx) => FuntaPopupDialog(
        variant: FuntaPopupVariant.success,
        title: title,
        description: description,
        headerBadgeText: headerBadgeText,
        statusPillText: statusPillText,
        contextCard: contextCard,
        primaryButtonText: primaryButtonText,
        primaryButtonIcon: primaryButtonIcon,
        primaryIconTrailing: primaryIconTrailing,
        secondaryButtonText: secondaryButtonText,
        onPrimaryPressed: onPressed,
      ),
    );
  }

  /// Helper to show a warning / delete confirmation dialog.
  static Future<bool?> showWarning(
    BuildContext context, {
    required String title,
    required String description,
    String primaryButtonText = 'Yes, Delete',
    String secondaryButtonText = 'Cancel',
    IconData? primaryButtonIcon = Icons.delete_outline_rounded,
    IconData? emblemIcon,
    String? headerBadgeText,
    String? statusPillText,
    FuntaPopupContextCard? contextCard,
    VoidCallback? onConfirmed,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierColor: FuntaColors.inverseSurface.withValues(alpha: 0.55),
      builder: (ctx) => FuntaPopupDialog(
        variant: FuntaPopupVariant.warning,
        title: title,
        description: description,
        headerBadgeText: headerBadgeText,
        statusPillText: statusPillText,
        customIcon: emblemIcon,
        contextCard: contextCard,
        primaryButtonText: primaryButtonText,
        primaryButtonIcon: primaryButtonIcon,
        secondaryButtonText: secondaryButtonText,
        onPrimaryPressed: onConfirmed,
      ),
    );
  }

  /// Helper to show an offline connection alert dialog.
  static Future<bool?> showOffline(
    BuildContext context, {
    String title = 'No internet connection',
    String description =
        'Live maps and schedule updates cannot load. Check your network and try again.',
    String primaryButtonText = 'Try Again',
    String secondaryButtonText = 'Close',
    String? headerBadgeText,
    String? statusPillText,
    FuntaPopupContextCard? contextCard,
    VoidCallback? onRetry,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierColor: FuntaColors.inverseSurface.withValues(alpha: 0.55),
      builder: (ctx) => FuntaPopupDialog(
        variant: FuntaPopupVariant.offline,
        title: title,
        description: description,
        headerBadgeText: headerBadgeText,
        statusPillText: statusPillText,
        contextCard: contextCard ??
            const FuntaPopupContextCard(
              icon: Icons.offline_pin_rounded,
              title: 'Saved Itinerary Active',
              subtitle: 'Your destination list is still viewable',
              iconBgColor: Color(0xFFFFDDB4),
              iconColor: Color(0xFF9F6800),
            ),
        primaryButtonText: primaryButtonText,
        primaryButtonIcon: Icons.refresh_rounded,
        secondaryButtonText: secondaryButtonText,
        onPrimaryPressed: onRetry,
      ),
    );
  }

  /// Helper to show a location / access permission dialog.
  static Future<bool?> showPermission(
    BuildContext context, {
    String title = 'Enable location access?',
    String description =
        'FUNTA uses your location to guide route navigation and detect when you arrive at destinations.',
    String primaryButtonText = 'Allow Location',
    String secondaryButtonText = 'Not Now',
    String? headerBadgeText,
    String? statusPillText,
    List<FuntaPopupBenefitItem>? benefits,
    VoidCallback? onGrant,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierColor: FuntaColors.inverseSurface.withValues(alpha: 0.55),
      builder: (ctx) => FuntaPopupDialog(
        variant: FuntaPopupVariant.permission,
        title: title,
        description: description,
        headerBadgeText: headerBadgeText,
        statusPillText: statusPillText,
        benefits: benefits ??
            const [
              FuntaPopupBenefitItem(
                icon: Icons.navigation_rounded,
                label: 'Accurate turn-by-turn navigation',
              ),
              FuntaPopupBenefitItem(
                icon: Icons.pin_drop_rounded,
                label: 'Check-in reminders near destinations',
              ),
            ],
        primaryButtonText: primaryButtonText,
        primaryButtonIcon: Icons.location_on_rounded,
        secondaryButtonText: secondaryButtonText,
        onPrimaryPressed: onGrant,
      ),
    );
  }

  /// Helper to show a default FUNTA confirmation dialog.
  static Future<bool?> showConfirm(
    BuildContext context, {
    required String title,
    required String description,
    String primaryButtonText = 'Yes, Save',
    String secondaryButtonText = 'Cancel',
    IconData? primaryButtonIcon = Icons.check_circle_rounded,
    IconData? emblemIcon,
    String? headerBadgeText,
    String? statusPillText,
    IconData? statusPillIcon,
    FuntaPopupContextCard? contextCard,
    Widget? customContent,
    VoidCallback? onConfirmed,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierColor: FuntaColors.inverseSurface.withValues(alpha: 0.55),
      builder: (ctx) => FuntaPopupDialog(
        variant: FuntaPopupVariant.defaultInfo,
        title: title,
        description: description,
        headerBadgeText: headerBadgeText,
        statusPillText: statusPillText,
        statusPillIcon: statusPillIcon,
        customIcon: emblemIcon,
        contextCard: contextCard,
        customContent: customContent,
        primaryButtonText: primaryButtonText,
        primaryButtonIcon: primaryButtonIcon,
        secondaryButtonText: secondaryButtonText,
        onPrimaryPressed: onConfirmed,
      ),
    );
  }

  /// Helper to show a manual check-in dialog with an optional note input.
  static Future<FuntaManualCheckInResult?> showManualCheckIn(
    BuildContext context, {
    required String stopName,
    String? fullStopName,
    String? subtitle,
    String? imageAsset,
    String? durationLabel,
    String? stopBadgeText,
    String noteHintText = 'Add a quick note (optional)...',
    String initialNote = '',
    String primaryButtonText = 'Confirm Check In',
    String secondaryButtonText = 'Cancel',
  }) async {
    final targetName = (fullStopName ?? stopName).trim();
    final res = await showDialog<FuntaManualCheckInResult>(
      context: context,
      barrierDismissible: true,
      barrierColor: FuntaColors.inverseSurface.withValues(alpha: 0.55),
      builder: (ctx) => FuntaPopupDialog(
        variant: FuntaPopupVariant.manualCheckIn,
        title: 'Check in at $stopName?',
        description:
            'Mark $targetName as visited in today\'s itinerary.',
        descriptionSpans: [
          const TextSpan(text: 'Mark '),
          TextSpan(
            text: targetName,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: FuntaColors.onSurface,
            ),
          ),
          const TextSpan(
            text: ' as visited in today\'s itinerary.',
          ),
        ],
        imageAsset: imageAsset,
        statusPillText: stopBadgeText ?? 'Check-in',
        statusPillIcon: Icons.flag_rounded,
        contextCard: FuntaPopupContextCard(
          icon: Icons.location_on_rounded,
          title: targetName,
          subtitle: subtitle ?? 'Active route stop',
          pillText: durationLabel,
          pillIcon: durationLabel != null ? Icons.schedule_rounded : null,
        ),
        showNoteInput: true,
        noteHintText: noteHintText,
        initialNote: initialNote,
        primaryButtonText: primaryButtonText,
        primaryButtonIcon: Icons.check_circle_rounded,
        secondaryButtonText: secondaryButtonText,
      ),
    );
    return res;
  }

  /// Helper to show a proximity auto check-in confirmation popup.
  static Future<bool?> showCheckInConfirmation(
    BuildContext context, {
    required String stopName,
    required String distanceLabel,
    required String subtitle,
    String? imageAsset,
    String? estLabel,
    String? stopBadgeText,
    String primaryButtonText = 'Check In Now',
    String secondaryButtonText = 'Later',
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierColor: FuntaColors.inverseSurface.withValues(alpha: 0.55),
      builder: (ctx) => FuntaPopupDialog(
        variant: FuntaPopupVariant.checkInConfirmation,
        title: 'Arrived at $stopName?',
        description:
            'You are near $stopName. Log this visit to your trip progress now?',
        descriptionSpans: [
          const TextSpan(text: 'You are near '),
          TextSpan(
            text: stopName,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: FuntaColors.onSurface,
            ),
          ),
          const TextSpan(
            text: '. Log this visit to your trip progress now?',
          ),
        ],
        imageAsset: imageAsset,
        headerBadgeText: 'Around $distanceLabel away',
        showPulsingHeaderDot: true,
        statusPillText: stopBadgeText ?? 'Nearby',
        statusPillIcon: Icons.flag_rounded,
        contextCard: FuntaPopupContextCard(
          icon: Icons.location_on_rounded,
          title: stopName,
          subtitle: subtitle,
          pillText: estLabel,
          pillIcon: estLabel != null ? Icons.schedule_rounded : null,
        ),
        primaryButtonText: primaryButtonText,
        primaryButtonIcon: Icons.check_circle_rounded,
        secondaryButtonText: secondaryButtonText,
      ),
    );
  }

  /// Helper to show a route switch confirmation popup with rich preview card.
  static Future<bool?> showSwitchRoute(
    BuildContext context, {
    required String title,
    required String description,
    List<InlineSpan>? descriptionSpans,
    String? imageAsset,
    String headerBadgeText = 'Switch Route',
    String statusPillText = 'Progress Saved',
    required FuntaPopupRoutePreview routePreview,
    String primaryButtonText = 'Start Now',
    String secondaryButtonText = 'Keep Current',
    VoidCallback? onConfirmed,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierColor: FuntaColors.inverseSurface.withValues(alpha: 0.55),
      builder: (ctx) => FuntaPopupDialog(
        variant: FuntaPopupVariant.switchRoute,
        title: title,
        description: description,
        descriptionSpans: descriptionSpans,
        imageAsset: imageAsset,
        headerBadgeText: headerBadgeText,
        statusPillText: statusPillText,
        statusPillIcon: Icons.bookmark_added_rounded,
        routePreview: routePreview,
        primaryButtonText: primaryButtonText,
        primaryButtonIcon: Icons.arrow_forward_rounded,
        primaryIconTrailing: true,
        secondaryButtonText: secondaryButtonText,
        onPrimaryPressed: onConfirmed,
      ),
    );
  }

  @override
  State<FuntaPopupDialog> createState() => _FuntaPopupDialogState();
}

class _FuntaPopupDialogState extends State<FuntaPopupDialog> {
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(text: widget.initialNote);
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  bool get _isPhotoVariant =>
      widget.variant == FuntaPopupVariant.manualCheckIn ||
      widget.variant == FuntaPopupVariant.checkInConfirmation ||
      widget.variant == FuntaPopupVariant.switchRoute;

  double get _headerHeight => _isPhotoVariant ? 112.0 : 96.0;

  _PopupThemeSpec get _spec {
    switch (widget.variant) {
      case FuntaPopupVariant.permission:
        return const _PopupThemeSpec(
          headerGradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE2DFFF), Color(0xFFEFECFF), Color(0xFFE8E5FF)],
          ),
          emblemGradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [FuntaColors.primary, FuntaColors.primaryContainer],
          ),
          emblemIcon: Icons.gps_fixed_rounded,
          emblemShadowColor: Color(0x4D483EE5),
          headerPillBg: Color(0xF2FFFFFF),
          headerPillBorder: Color(0x66FFFFFF),
          headerPillTextColor: FuntaColors.primary,
          headerPillIcon: Icons.gps_fixed_rounded,
          headerPillText: 'Access Permission',
          closeBg: Color(0xEBFFFFFF),
          closeBorder: Color(0x80FFFFFF),
          closeColor: FuntaColors.onSurface,
          statusPillBg: Color(0xFFEFECFF),
          statusPillTextColor: FuntaColors.onSurface,
          statusPillText: 'While Using App',
          defaultPrimaryText: 'Allow Location',
          isDestructive: false,
        );
      case FuntaPopupVariant.success:
        return const _PopupThemeSpec(
          headerGradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF10B981), Color(0xFF14B8A6), Color(0xFF483EE5)],
          ),
          emblemGradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF059669), Color(0xFF0D9488)],
          ),
          emblemIcon: Icons.task_alt_rounded,
          emblemShadowColor: Color(0x4D059669),
          headerPillBg: Color(0x33FFFFFF),
          headerPillBorder: Color(0x4DFFFFFF),
          headerPillTextColor: Colors.white,
          headerPillIcon: Icons.celebration_rounded,
          headerPillText: 'Ready to Go',
          closeBg: Color(0x4D0F172A),
          closeBorder: Color(0x33FFFFFF),
          closeColor: Colors.white,
          statusPillBg: Color(0xFFECFDF5),
          statusPillBorder: Color(0xFFA7F3D0),
          statusPillTextColor: Color(0xFF059669),
          statusPillText: 'Success',
          defaultPrimaryText: 'View Itinerary',
          isDestructive: false,
        );
      case FuntaPopupVariant.offline:
        return const _PopupThemeSpec(
          headerGradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFDDB4), Color(0xFFFEF3C7), Color(0xFFFED7AA)],
          ),
          emblemGradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF9F6800), Color(0xFFB45309)],
          ),
          emblemIcon: Icons.wifi_off_rounded,
          emblemShadowColor: Color(0x4D9F6800),
          headerPillBg: Color(0xEBFFFFFF),
          headerPillBorder: Color(0x80FFFFFF),
          headerPillTextColor: Color(0xFF3E2700),
          headerPillIcon: Icons.signal_wifi_off_rounded,
          headerPillText: 'Offline Mode',
          closeBg: Color(0xEBFFFFFF),
          closeBorder: Color(0x80FFFFFF),
          closeColor: Color(0xFF3E2700),
          statusPillBg: Color(0xFFFFDDB4),
          statusPillTextColor: Color(0xFF3E2700),
          statusPillText: 'No Connection',
          defaultPrimaryText: 'Try Again',
          isDestructive: false,
        );
      case FuntaPopupVariant.warning:
        return const _PopupThemeSpec(
          headerGradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFDAD6), Color(0xFFFEE2E2), Color(0xFFFECDD3)],
          ),
          emblemGradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFBA1A1A), Color(0xFFDC2626)],
          ),
          emblemIcon: Icons.delete_forever_rounded,
          emblemShadowColor: Color(0x4DBA1A1A),
          headerPillBg: Color(0xF2FFFFFF),
          headerPillBorder: Color(0x80FFFFFF),
          headerPillTextColor: Color(0xFFBA1A1A),
          headerPillIcon: Icons.warning_amber_rounded,
          headerPillText: 'Warning',
          closeBg: Color(0xEBFFFFFF),
          closeBorder: Color(0x80FFFFFF),
          closeColor: Color(0xFFBA1A1A),
          statusPillBg: Color(0xFFFFDAD6),
          statusPillTextColor: Color(0xFFBA1A1A),
          statusPillText: 'Permanent Action',
          defaultPrimaryText: 'Yes, Delete',
          isDestructive: true,
        );
      case FuntaPopupVariant.defaultInfo:
        return const _PopupThemeSpec(
          headerGradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              FuntaColors.primary,
              FuntaColors.primaryContainer,
              Color(0xFF818CF8),
            ],
          ),
          emblemGradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [FuntaColors.primary, FuntaColors.primaryContainer],
          ),
          emblemIcon: Icons.bookmark_added_rounded,
          emblemShadowColor: Color(0x4D483EE5),
          headerPillBg: Color(0x33FFFFFF),
          headerPillBorder: Color(0x4DFFFFFF),
          headerPillTextColor: Colors.white,
          headerPillIcon: Icons.explore_rounded,
          headerPillText: 'FUNTA',
          closeBg: Color(0x400F172A),
          closeBorder: Color(0x33FFFFFF),
          closeColor: Colors.white,
          statusPillBg: Color(0xFFE2DFFF),
          statusPillTextColor: FuntaColors.primary,
          statusPillIcon: Icons.auto_awesome_rounded,
          statusPillText: 'Confirmation',
          defaultPrimaryText: 'Yes, Save',
          isDestructive: false,
        );
      case FuntaPopupVariant.manualCheckIn:
        return const _PopupThemeSpec(
          headerGradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              FuntaColors.inverseSurface,
              FuntaColors.onPrimaryFixed,
              FuntaColors.primary,
            ],
          ),
          emblemGradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [FuntaColors.primary, FuntaColors.primaryContainer],
          ),
          emblemIcon: Icons.add_location_alt_rounded,
          emblemShadowColor: Color(0x4D483EE5),
          headerPillBg: Color(0x80000000),
          headerPillBorder: Color(0x33FFFFFF),
          headerPillTextColor: Colors.white,
          headerPillIcon: Icons.touch_app_rounded,
          headerPillText: 'Manual Check-in',
          closeBg: Color(0x73000000),
          closeBorder: Color(0x33FFFFFF),
          closeColor: Colors.white,
          statusPillBg: Color(0xFFE2DFFF),
          statusPillTextColor: FuntaColors.primary,
          statusPillIcon: Icons.flag_rounded,
          statusPillText: 'Check-in',
          defaultPrimaryText: 'Confirm Check In',
          isDestructive: false,
        );
      case FuntaPopupVariant.checkInConfirmation:
        return const _PopupThemeSpec(
          headerGradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              FuntaColors.inverseSurface,
              FuntaColors.onPrimaryFixed,
              FuntaColors.primary,
            ],
          ),
          emblemGradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [FuntaColors.primary, FuntaColors.primaryContainer],
          ),
          emblemIcon: Icons.where_to_vote_rounded,
          emblemShadowColor: Color(0x4D483EE5),
          headerPillBg: Color(0x80000000),
          headerPillBorder: Color(0x33FFFFFF),
          headerPillTextColor: Colors.white,
          headerPillText: 'Nearby Location',
          closeBg: Color(0x73000000),
          closeBorder: Color(0x33FFFFFF),
          closeColor: Colors.white,
          statusPillBg: Color(0xFFE2DFFF),
          statusPillTextColor: FuntaColors.primary,
          statusPillIcon: Icons.flag_rounded,
          statusPillText: 'Check-in',
          defaultPrimaryText: 'Check In Now',
          isDestructive: false,
        );
      case FuntaPopupVariant.switchRoute:
        return const _PopupThemeSpec(
          headerGradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              FuntaColors.inverseSurface,
              FuntaColors.onPrimaryFixed,
              FuntaColors.primary,
            ],
          ),
          emblemGradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [FuntaColors.primary, FuntaColors.primaryContainer],
          ),
          emblemIcon: Icons.swap_horiz_rounded,
          emblemShadowColor: Color(0x4D483EE5),
          headerPillBg: Color(0x80000000),
          headerPillBorder: Color(0x33FFFFFF),
          headerPillTextColor: Colors.white,
          headerPillIcon: Icons.auto_awesome_rounded,
          headerPillIconColor: Color(0xFFFBBF24),
          headerPillText: 'Switch Route',
          closeBg: Color(0x73000000),
          closeBorder: Color(0x33FFFFFF),
          closeColor: Colors.white,
          statusPillBg: Color(0xFFE2DFFF),
          statusPillTextColor: FuntaColors.primary,
          statusPillIcon: Icons.bookmark_added_rounded,
          statusPillText: 'Progress Saved',
          defaultPrimaryText: 'Start Now',
          isDestructive: false,
        );
    }
  }

  void _dismiss() {
    if (widget.showNoteInput) {
      Navigator.of(context).pop(const FuntaManualCheckInResult(confirmed: false));
    } else {
      Navigator.of(context).pop(false);
    }
    widget.onSecondaryPressed?.call();
  }

  void _confirm() {
    if (widget.showNoteInput) {
      Navigator.of(context).pop(
        FuntaManualCheckInResult(
          confirmed: true,
          note: _noteController.text.trim(),
        ),
      );
    } else {
      Navigator.of(context).pop(true);
    }
    widget.onPrimaryPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final spec = _spec;
    final resolvedEmblemIcon = widget.customIcon ?? spec.emblemIcon;
    final resolvedHeaderBadge = widget.headerBadgeText ?? spec.headerPillText;
    final resolvedHeaderIcon = widget.headerBadgeIcon ?? spec.headerPillIcon;
    final resolvedStatusPill = widget.statusPillText ?? spec.statusPillText;
    final resolvedStatusIcon = widget.statusPillIcon ?? spec.statusPillIcon;
    final resolvedPrimaryText =
        widget.primaryButtonText ?? spec.defaultPrimaryText;
    final hasSecondary = widget.secondaryButtonText != null &&
        widget.secondaryButtonText!.trim().isNotEmpty;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 342),
        child: Container(
          decoration: BoxDecoration(
            color: FuntaColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: FuntaColors.outlineVariant.withValues(alpha: 0.40),
            ),
            boxShadow: [
              BoxShadow(
                color: FuntaColors.onSurface.withValues(alpha: 0.16),
                blurRadius: 44,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: SingleChildScrollView(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Hero Header Band (graphic pattern or photo scrim)
                      SizedBox(
                        height: _headerHeight,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (_isPhotoVariant) ...[
                              if (widget.imageAsset != null &&
                                  widget.imageAsset!.trim().isNotEmpty)
                                FuntaSmartImage(
                                  widget.imageAsset!,
                                  width: double.infinity,
                                  height: _headerHeight,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      _PopupPhotoFallback(
                                    gradient: spec.headerGradient,
                                  ),
                                )
                              else
                                _PopupPhotoFallback(
                                  gradient: spec.headerGradient,
                                ),
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.black.withValues(alpha: 0.35),
                                      FuntaColors.primary.withValues(
                                        alpha: 0.22,
                                      ),
                                      Colors.black.withValues(alpha: 0.78),
                                    ],
                                    stops: const [0.0, 0.48, 1.0],
                                  ),
                                ),
                              ),
                            ] else ...[
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: spec.headerGradient,
                                ),
                              ),
                              CustomPaint(
                                painter: _PopupHeaderPatternPainter(
                                  variant: widget.variant,
                                ),
                              ),
                            ],

                            // Top Bar: Left pill badge + Right circular close
                            Positioned(
                              top: 14,
                              left: 16,
                              right: 16,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: spec.headerPillBg,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        border: Border.all(
                                          color: spec.headerPillBorder,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (widget.showPulsingHeaderDot ||
                                              widget.variant ==
                                                  FuntaPopupVariant
                                                      .checkInConfirmation) ...[
                                            const _PopupPulsingDot(),
                                            const SizedBox(width: 6),
                                          ] else if (resolvedHeaderIcon !=
                                              null) ...[
                                            Icon(
                                              resolvedHeaderIcon,
                                              size: 13.5,
                                              color: spec.headerPillIconColor ??
                                                  spec.headerPillTextColor,
                                            ),
                                            const SizedBox(width: 5),
                                          ],
                                          Flexible(
                                            child: Text(
                                              resolvedHeaderBadge,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                height: 1.15,
                                                letterSpacing: 0.15,
                                                fontWeight: FontWeight.w700,
                                                color: spec.headerPillTextColor,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Material(
                                    color: spec.closeBg,
                                    shape: CircleBorder(
                                      side: BorderSide(color: spec.closeBorder),
                                    ),
                                    child: InkWell(
                                      customBorder: const CircleBorder(),
                                      onTap: _dismiss,
                                      child: SizedBox(
                                        width: 32,
                                        height: 32,
                                        child: Icon(
                                          Icons.close_rounded,
                                          size: 18,
                                          color: spec.closeColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Content Body (leaves space for overlapping circular emblem + status pill)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 42, 20, 20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              widget.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 19.5,
                                height: 1.28,
                                letterSpacing: -0.25,
                                fontWeight: FontWeight.w800,
                                color: FuntaColors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 6),
                            if (widget.descriptionSpans != null &&
                                widget.descriptionSpans!.isNotEmpty)
                              Text.rich(
                                TextSpan(
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    height: 1.45,
                                    fontWeight: FontWeight.w500,
                                    color: FuntaColors.onSurfaceVariant,
                                  ),
                                  children: widget.descriptionSpans!,
                                ),
                              )
                            else
                              Text(
                                widget.description,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  height: 1.45,
                                  fontWeight: FontWeight.w500,
                                  color: FuntaColors.onSurfaceVariant,
                                ),
                              ),

                            // Optional Benefits Checklist Card
                            if (widget.benefits != null &&
                                widget.benefits!.isNotEmpty) ...[
                              const SizedBox(height: 14),
                              _BenefitsCard(items: widget.benefits!),
                            ],

                            // Optional Context Summary Card
                            if (widget.contextCard != null) ...[
                              const SizedBox(height: 14),
                              _ContextSummaryCard(
                                card: widget.contextCard!,
                                variant: widget.variant,
                              ),
                            ],

                            // Optional Rich Route Preview Card (Switch Route)
                            if (widget.routePreview != null) ...[
                              const SizedBox(height: 14),
                              _RoutePreviewCard(preview: widget.routePreview!),
                            ],

                            // Optional Custom Content
                            if (widget.customContent != null) ...[
                              const SizedBox(height: 14),
                              widget.customContent!,
                            ],

                            // Optional Note Input (Manual Check-in)
                            if (widget.showNoteInput) ...[
                              const SizedBox(height: 12),
                              Container(
                                decoration: BoxDecoration(
                                  color: FuntaColors.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: FuntaColors.outlineVariant
                                        .withValues(alpha: 0.45),
                                  ),
                                ),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
                                child: TextField(
                                  controller: _noteController,
                                  textInputAction: TextInputAction.done,
                                  onSubmitted: (_) => _confirm(),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: FuntaColors.onSurface,
                                  ),
                                  decoration: InputDecoration(
                                    isDense: true,
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 11,
                                    ),
                                    icon: const Icon(
                                      Icons.edit_note_rounded,
                                      size: 20,
                                      color: FuntaColors.onSurfaceVariant,
                                    ),
                                    hintText: widget.noteHintText,
                                    hintStyle: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: FuntaColors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ),
                            ],

                            const SizedBox(height: 18),

                            // Action Buttons Row
                            Row(
                              children: [
                                if (hasSecondary) ...[
                                  Material(
                                    color: const Color(0xFFEFECFF),
                                    borderRadius: BorderRadius.circular(999),
                                    child: InkWell(
                                      onTap: _dismiss,
                                      borderRadius: BorderRadius.circular(999),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 20,
                                          vertical: 12.5,
                                        ),
                                        child: Text(
                                          widget.secondaryButtonText!,
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                            color: FuntaColors.onSurface,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                ],
                                Expanded(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: spec.isDestructive
                                          ? const LinearGradient(
                                              colors: [
                                                Color(0xFFBA1A1A),
                                                Color(0xFFDC2626),
                                              ],
                                            )
                                          : const LinearGradient(
                                              begin: Alignment.centerLeft,
                                              end: Alignment.centerRight,
                                              colors: [
                                                FuntaColors.primary,
                                                FuntaColors.primaryContainer,
                                              ],
                                            ),
                                      borderRadius: BorderRadius.circular(999),
                                      boxShadow: [
                                        BoxShadow(
                                          color: (spec.isDestructive
                                                  ? const Color(0xFFBA1A1A)
                                                  : FuntaColors.primary)
                                              .withValues(alpha: 0.28),
                                          blurRadius: 14,
                                          offset: const Offset(0, 5),
                                        ),
                                      ],
                                    ),
                                    child: Material(
                                      color: Colors.transparent,
                                      borderRadius: BorderRadius.circular(999),
                                      child: InkWell(
                                        onTap: _confirm,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 12.5,
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              if (widget.primaryButtonIcon !=
                                                      null &&
                                                  !widget
                                                      .primaryIconTrailing) ...[
                                                Icon(
                                                  widget.primaryButtonIcon,
                                                  size: 17,
                                                  color: FuntaColors.onPrimary,
                                                ),
                                                const SizedBox(width: 6),
                                              ],
                                              Flexible(
                                                child: Text(
                                                  resolvedPrimaryText,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 13.5,
                                                    fontWeight: FontWeight.w700,
                                                    color:
                                                        FuntaColors.onPrimary,
                                                  ),
                                                ),
                                              ),
                                              if (widget.primaryButtonIcon !=
                                                      null &&
                                                  widget
                                                      .primaryIconTrailing) ...[
                                                const SizedBox(width: 6),
                                                Icon(
                                                  widget.primaryButtonIcon,
                                                  size: 17,
                                                  color: FuntaColors.onPrimary,
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Overlapping Circular 56x56 Emblem + Right Status Pill
                  Positioned(
                    top: _headerHeight - 28,
                    left: 20,
                    right: 20,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: widget.customIconBgColor,
                            gradient: widget.customIconBgColor == null
                                ? spec.emblemGradient
                                : null,
                            border: Border.all(
                              color: FuntaColors.surfaceContainerLowest,
                              width: 4,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: spec.emblemShadowColor,
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Icon(
                            resolvedEmblemIcon,
                            size: 26,
                            color: widget.customIconColor ?? Colors.white,
                          ),
                        ),
                        if (resolvedStatusPill.trim().isNotEmpty)
                          Container(
                            margin: const EdgeInsets.only(bottom: 2),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4.5,
                            ),
                            decoration: BoxDecoration(
                              color: spec.statusPillBg,
                              borderRadius: BorderRadius.circular(999),
                              border: spec.statusPillBorder != null
                                  ? Border.all(color: spec.statusPillBorder!)
                                  : null,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (resolvedStatusIcon != null) ...[
                                  Icon(
                                    resolvedStatusIcon,
                                    size: 13,
                                    color: spec.statusPillTextColor,
                                  ),
                                  const SizedBox(width: 4),
                                ],
                                Text(
                                  resolvedStatusPill,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    height: 1.15,
                                    letterSpacing: 0.1,
                                    fontWeight: FontWeight.w700,
                                    color: spec.statusPillTextColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PopupThemeSpec {
  final Gradient headerGradient;
  final Gradient emblemGradient;
  final IconData emblemIcon;
  final Color emblemShadowColor;
  final Color headerPillBg;
  final Color headerPillBorder;
  final Color headerPillTextColor;
  final IconData? headerPillIcon;
  final Color? headerPillIconColor;
  final String headerPillText;
  final Color closeBg;
  final Color closeBorder;
  final Color closeColor;
  final Color statusPillBg;
  final Color? statusPillBorder;
  final Color statusPillTextColor;
  final IconData? statusPillIcon;
  final String statusPillText;
  final String defaultPrimaryText;
  final bool isDestructive;

  const _PopupThemeSpec({
    required this.headerGradient,
    required this.emblemGradient,
    required this.emblemIcon,
    required this.emblemShadowColor,
    required this.headerPillBg,
    required this.headerPillBorder,
    required this.headerPillTextColor,
    this.headerPillIcon,
    this.headerPillIconColor,
    required this.headerPillText,
    required this.closeBg,
    required this.closeBorder,
    required this.closeColor,
    required this.statusPillBg,
    this.statusPillBorder,
    required this.statusPillTextColor,
    this.statusPillIcon,
    required this.statusPillText,
    required this.defaultPrimaryText,
    required this.isDestructive,
  });
}

class _BenefitsCard extends StatelessWidget {
  final List<FuntaPopupBenefitItem> items;

  const _BenefitsCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE2DFFF),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    items[i].icon,
                    size: 16,
                    color: FuntaColors.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    items[i].label,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: FuntaColors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ContextSummaryCard extends StatelessWidget {
  final FuntaPopupContextCard card;
  final FuntaPopupVariant variant;

  const _ContextSummaryCard({
    required this.card,
    required this.variant,
  });

  @override
  Widget build(BuildContext context) {
    Color defaultIconBg = FuntaColors.primaryFixed;
    Color defaultIconColor = FuntaColors.primary;
    if (variant == FuntaPopupVariant.success) {
      defaultIconBg = FuntaColors.emeraldSurface;
      defaultIconColor = FuntaColors.emeraldInk;
    } else if (variant == FuntaPopupVariant.offline) {
      defaultIconBg = const Color(0xFFFFDDB4);
      defaultIconColor = const Color(0xFF9F6800);
    } else if (variant == FuntaPopupVariant.warning) {
      defaultIconBg = const Color(0xFFFFDAD6);
      defaultIconColor = const Color(0xFFBA1A1A);
    }

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.38),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: card.iconBgColor ?? defaultIconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(
              card.icon,
              size: 19,
              color: card.iconColor ?? defaultIconColor,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  card.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  card.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: FuntaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (card.pillText != null && card.pillText!.trim().isNotEmpty) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: card.pillBgColor ?? FuntaColors.surfaceContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (card.pillIcon != null) ...[
                    Icon(
                      card.pillIcon,
                      size: 13,
                      color: card.pillTextColor ?? FuntaColors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    card.pillText!,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: card.pillTextColor ?? FuntaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RoutePreviewCard extends StatelessWidget {
  final FuntaPopupRoutePreview preview;

  const _RoutePreviewCard({required this.preview});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: FuntaColors.outlineVariant.withValues(alpha: 0.40),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: Color(0xFFE2DFFF),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  preview.icon,
                  size: 18,
                  color: FuntaColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  preview.modeLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFDDB4),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  preview.durationLabel,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF3E2700),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 15,
                color: FuntaColors.primary,
              ),
              const SizedBox(width: 4),
              Text(
                preview.stopsLabel,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: FuntaColors.onSurfaceVariant,
                ),
              ),
              const _MetricDot(),
              const Icon(
                Icons.route_rounded,
                size: 15,
                color: FuntaColors.primary,
              ),
              const SizedBox(width: 4),
              Text(
                preview.distanceLabel,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: FuntaColors.onSurfaceVariant,
                ),
              ),
              if (preview.ratingLabel != null &&
                  preview.ratingLabel!.trim().isNotEmpty) ...[
                const _MetricDot(),
                const Icon(
                  Icons.star_rounded,
                  size: 15,
                  color: Color(0xFFD97706),
                ),
                const SizedBox(width: 3),
                Text(
                  preview.ratingLabel!,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onSurface,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricDot extends StatelessWidget {
  const _MetricDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 4,
      height: 4,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: FuntaColors.outlineVariant.withValues(alpha: 0.9),
        shape: BoxShape.circle,
      ),
    );
  }
}

class _PopupPhotoFallback extends StatelessWidget {
  final Gradient gradient;

  const _PopupPhotoFallback({required this.gradient});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(gradient: gradient),
      child: Align(
        alignment: Alignment.centerRight,
        child: Padding(
          padding: const EdgeInsets.only(right: 20, top: 24),
          child: Icon(
            Icons.landscape_rounded,
            size: 52,
            color: FuntaColors.onPrimary.withValues(alpha: 0.14),
          ),
        ),
      ),
    );
  }
}

class _PopupPulsingDot extends StatefulWidget {
  const _PopupPulsingDot();

  @override
  State<_PopupPulsingDot> createState() => _PopupPulsingDotState();
}

class _PopupPulsingDotState extends State<_PopupPulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 10,
      height: 10,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final t = _controller.value;
              return Transform.scale(
                scale: 1.0 + (t * 0.9),
                child: Opacity(
                  opacity: (1.0 - t) * 0.75,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF59E0B),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              );
            },
          ),
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Color(0xFFF59E0B),
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}

class _PopupHeaderPatternPainter extends CustomPainter {
  final FuntaPopupVariant variant;

  const _PopupHeaderPatternPainter({required this.variant});

  @override
  void paint(Canvas canvas, Size size) {
    switch (variant) {
      case FuntaPopupVariant.permission:
        final cx = size.width * 0.44;
        final cy = size.height * 1.02;
        _drawDashedCircle(
          canvas,
          Offset(cx, cy),
          38,
          Paint()
            ..color = const Color(0xFF625BFF).withValues(alpha: 0.32)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4,
        );
        canvas.drawCircle(
          Offset(cx, cy),
          64,
          Paint()
            ..color = const Color(0xFF625BFF).withValues(alpha: 0.16)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
        canvas.drawCircle(
          Offset(cx, cy),
          90,
          Paint()
            ..color = const Color(0xFF625BFF).withValues(alpha: 0.10)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0,
        );
        break;
      case FuntaPopupVariant.success:
        canvas.drawCircle(
          Offset(size.width * 0.16, size.height * 0.85),
          28,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.25)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
        _drawDashedCircle(
          canvas,
          Offset(size.width * 0.84, size.height * 0.22),
          48,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.35)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
        canvas.drawCircle(
          Offset(size.width * 0.54, size.height * 0.24),
          4.5,
          Paint()..color = Colors.white.withValues(alpha: 0.38),
        );
        canvas.drawCircle(
          Offset(size.width * 0.68, size.height * 0.72),
          3.5,
          Paint()..color = Colors.white.withValues(alpha: 0.34),
        );
        break;
      case FuntaPopupVariant.offline:
        final amberStroke = Paint()
          ..color = const Color(0xFF9F6800).withValues(alpha: 0.32)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4;
        _drawDashedCircle(
          canvas,
          Offset(size.width * 0.13, size.height * 0.26),
          30,
          amberStroke,
        );
        _drawDashedArc(
          canvas,
          Offset(size.width * 0.78, size.height * 1.15),
          48,
          math.pi,
          math.pi * 0.62,
          amberStroke,
        );
        _drawDashedArc(
          canvas,
          Offset(size.width * 0.78, size.height * 1.15),
          64,
          math.pi * 1.05,
          math.pi * 0.56,
          amberStroke,
        );
        break;
      case FuntaPopupVariant.warning:
        canvas.drawCircle(
          Offset(size.width * 0.14, size.height * 0.82),
          28,
          Paint()
            ..color = const Color(0xFFBA1A1A).withValues(alpha: 0.24)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
        _drawDashedCircle(
          canvas,
          Offset(size.width * 0.84, size.height * 0.22),
          48,
          Paint()
            ..color = const Color(0xFFBA1A1A).withValues(alpha: 0.24)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
        break;
      case FuntaPopupVariant.defaultInfo:
        canvas.drawCircle(
          Offset(size.width * 0.14, size.height * 0.84),
          32,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.22)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
        _drawDashedCircle(
          canvas,
          Offset(size.width * 0.88, size.height * 0.28),
          52,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.22)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4,
        );
        final path = Path()
          ..moveTo(0, size.height * 0.68)
          ..quadraticBezierTo(
            size.width * 0.35,
            size.height * 0.42,
            size.width * 0.65,
            size.height * 0.54,
          )
          ..quadraticBezierTo(
            size.width * 0.88,
            size.height * 0.64,
            size.width,
            size.height * 0.24,
          );
        _drawDashedPath(
          canvas,
          path,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.30)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..strokeCap = StrokeCap.round,
        );
        break;
      default:
        break;
    }
  }

  void _drawDashedCircle(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    final circumference = 2 * math.pi * radius;
    const dashLen = 6.0;
    const gapLen = 5.0;
    final count = (circumference / (dashLen + gapLen)).floor();
    final sweep = (dashLen / circumference) * 2 * math.pi;
    final step = (2 * math.pi) / count;
    final rect = Rect.fromCircle(center: center, radius: radius);
    for (var i = 0; i < count; i++) {
      canvas.drawArc(rect, i * step, sweep, false, paint);
    }
  }

  void _drawDashedArc(
    Canvas canvas,
    Offset center,
    double radius,
    double startAngle,
    double sweepAngle,
    Paint paint,
  ) {
    final arcLen = sweepAngle * radius;
    const dashLen = 7.0;
    const gapLen = 5.0;
    final count = (arcLen / (dashLen + gapLen)).floor().clamp(1, 80);
    final stepAngle = sweepAngle / count;
    final dashAngle = stepAngle * (dashLen / (dashLen + gapLen));
    final rect = Rect.fromCircle(center: center, radius: radius);
    for (var i = 0; i < count; i++) {
      canvas.drawArc(
        rect,
        startAngle + i * stepAngle,
        dashAngle,
        false,
        paint,
      );
    }
  }

  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
    for (final metric in path.computeMetrics()) {
      double dist = 0;
      const dashLen = 7.0;
      const gapLen = 6.0;
      while (dist < metric.length) {
        final end = math.min(dist + dashLen, metric.length);
        canvas.drawPath(metric.extractPath(dist, end), paint);
        dist += dashLen + gapLen;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PopupHeaderPatternPainter oldDelegate) =>
      oldDelegate.variant != variant;
}
