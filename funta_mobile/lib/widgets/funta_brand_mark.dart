import 'package:material_ui/material_ui.dart';
import '../theme/funta_theme.dart';

class FuntaBrandMark extends StatelessWidget {
  final bool showLogo;
  final double logoSize;
  final double logoRadius;
  final double fontSize;
  final Color color;

  const FuntaBrandMark({
    super.key,
    this.showLogo = true,
    this.logoSize = 32,
    this.logoRadius = 8,
    this.fontSize = 20,
    this.color = FuntaColors.onSurface,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showLogo) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(logoRadius),
            child: Image.asset(
              'assets/images/funta_logo.png',
              width: logoSize,
              height: logoSize,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 8),
        ],
        Text(
          'FUNTA',
          style: TextStyle(
            fontSize: fontSize,
            height: 1.1,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            color: color,
          ),
        ),
      ],
    );
  }
}
