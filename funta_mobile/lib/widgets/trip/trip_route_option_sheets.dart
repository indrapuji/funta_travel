import 'package:material_ui/material_ui.dart';

import '../../services/smart_loop_service.dart';
import '../../theme/funta_theme.dart';
import '../common/funta_bottom_sheet.dart';

/// Action selected from [showTripPinStopSheet].
enum TripStopPinAction {
  pinStart,
  pinEnd,
  unpin,
}

/// Shared modal sheet for choosing either the origin hotel or a departure hub
/// preset as the loop endpoint / final day drop-off point.
Future<void> showTripEndpointPickerSheet({
  required BuildContext context,
  required String title,
  required String subtitle,
  required String hotelShort,
  required String hotelSubtitle,
  required bool hasCustomEnd,
  required String? currentEndLocation,
  required List<({String label, GeoCoord coord})> presets,
  required String presetSubtitle,
  required VoidCallback onSelectHotel,
  required ValueChanged<String> onSelectPreset,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetCtx) {
      return SafeArea(
        top: false,
        child: FuntaBottomSheetScaffold(
          title: title,
          subtitle: subtitle,
          maxHeightFactor: 0.78,
          onClose: () => Navigator.pop(sheetCtx),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.hotel_rounded,
                    color: FuntaColors.primary,
                  ),
                  title: Text(
                    'Same Hotel ($hotelShort)',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Text(
                    hotelSubtitle,
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: !hasCustomEnd
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: FuntaColors.primary,
                        )
                      : null,
                  onTap: () {
                    Navigator.pop(sheetCtx);
                    onSelectHotel();
                  },
                ),
                const Divider(height: 8),
                for (final preset in presets)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.flag_rounded,
                      color: FuntaColors.amberInk,
                    ),
                    title: Text(
                      preset.label,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Text(
                      presetSubtitle,
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: currentEndLocation == preset.label
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: FuntaColors.primary,
                          )
                        : null,
                    onTap: () {
                      Navigator.pop(sheetCtx);
                      onSelectPreset(preset.label);
                    },
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Shared modal sheet for pinning a stop as the first stop, last/sunset stop,
/// or returning it to automatic Smart Loop ordering.
Future<TripStopPinAction?> showTripPinStopSheet({
  required BuildContext context,
  required String title,
  required String subtitle,
  required bool isPinnedStart,
  required bool isPinnedEnd,
}) {
  return showModalBottomSheet<TripStopPinAction>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetCtx) {
      return SafeArea(
        top: false,
        child: FuntaBottomSheetScaffold(
          title: title,
          subtitle: subtitle,
          maxHeightFactor: 0.72,
          onClose: () => Navigator.pop(sheetCtx),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.wb_sunny_rounded,
                    color: FuntaColors.primary,
                  ),
                  title: const Text(
                    'Pin as First Stop',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  trailing: isPinnedStart
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: FuntaColors.primary,
                        )
                      : null,
                  onTap: () => Navigator.pop(
                    sheetCtx,
                    TripStopPinAction.pinStart,
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.nights_stay_rounded,
                    color: FuntaColors.amberInk,
                  ),
                  title: const Text(
                    'Pin as Last / Sunset Stop',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  trailing: isPinnedEnd
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: FuntaColors.primary,
                        )
                      : null,
                  onTap: () => Navigator.pop(
                    sheetCtx,
                    TripStopPinAction.pinEnd,
                  ),
                ),
                if (isPinnedStart || isPinnedEnd)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.auto_fix_high_rounded,
                      color: FuntaColors.onSurfaceVariant,
                    ),
                    title: const Text(
                      'Auto Order (Unpin)',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    onTap: () => Navigator.pop(
                      sheetCtx,
                      TripStopPinAction.unpin,
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
