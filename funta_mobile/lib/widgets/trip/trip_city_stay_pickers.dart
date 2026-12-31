import 'package:material_ui/material_ui.dart';

import '../../repositories/funta_api_repository.dart';
import '../../services/smart_loop_service.dart';
import '../../theme/funta_theme.dart';
import '../common/funta_bottom_sheet.dart';

/// Shared lodging suggestion item used by city/stay pickers in Trip Creation screens.
class TripStayOption {
  final String name;
  final String subtitle;

  const TripStayOption({
    required this.name,
    required this.subtitle,
  });
}

/// Shows the shared Destination City picker modal built on [FuntaBottomSheetScaffold].
Future<String?> showTripCityPickerSheet({
  required BuildContext context,
  required String currentCity,
}) {
  final normalizedCity = currentCity.toLowerCase();
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (sheetContext) {
      return SafeArea(
        top: false,
        child: Center(
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: FuntaBottomSheetScaffold(
              title: 'Select Destination City',
              maxHeightFactor: 0.78,
              showCloseButton: false,
              onClose: () => Navigator.of(sheetContext).pop(),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (int i = 0;
                        i < SmartLoopService.supportedCities.length;
                        i++) ...[
                      if (i > 0) const SizedBox(height: 8),
                      Material(
                        color: normalizedCity ==
                                SmartLoopService.supportedCities[i].city
                                    .toLowerCase()
                            ? FuntaColors.primaryFixed
                            : FuntaColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => Navigator.of(sheetContext).pop(
                            SmartLoopService.supportedCities[i].city,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.location_city_rounded,
                                  size: 18,
                                  color: FuntaColors.primary,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        SmartLoopService
                                            .supportedCities[i].label,
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: FuntaColors.onSurface,
                                        ),
                                      ),
                                      Text(
                                        SmartLoopService
                                            .supportedCities[i].subtitle,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          color: FuntaColors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (normalizedCity ==
                                    SmartLoopService.supportedCities[i].city
                                        .toLowerCase())
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    size: 18,
                                    color: FuntaColors.primary,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Fetches lodging suggestions for [cityShort] and shows the shared Stay picker modal.
Future<String?> showTripStayPickerSheet({
  required BuildContext context,
  required String cityShort,
  required String currentHotel,
}) async {
  final normalizedHotel = currentHotel.toLowerCase();
  List<TripStayOption> stayOptions = const [];
  try {
    final suggestions = await FuntaApiRepository.instance.autocompletePlaces(
      input: '',
      city: cityShort,
      type: 'lodging',
    );
    stayOptions = suggestions
        .map(
          (item) => TripStayOption(
            name: (item['primary_text'] as String?) ?? '',
            subtitle: (item['secondary_text'] as String?) ?? '',
          ),
        )
        .where((s) => s.name.isNotEmpty)
        .toList();
  } catch (_) {
    stayOptions = const [];
  }
  if (!context.mounted) return null;

  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (sheetContext) {
      return SafeArea(
        top: false,
        child: Center(
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: FuntaBottomSheetScaffold(
              title: 'Select $cityShort Stay',
              maxHeightFactor: 0.78,
              onClose: () => Navigator.of(sheetContext).pop(),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (stayOptions.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          'No stay suggestions found for this city.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: FuntaColors.onSurfaceVariant,
                          ),
                        ),
                      )
                    else
                      for (int i = 0; i < stayOptions.length; i++) ...[
                        if (i > 0) const SizedBox(height: 8),
                        _TripStayOptionTile(
                          option: stayOptions[i],
                          isSelected:
                              normalizedHotel == stayOptions[i].name.toLowerCase(),
                          onTap: () => Navigator.of(sheetContext)
                              .pop(stayOptions[i].name),
                        ),
                      ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _TripStayOptionTile extends StatelessWidget {
  final TripStayOption option;
  final bool isSelected;
  final VoidCallback onTap;

  const _TripStayOptionTile({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? FuntaColors.primaryFixed.withValues(alpha: 0.5)
          : FuntaColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? FuntaColors.primary.withValues(alpha: 0.35)
                  : FuntaColors.outlineVariant.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      option.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                isSelected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 22,
                color: isSelected
                    ? FuntaColors.primary
                    : FuntaColors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
