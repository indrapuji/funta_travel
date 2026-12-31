import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../../theme/funta_theme.dart';

/// Kategori varian toast yang ada di FUNTA.
enum FuntaToastType {
  /// Pesan informasi umum (ikon info, latar standar gelap/inverse surface dengan progress bar).
  info,

  /// Pesan berhasil / check-in / tersimpan (ikon centang hijau/emerald dengan badge gradient).
  success,

  /// Pesan kesalahan / gagal (ikon error merah/rose dengan badge gradient dan aksi).
  error,

  /// Pesan peringatan (ikon peringatan amber/oranye dengan badge gradient).
  warning,
}

/// Helper untuk mendeteksi varian toast secara otomatis berdasarkan konten pesan
/// jika pemanggil menggunakan varian default (info).
FuntaToastType _resolveToastType(
  String message,
  FuntaToastType requestedType,
  SnackBarAction? action,
  String? actionLabel,
) {
  // Jika tipe sudah diatur secara eksplisit bukan default info, gunakan yang diminta
  if (requestedType != FuntaToastType.info) {
    return requestedType;
  }

  // Jika terdapat action tapi pesan tidak spesifik, bisa dicek
  final lower = message.toLowerCase();

  // Pola Sukses / Tersimpan / Check-in
  if (lower.contains('berhasil') ||
      lower.contains('sukses') ||
      lower.contains('success') ||
      lower.contains('tersimpan') ||
      lower.contains('saved') ||
      lower.contains('ditambahkan') ||
      lower.contains('terhapus') ||
      lower.contains('check-in') ||
      lower.contains('checked in') ||
      lower.contains('published') ||
      lower.contains('updated') ||
      lower.contains('attached')) {
    return FuntaToastType.success;
  }

  // Pola Error / Gagal / Offline / Mati
  if (lower.contains('gagal') ||
      lower.contains('error') ||
      lower.contains('failed') ||
      lower.contains('tidak ditemukan') ||
      lower.contains('turned off') ||
      lower.contains('mati') ||
      lower.contains('could not') ||
      lower.contains('unable to') ||
      lower.contains('terputus') ||
      lower.contains('salah') ||
      lower.contains('not included')) {
    return FuntaToastType.error;
  }

  // Pola Peringatan / Warning / Batasan
  if (lower.contains('peringatan') ||
      lower.contains('warning') ||
      lower.contains('perhatian') ||
      lower.contains('minimal') ||
      lower.contains('at least') ||
      lower.contains('please keep') ||
      lower.contains('please write') ||
      lower.contains('already read') ||
      lower.contains('up to 2 photos') ||
      lower.contains('no photo available') ||
      lower.contains('coming soon')) {
    return FuntaToastType.warning;
  }

  return FuntaToastType.info;
}

/// Helper untuk menentukan subtitle kontekstual jika belum diberikan secara eksplisit.
String? _resolveSubtitle(String message, FuntaToastType type, String? explicitSubtitle) {
  if (explicitSubtitle != null && explicitSubtitle.isNotEmpty) {
    return explicitSubtitle;
  }

  // Jika pesan memiliki baris baru (\n), pisahkan jadi title dan subtitle
  if (message.contains('\n')) {
    final parts = message.split('\n');
    if (parts.length > 1 && parts[1].trim().isNotEmpty) {
      return parts.sublist(1).join(' ').trim();
    }
  }

  final lower = message.toLowerCase();

  // Subtitle kontekstual cerdas sesuai mockup FUNTA Toasts
  if (type == FuntaToastType.info) {
    if (lower.contains('location detected') || lower.contains('showing places')) {
      return 'Showing places & routes nearby';
    }
  } else if (type == FuntaToastType.success) {
    if (lower.contains('check-in') || lower.contains('saved') || lower.contains('tersimpan')) {
      return 'Trip saved to your trips';
    }
  } else if (type == FuntaToastType.warning) {
    if (lower.contains('loop') || lower.contains('destination') || lower.contains('route')) {
      return 'Route validation warning';
    }
  } else if (type == FuntaToastType.error) {
    if (lower.contains('gps') || lower.contains('location') || lower.contains('turned off')) {
      return 'Enable location to start navigation';
    }
  }

  return null;
}

/// Menampilkan floating rounded Funta snackbar toast modular, menggantikan toast aktif.
///
/// Fitur Utama:
/// - Visual presisi sesuai mockup FUNTA Toasts (Info Gelap dengan bar progress,
///   Success Emerald dengan double-badge gradient, Warning Amber, dan Error Rose dengan aksi).
/// - **Future Enhancement 1**: Swipe-to-dismiss halus menggunakan [DismissDirection.horizontal].
/// - **Future Enhancement 2**: Tactile haptic feedback otomatis sesuai tingkat severitas toast.
/// - Kompatibilitas 100% mundur dengan seluruh panggilan `showFuntaToast` yang sudah ada.
void showFuntaToast(
  BuildContext context,
  String message, {
  String? subtitle,
  FuntaToastType type = FuntaToastType.info,
  IconData? icon,
  SnackBarAction? action,
  String? actionLabel,
  VoidCallback? onAction,
  Duration? duration,
  bool enableHaptic = true,
}) {
  final resolvedType = _resolveToastType(message, type, action, actionLabel);
  final resolvedSubtitle = _resolveSubtitle(message, resolvedType, subtitle);
  final displayTitle = message.contains('\n') ? message.split('\n').first.trim() : message;

  final resolvedActionLabel = actionLabel ?? action?.label;
  final resolvedOnAction = onAction ?? action?.onPressed;

  // Future Enhancement 2: Tactile Haptic Feedback
  if (enableHaptic) {
    try {
      switch (resolvedType) {
        case FuntaToastType.success:
          HapticFeedback.lightImpact();
          break;
        case FuntaToastType.warning:
          HapticFeedback.mediumImpact();
          break;
        case FuntaToastType.error:
          HapticFeedback.heavyImpact();
          break;
        case FuntaToastType.info:
          HapticFeedback.selectionClick();
          break;
      }
    } catch (_) {
      // Abaikan di lingkungan web atau perangkat yang tidak memiliki modul vibrasi
    }
  }

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: _FuntaToastCard(
          type: resolvedType,
          title: displayTitle,
          subtitle: resolvedSubtitle,
          icon: icon,
          actionLabel: resolvedActionLabel,
          onAction: resolvedOnAction,
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        padding: EdgeInsets.zero,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        behavior: SnackBarBehavior.floating,
        // Future Enhancement 1: Smooth horizontal swipe-to-dismiss gesture
        dismissDirection: DismissDirection.horizontal,
        duration: duration ??
            Duration(milliseconds: resolvedActionLabel != null ? 4200 : 2600),
      ),
    );
}

/// Helper khusus menampilkan toast sukses.
void showFuntaSuccessToast(
  BuildContext context,
  String message, {
  String? subtitle,
  IconData? icon,
  Duration? duration,
  bool enableHaptic = true,
}) {
  showFuntaToast(
    context,
    message,
    subtitle: subtitle,
    type: FuntaToastType.success,
    icon: icon,
    duration: duration,
    enableHaptic: enableHaptic,
  );
}

/// Helper khusus menampilkan toast error.
void showFuntaErrorToast(
  BuildContext context,
  String message, {
  String? subtitle,
  IconData? icon,
  SnackBarAction? action,
  String? actionLabel,
  VoidCallback? onAction,
  Duration? duration,
  bool enableHaptic = true,
}) {
  showFuntaToast(
    context,
    message,
    subtitle: subtitle,
    type: FuntaToastType.error,
    icon: icon,
    action: action,
    actionLabel: actionLabel,
    onAction: onAction,
    duration: duration,
    enableHaptic: enableHaptic,
  );
}

/// Helper khusus menampilkan toast peringatan.
void showFuntaWarningToast(
  BuildContext context,
  String message, {
  String? subtitle,
  IconData? icon,
  Duration? duration,
  bool enableHaptic = true,
}) {
  showFuntaToast(
    context,
    message,
    subtitle: subtitle,
    type: FuntaToastType.warning,
    icon: icon,
    duration: duration,
    enableHaptic: enableHaptic,
  );
}

/// Helper khusus menampilkan toast informasi.
void showFuntaInfoToast(
  BuildContext context,
  String message, {
  String? subtitle,
  IconData? icon,
  Duration? duration,
  bool enableHaptic = true,
}) {
  showFuntaToast(
    context,
    message,
    subtitle: subtitle,
    type: FuntaToastType.info,
    icon: icon,
    duration: duration,
    enableHaptic: enableHaptic,
  );
}

/// Widget kartu toast kustom FUNTA dengan rounded 20px, shadow halus, ikon badge gradient,
/// tombol aksi chip, tombol tutup cepat, dan progress line pada varian Info.
class _FuntaToastCard extends StatelessWidget {
  final FuntaToastType type;
  final String title;
  final String? subtitle;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _FuntaToastCard({
    required this.type,
    required this.title,
    this.subtitle,
    this.icon,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final (bgColor, borderColor, shadowList) = switch (type) {
      FuntaToastType.info => (
          FuntaColors.inverseSurface,
          const Color(0xFFC3C0FF).withValues(alpha: 0.14),
          [
            BoxShadow(
              color: const Color(0xFF1A1A2C).withValues(alpha: 0.36),
              blurRadius: 36,
              offset: const Offset(0, 14),
              spreadRadius: -6,
            ),
            BoxShadow(
              color: const Color(0xFFC3C0FF).withValues(alpha: 0.10),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
      FuntaToastType.success => (
          FuntaColors.surfaceContainerLowest,
          const Color(0xFFA7F3D0).withValues(alpha: 0.70),
          [
            BoxShadow(
              color: const Color(0xFF1A1A2C).withValues(alpha: 0.14),
              blurRadius: 32,
              offset: const Offset(0, 12),
              spreadRadius: -6,
            ),
            BoxShadow(
              color: const Color(0xFF10B981).withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
      FuntaToastType.warning => (
          FuntaColors.surfaceContainerLowest,
          const Color(0xFFFDE68A).withValues(alpha: 0.75),
          [
            BoxShadow(
              color: const Color(0xFF1A1A2C).withValues(alpha: 0.14),
              blurRadius: 32,
              offset: const Offset(0, 12),
              spreadRadius: -6,
            ),
            BoxShadow(
              color: const Color(0xFFFBBF24).withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
      FuntaToastType.error => (
          FuntaColors.surfaceContainerLowest,
          const Color(0xFFFECDD3).withValues(alpha: 0.75),
          [
            BoxShadow(
              color: const Color(0xFF1A1A2C).withValues(alpha: 0.14),
              blurRadius: 32,
              offset: const Offset(0, 12),
              spreadRadius: -6,
            ),
            BoxShadow(
              color: const Color(0xFFBA1A1A).withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
    };

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: shadowList,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildIconBadge(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                            color: type == FuntaToastType.info
                                ? Colors.white
                                : FuntaColors.onSurface,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (subtitle != null && subtitle!.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle!,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              height: 1.2,
                              color: type == FuntaToastType.info
                                  ? const Color(0xFFF2EFFF).withValues(alpha: 0.75)
                                  : FuntaColors.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (actionLabel != null && actionLabel!.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    _buildActionChip(context),
                  ],
                  const SizedBox(width: 4),
                  _buildDismissButton(context),
                ],
              ),
            ),
            if (type == FuntaToastType.info)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  height: 2.5,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFF625BFF),
                        Color(0xFFC3C0FF),
                        Color(0xFF625BFF),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconBadge() {
    switch (type) {
      case FuntaToastType.info:
        return Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFF625BFF).withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFC3C0FF).withValues(alpha: 0.30),
              width: 1,
            ),
          ),
          child: Center(
            child: Icon(
              icon ?? Icons.info_outline_rounded,
              size: 21,
              color: const Color(0xFFC3C0FF),
            ),
          ),
        );

      case FuntaToastType.success:
        return Container(
          width: 40,
          height: 40,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFECFDF5),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF10B981), Color(0xFF0D9488)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF10B981).withValues(alpha: 0.25),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Center(
              child: Icon(
                icon ?? Icons.check_circle_rounded,
                size: 18,
                color: Colors.white,
              ),
            ),
          ),
        );

      case FuntaToastType.warning:
        return Container(
          width: 40,
          height: 40,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBEB),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFBBF24), Color(0xFFD97706)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFBBF24).withValues(alpha: 0.25),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Center(
              child: Icon(
                icon ?? Icons.warning_amber_rounded,
                size: 18,
                color: Colors.white,
              ),
            ),
          ),
        );

      case FuntaToastType.error:
        return Container(
          width: 40,
          height: 40,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF1F2),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFBA1A1A), Color(0xFFD93838)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFBA1A1A).withValues(alpha: 0.25),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Center(
              child: Icon(
                icon ?? Icons.error_outline_rounded,
                size: 18,
                color: Colors.white,
              ),
            ),
          ),
        );
    }
  }

  Widget _buildActionChip(BuildContext context) {
    final chipBg = switch (type) {
      FuntaToastType.error => const Color(0xFFFFF1F2),
      FuntaToastType.warning => const Color(0xFFFFFBEB),
      FuntaToastType.success => const Color(0xFFECFDF5),
      FuntaToastType.info => const Color(0xFF625BFF).withValues(alpha: 0.25),
    };

    final chipTextColor = switch (type) {
      FuntaToastType.error => FuntaColors.error,
      FuntaToastType.warning => const Color(0xFFB45309),
      FuntaToastType.success => const Color(0xFF047857),
      FuntaToastType.info => const Color(0xFFC3C0FF),
    };

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          onAction?.call();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: chipBg,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            actionLabel!,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: chipTextColor,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDismissButton(BuildContext context) {
    final iconColor = type == FuntaToastType.info
        ? const Color(0xFFF2EFFF).withValues(alpha: 0.65)
        : FuntaColors.onSurfaceVariant.withValues(alpha: 0.70);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
        },
        child: SizedBox(
          width: 28,
          height: 28,
          child: Center(
            child: Icon(
              Icons.close_rounded,
              size: 16,
              color: iconColor,
            ),
          ),
        ),
      ),
    );
  }
}


