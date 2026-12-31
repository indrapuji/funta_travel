import 'package:material_ui/material_ui.dart';

/// Shows a floating rounded Funta snackbar toast, replacing any active one.
void showFuntaToast(
  BuildContext context,
  String message, {
  SnackBarAction? action,
  Duration? duration,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        action: action,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        duration: duration ??
            Duration(milliseconds: action != null ? 3800 : 2200),
      ),
    );
}
