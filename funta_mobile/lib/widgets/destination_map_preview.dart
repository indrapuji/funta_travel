import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:material_ui/material_ui.dart';
import '../models/destination_model.dart';
import '../theme/funta_theme.dart';

class FuntaDestinationMapPreview extends StatelessWidget {
  final String address;
  final FuntaMapTheme mapTheme;
  final double? latitude;
  final double? longitude;
  final VoidCallback? onTap;

  const FuntaDestinationMapPreview({
    super.key,
    required this.address,
    required this.mapTheme,
    this.latitude,
    this.longitude,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasCoords = latitude != null &&
        longitude != null &&
        latitude!.isFinite &&
        longitude!.isFinite;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: double.infinity,
        height: 156,
        decoration: BoxDecoration(
          color: const Color(0xFFEEF2F6),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFEBE8FF)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned.fill(
              child: hasCoords
                  ? IgnorePointer(
                      child: FlutterMap(
                        options: MapOptions(
                          initialCenter: LatLng(latitude!, longitude!),
                          initialZoom: 15.0,
                          interactionOptions: const InteractionOptions(
                            flags: InteractiveFlag.none,
                          ),
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.funta.app',
                          ),
                        ],
                      ),
                    )
                  : CustomPaint(
                      painter: _StylizedMapPainter(mapTheme: mapTheme),
                    ),
            ),
            Align(
              alignment: const Alignment(0, -0.14),
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF625BFF).withValues(alpha: 0.20),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFF5B50F6),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF5B50F6).withValues(alpha: 0.42),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.location_on_rounded,
                    size: 17,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 12,
              bottom: 12,
              right: 12,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(
                        color: FuntaColors.onSurface.withValues(alpha: 0.14),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        size: 14,
                        color: FuntaColors.primaryContainer,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          address,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: FuntaColors.onSurface,
                          ),
                        ),
                      ),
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
}

class _StylizedMapPainter extends CustomPainter {
  final FuntaMapTheme mapTheme;

  const _StylizedMapPainter({required this.mapTheme});

  @override
  void paint(Canvas canvas, Size size) {
    final landPaint = Paint()..color = const Color(0xFFEEF2F6);
    canvas.drawRect(Offset.zero & size, landPaint);

    final blockPaint = Paint()..color = const Color(0xFFE1E8EE);
    final greenPaint = Paint()..color = const Color(0xFFC9E9CE);
    final lightGreenPaint = Paint()..color = const Color(0xFFDDF3E0);
    final waterPaint = Paint()..color = const Color(0xFFD5ECFA);
    final sandPaint = Paint()..color = const Color(0xFFF6EED9);

    if (mapTheme == FuntaMapTheme.coastal) {
      final waterPath = Path()
        ..moveTo(0, 0)
        ..lineTo(size.width, 0)
        ..lineTo(size.width, size.height * 0.42)
        ..quadraticBezierTo(
          size.width * 0.52,
          size.height * 0.34,
          0,
          size.height * 0.48,
        )
        ..close();
      canvas.drawPath(waterPath, waterPaint);

      final sandPath = Path()
        ..moveTo(0, size.height * 0.48)
        ..quadraticBezierTo(
          size.width * 0.52,
          size.height * 0.34,
          size.width,
          size.height * 0.42,
        )
        ..lineTo(size.width, size.height * 0.54)
        ..quadraticBezierTo(
          size.width * 0.52,
          size.height * 0.44,
          0,
          size.height * 0.58,
        )
        ..close();
      canvas.drawPath(sandPath, sandPaint);

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            size.width * 0.08,
            size.height * 0.62,
            size.width * 0.24,
            size.height * 0.28,
          ),
          const Radius.circular(8),
        ),
        blockPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            size.width * 0.66,
            size.height * 0.6,
            size.width * 0.26,
            size.height * 0.3,
          ),
          const Radius.circular(8),
        ),
        blockPaint,
      );
    } else if (mapTheme == FuntaMapTheme.park) {
      for (final rect in [
        Rect.fromLTWH(size.width * 0.05, size.height * 0.1, size.width * 0.18, size.height * 0.34),
        Rect.fromLTWH(size.width * 0.77, size.height * 0.1, size.width * 0.18, size.height * 0.32),
        Rect.fromLTWH(size.width * 0.05, size.height * 0.56, size.width * 0.18, size.height * 0.32),
        Rect.fromLTWH(size.width * 0.77, size.height * 0.54, size.width * 0.18, size.height * 0.34),
      ]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(8)),
          blockPaint,
        );
      }

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(size.width * 0.3, size.height * 0.1, size.width * 0.4, size.height * 0.8),
          const Radius.circular(18),
        ),
        greenPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(size.width * 0.35, size.height * 0.22, size.width * 0.3, size.height * 0.56),
          const Radius.circular(14),
        ),
        lightGreenPaint,
      );
    } else {
      for (final rect in [
        Rect.fromLTWH(size.width * 0.05, size.height * 0.1, size.width * 0.22, size.height * 0.32),
        Rect.fromLTWH(size.width * 0.32, size.height * 0.1, size.width * 0.36, size.height * 0.33),
        Rect.fromLTWH(size.width * 0.73, size.height * 0.1, size.width * 0.22, size.height * 0.32),
        Rect.fromLTWH(size.width * 0.05, size.height * 0.54, size.width * 0.24, size.height * 0.35),
        Rect.fromLTWH(size.width * 0.71, size.height * 0.54, size.width * 0.24, size.height * 0.35),
      ]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(8)),
          blockPaint,
        );
      }
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(size.width * 0.34, size.height * 0.53, size.width * 0.32, size.height * 0.36),
          const Radius.circular(12),
        ),
        greenPaint,
      );
    }

    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 5.5
      ..style = PaintingStyle.stroke;

    canvas.drawLine(Offset(0, size.height * 0.49), Offset(size.width, size.height * 0.49), roadPaint);
    canvas.drawLine(Offset(size.width * 0.27, 0), Offset(size.width * 0.27, size.height), roadPaint);
    canvas.drawLine(Offset(size.width * 0.73, 0), Offset(size.width * 0.73, size.height), roadPaint);

    final minorRoadPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke;

    canvas.drawLine(Offset(0, size.height * 0.21), Offset(size.width, size.height * 0.21), minorRoadPaint);
    canvas.drawLine(Offset(0, size.height * 0.82), Offset(size.width, size.height * 0.82), minorRoadPaint);
    canvas.drawLine(Offset(size.width * 0.5, 0), Offset(size.width * 0.5, size.height), minorRoadPaint);
  }

  @override
  bool shouldRepaint(covariant _StylizedMapPainter oldDelegate) {
    return oldDelegate.mapTheme != mapTheme;
  }
}
