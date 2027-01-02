import 'package:material_ui/material_ui.dart';
import '../network/mock_rest_server.dart';
import '../repositories/auth_trip_repository.dart';
import '../services/session_service.dart';
import '../theme/funta_theme.dart';
import 'login_screen.dart';
import '../widgets/common/funta_toast.dart';
import 'main_shell_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {
  static const String _kHeroAsset = 'assets/images/onboard_1.jpg';

  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _verifyPasswordCtrl = TextEditingController();

  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _verifyPasswordFocus = FocusNode();

  late final AnimationController _sheetController;
  late final Animation<Offset> _sheetSlide;
  late final Animation<double> _sheetFade;

  bool _agreedTerms = false;
  bool _obscurePassword = true;
  bool _obscureVerifyPassword = true;
  bool _isSubmitting = false;

  bool _nameFocused = false;
  bool _emailFocused = false;
  bool _phoneFocused = false;
  bool _passwordFocused = false;
  bool _verifyPasswordFocused = false;

  String? _legalNotice;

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

    _nameFocus.addListener(() {
      if (mounted) setState(() => _nameFocused = _nameFocus.hasFocus);
    });
    _emailFocus.addListener(() {
      if (mounted) setState(() => _emailFocused = _emailFocus.hasFocus);
    });
    _phoneFocus.addListener(() {
      if (mounted) setState(() => _phoneFocused = _phoneFocus.hasFocus);
    });
    _passwordFocus.addListener(() {
      if (mounted) setState(() => _passwordFocused = _passwordFocus.hasFocus);
    });
    _verifyPasswordFocus.addListener(() {
      if (mounted) {
        setState(() => _verifyPasswordFocused = _verifyPasswordFocus.hasFocus);
      }
    });
  }

  @override
  void dispose() {
    _sheetController.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _verifyPasswordCtrl.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _phoneFocus.dispose();
    _passwordFocus.dispose();
    _verifyPasswordFocus.dispose();
    super.dispose();
  }

  Future<void> _enterHome(
    String name, {
    String? email,
    String? overrideToken,
    String? userId,
    bool isGuest = false,
  }) async {
    final token =
        isGuest ? null : (overrideToken ?? MockRestServer.tokenEmptyTrips);
    if (isGuest) {
      await FuntaSessionService.instance.saveGuestSession(userName: name);
    } else if (token != null) {
      await FuntaSessionService.instance.saveAuthenticatedSession(
        token: token,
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
          authToken: token,
        ),
      ),
      (route) => false,
    );
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_agreedTerms) {
      showFuntaToast(
        context,
        'Please agree to the Terms of Service and Privacy Policy.',
      );
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);
    try {
      final session = await AuthTripRepository.instance.register(
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
        phone: _phoneCtrl.text.trim(),
      );
      if (!mounted) return;
      await _enterHome(
        _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        overrideToken: session.token,
      );
    } on AuthTripApiException catch (e) {
      if (!mounted) return;
      showFuntaToast(context, e.message);
    } catch (_) {
      if (!mounted) return;
      showFuntaToast(
        context,
        'Unable to create account right now. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  InputDecoration _fieldDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontSize: 14,
        color: FuntaColors.outline,
      ),
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      errorBorder: InputBorder.none,
      focusedErrorBorder: InputBorder.none,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(vertical: 10),
    );
  }

  Widget _buildInputShell({
    required bool isFocused,
    required IconData leadingIcon,
    required Widget field,
    Widget? trailing,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 1),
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
          Icon(leadingIcon, size: 19, color: FuntaColors.outline),
          const SizedBox(width: 10),
          Expanded(child: field),
          if (trailing != null) ...[
            const SizedBox(width: 6),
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
      height: 44,
      child: Material(
        color: FuntaColors.surfaceContainerLow,
        shape: StadiumBorder(
          side: BorderSide(
            color: FuntaColors.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onPressed,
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
    final heroHeight = 176.0 + topInset;
    final sheetTop = heroHeight - 20.0;
    final minSheetHeight =
        (screenHeight - sheetTop).clamp(0.0, double.infinity);

    return Scaffold(
      backgroundColor: FuntaColors.inverseSurface,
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
                    color: FuntaColors.inverseSurface,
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
                        padding: const EdgeInsets.fromLTRB(24, 10, 24, 6),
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
                                  onPressed: () => _enterHome('Guest Explorer',
                                      isGuest: true),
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
                        padding: EdgeInsets.fromLTRB(24, 0, 24, 28),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'GET STARTED',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1.2,
                                color: FuntaColors.primaryFixedDim,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Create Your Account',
                              style: TextStyle(
                                fontSize: 22,
                                height: 1.27,
                                letterSpacing: -0.33,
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
                      20,
                      24,
                      20 + bottomInset,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: (minSheetHeight - 40 - bottomInset)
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
                                  'Start planning smarter trips and make every journey count.',
                                  style: TextStyle(
                                    fontSize: 13,
                                    height: 1.38,
                                    color: FuntaColors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                _buildInputShell(
                                  isFocused: _nameFocused,
                                  leadingIcon: Icons.person_outline,
                                  field: TextFormField(
                                    controller: _nameCtrl,
                                    focusNode: _nameFocus,
                                    textInputAction: TextInputAction.next,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: FuntaColors.onSurface,
                                    ),
                                    decoration: _fieldDecoration(
                                      'Enter your full name',
                                    ),
                                    validator: (val) =>
                                        (val == null || val.trim().length < 2)
                                            ? 'Enter your full name'
                                            : null,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                _buildInputShell(
                                  isFocused: _emailFocused,
                                  leadingIcon: Icons.mail_outline,
                                  field: TextFormField(
                                    controller: _emailCtrl,
                                    focusNode: _emailFocus,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: FuntaColors.onSurface,
                                    ),
                                    decoration: _fieldDecoration(
                                      'Enter your email address',
                                    ),
                                    validator: (val) =>
                                        (val == null || !val.contains('@'))
                                            ? 'Enter a valid email'
                                            : null,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                _buildInputShell(
                                  isFocused: _phoneFocused,
                                  leadingIcon: Icons.phone_outlined,
                                  field: TextFormField(
                                    controller: _phoneCtrl,
                                    focusNode: _phoneFocus,
                                    keyboardType: TextInputType.phone,
                                    textInputAction: TextInputAction.next,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: FuntaColors.onSurface,
                                    ),
                                    decoration: _fieldDecoration(
                                      'Enter your phone number',
                                    ),
                                    validator: (val) {
                                      final digits = (val ?? '')
                                          .replaceAll(RegExp(r'\D'), '');
                                      return digits.length < 8
                                          ? 'Enter a valid phone number'
                                          : null;
                                    },
                                  ),
                                ),
                                const SizedBox(height: 10),
                                _buildInputShell(
                                  isFocused: _passwordFocused,
                                  leadingIcon: Icons.lock_outline,
                                  field: TextFormField(
                                    controller: _passwordCtrl,
                                    focusNode: _passwordFocus,
                                    obscureText: _obscurePassword,
                                    textInputAction: TextInputAction.next,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: FuntaColors.onSurface,
                                    ),
                                    decoration: _fieldDecoration(
                                      'Create a password',
                                    ),
                                    validator: (val) =>
                                        (val == null || val.length < 6)
                                            ? 'Minimum 6 characters'
                                            : null,
                                  ),
                                  trailing: IconButton(
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                      minWidth: 26,
                                      minHeight: 26,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _obscurePassword = !_obscurePassword;
                                      });
                                    },
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                      size: 19,
                                      color: _passwordFocused
                                          ? FuntaColors.primaryContainer
                                          : FuntaColors.outline,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                _buildInputShell(
                                  isFocused: _verifyPasswordFocused,
                                  leadingIcon: Icons.lock_outline,
                                  field: TextFormField(
                                    controller: _verifyPasswordCtrl,
                                    focusNode: _verifyPasswordFocus,
                                    obscureText: _obscureVerifyPassword,
                                    textInputAction: TextInputAction.done,
                                    onFieldSubmitted: (_) => _submit(),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: FuntaColors.onSurface,
                                    ),
                                    decoration: _fieldDecoration(
                                      'Confirm your password',
                                    ),
                                    validator: (val) {
                                      if (val == null || val.isEmpty) {
                                        return 'Please confirm your password';
                                      }
                                      if (val != _passwordCtrl.text) {
                                        return 'Passwords do not match';
                                      }
                                      return null;
                                    },
                                  ),
                                  trailing: IconButton(
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                      minWidth: 26,
                                      minHeight: 26,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _obscureVerifyPassword =
                                            !_obscureVerifyPassword;
                                      });
                                    },
                                    icon: Icon(
                                      _obscureVerifyPassword
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                      size: 19,
                                      color: _verifyPasswordFocused
                                          ? FuntaColors.primaryContainer
                                          : FuntaColors.outline,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: Checkbox(
                                        value: _agreedTerms,
                                        activeColor:
                                            FuntaColors.primaryContainer,
                                        materialTapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(5),
                                        ),
                                        side: const BorderSide(
                                          color: FuntaColors.outlineVariant,
                                          width: 1.5,
                                        ),
                                        onChanged: (val) => setState(
                                          () => _agreedTerms = val ?? false,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Wrap(
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          const Text(
                                            'I agree to the ',
                                            style: TextStyle(
                                              fontSize: 12,
                                              height: 1.35,
                                              color:
                                                  FuntaColors.onSurfaceVariant,
                                            ),
                                          ),
                                          GestureDetector(
                                            onTap: () => setState(
                                              () => _legalNotice =
                                                  _legalNotice == 'terms'
                                                      ? null
                                                      : 'terms',
                                            ),
                                            child: const Text(
                                              'Terms of Service',
                                              style: TextStyle(
                                                fontSize: 12,
                                                height: 1.35,
                                                color: FuntaColors
                                                    .primaryContainer,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          const Text(
                                            ' and ',
                                            style: TextStyle(
                                              fontSize: 12,
                                              height: 1.35,
                                              color:
                                                  FuntaColors.onSurfaceVariant,
                                            ),
                                          ),
                                          GestureDetector(
                                            onTap: () => setState(
                                              () => _legalNotice =
                                                  _legalNotice == 'privacy'
                                                      ? null
                                                      : 'privacy',
                                            ),
                                            child: const Text(
                                              'Privacy Policy',
                                              style: TextStyle(
                                                fontSize: 12,
                                                height: 1.35,
                                                color: FuntaColors
                                                    .primaryContainer,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          const Text(
                                            '.',
                                            style: TextStyle(
                                              fontSize: 12,
                                              height: 1.35,
                                              color:
                                                  FuntaColors.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                if (_legalNotice != null) ...[
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: FuntaColors.surfaceContainerLow,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            _legalNotice == 'terms'
                                                ? 'FUNTA Terms of Service: Saved itineraries and route preferences are stored securely for your personal travel planning.'
                                                : 'FUNTA Privacy Policy: Your profile details are never shared with third parties and can be reset anytime.',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              height: 1.4,
                                              color:
                                                  FuntaColors.onSurfaceVariant,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        GestureDetector(
                                          onTap: () => setState(
                                            () => _legalNotice = null,
                                          ),
                                          child: const Text(
                                            'Close',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color:
                                                  FuntaColors.primaryContainer,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 14),
                                SizedBox(
                                  width: double.infinity,
                                  height: 48,
                                  child: FilledButton(
                                    style: FilledButton.styleFrom(
                                      backgroundColor:
                                          FuntaColors.primaryContainer,
                                      shape: const StadiumBorder(),
                                      elevation: 3,
                                      shadowColor: const Color(0x281A1A2C),
                                    ),
                                    onPressed: _isSubmitting ? null : _submit,
                                    child: _isSubmitting
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2.2,
                                              color: FuntaColors.onPrimary,
                                            ),
                                          )
                                        : const Text(
                                            'Create Account',
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                              color: FuntaColors.onPrimary,
                                            ),
                                          ),
                                  ),
                                ),
                                const SizedBox(height: 14),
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
                                        'OR SIGN UP WITH',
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
                                const SizedBox(height: 14),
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
                                        onPressed: () =>
                                            _enterHome('Google Traveler'),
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
                                        onPressed: () =>
                                            _enterHome('Apple Traveler'),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 14),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text(
                                    'Already have an account?',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: FuntaColors.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.of(context).pushReplacement(
                                        MaterialPageRoute(
                                          builder: (_) => const LoginScreen(),
                                        ),
                                      );
                                    },
                                    child: const Text(
                                      'Log In',
                                      style: TextStyle(
                                        fontSize: 13,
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
