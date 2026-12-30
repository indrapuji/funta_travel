import 'package:material_ui/material_ui.dart';
import '../network/mock_rest_server.dart';
import '../repositories/auth_trip_repository.dart';
import '../services/session_service.dart';
import '../theme/funta_theme.dart';
import 'forgot_password_screen.dart';
import 'main_shell_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  final AuthTripRepository? repository;

  const LoginScreen({
    super.key,
    this.repository,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  static const Color _kInverseSurface = Color(0xFF2F2F42);
  static const String _kHeroAsset = 'assets/images/onboard_4.jpg';

  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  late final AnimationController _sheetController;
  late final Animation<Offset> _sheetSlide;
  late final Animation<double> _sheetFade;

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _emailFocused = false;
  bool _passwordFocused = false;
  String? _errorMessage;

  AuthTripRepository get _repository =>
      widget.repository ?? AuthTripRepository.instance;

  @override
  void initState() {
    super.initState();
    _sheetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    final curved = CurvedAnimation(
      parent: _sheetController,
      curve: const Cubic(0.22, 1.0, 0.36, 1.0),
    );
    _sheetSlide = Tween<Offset>(
      begin: const Offset(0, 1.0),
      end: Offset.zero,
    ).animate(curved);
    _sheetFade = Tween<double>(begin: 0.4, end: 1.0).animate(curved);
    _sheetController.forward();

    _emailFocus.addListener(() {
      if (mounted) setState(() => _emailFocused = _emailFocus.hasFocus);
    });
    _passwordFocus.addListener(() {
      if (mounted) setState(() => _passwordFocused = _passwordFocus.hasFocus);
    });
  }

  @override
  void dispose() {
    _sheetController.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _enterHome(
    String name, {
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
    if (!mounted) return;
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

  Future<void> _submit() async {
    if (_isLoading) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final session = await _repository.login(
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
      );
      if (!mounted) return;
      await _enterHome(
        session.name,
        email: session.email,
        userId: session.user.id,
        isGuest: false,
        authToken: session.token,
      );
    } on AuthTripApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Terjadi kesalahan koneksi. Silakan coba lagi.';
        _isLoading = false;
      });
    }
  }

  Widget _buildInputShell({
    required bool isFocused,
    required IconData leadingIcon,
    required Widget field,
    Widget? trailing,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: isFocused
            ? FuntaColors.surfaceContainerLowest
            : FuntaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isFocused ? FuntaColors.primaryContainer : Colors.transparent,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Icon(leadingIcon, size: 20, color: FuntaColors.outline),
          const SizedBox(width: 12),
          Expanded(child: field),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing,
          ],
        ],
      ),
    );
  }

  Widget _buildSocialPillButton({
    required Widget icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      height: 48,
      child: Material(
        color: FuntaColors.surfaceContainerLow,
        shape: StadiumBorder(
          side: BorderSide(
            color: FuntaColors.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: _isLoading ? null : onPressed,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              icon,
              const SizedBox(width: 10),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: FuntaColors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final screenHeight = MediaQuery.of(context).size.height;
    final heroHeight = 224.0 + topInset;
    final sheetTop = heroHeight - 20.0;
    final minSheetHeight =
        (screenHeight - sheetTop).clamp(0.0, double.infinity);

    return Scaffold(
      backgroundColor: _kInverseSurface,
      body: Stack(
        children: [
          // Full-Bleed Local Indonesian Hero Backdrop
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: heroHeight,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  _kHeroAsset,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const ColoredBox(
                    color: _kInverseSurface,
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x99000000),
                        Color(0x4D000000),
                        Color(0xBF000000),
                      ],
                      stops: [0.0, 0.5, 1.0],
                    ),
                  ),
                ),
                SafeArea(
                  bottom: false,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Bar: Back + Centered Wordmark + Guest
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Navigator.of(context).canPop()
                                    ? InkWell(
                                        customBorder: const CircleBorder(),
                                        onTap: () =>
                                            Navigator.of(context).maybePop(),
                                        child: Container(
                                          width: 36,
                                          height: 36,
                                          decoration: const BoxDecoration(
                                            color: Color(0x4D000000),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.chevron_left,
                                            size: 20,
                                            color: FuntaColors.onPrimary,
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
                                    height: 1.33,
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
                                child: TextButton(
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    minimumSize: const Size(0, 32),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: _isLoading
                                      ? null
                                      : () => _enterHome(
                                            'Guest Explorer',
                                            isGuest: true,
                                            authToken: null,
                                          ),
                                  child: const Text(
                                    'Guest',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: FuntaColors.onPrimary,
                                      decoration: TextDecoration.underline,
                                      decorationColor: FuntaColors.onPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Hero Headline
                      const Padding(
                        padding: EdgeInsets.fromLTRB(24, 0, 24, 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'WELCOME BACK',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1.2,
                                color: FuntaColors.primaryFixedDim,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Log In to FUNTA',
                              style: TextStyle(
                                fontSize: 24,
                                height: 1.33,
                                letterSpacing: -0.36,
                                fontWeight: FontWeight.w700,
                                color: FuntaColors.onPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Elevated Animated Bottom Sheet Form
          Positioned(
            top: sheetTop,
            left: 0,
            right: 0,
            bottom: 0,
            child: SlideTransition(
              position: _sheetSlide,
              child: FadeTransition(
                opacity: _sheetFade,
                child: Container(
                  decoration: const BoxDecoration(
                    color: FuntaColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x141A1A2C),
                        blurRadius: 24,
                        offset: Offset(0, -4),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      24,
                      28,
                      24,
                      24 + bottomInset,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: (minSheetHeight - 52 - bottomInset)
                            .clamp(0.0, double.infinity),
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Text(
                                  'Your next adventure is just a step away.',
                                  style: TextStyle(
                                    fontSize: 15,
                                    height: 1.47,
                                    color: FuntaColors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                _buildInputShell(
                                  isFocused: _emailFocused,
                                  leadingIcon: Icons.mail_outline,
                                  field: TextFormField(
                                    controller: _emailCtrl,
                                    focusNode: _emailFocus,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      color: FuntaColors.onSurface,
                                    ),
                                    decoration: const InputDecoration(
                                      hintText: 'Enter your email address',
                                      hintStyle: TextStyle(
                                        fontSize: 15,
                                        color: FuntaColors.outline,
                                      ),
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      errorBorder: InputBorder.none,
                                      focusedErrorBorder: InputBorder.none,
                                      isDense: true,
                                      contentPadding:
                                          EdgeInsets.symmetric(vertical: 12),
                                    ),
                                    validator: (val) =>
                                        (val == null || !val.contains('@'))
                                            ? 'Enter a valid email'
                                            : null,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                _buildInputShell(
                                  isFocused: _passwordFocused,
                                  leadingIcon: Icons.lock_outline,
                                  field: TextFormField(
                                    controller: _passwordCtrl,
                                    focusNode: _passwordFocus,
                                    obscureText: _obscurePassword,
                                    textInputAction: TextInputAction.done,
                                    onFieldSubmitted: (_) => _submit(),
                                    style: const TextStyle(
                                      fontSize: 15,
                                      color: FuntaColors.onSurface,
                                    ),
                                    decoration: const InputDecoration(
                                      hintText: 'Enter your password',
                                      hintStyle: TextStyle(
                                        fontSize: 15,
                                        color: FuntaColors.outline,
                                      ),
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      errorBorder: InputBorder.none,
                                      focusedErrorBorder: InputBorder.none,
                                      isDense: true,
                                      contentPadding:
                                          EdgeInsets.symmetric(vertical: 12),
                                    ),
                                    validator: (val) =>
                                        (val == null || val.length < 6)
                                            ? 'Minimum 6 characters'
                                            : null,
                                  ),
                                  trailing: IconButton(
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                      minWidth: 28,
                                      minHeight: 28,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _obscurePassword = !_obscurePassword;
                                      });
                                    },
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      size: 20,
                                      color: _passwordFocused
                                          ? FuntaColors.primaryContainer
                                          : FuntaColors.outline,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: _isLoading
                                        ? null
                                        : () async {
                                            final scaffoldMessenger =
                                                ScaffoldMessenger.of(context);
                                            final resetEmail =
                                                await Navigator.of(context)
                                                    .push<String>(
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    ForgotPasswordScreen(
                                                  initialEmail:
                                                      _emailCtrl.text.trim(),
                                                  repository: _repository,
                                                ),
                                              ),
                                            );
                                            if (!mounted) {
                                              return;
                                            }
                                            if (resetEmail == null ||
                                                resetEmail.isEmpty) {
                                              return;
                                            }
                                            setState(() {
                                              _emailCtrl.text = resetEmail;
                                              _passwordCtrl.clear();
                                              _errorMessage = null;
                                            });
                                            scaffoldMessenger.showSnackBar(
                                              const SnackBar(
                                                behavior:
                                                    SnackBarBehavior.floating,
                                                content: Text(
                                                  'Password updated. Please log in with your new password.',
                                                ),
                                              ),
                                            );
                                          },
                                    child: const Text(
                                      'Forgot Password?',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: FuntaColors.primaryContainer,
                                      ),
                                    ),
                                  ),
                                ),
                                if (_errorMessage != null) ...[
                                  Container(
                                    width: double.infinity,
                                    margin: const EdgeInsets.only(bottom: 14),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: FuntaColors.errorContainer,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.error_outline_rounded,
                                          size: 18,
                                          color: FuntaColors.error,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            _errorMessage!,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: FuntaColors.error,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ] else
                                  const SizedBox(height: 6),
                                SizedBox(
                                  width: double.infinity,
                                  height: 52,
                                  child: FilledButton(
                                    style: FilledButton.styleFrom(
                                      backgroundColor:
                                          FuntaColors.primaryContainer,
                                      shape: const StadiumBorder(),
                                      elevation: 3,
                                      shadowColor: const Color(0x281A1A2C),
                                    ),
                                    onPressed: _isLoading ? null : _submit,
                                    child: _isLoading
                                        ? const SizedBox(
                                            width: 22,
                                            height: 22,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2.4,
                                              color: FuntaColors.onPrimary,
                                            ),
                                          )
                                        : const Text(
                                            'Log In',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                              color: FuntaColors.onPrimary,
                                            ),
                                          ),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Divider(
                                        color: FuntaColors.outlineVariant
                                            .withValues(alpha: 0.5),
                                        height: 1,
                                      ),
                                    ),
                                    const Padding(
                                      padding:
                                          EdgeInsets.symmetric(horizontal: 12),
                                      child: Text(
                                        'OR CONTINUE WITH',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 0.8,
                                          color: FuntaColors.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Divider(
                                        color: FuntaColors.outlineVariant
                                            .withValues(alpha: 0.5),
                                        height: 1,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 24),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildSocialPillButton(
                                        icon: const Icon(
                                          Icons.g_mobiledata,
                                          size: 24,
                                          color: Color(0xFF4285F4),
                                        ),
                                        label: 'Google',
                                        onPressed: () => _enterHome(
                                          'Google Traveler',
                                          isGuest: false,
                                          authToken:
                                              MockRestServer.tokenEmptyTrips,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _buildSocialPillButton(
                                        icon: const Icon(
                                          Icons.apple,
                                          size: 18,
                                          color: FuntaColors.onSurface,
                                        ),
                                        label: 'Apple',
                                        onPressed: () => _enterHome(
                                          'Apple Traveler',
                                          isGuest: false,
                                          authToken:
                                              MockRestServer.tokenEmptyTrips,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 24),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text(
                                    "Don't have an account?",
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: FuntaColors.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  GestureDetector(
                                    onTap: _isLoading
                                        ? null
                                        : () {
                                            Navigator.of(context)
                                                .pushReplacement(
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    const RegisterScreen(),
                                              ),
                                            );
                                          },
                                    child: const Text(
                                      'Create Account',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: FuntaColors.primaryContainer,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
