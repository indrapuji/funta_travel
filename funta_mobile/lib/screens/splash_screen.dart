import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../services/session_service.dart';
import '../theme/funta_theme.dart';
import 'login_screen.dart';
import 'main_shell_screen.dart';
import 'onboarding_screen.dart';

const Color _kInverseSurface = Color(0xFF2F2F42);

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _progressController;
  late final AnimationController _floatController;
  late final Animation<double> _floatOffset;
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _floatOffset = Tween<double>(begin: 0, end: -4).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    _navTimer = Timer(const Duration(milliseconds: 1900), _goToOnboarding);
  }

  Widget _resolveNextScreen() {
    final session = FuntaSessionService.instance;
    if (session.hasAuthenticatedSession) {
      return MainShellScreen(
        userName: session.displayName,
        userEmail: session.userEmail,
        isGuest: false,
        authToken: session.authToken,
      );
    }
    if (session.isGuest) {
      return MainShellScreen(
        userName: session.displayName,
        isGuest: true,
      );
    }
    if (session.hasSeenOnboarding) {
      return const LoginScreen();
    }
    return const OnboardingScreen();
  }

  void _goToOnboarding() {
    if (!mounted) return;
    final nextScreen = _resolveNextScreen();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (_, __, ___) => nextScreen,
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _progressController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kInverseSurface,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          _navTimer?.cancel();
          _goToOnboarding();
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Full-bleed Indonesian photography (local asset)
            Image.asset(
              'assets/images/splash.jpg',
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (_, __, ___) =>
                  const ColoredBox(color: _kInverseSurface),
            ),

            // Deep atmospheric scrim
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.0, 0.45, 1.0],
                    colors: [
                      Colors.black.withValues(alpha: 0.50),
                      Colors.black.withValues(alpha: 0.45),
                      Colors.black.withValues(alpha: 0.85),
                    ],
                  ),
                ),
              ),
            ),

            // Content overlay
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 40,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(height: 40),

                    // Centered brand identity
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedBuilder(
                          animation: _floatOffset,
                          builder: (context, child) {
                            return Transform.translate(
                              offset: Offset(0, _floatOffset.value),
                              child: child,
                            );
                          },
                          child: Container(
                            width: 96,
                            height: 96,
                            decoration: BoxDecoration(
                              color: FuntaColors.primaryContainer,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.25),
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF0E006A)
                                      .withValues(alpha: 0.35),
                                  blurRadius: 32,
                                  offset: const Offset(0, 12),
                                ),
                              ],
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Image.asset(
                              'assets/images/funta_logo.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'FUNTA',
                          style: TextStyle(
                            fontSize: 32,
                            height: 40 / 32,
                            letterSpacing: 3.2,
                            fontWeight: FontWeight.w800,
                            color: FuntaColors.onPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Fun Travel',
                          style: TextStyle(
                            fontSize: 18,
                            height: 24 / 18,
                            letterSpacing: 0.45,
                            fontWeight: FontWeight.w500,
                            color:
                                FuntaColors.onPrimary.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),

                    // Subtle bottom loading indicator + tagline
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 112,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: AnimatedBuilder(
                              animation: _progressController,
                              builder: (context, _) {
                                final t = Curves.easeInOut
                                    .transform(_progressController.value);
                                // Slide a 56px bar cleanly across the 112px track
                                final dx = -56.0 + (t * 168.0);
                                return Align(
                                  alignment: Alignment.centerLeft,
                                  child: Transform.translate(
                                    offset: Offset(dx, 0),
                                    child: Container(
                                      width: 56,
                                      height: 4,
                                      decoration: BoxDecoration(
                                        color: FuntaColors.primaryContainer,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Explore the World Smarter',
                            style: TextStyle(
                              fontSize: 13,
                              height: 18 / 13,
                              letterSpacing: 0.35,
                              fontWeight: FontWeight.w500,
                              color:
                                  FuntaColors.onPrimary.withValues(alpha: 0.70),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
