import 'dart:async';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../config/api_config.dart';
import '../repositories/auth_trip_repository.dart';
import '../theme/funta_theme.dart';
import 'reset_new_password_screen.dart';

class VerifyResetOtpScreen extends StatefulWidget {
  final String email;
  final int expiresInSeconds;
  final String? demoOtp;
  final AuthTripRepository? repository;

  const VerifyResetOtpScreen({
    super.key,
    required this.email,
    this.expiresInSeconds = 600,
    this.demoOtp,
    this.repository,
  });

  @override
  State<VerifyResetOtpScreen> createState() => _VerifyResetOtpScreenState();
}

class _VerifyResetOtpScreenState extends State<VerifyResetOtpScreen>
    with SingleTickerProviderStateMixin {
  static const Color _kInverseSurface = Color(0xFF2F2F42);
  static const String _kHeroAsset = 'assets/images/onboard_4.jpg';
  static const int _otpLength = 6;
  static const int _resendCooldownSeconds = 60;

  late final List<TextEditingController> _digitControllers;
  late final List<FocusNode> _digitFocusNodes;

  late final AnimationController _sheetController;
  late final Animation<Offset> _sheetSlide;
  late final Animation<double> _sheetFade;

  Timer? _resendTimer;
  int _resendSecondsLeft = _resendCooldownSeconds;
  bool _isVerifying = false;
  bool _isResending = false;
  String? _errorMessage;
  String? _currentDemoOtp;

  AuthTripRepository get _repository =>
      widget.repository ?? AuthTripRepository.instance;

  String get _enteredOtp =>
      _digitControllers.map((c) => c.text.trim()).join();

  bool get _isComplete => _enteredOtp.length == _otpLength;

  @override
  void initState() {
    super.initState();
    _currentDemoOtp = widget.demoOtp;
    _digitControllers = List.generate(
      _otpLength,
      (_) => TextEditingController(),
    );
    _digitFocusNodes = List.generate(
      _otpLength,
      (index) => FocusNode(
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.backspace &&
              _digitControllers[index].text.isEmpty &&
              index > 0) {
            _digitControllers[index - 1].clear();
            _digitFocusNodes[index - 1].requestFocus();
            setState(() {});
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
      ),
    );
    for (final node in _digitFocusNodes) {
      node.addListener(() {
        if (mounted) setState(() {});
      });
    }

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

    _startResendTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _digitFocusNodes.first.requestFocus();
    });
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() => _resendSecondsLeft = _resendCooldownSeconds);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSecondsLeft <= 1) {
        timer.cancel();
        setState(() => _resendSecondsLeft = 0);
      } else {
        setState(() => _resendSecondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _sheetController.dispose();
    for (final c in _digitControllers) {
      c.dispose();
    }
    for (final f in _digitFocusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _fillOtp(String code) {
    final digits = code.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return;
    for (int i = 0; i < _otpLength; i++) {
      _digitControllers[i].text = i < digits.length ? digits[i] : '';
    }
    final targetIdx =
        digits.length >= _otpLength ? _otpLength - 1 : digits.length;
    _digitFocusNodes[targetIdx].requestFocus();
    setState(() => _errorMessage = null);
  }

  void _handleDigitChanged(int index, String value) {
    final digitsOnly = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.length > 1) {
      _fillOtp(digitsOnly);
      return;
    }

    if (digitsOnly != value) {
      _digitControllers[index].text = digitsOnly;
      _digitControllers[index].selection = TextSelection.collapsed(
        offset: digitsOnly.length,
      );
    }

    if (digitsOnly.isNotEmpty && index < _otpLength - 1) {
      _digitFocusNodes[index + 1].requestFocus();
    } else if (digitsOnly.isEmpty && index > 0) {
      _digitFocusNodes[index - 1].requestFocus();
    }
    setState(() => _errorMessage = null);
  }

  Future<void> _resendCode() async {
    if (_isResending || _resendSecondsLeft > 0) return;
    setState(() {
      _isResending = true;
      _errorMessage = null;
    });
    try {
      final result = await _repository.requestPasswordReset(
        email: widget.email,
      );
      if (!mounted) return;
      setState(() {
        _isResending = false;
        _currentDemoOtp = FuntaApiConfig.useRealApi ? null : result.demoOtp;
      });
      _startResendTimer();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('A new verification code was sent to ${widget.email}.'),
          ),
        );
    } on AuthTripApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isResending = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to resend code. Please try again.';
        _isResending = false;
      });
    }
  }

  Future<void> _verifyOtp() async {
    if (_isVerifying) return;
    final otp = _enteredOtp;
    if (otp.length != _otpLength) {
      setState(() {
        _errorMessage = 'Please enter all 6 digits of the verification code.';
      });
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isVerifying = true;
      _errorMessage = null;
    });

    try {
      final result = await _repository.verifyResetOtp(
        email: widget.email,
        otp: otp,
      );
      if (!mounted) return;
      setState(() => _isVerifying = false);

      final resetEmail = await Navigator.of(context).push<String>(
        MaterialPageRoute(
          builder: (_) => ResetNewPasswordScreen(
            email: result.email,
            resetToken: result.resetToken,
            otp: otp,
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
        _isVerifying = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Connection error. Please try again.';
        _isVerifying = false;
      });
    }
  }

  String _formatCountdown(int seconds) {
    final mins = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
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
                              'STEP 2 OF 3',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1.2,
                                color: FuntaColors.primaryFixedDim,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Verify OTP Code',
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                fontSize: 15,
                                height: 1.47,
                                color: FuntaColors.onSurfaceVariant,
                              ),
                              children: [
                                const TextSpan(
                                  text: 'Enter the 6-digit code sent to ',
                                ),
                                TextSpan(
                                  text: widget.email,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: FuntaColors.onSurface,
                                  ),
                                ),
                                const TextSpan(text: '.'),
                              ],
                            ),
                          ),
                          if (!FuntaApiConfig.useRealApi &&
                              _currentDemoOtp != null &&
                              _currentDemoOtp!.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3F2FC),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: FuntaColors.primaryContainer
                                      .withValues(alpha: 0.28),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.mark_email_read_outlined,
                                    size: 19,
                                    color: FuntaColors.primaryContainer,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Simulated Inbox Code: $_currentDemoOtp',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: FuntaColors.onSurface,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    onPressed: () => _fillOtp(_currentDemoOtp!),
                                    child: const Text(
                                      'Fill',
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
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: List.generate(_otpLength, (index) {
                              final hasFocus = _digitFocusNodes[index].hasFocus;
                              final hasText =
                                  _digitControllers[index].text.isNotEmpty;
                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right: index == _otpLength - 1 ? 0 : 8,
                                  ),
                                  child: AnimatedContainer(
                                    duration:
                                        const Duration(milliseconds: 140),
                                    height: 56,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: hasFocus
                                          ? FuntaColors.surfaceContainerLowest
                                          : FuntaColors.surfaceContainerLow,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: hasFocus || hasText
                                            ? FuntaColors.primaryContainer
                                            : Colors.transparent,
                                        width: 2,
                                      ),
                                    ),
                                    child: TextField(
                                      controller: _digitControllers[index],
                                      focusNode: _digitFocusNodes[index],
                                      keyboardType: TextInputType.number,
                                      textAlign: TextAlign.center,
                                      maxLength: 6,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                      ],
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                        color: FuntaColors.onSurface,
                                      ),
                                      decoration: const InputDecoration(
                                        counterText: '',
                                        border: InputBorder.none,
                                        enabledBorder: InputBorder.none,
                                        focusedBorder: InputBorder.none,
                                        isDense: true,
                                        contentPadding: EdgeInsets.zero,
                                      ),
                                      onChanged: (val) =>
                                          _handleDigitChanged(index, val),
                                      onSubmitted: (_) {
                                        if (_isComplete) _verifyOtp();
                                      },
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                "Didn't receive the code? ",
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: FuntaColors.onSurfaceVariant,
                                ),
                              ),
                              if (_resendSecondsLeft > 0)
                                Text(
                                  'Resend in ${_formatCountdown(_resendSecondsLeft)}',
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: FuntaColors.outline,
                                  ),
                                )
                              else
                                TextButton(
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 2,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: _isResending ? null : _resendCode,
                                  child: Text(
                                    _isResending ? 'Sending...' : 'Resend Code',
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: FuntaColors.primaryContainer,
                                    ),
                                  ),
                                ),
                            ],
                          ),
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
                              onPressed: (_isVerifying || !_isComplete)
                                  ? null
                                  : _verifyOtp,
                              child: _isVerifying
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.4,
                                        color: FuntaColors.onPrimary,
                                      ),
                                    )
                                  : const Text(
                                      'Verify Code',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: FuntaColors.onPrimary,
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
        ],
      ),
    );
  }
}
