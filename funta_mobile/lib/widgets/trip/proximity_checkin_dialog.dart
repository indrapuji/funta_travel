import 'package:material_ui/material_ui.dart';

import '../../services/location_service.dart';
import '../../theme/funta_theme.dart';
import '../common/funta_card.dart';
import '../common/funta_popup_dialog.dart';

/// Displays an interactive check-in confirmation popup when the user's live GPS
/// enters the proximity radius around an unvisited destination stop.
///
/// Header image, stop progress badge, title, location area, and estimated visit
/// duration all adapt dynamically to the active destination stop.
///
/// Returns `true` when the user taps **Check In Now**, or `false` when
/// dismissed / **Later**.
Future<bool> showFuntaProximityCheckInDialog(
  BuildContext context, {
  required String stopName,
  required String area,
  required double distanceMeters,
  String? imageAsset,
  String? durationLabel,
  String? scheduleLabel,
  int? stopNumber,
  int? totalStops,
  int? dayNumber,
}) async {
  final distText = FuntaLocationService.formatDistanceMeters(distanceMeters);
  final cleanArea = area.trim();
  final subtitleText = cleanArea.isNotEmpty && dayNumber != null
      ? '$cleanArea · Day $dayNumber'
      : (cleanArea.isNotEmpty
          ? cleanArea
          : (dayNumber != null ? 'Day $dayNumber' : 'Active route stop'));
  final rawDuration = (durationLabel ?? scheduleLabel ?? '').trim();
  final estLabel = rawDuration.isEmpty
      ? null
      : (rawDuration.toLowerCase().startsWith('est')
          ? rawDuration
          : 'Est. $rawDuration');
  final stopBadgeText = stopNumber != null && totalStops != null && totalStops > 0
      ? 'Stop $stopNumber of $totalStops'
      : (stopNumber != null
          ? 'Stop $stopNumber'
          : (dayNumber != null ? 'Day $dayNumber' : 'Nearby'));

  final result = await FuntaPopupDialog.showCheckInConfirmation(
    context,
    stopName: stopName,
    distanceLabel: distText,
    subtitle: subtitleText,
    imageAsset: imageAsset,
    estLabel: estLabel,
    stopBadgeText: stopBadgeText,
  );
  return result == true;
}

/// Displays the unified FUNTA manual check-in confirmation popup with optional
/// short note input. Returns a [FuntaManualCheckInResult] when dismissed or
/// confirmed.
Future<FuntaManualCheckInResult?> showFuntaManualCheckInDialog(
  BuildContext context, {
  required String stopName,
  String? fullStopName,
  required String area,
  String? imageAsset,
  String? durationLabel,
  int? stopNumber,
  int? totalStops,
  int? dayNumber,
  String initialNote = '',
}) {
  final cleanArea = area.trim();
  final subtitleText = cleanArea.isNotEmpty && dayNumber != null
      ? '$cleanArea · Day $dayNumber'
      : (cleanArea.isNotEmpty
          ? cleanArea
          : (dayNumber != null ? 'Day $dayNumber' : 'Active route stop'));
  final rawDuration = (durationLabel ?? '').trim();
  final estLabel = rawDuration.isEmpty
      ? null
      : (rawDuration.toLowerCase().startsWith('est')
          ? rawDuration
          : 'Est. $rawDuration');
  final stopBadgeText = stopNumber != null && totalStops != null && totalStops > 0
      ? 'Stop $stopNumber of $totalStops'
      : (stopNumber != null
          ? 'Stop $stopNumber'
          : (dayNumber != null ? 'Day $dayNumber' : 'Check-in'));

  return FuntaPopupDialog.showManualCheckIn(
    context,
    stopName: stopName,
    fullStopName: fullStopName ?? stopName,
    subtitle: subtitleText,
    imageAsset: imageAsset,
    durationLabel: estLabel,
    stopBadgeText: stopBadgeText,
    initialNote: initialNote,
  );
}

/// Live GPS proximity & offline trip cache banner shown inside active trip
/// screens so travelers see distance to the next stop, quick proximity
/// check-in, and zero-signal cache readiness in one glance.
class FuntaLiveGpsOfflineBar extends StatelessWidget {
  final bool isGpsActive;
  final bool isRequestingGps;
  final String? nearestStopName;
  final double? nearestDistanceMeters;
  final bool isOfflineCached;
  final DateTime? offlineCachedAt;
  final VoidCallback onEnableOrRefreshGps;
  final VoidCallback? onPromptNearbyCheckIn;
  final VoidCallback onSaveOffline;

  const FuntaLiveGpsOfflineBar({
    super.key,
    required this.isGpsActive,
    this.isRequestingGps = false,
    this.nearestStopName,
    this.nearestDistanceMeters,
    required this.isOfflineCached,
    this.offlineCachedAt,
    required this.onEnableOrRefreshGps,
    this.onPromptNearbyCheckIn,
    required this.onSaveOffline,
  });

  bool get _isWithinCheckInZone =>
      nearestDistanceMeters != null &&
      nearestDistanceMeters! <= FuntaLocationService.checkInRadiusMeters;

  String _formatTime(DateTime dt) {
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final distLabel = nearestDistanceMeters != null
        ? FuntaLocationService.formatDistanceMeters(nearestDistanceMeters!)
        : null;

    final String gpsHeadline;
    final String gpsSubline;
    if (_isWithinCheckInZone && nearestStopName != null) {
      gpsHeadline = 'Near $nearestStopName (~$distLabel)';
      gpsSubline = 'Ready for auto check-in at this stop';
    } else if (isGpsActive && nearestStopName != null && distLabel != null) {
      gpsHeadline = 'GPS Live · $distLabel to $nearestStopName';
      gpsSubline = 'Check-in popup triggers within 250 m';
    } else if (isGpsActive) {
      gpsHeadline = 'GPS Live active';
      gpsSubline = 'Waiting for signal or all stops visited';
    } else {
      gpsHeadline = 'Live GPS & Auto Check-In';
      gpsSubline = 'Enable GPS for live distance & check-in alerts';
    }

    return FuntaCard(
      padding: const EdgeInsets.all(13),
      borderRadius: 20,
      borderAlpha: _isWithinCheckInZone ? 0.45 : 0.25,
      color: _isWithinCheckInZone
          ? FuntaColors.emeraldSurface.withValues(alpha: 0.65)
          : FuntaColors.surfaceContainerLowest,
      boxShadow: FuntaShadows.soft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: _isWithinCheckInZone
                      ? FuntaColors.emeraldSurface
                      : (isGpsActive
                          ? FuntaColors.primaryFixed
                          : FuntaColors.surfaceContainerLow),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  _isWithinCheckInZone
                      ? Icons.where_to_vote_rounded
                      : (isGpsActive
                          ? Icons.gps_fixed_rounded
                          : Icons.gps_not_fixed_rounded),
                  size: 18,
                  color: _isWithinCheckInZone
                      ? FuntaColors.emeraldInk
                      : (isGpsActive
                          ? FuntaColors.primary
                          : FuntaColors.onSurfaceVariant),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      gpsHeadline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: _isWithinCheckInZone
                            ? FuntaColors.emeraldInk
                            : FuntaColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      gpsSubline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (_isWithinCheckInZone && onPromptNearbyCheckIn != null)
                FilledButton(
                  onPressed: onPromptNearbyCheckIn,
                  style: FilledButton.styleFrom(
                    backgroundColor: FuntaColors.emeraldInk,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: const StadiumBorder(),
                  ),
                  child: const Text(
                    'Check In',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              else
                Material(
                  color: isGpsActive
                      ? FuntaColors.primaryFixed
                      : FuntaColors.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                  child: InkWell(
                    onTap: isRequestingGps ? null : onEnableOrRefreshGps,
                    borderRadius: BorderRadius.circular(999),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isRequestingGps
                                ? Icons.hourglass_top_rounded
                                : (isGpsActive
                                    ? Icons.refresh_rounded
                                    : Icons.my_location_rounded),
                            size: 13,
                            color: isGpsActive
                                ? FuntaColors.primary
                                : FuntaColors.onPrimaryContainer,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isRequestingGps
                                ? 'Locating...'
                                : (isGpsActive ? 'Update' : 'Enable GPS'),
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: isGpsActive
                                  ? FuntaColors.primary
                                  : FuntaColors.onPrimaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 9),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: FuntaColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  isOfflineCached
                      ? Icons.offline_pin_rounded
                      : Icons.download_for_offline_outlined,
                  size: 15,
                  color: isOfflineCached
                      ? FuntaColors.emeraldInk
                      : FuntaColors.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    isOfflineCached
                        ? (offlineCachedAt != null
                            ? 'Saved offline (${_formatTime(offlineCachedAt!)}) · Ready without signal'
                            : 'Route & guide saved offline')
                        : 'Save route & guide for offline access',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: isOfflineCached
                          ? FuntaColors.emeraldInk
                          : FuntaColors.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: onSaveOffline,
                  child: Text(
                    isOfflineCached ? 'Update' : 'Save Offline',
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: FuntaColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
