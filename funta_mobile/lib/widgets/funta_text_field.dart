import 'package:material_ui/material_ui.dart';
import '../theme/funta_theme.dart';

class FuntaTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final IconData prefixIcon;
  final Color iconColor;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final bool isPassword;
  final bool defaultHiddenIcon;
  final double verticalPadding;
  final String? Function(String?)? validator;

  const FuntaTextField({
    super.key,
    required this.controller,
    required this.hint,
    required this.prefixIcon,
    this.iconColor = FuntaColors.outline,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.isPassword = false,
    this.defaultHiddenIcon = true,
    this.verticalPadding = 16,
    this.validator,
  });

  @override
  State<FuntaTextField> createState() => _FuntaTextFieldState();
}

class _FuntaTextFieldState extends State<FuntaTextField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final hiddenIcon = widget.defaultHiddenIcon
        ? (_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined)
        : (_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined);

    return TextFormField(
      controller: widget.controller,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      obscureText: widget.isPassword ? _obscure : false,
      validator: widget.validator,
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: const TextStyle(color: FuntaColors.outline, fontSize: 15),
        prefixIcon: Icon(widget.prefixIcon, color: widget.iconColor, size: 20),
        suffixIcon: widget.isPassword
            ? IconButton(
                icon: Icon(hiddenIcon, color: widget.iconColor),
                onPressed: () => setState(() => _obscure = !_obscure),
              )
            : null,
        filled: true,
        fillColor: const Color(0xFFF5F3FF),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: widget.verticalPadding,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: FuntaColors.primaryContainer,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
