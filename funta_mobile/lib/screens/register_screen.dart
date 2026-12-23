import 'package:material_ui/material_ui.dart';
import '../network/mock_rest_server.dart';
import '../theme/funta_theme.dart';
import '../widgets/funta_brand_mark.dart';
import '../widgets/funta_buttons.dart';
import '../widgets/funta_text_field.dart';
import '../widgets/social_auth_section.dart';
import 'main_shell_screen.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _verifyPasswordCtrl = TextEditingController();
  bool _agreedTerms = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _verifyPasswordCtrl.dispose();
    super.dispose();
  }

  void _enterHome(String name, {bool isGuest = false}) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => MainShellScreen(
          userName: name,
          isGuest: isGuest,
          authToken: isGuest ? null : MockRestServer.tokenEmptyTrips,
        ),
      ),
      (route) => false,
    );
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_agreedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please agree to the Terms of Service and Privacy Policy.'),
        ),
      );
      return;
    }
    _enterHome(_nameCtrl.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FuntaColors.surfaceContainerLowest,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).maybePop(),
                      child: const FuntaBrandMark(
                        logoSize: 28,
                        logoRadius: 999,
                        fontSize: 22,
                        color: FuntaColors.primaryContainer,
                      ),
                    ),
                    TextButton(
                      onPressed: () => _enterHome('Guest Explorer', isGuest: true),
                      child: const Text(
                        'Skip',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: FuntaColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Create Your Account',
                            style: TextStyle(
                              fontSize: 28,
                              height: 1.2,
                              fontWeight: FontWeight.w800,
                              color: FuntaColors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Start planning smarter trips and make every journey count.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F0FF),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(
                        Icons.location_on,
                        color: FuntaColors.primaryContainer,
                        size: 30,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                FuntaTextField(
                  controller: _nameCtrl,
                  hint: 'Enter your full name',
                  prefixIcon: Icons.person_outline,
                  validator: (val) =>
                      (val == null || val.trim().length < 2) ? 'Enter your full name' : null,
                ),
                const SizedBox(height: 14),
                FuntaTextField(
                  controller: _emailCtrl,
                  hint: 'Enter your email address',
                  prefixIcon: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                  validator: (val) =>
                      (val == null || !val.contains('@')) ? 'Enter a valid email' : null,
                ),
                const SizedBox(height: 14),
                FuntaTextField(
                  controller: _phoneCtrl,
                  hint: 'Enter your phone number',
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: (val) {
                    final digits = (val ?? '').replaceAll(RegExp(r'\D'), '');
                    return digits.length < 8 ? 'Enter a valid phone number' : null;
                  },
                ),
                const SizedBox(height: 14),
                FuntaTextField(
                  controller: _passwordCtrl,
                  hint: 'Create a password',
                  prefixIcon: Icons.lock_outline,
                  isPassword: true,
                  validator: (val) =>
                      (val == null || val.length < 6) ? 'Minimum 6 characters' : null,
                ),
                const SizedBox(height: 14),
                FuntaTextField(
                  controller: _verifyPasswordCtrl,
                  hint: 'Confirm your password',
                  prefixIcon: Icons.lock_outline,
                  textInputAction: TextInputAction.done,
                  isPassword: true,
                  validator: (val) {
                    if (val == null || val.isEmpty) return 'Please confirm your password';
                    if (val != _passwordCtrl.text) return 'Passwords do not match';
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                Row(
                  children: [
                    Checkbox(
                      value: _agreedTerms,
                      activeColor: FuntaColors.primaryContainer,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      onChanged: (val) => setState(() => _agreedTerms = val ?? false),
                    ),
                    Expanded(
                      child: RichText(
                        text: const TextSpan(
                          style: TextStyle(fontSize: 13, color: FuntaColors.onSurfaceVariant),
                          children: [
                            TextSpan(text: 'I agree to the '),
                            TextSpan(
                              text: 'Terms of Service',
                              style: TextStyle(
                                color: FuntaColors.primaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            TextSpan(text: ' and '),
                            TextSpan(
                              text: 'Privacy Policy',
                              style: TextStyle(
                                color: FuntaColors.primaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            TextSpan(text: '.'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                FuntaPrimaryButton(
                  label: 'Create Account',
                  height: 54,
                  fontWeight: FontWeight.w700,
                  onPressed: _submit,
                ),
                const SizedBox(height: 22),

                FuntaSocialAuthSection(
                  dividerLabel: 'OR SIGN UP WITH',
                  outlined: true,
                  onGoogle: () => _enterHome('Google Traveler'),
                  onApple: () => _enterHome('Apple Traveler'),
                ),
                const SizedBox(height: 22),

                Center(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Already have an account? ',
                            style: TextStyle(color: FuntaColors.onSurfaceVariant, fontSize: 14),
                          ),
                          GestureDetector(
                            onTap: () {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(builder: (_) => const LoginScreen()),
                              );
                            },
                            child: const Text(
                              'Log In',
                              style: TextStyle(
                                color: FuntaColors.primaryContainer,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                      TextButton(
                        onPressed: () => _enterHome('Guest Explorer', isGuest: true),
                        child: const Text(
                          'Continue as Guest Explorer',
                          style: TextStyle(color: FuntaColors.onSurfaceVariant, fontSize: 13),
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
    );
  }
}
