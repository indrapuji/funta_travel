import 'package:material_ui/material_ui.dart';
import '../data/destinations_data.dart';
import '../models/user_profile_models.dart';
import '../repositories/profile_favorite_repository.dart';
import '../theme/funta_theme.dart';

class EditProfileScreen extends StatefulWidget {
  final UserProfileData profile;
  final String? authToken;
  final bool isGuest;
  final ValueChanged<UserProfileData> onSave;
  final ProfileFavoriteRepository? repository;

  const EditProfileScreen({
    super.key,
    required this.profile,
    this.authToken,
    this.isGuest = false,
    required this.onSave,
    this.repository,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static final List<String> _interestOptions = funtaDefaultCategories
      .where((c) => c != 'All')
      .toList(growable: false);

  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _homeCityCtrl;
  late final TextEditingController _bioCtrl;
  late Set<String> _selectedInterests;
  String? _errorText;
  bool _isSaving = false;
  bool _redirectedGuest = false;

  ProfileFavoriteRepository get _repository =>
      widget.repository ?? ProfileFavoriteRepository.instance;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.profile.name);
    _emailCtrl = TextEditingController(text: widget.profile.email);
    _phoneCtrl = TextEditingController(text: widget.profile.phone);
    _homeCityCtrl = TextEditingController(text: widget.profile.homeCity);
    _bioCtrl = TextEditingController(text: widget.profile.bio);
    _selectedInterests = Set<String>.from(widget.profile.travelInterests);

    if (widget.isGuest) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _redirectedGuest) return;
        _redirectedGuest = true;
        Navigator.of(context).pushReplacementNamed('/login');
      });
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _homeCityCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  void _toggleInterest(String label) {
    setState(() {
      if (_selectedInterests.contains(label)) {
        _selectedInterests.remove(label);
      } else {
        _selectedInterests.add(label);
      }
    });
  }

  Future<void> _submit() async {
    if (_isSaving) return;
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    if (name.isEmpty) {
      setState(() => _errorText = 'Full name cannot be empty.');
      return;
    }
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _errorText = 'Please enter a valid email address.');
      return;
    }

    final draft = widget.profile.copyWith(
      name: name,
      email: email,
      phone: _phoneCtrl.text.trim(),
      homeCity: _homeCityCtrl.text.trim(),
      bio: _bioCtrl.text.trim(),
      travelInterests: _selectedInterests.toList(),
    );

    final token = widget.authToken;
    if (token != null && token.isNotEmpty) {
      setState(() {
        _isSaving = true;
        _errorText = null;
      });
      try {
        final updated = await _repository.updateProfile(
          token: token,
          profile: draft,
        );
        if (!mounted) return;
        widget.onSave(updated);
        Navigator.of(context).pop();
      } on ProfileApiException catch (e) {
        if (!mounted) return;
        setState(() {
          _errorText = e.message;
          _isSaving = false;
        });
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _errorText = 'Failed to save profile. Please try again.';
          _isSaving = false;
        });
      }
      return;
    }

    setState(() => _errorText = null);
    widget.onSave(draft);
    Navigator.of(context).pop();
  }

  String get _previewInitials {
    final parts = _nameCtrl.text
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'IP';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts[0].substring(0, 1) + parts[1].substring(0, 1)).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    if (widget.isGuest) {
      return const Scaffold(
        backgroundColor: FuntaColors.surfaceSnow,
        body: Center(
          child: CircularProgressIndicator(color: FuntaColors.primaryContainer),
        ),
      );
    }

    return Scaffold(
      backgroundColor: FuntaColors.surfaceSnow,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(
                children: [
                  _CircleBackButton(
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const Expanded(
                    child: Text(
                      'Edit Profile',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                child: Column(
                  children: [
                    Stack(
                      children: [
                        Container(
                          width: 92,
                          height: 92,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                FuntaColors.primaryContainer,
                                FuntaColors.primary,
                              ],
                            ),
                            border: Border.all(
                              color: const Color(0xFFDED9FF),
                              width: 3,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _previewInitials,
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: FuntaColors.primaryContainer,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(
                              Icons.photo_camera_outlined,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Change Profile Photo',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.primaryContainer,
                      ),
                    ),
                    if (_errorText != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF1F2),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFFECDD3)),
                        ),
                        child: Text(
                          _errorText!,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFFBE123C),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: FuntaColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: FuntaColors.surfaceTintHigh),
                        boxShadow: [
                          BoxShadow(
                            color:
                                FuntaColors.onSurface.withValues(alpha: 0.04),
                            blurRadius: 20,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Personal Details',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: FuntaColors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _ProfileInputField(
                            label: 'Full Name',
                            controller: _nameCtrl,
                            onChanged: (_) => setState(() {}),
                          ),
                          const SizedBox(height: 14),
                          _ProfileInputField(
                            label: 'Email Address',
                            controller: _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 14),
                          _ProfileInputField(
                            label: 'Phone Number',
                            controller: _phoneCtrl,
                            keyboardType: TextInputType.phone,
                          ),
                          const SizedBox(height: 14),
                          _ProfileInputField(
                            label: 'Home City',
                            controller: _homeCityCtrl,
                            prefixIcon: Icons.location_on_outlined,
                          ),
                          const SizedBox(height: 14),
                          _ProfileInputField(
                            label: 'Bio',
                            controller: _bioCtrl,
                            maxLines: 3,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: FuntaColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: FuntaColors.surfaceTintHigh),
                        boxShadow: [
                          BoxShadow(
                            color:
                                FuntaColors.onSurface.withValues(alpha: 0.04),
                            blurRadius: 20,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Travel Interests',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: FuntaColors.onSurface,
                                ),
                              ),
                              Text(
                                'Tap to toggle',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: FuntaColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _interestOptions.map((interest) {
                              final active =
                                  _selectedInterests.contains(interest);
                              return InkWell(
                                onTap: () => _toggleInterest(interest),
                                borderRadius: BorderRadius.circular(999),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: active
                                        ? FuntaColors.surfaceContainer
                                        : const Color(0xFFF8F7FF),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: active
                                          ? FuntaColors.primaryBorderSoft
                                          : FuntaColors.surfaceBorder,
                                    ),
                                  ),
                                  child: Text(
                                    interest,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: active
                                          ? FuntaColors.primaryContainer
                                          : FuntaColors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 14 + bottomInset),
              decoration: const BoxDecoration(
                color: FuntaColors.surfaceContainerLowest,
                border: Border(top: BorderSide(color: FuntaColors.surfaceTintHigh)),
              ),
              child: Row(
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(96, 48),
                      backgroundColor: FuntaColors.surfaceSoft,
                      side: const BorderSide(color: FuntaColors.surfaceBorder),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: FuntaColors.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _isSaving ? null : _submit,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        backgroundColor: FuntaColors.primaryContainer,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 18,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Save Changes',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleBackButton extends StatelessWidget {
  final VoidCallback onTap;

  const _CircleBackButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 40,
        height: 40,
        decoration: const BoxDecoration(
          color: Color(0xFFF3F1FF),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.arrow_back_rounded,
          size: 20,
          color: FuntaColors.onSurface,
        ),
      ),
    );
  }
}

class _ProfileInputField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final IconData? prefixIcon;
  final int maxLines;
  final ValueChanged<String>? onChanged;

  const _ProfileInputField({
    required this.label,
    required this.controller,
    this.keyboardType,
    this.prefixIcon,
    this.maxLines = 1,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: FuntaColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          onChanged: onChanged,
          style: const TextStyle(
            fontSize: 14,
            color: FuntaColors.onSurface,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: FuntaColors.surfaceSoft,
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon,
                    size: 18, color: FuntaColors.onSurfaceVariant)
                : null,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: FuntaColors.surfaceBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: FuntaColors.primaryContainer,
                width: 1.4,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
