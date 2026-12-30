import 'package:material_ui/material_ui.dart';
import '../config/api_config.dart';
import '../theme/funta_theme.dart';

/// Unified image renderer that supports both bundled local assets (`assets/...`)
/// and remote URLs (`http://`, `https://`, or server-relative `/...`).
class FuntaSmartImage extends StatelessWidget {
  final String? source;
  final double? width;
  final double? height;
  final BoxFit fit;
  final AlignmentGeometry alignment;
  final Widget Function(
    BuildContext context,
    Object error,
    StackTrace? stackTrace,
  )? errorBuilder;

  const FuntaSmartImage(
    this.source, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.errorBuilder,
  });

  static bool isNetworkSource(String path) {
    final lower = path.trim().toLowerCase();
    return lower.startsWith('http://') ||
        lower.startsWith('https://') ||
        lower.startsWith('/');
  }

  Widget _buildDefaultFallback(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: FuntaColors.surfaceContainer,
      alignment: Alignment.center,
      child: const Icon(
        Icons.place_outlined,
        color: FuntaColors.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final raw = (source ?? '').trim();
    if (raw.isEmpty) {
      return errorBuilder?.call(
            context,
            ArgumentError('Empty image source'),
            null,
          ) ??
          _buildDefaultFallback(context);
    }

    if (isNetworkSource(raw)) {
      final resolvedUrl = FuntaApiConfig.resolveMediaUrl(raw);
      return Image.network(
        resolvedUrl,
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        loadingBuilder: (ctx, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: width,
            height: height,
            color: FuntaColors.surfaceContainerLow,
          );
        },
        errorBuilder: (ctx, err, stack) =>
            errorBuilder?.call(ctx, err, stack) ?? _buildDefaultFallback(ctx),
      );
    }

    return Image.asset(
      raw,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      errorBuilder: (ctx, err, stack) =>
          errorBuilder?.call(ctx, err, stack) ?? _buildDefaultFallback(ctx),
    );
  }
}
