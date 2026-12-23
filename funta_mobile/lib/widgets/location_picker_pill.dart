import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import '../theme/funta_theme.dart';

class FuntaLocationPickerPill extends StatelessWidget {
  final String selectedLocation;
  final List<String> locations;
  final ValueChanged<String> onSelectLocation;
  final VoidCallback? onUseCurrentLocation;
  final bool isLocating;
  final bool elevated;
  final bool isGlass;

  const FuntaLocationPickerPill({
    super.key,
    required this.selectedLocation,
    required this.locations,
    required this.onSelectLocation,
    this.onUseCurrentLocation,
    this.isLocating = false,
    this.elevated = false,
    this.isGlass = false,
  });

  void _openPicker(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: FuntaColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: FuntaColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Choose Location',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: FuntaColors.onSurface,
                  ),
                ),
                if (onUseCurrentLocation != null) ...[
                  const SizedBox(height: 10),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: Color(0xFFEBE8FF)),
                    ),
                    tileColor: const Color(0xFFF5F3FF),
                    leading: const Icon(
                      Icons.my_location_rounded,
                      size: 19,
                      color: FuntaColors.primaryContainer,
                    ),
                    title: const Text(
                      'Use Current Location',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.primaryContainer,
                      ),
                    ),
                    subtitle: const Text(
                      'Detect your nearest city automatically',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: FuntaColors.onSurfaceVariant,
                      ),
                    ),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      onUseCurrentLocation?.call();
                    },
                  ),
                ],
                const SizedBox(height: 10),
                ...locations.map((loc) {
                  final active = loc == selectedLocation;
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    tileColor:
                        active ? const Color(0xFFF5F3FF) : Colors.transparent,
                    leading: const Icon(
                      Icons.location_on_rounded,
                      size: 19,
                      color: FuntaColors.primaryContainer,
                    ),
                    title: Text(
                      loc,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                        color: active
                            ? FuntaColors.primaryContainer
                            : FuntaColors.onSurface,
                      ),
                    ),
                    trailing: active
                        ? const Icon(
                            Icons.check_rounded,
                            size: 18,
                            color: FuntaColors.primaryContainer,
                          )
                        : null,
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      onSelectLocation(loc);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final pillContent = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: isGlass
            ? Colors.black.withValues(alpha: 0.35)
            : elevated
                ? Colors.white.withValues(alpha: 0.96)
                : FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
        border: isGlass
            ? Border.all(color: Colors.white.withValues(alpha: 0.16))
            : null,
        boxShadow: elevated && !isGlass
            ? [
                BoxShadow(
                  color: FuntaColors.onSurface.withValues(alpha: 0.12),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isLocating)
            SizedBox(
              width: 13,
              height: 13,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: isGlass
                    ? FuntaColors.tertiaryFixedDim
                    : FuntaColors.primaryContainer,
              ),
            )
          else
            Icon(
              Icons.location_on_rounded,
              size: 15,
              color: isGlass
                  ? FuntaColors.tertiaryFixedDim
                  : FuntaColors.primaryContainer,
            ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              isLocating ? 'Locating...' : selectedLocation,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isGlass ? FuntaColors.onPrimary : FuntaColors.onSurface,
              ),
            ),
          ),
          const SizedBox(width: 2),
          Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 16,
            color: isGlass
                ? FuntaColors.onPrimary.withValues(alpha: 0.85)
                : FuntaColors.onSurfaceVariant,
          ),
        ],
      ),
    );

    return InkWell(
      onTap: isLocating ? null : () => _openPicker(context),
      borderRadius: BorderRadius.circular(999),
      child: isGlass
          ? ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: pillContent,
              ),
            )
          : pillContent,
    );
  }
}
