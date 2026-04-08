// lib/features/auth/screens/register_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/location_data.dart';
import '../../../core/theme/app_theme.dart';
import '../../../widgets/app_button.dart';
import '../providers/auth_provider.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  int _step = 0; // 0: Personal, 1: Location
  bool _obscure = true;
  bool _obscureConfirm = true;

  // Controllers
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  // Location
  String? _country;
  String? _state;
  String? _city;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_country == null || _state == null || _city == null) {
      _showError('Please select country, state and city');
      return;
    }

    final success = await ref.read(authNotifierProvider.notifier).signUp(
          email: _emailCtrl.text.trim(),
          password: _passwordCtrl.text,
          ownerName: _nameCtrl.text.trim(),
          phoneNumber: _phoneCtrl.text.trim(),
          country: _country,
          state: _state,
          city: _city,
        );

    if (success && mounted) {
      _showSuccess();
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSuccess() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('🎉 Account Created!',
            style: TextStyle(color: AppColors.textPrimary)),
        content: const Text(
          'Your account has been created successfully. Please sign in.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.go('/login');
            },
            child: const Text('Sign In', style: TextStyle(color: AppColors.gold)),
          ),
        ],
      ),
    );
  }

  Widget _buildStep0() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Full Name *'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _nameCtrl,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: const InputDecoration(
            hintText: 'Your full name',
            prefixIcon: Icon(Icons.person_outline,
                color: AppColors.textMuted, size: 18),
          ),
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Required' : null,
        ),
        const SizedBox(height: 16),
        _label('Email Address *'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _emailCtrl,
          keyboardType: TextInputType.emailAddress,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: const InputDecoration(
            hintText: 'you@example.com',
            prefixIcon:
                Icon(Icons.email_outlined, color: AppColors.textMuted, size: 18),
          ),
          validator: (v) {
            if (v == null || v.isEmpty) return 'Required';
            if (!v.contains('@')) return 'Invalid email';
            return null;
          },
        ),
        const SizedBox(height: 16),
        _label('Phone Number'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _phoneCtrl,
          keyboardType: TextInputType.phone,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: const InputDecoration(
            hintText: '+91 98765 43210',
            prefixIcon:
                Icon(Icons.phone_outlined, color: AppColors.textMuted, size: 18),
          ),
        ),
        const SizedBox(height: 16),
        _label('Password *'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _passwordCtrl,
          obscureText: _obscure,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Min 8 characters',
            prefixIcon: const Icon(Icons.lock_outline,
                color: AppColors.textMuted, size: 18),
            suffixIcon: IconButton(
              icon: Icon(_obscure
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
                  color: AppColors.textMuted, size: 18),
              onPressed: () => setState(() => _obscure = !_obscure),
            ),
          ),
          validator: (v) {
            if (v == null || v.isEmpty) return 'Required';
            if (v.length < 8) return 'Min 8 characters';
            return null;
          },
        ),
        const SizedBox(height: 16),
        _label('Confirm Password *'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _confirmCtrl,
          obscureText: _obscureConfirm,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Repeat your password',
            prefixIcon: const Icon(Icons.lock_outline,
                color: AppColors.textMuted, size: 18),
            suffixIcon: IconButton(
              icon: Icon(_obscureConfirm
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
                  color: AppColors.textMuted, size: 18),
              onPressed: () =>
                  setState(() => _obscureConfirm = !_obscureConfirm),
            ),
          ),
          validator: (v) {
            if (v == null || v.isEmpty) return 'Required';
            if (v != _passwordCtrl.text) return 'Passwords do not match';
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildStep1() {
    final states = _country != null ? getStates(_country!) : <String>[];
    final cities =
        (_country != null && _state != null) ? getCities(_country!, _state!) : <String>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Country *'),
        const SizedBox(height: 6),
        _dropdown(
          value: _country,
          hint: 'Select country',
          items: getCountries(),
          onChanged: (v) => setState(() {
            _country = v;
            _state = null;
            _city = null;
          }),
        ),
        const SizedBox(height: 16),
        _label('State *'),
        const SizedBox(height: 6),
        _dropdown(
          value: _state,
          hint: _country == null ? 'Select country first' : 'Select state',
          items: states,
          onChanged: _country == null
              ? null
              : (v) => setState(() {
                    _state = v;
                    _city = null;
                  }),
        ),
        const SizedBox(height: 16),
        _label('City *'),
        const SizedBox(height: 6),
        _dropdown(
          value: _city,
          hint: _state == null ? 'Select state first' : 'Select city',
          items: cities,
          onChanged:
              _state == null ? null : (v) => setState(() => _city = v),
        ),
        const SizedBox(height: 4),
        Text(
          'Hotels near your city will be shown on home screen',
          style: GoogleFonts.dmSans(
            fontSize: 12,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _dropdown({
    required String? value,
    required String hint,
    required List<String> items,
    required void Function(String?)? onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: Text(hint,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 14)),
          isExpanded: true,
          dropdownColor: AppColors.surface2,
          icon: const Icon(Icons.keyboard_arrow_down,
              color: AppColors.textMuted),
          items: items
              .map((s) => DropdownMenuItem(
                    value: s,
                    child: Text(s,
                        style: const TextStyle(
                            color: AppColors.textPrimary, fontSize: 14)),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            children: [
              // Header
              Row(
                children: [
                  if (_step > 0)
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios,
                          color: AppColors.textPrimary, size: 18),
                      onPressed: () => setState(() => _step--),
                    ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.goldDim,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: AppColors.gold.withOpacity(0.3)),
                    ),
                    child: Text(
                      'Step ${_step + 1} of 2',
                      style: const TextStyle(
                          color: AppColors.gold,
                          fontSize: 12,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Title
              Text(
                _step == 0 ? 'Create Account' : 'Your Location',
                style: GoogleFonts.syne(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _step == 0
                    ? 'Fill in your personal details'
                    : 'Help us show nearby hotels',
                style: GoogleFonts.dmSans(
                    fontSize: 14, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 28),

              // Error
              if (authState.hasError)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.redDim,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.red.withOpacity(0.3)),
                  ),
                  child: Text(
                    authState.error.toString(),
                    style: const TextStyle(color: AppColors.red, fontSize: 13),
                  ),
                ),

              // Form card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Form(
                  key: _formKey,
                  child: _step == 0 ? _buildStep0() : _buildStep1(),
                ),
              ),

              const SizedBox(height: 20),

              // Navigation buttons
              if (_step == 0)
                AppButton(
                  label: 'Continue →',
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      setState(() => _step = 1);
                    }
                  },
                )
              else
                AppButton(
                  label: 'Create Account',
                  isLoading: authState.isLoading,
                  onPressed: _submit,
                ),

              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Already have an account? ',
                    style: GoogleFonts.dmSans(
                        color: AppColors.textSecondary, fontSize: 14),
                  ),
                  GestureDetector(
                    onTap: () => context.go('/login'),
                    child: Text(
                      'Sign In',
                      style: GoogleFonts.dmSans(
                        color: AppColors.gold,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
          letterSpacing: 1.0,
        ),
      );
}
