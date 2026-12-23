import 'package:material_ui/material_ui.dart';
import '../theme/funta_theme.dart';

class FuntaSocialAuthSection extends StatelessWidget {
  final String dividerLabel;
  final bool outlined;
  final VoidCallback onGoogle;
  final VoidCallback onApple;

  const FuntaSocialAuthSection({
    super.key,
    required this.dividerLabel,
    this.outlined = false,
    required this.onGoogle,
    required this.onApple,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            const Expanded(child: Divider(color: FuntaColors.surfaceVariant)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                dividerLabel,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: FuntaColors.outline,
                ),
              ),
            ),
            const Expanded(child: Divider(color: FuntaColors.surfaceVariant)),
          ],
        ),
        const SizedBox(height: 20),
        _buildSocialButton(
          icon: const Icon(Icons.g_mobiledata, size: 26, color: Color(0xFF4285F4)),
          label: 'Continue with Google',
          onPressed: onGoogle,
        ),
        const SizedBox(height: 12),
        _buildSocialButton(
          icon: const Icon(Icons.apple, size: 22),
          label: 'Continue with Apple',
          onPressed: onApple,
        ),
      ],
    );
  }

  Widget _buildSocialButton({
    required Widget icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    final textWeight = outlined ? FontWeight.w600 : FontWeight.w700;
    if (outlined) {
      return SizedBox(
        width: double.infinity,
        height: 52,
        child: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: FuntaColors.onSurface,
            side: const BorderSide(color: FuntaColors.surfaceVariant),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          onPressed: onPressed,
          icon: icon,
          label: Text(
            label,
            style: TextStyle(fontSize: 15, fontWeight: textWeight),
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: TextButton.icon(
        style: TextButton.styleFrom(
          backgroundColor: const Color(0xFFF5F3FF),
          foregroundColor: FuntaColors.onSurface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        onPressed: onPressed,
        icon: icon,
        label: Text(
          label,
          style: TextStyle(fontSize: 15, fontWeight: textWeight),
        ),
      ),
    );
  }
}
