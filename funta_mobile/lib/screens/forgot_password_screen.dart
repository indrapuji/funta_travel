import 'package:material_ui/material_ui.dart';
import '../config/api_config.dart';
import '../repositories/auth_trip_repository.dart';
import '../theme/funta_theme.dart';
import 'verify_reset_otp_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  final String? initialEmail;
  final AuthTripRepository? repository;

  const ForgotPasswordScreen({
    super.key,
    this.initialEmail,
    this.repository,
  });

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen>
    with SingleTickerProviderStateMixin {
  static const Color _kInverseSurface = Color(0xFF2F2F42);
  static const String _kHeroAsset = 'assets/images/onboard_4.jpg';

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailCtrl;
  final _emailFocus = FocusNode();

  late final AnimationController _sheetController;
  late final Animation<Offset> _sheetSlide;
  late final Animation<double> _sheetFade;

  bool _emailFocused = false;
  bool _isLoading = false;
  String? _errorMessage;

  AuthTripRepository get _repository =>
      widget.repository ?? AuthTripRepository.instance;

  @override
  void initState() {
    super.initState();
    _emailCtrl = TextEditingController(text: (widget.initialEmail ?? '').trim());
    _sheetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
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
  }

  @override
  void dispose() {
    _sheetController.dispose();
    _emailCtrl.dispose();
    _emailFocus.dispose();
    super.dispose();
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
      final result = await _repository.requestPasswordReset(
        email: _emailCtrl.text,
      );
      if (!mounted) return;
      setState(() => _isLoading = false);

      final resetEmail = await Navigator.of(context).push<String>(
        MaterialPageRoute(
          builder: (_) => VerifyResetOtpScreen(
            email: result.email,
            expiresInSeconds: result.expiresInSeconds,
            demoOtp: FuntaApiConfig.useRealApi ? null : result.demoOtp,
            repository: widget.repository,
          ),
        ),
      );
      if (!mounted) return;
      if (resetEmail != null && resetEmail.isNotEmpty) {
        Navigator.of(context).pop(resetEmail);
      }
    } on AuthTripApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Connection error. Please check your internet and try again.';
        _isLoading = false;
      });
    }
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
                  errorBuilder: (_, __, ___) =>
                      const ColoredBox(color: _kInverseSurface),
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
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: () => Navigator.of(context).maybePop(),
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
                                ),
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
                            const Expanded(child: SizedBox(height: 36)),
                          ],
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.fromLTRB(24, 0, 24, 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ACCOUNT RECOVERY',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1.2,
                                color: FuntaColors.primaryFixedDim,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Forgot Password',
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
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Enter the email linked to your FUNTA account and we will send a 6-digit verification code.',
                              style: TextStyle(
                                fontSize: 15,
                                height: 1.47,
                                color: FuntaColors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 24),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _emailFocused
                                    ? FuntaColors.surfaceContainerLowest
                                    : FuntaColors.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: _emailFocused
                                      ? FuntaColors.primaryContainer
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.mail_outline,
                                    size: 20,
                                    color: FuntaColors.outline,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _emailCtrl,
                                      focusNode: _emailFocus,
                                      keyboardType: TextInputType.emailAddress,
                                      textInputAction: TextInputAction.done,
                                      onFieldSubmitted: (_) => _submit(),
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
                                      validator: (val) {
                                        final v = (val ?? '').trim();
                                        if (v.isEmpty ||
                                            !v.contains('@') ||
                                            !v.contains('.')) {
                                          return 'Enter a valid email address';
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (!FuntaApiConfig.useRealApi) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3F2FC),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.info_outline_rounded,
                                      size: 17,
                                      color: FuntaColors.primaryContainer,
                                    ),
                                    SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Fake API mode: try demo account indra@funta.id or baru@funta.id.',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          height: 1.4,
                                          color: FuntaColors.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            if (_errorMessage != null) ...[
                              const SizedBox(height: 16),
                              Container(
                                width: double.infinity,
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
                            ],
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: FuntaColors.primaryContainer,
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
                                        'Send Verification Code',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: FuntaColors.onPrimary,
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Center(
                              child: TextButton(
                                onPressed: _isLoading
                                    ? null
                                    : () => Navigator.of(context).maybePop(),
                                child: const Text(
                                  'Back to Log In',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: FuntaColors.primaryContainer,
                                  ),
                                ),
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
