import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../services/session_service.dart';
import '../theme/funta_theme.dart';
import 'main_shell_screen.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class _OnboardingSlideData {
  final String assetPath;
  final IconData fallbackIcon;
  final String titleLine1;
  final String titleLine2;
  final String description;

  const _OnboardingSlideData({
    required this.assetPath,
    required this.fallbackIcon,
    required this.titleLine1,
    required this.titleLine2,
    required this.description,
  });
}

const List<_OnboardingSlideData> _onboardingSlides = [
  _OnboardingSlideData(
    assetPath: 'assets/images/onboard_1.jpg',
    fallbackIcon: Icons.temple_buddhist_outlined,
    titleLine1: 'Explore More.',
    titleLine2: 'Travel Less.',
    description:
        "Discover the smartest routes across beaches, landmarks, and cities worldwide, arranged in the fastest order with zero backtracking.",
  ),
  _OnboardingSlideData(
    assetPath: 'assets/images/onboard_2.jpg',
    fallbackIcon: Icons.terrain_outlined,
    titleLine1: 'More Places.',
    titleLine2: 'Less Time.',
    description:
        'Pick your starting stay, choose your favorite stops, and let FUNTA organize every train, flight, and scenic drive in seconds.',
  ),
  _OnboardingSlideData(
    assetPath: 'assets/images/onboard_3.jpg',
    fallbackIcon: Icons.water_outlined,
    titleLine1: 'Every Stop.',
    titleLine2: 'Perfectly Planned.',
    description:
        'Enjoy the beauty of every destination while FUNTA handles the route timing, budget, and your smooth loop back to the hotel.',
  ),
  _OnboardingSlideData(
    assetPath: 'assets/images/onboard_4.jpg',
    fallbackIcon: Icons.explore_outlined,
    titleLine1: 'Ready to Explore.',
    titleLine2: 'Start Now.',
    description:
        'Create an account or log in to save your smart itineraries and access them anywhere.',
  ),
];

const Color _kInverseSurface = Color(0xFF2F2F42);

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  bool get _isAuthStep => _currentPage == 3;

  void _goToPage(int index) {
    final target = index.clamp(0, _onboardingSlides.length - 1);
    _controller.animateToPage(
      target,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _goNext() {
    if (_currentPage < 3) {
      _goToPage(_currentPage + 1);
    }
  }

  void _goPrevious() {
    if (_currentPage > 0) {
      _goToPage(_currentPage - 1);
    }
  }

  void _skipToAuth() {
    unawaited(FuntaSessionService.instance.markOnboardingSeen());
    _goToPage(3);
  }

  void _openRegister() {
    unawaited(FuntaSessionService.instance.markOnboardingSeen());
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RegisterScreen()),
    );
  }

  void _openLogin() {
    unawaited(FuntaSessionService.instance.markOnboardingSeen());
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void _continueGuest() {
    unawaited(FuntaSessionService.instance.saveGuestSession());
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => const MainShellScreen(
          userName: 'Guest Explorer',
          isGuest: true,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeSlide = _onboardingSlides[_currentPage];

    return Scaffold(
      backgroundColor: _kInverseSurface,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Full-bleed swipeable photography
          PageView.builder(
            controller: _controller,
            itemCount: _onboardingSlides.length,
            onPageChanged: (idx) => setState(() => _currentPage = idx),
            itemBuilder: (context, index) {
              final slide = _onboardingSlides[index];
              return Image.asset(
                slide.assetPath,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                errorBuilder: (_, __, ___) => Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        FuntaColors.primary.withValues(alpha: 0.72),
                        _kInverseSurface,
                      ],
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      slide.fallbackIcon,
                      size: 72,
                      color: Colors.white.withValues(alpha: 0.4),
                    ),
                  ),
                ),
              );
            },
          ),

          // Top & bottom contrast scrims
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.35, 1.0],
                  colors: [
                    Colors.black.withValues(alpha: 0.55),
                    Colors.transparent,
                    Colors.black.withValues(alpha: _isAuthStep ? 0.95 : 0.90),
                  ],
                ),
              ),
            ),
          ),

          // Stationary top bar and bottom overlay
          SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildTopBar(),
                _buildBottomOverlay(activeSlide),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: _isAuthStep
                  ? Material(
                      color: Colors.black.withValues(alpha: 0.25),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => _goToPage(2),
                        child: const SizedBox(
                          width: 36,
                          height: 36,
                          child: Icon(
                            Icons.chevron_left,
                            size: 20,
                            color: FuntaColors.onPrimary,
                          ),
                        ),
                      ),
                    )
                  : const SizedBox(height: 36),
            ),
          ),
          const Expanded(
            child: Center(
              child: Text(
                'FUNTA',
                style: TextStyle(
                  fontSize: 18,
                  height: 24 / 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.8,
                  color: FuntaColors.onPrimary,
                ),
              ),
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: _currentPage < 2
                  ? _buildUnderlinedTopAction(
                      label: 'Skip',
                      onTap: _skipToAuth,
                    )
                  : _isAuthStep
                      ? _buildUnderlinedTopAction(
                          label: 'Guest',
                          onTap: _continueGuest,
                        )
                      : const SizedBox(height: 36),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnderlinedTopAction({
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            height: 18 / 13,
            fontWeight: FontWeight.w600,
            color: FuntaColors.onPrimary,
            decoration: TextDecoration.underline,
            decorationColor: FuntaColors.onPrimary,
            decorationThickness: 1.4,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomOverlay(_OnboardingSlideData slide) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${slide.titleLine1}\n${slide.titleLine2}',
            maxLines: 2,
            style: const TextStyle(
              fontSize: 32,
              height: 40 / 32,
              letterSpacing: -0.64,
              fontWeight: FontWeight.w800,
              color: FuntaColors.onPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            slide.description,
            style: TextStyle(
              fontSize: 15,
              height: 22 / 15,
              fontWeight: FontWeight.w400,
              color: FuntaColors.onPrimary.withValues(alpha: 0.9),
            ),
          ),
          SizedBox(height: _isAuthStep ? 24 : 20),
          if (!_isAuthStep) ...[
            // 3-segment progress indicator
            Row(
              children: List.generate(3, (idx) {
                final active = idx == _currentPage;
                return GestureDetector(
                  onTap: () => _goToPage(idx),
                  child: Container(
                    margin: const EdgeInsets.only(right: 6),
                    width: 32,
                    height: 4,
                    decoration: BoxDecoration(
                      color: active
                          ? FuntaColors.onPrimary
                          : FuntaColors.onPrimary.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: _currentPage == 0
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.spaceBetween,
              children: [
                if (_currentPage > 0)
                  InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: _goPrevious,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 10,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.chevron_left,
                            size: 18,
                            color: FuntaColors.onPrimary.withValues(alpha: 0.9),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Previous',
                            style: TextStyle(
                              fontSize: 13,
                              height: 18 / 13,
                              fontWeight: FontWeight.w600,
                              color:
                                  FuntaColors.onPrimary.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                Material(
                  color: FuntaColors.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                  elevation: 0,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: _goNext,
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: [
                          BoxShadow(
                            color:
                                FuntaColors.onSurface.withValues(alpha: 0.22),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        _currentPage == 2 ? 'Get Started' : 'Next',
                        style: const TextStyle(
                          fontSize: 13,
                          height: 18 / 13,
                          fontWeight: FontWeight.w700,
                          color: FuntaColors.onPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ] else ...[
            // Auth Actions
            SizedBox(
              width: double.infinity,
              height: 52,
              child: Material(
                color: FuntaColors.primaryContainer,
                borderRadius: BorderRadius.circular(999),
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: _openRegister,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: [
                        BoxShadow(
                          color: FuntaColors.onSurface.withValues(alpha: 0.22),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'Register',
                      style: TextStyle(
                        fontSize: 16,
                        height: 20 / 16,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.onPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: Material(
                color: Colors.white.withValues(alpha: 0.15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                  side: BorderSide(
                    color: Colors.white.withValues(alpha: 0.4),
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: _openLogin,
                  child: const Center(
                    child: Text(
                      'Login',
                      style: TextStyle(
                        fontSize: 16,
                        height: 20 / 16,
                        fontWeight: FontWeight.w600,
                        color: FuntaColors.onPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
