import 'package:material_ui/material_ui.dart';
import '../repositories/auth_trip_repository.dart';
import '../theme/funta_theme.dart';

class ResetNewPasswordScreen extends StatefulWidget {
  final String email;
  final String resetToken;
  final String? otp;
  final AuthTripRepository? repository;

  const ResetNewPasswordScreen({
    super.key,
    required this.email,
    required this.resetToken,
    this.otp,
    this.repository,
  });

  @override
  State<ResetNewPasswordScreen> createState() => _ResetNewPasswordScreenState();
}

class _ResetNewPasswordScreenState extends State<ResetNewPasswordScreen>
    with SingleTickerProviderStateMixin {
  static const Color _kInverseSurface = Color(0xFF2F2F42);
  static const String _kHeroAsset = 'assets/images/onboard_4.jpg';

  final _formKey = GlobalKey<FormState>();
  final _newPasswordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  final _newPasswordFocus = FocusNode();
  final _confirmPasswordFocus = FocusNode();

  late final AnimationController _sheetController;
  late final Animation<Offset> _sheetSlide;
  late final Animation<double> _sheetFade;

  bool _newFocused = false;
  bool _confirmFocused = false;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isSaving = false;
  String? _errorMessage;

  AuthTripRepository get _repository =>
      widget.repository ?? AuthTripRepository.instance;

  bool get _hasMinLength => _newPasswordCtrl.text.length >= 6;

  bool get _passwordsMatch =>
      _newPasswordCtrl.text.isNotEmpty &&
      _newPasswordCtrl.text == _confirmPasswordCtrl.text;

  @override
  void initState() {
    super.initState();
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

    _newPasswordFocus.addListener(() {
      if (mounted) setState(() => _newFocused = _newPasswordFocus.hasFocus);
    });
    _confirmPasswordFocus.addListener(() {
      if (mounted) {
        setState(() => _confirmFocused = _confirmPasswordFocus.hasFocus);
      }
    });
    _newPasswordCtrl.addListener(() {
      if (mounted) setState(() {});
    });
    _confirmPasswordCtrl.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _sheetController.dispose();
    _newPasswordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    _newPasswordFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      await _repository.resetPassword(
        email: widget.email,
        newPassword: _newPasswordCtrl.text,
        resetToken: widget.resetToken,
        otp: widget.otp,
      );
      if (!mounted) return;
      setState(() => _isSaving = false);

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          backgroundColor: FuntaColors.surfaceContainerLowest,
          title: const Column(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: Color(0xFFEEECFB),
                child: Icon(
                  Icons.check_rounded,
                  size: 28,
                  color: FuntaColors.primaryContainer,
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Password Updated',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: FuntaColors.onSurface,
                ),
              ),
            ],
          ),
          content: Text(
            'Your password for ${widget.email} has been updated. Please log in with your new password.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              height: 1.45,
              color: FuntaColors.onSurfaceVariant,
            ),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            SizedBox(
              width: double.infinity,
              height: 46,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: FuntaColors.primaryContainer,
                  shape: const StadiumBorder(),
                ),
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text(
                  'Log In Now',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: FuntaColors.onPrimary,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pop(widget.email);
    } on AuthTripApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isSaving = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Connection error. Please try again.';
        _isSaving = false;
      });
    }
  }

  Widget _buildPasswordShell({
    required bool isFocused,
    required Widget field,
    required Widget trailing,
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
          const Icon(
            Icons.lock_outline,
            size: 20,
            color: FuntaColors.outline,
          ),
          const SizedBox(width: 12),
          Expanded(child: field),
          const SizedBox(width: 8),
          trailing,
        ],
      ),
    );
  }

  Widget _buildRuleRow({required bool satisfied, required String label}) {
    return Row(
      children: [
        Icon(
          satisfied
              ? Icons.check_circle_rounded
              : Icons.radio_button_unchecked_rounded,
          size: 16,
          color: satisfied
              ? FuntaColors.primaryContainer
              : FuntaColors.outline,
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: satisfied ? FontWeight.w600 : FontWeight.w400,
            color: satisfied
                ? FuntaColors.onSurface
                : FuntaColors.onSurfaceVariant,
          ),
        ),
      ],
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
                              'STEP 3 OF 3',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1.2,
                                color: FuntaColors.primaryFixedDim,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Set New Password',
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
                            Text(
                              'Create a new password for ${widget.email}.',
                              style: const TextStyle(
                                fontSize: 15,
                                height: 1.47,
                                color: FuntaColors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 24),
                            _buildPasswordShell(
                              isFocused: _newFocused,
                              field: TextFormField(
                                controller: _newPasswordCtrl,
                                focusNode: _newPasswordFocus,
                                obscureText: _obscureNew,
                                textInputAction: TextInputAction.next,
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: FuntaColors.onSurface,
                                ),
                                decoration: const InputDecoration(
                                  hintText: 'Enter new password',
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
                                onPressed: () => setState(
                                    () => _obscureNew = !_obscureNew),
                                icon: Icon(
                                  _obscureNew
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 20,
                                  color: _newFocused
                                      ? FuntaColors.primaryContainer
                                      : FuntaColors.outline,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildPasswordShell(
                              isFocused: _confirmFocused,
                              field: TextFormField(
                                controller: _confirmPasswordCtrl,
                                focusNode: _confirmPasswordFocus,
                                obscureText: _obscureConfirm,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _submit(),
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: FuntaColors.onSurface,
                                ),
                                decoration: const InputDecoration(
                                  hintText: 'Confirm new password',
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
                                  if (val == null || val.isEmpty) {
                                    return 'Please confirm your password';
                                  }
                                  if (val != _newPasswordCtrl.text) {
                                    return 'Passwords do not match';
                                  }
                                  return null;
                                },
                              ),
                              trailing: IconButton(
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 28,
                                  minHeight: 28,
                                ),
                                onPressed: () => setState(
                                    () => _obscureConfirm = !_obscureConfirm),
                                icon: Icon(
                                  _obscureConfirm
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 20,
                                  color: _confirmFocused
                                      ? FuntaColors.primaryContainer
                                      : FuntaColors.outline,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            _buildRuleRow(
                              satisfied: _hasMinLength,
                              label: 'At least 6 characters',
                            ),
                            const SizedBox(height: 6),
                            _buildRuleRow(
                              satisfied: _passwordsMatch,
                              label: 'Passwords match',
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
                                onPressed: _isSaving ? null : _submit,
                                child: _isSaving
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.4,
                                          color: FuntaColors.onPrimary,
                                        ),
                                      )
                                    : const Text(
                                        'Update Password',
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
          ),
        ],
      ),
    );
  }
}
