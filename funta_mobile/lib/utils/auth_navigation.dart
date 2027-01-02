import 'package:material_ui/material_ui.dart';
import '../models/user_trip_models.dart';
import '../screens/main_shell_screen.dart';
import '../services/session_service.dart';

/// Shared helper to persist guest or authenticated session state from
/// [AuthSession] and navigate cleanly to [MainShellScreen].
class FuntaAuthNavigation {
  const FuntaAuthNavigation._();

  static Future<void> enterHomeFromSession(
    BuildContext context, {
    required AuthSession session,
    String? fallbackName,
    String? fallbackEmail,
  }) {
    final resolvedName = session.name.trim().isNotEmpty
        ? session.name.trim()
        : (fallbackName?.trim().isNotEmpty == true
            ? fallbackName!.trim()
            : 'Traveler');
    final resolvedEmail = session.email.trim().isNotEmpty
        ? session.email.trim()
        : fallbackEmail?.trim();
    final resolvedUserId =
        session.user.id.trim().isNotEmpty ? session.user.id.trim() : null;

    return enterHome(
      context,
      name: resolvedName,
      email: resolvedEmail,
      userId: resolvedUserId,
      isGuest: false,
      authToken: session.token,
    );
  }

  static Future<void> enterHome(
    BuildContext context, {
    required String name,
    String? email,
    String? userId,
    required bool isGuest,
    String? authToken,
  }) async {
    if (isGuest) {
      await FuntaSessionService.instance.saveGuestSession(userName: name);
    } else if (authToken != null && authToken.trim().isNotEmpty) {
      await FuntaSessionService.instance.saveAuthenticatedSession(
        token: authToken,
        userName: name,
        userEmail: email,
        userId: userId,
      );
    }
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => MainShellScreen(
          userName: name,
          userEmail: email,
          isGuest: isGuest,
          authToken: authToken,
        ),
      ),
      (route) => false,
    );
  }
}
