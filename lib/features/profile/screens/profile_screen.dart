// lib/features/profile/screens/profile_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/location_data.dart';
import '../../../core/theme/app_theme.dart';
import '../../../widgets/app_button.dart';
import '../../auth/providers/auth_provider.dart';
import '../../auth/repositories/auth_repository.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  bool _isLoading = false;
  bool _isEditing = false;
  String? _country;
  String? _state;
  String? _city;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _loadProfile(profile) {
    _nameCtrl.text = profile?.ownerName ?? '';
    _phoneCtrl.text = profile?.phoneNumber ?? '';
    _country = profile?.country;
    _state = profile?.state;
    _city = profile?.city;
  }

  Future<void> _saveProfile() async {
    setState(() => _isLoading = true);
    try {
      final repo = ref.read(authRepositoryProvider);
      await repo.updateProfile({
        'owner_name': _nameCtrl.text.trim(),
        'phone_number': _phoneCtrl.text.trim(),
        'country': _country,
        'state': _state,
        'city': _city,
      });
      ref.invalidate(currentProfileProvider);
      setState(() => _isEditing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated!'),
            backgroundColor: AppColors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Sign Out', style: GoogleFonts.syne(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
        content: Text('Are you sure you want to sign out?',
            style: GoogleFonts.dmSans(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sign Out', style: TextStyle(color: AppColors.red)),
          ),
        ],
      ),
    );
    
    if (confirm == true && mounted) {
      await ref.read(authNotifierProvider.notifier).signOut();
      if (mounted) {
        context.go('/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(currentProfileProvider);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text('My Profile',
            style: GoogleFonts.syne(fontWeight: FontWeight.w700, fontSize: 18)),
        automaticallyImplyLeading: false,
        actions: [
          if (!_isEditing)
            TextButton(
              onPressed: () => setState(() => _isEditing = true),
              child: Text('Edit',
                  style: GoogleFonts.syne(color: AppColors.gold, fontWeight: FontWeight.w600)),
            )
          else
            TextButton(
              onPressed: () => setState(() => _isEditing = false),
              child: const Text('Cancel',
                  style: TextStyle(color: AppColors.textSecondary)),
            ),
        ],
      ),
      body: profileAsync.when(
        data: (profile) {
          if (profile != null && _nameCtrl.text.isEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) => _loadProfile(profile));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Avatar
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.gold, AppColors.goldLight],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: AppColors.goldGlow, blurRadius: 24)],
                        ),
                        child: Center(
                          child: Text(
                            profile?.ownerName.isNotEmpty == true
                                ? profile!.ownerName[0].toUpperCase()
                                : '?',
                            style: GoogleFonts.syne(
                              fontSize: 36,
                              fontWeight: FontWeight.w800,
                              color: AppColors.bg,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        profile?.ownerName ?? 'User',
                        style: GoogleFonts.syne(
                            fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        profile?.email ?? '',
                        style: GoogleFonts.dmSans(color: AppColors.textSecondary, fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.goldDim,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.gold.withOpacity(0.3)),
                        ),
                        child: Text(
                          'Hotel Guest',
                          style: GoogleFonts.syne(
                              color: AppColors.gold, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // Profile form
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Account Details',
                          style: GoogleFonts.syne(
                              fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                      const SizedBox(height: 16),
                      _field('Full Name', _nameCtrl, Icons.person_outline, enabled: _isEditing),
                      const SizedBox(height: 14),
                      _field('Email', TextEditingController(text: profile?.email ?? ''),
                          Icons.email_outlined, enabled: false, opacity: 0.6),
                      const SizedBox(height: 14),
                      _field('Phone Number', _phoneCtrl, Icons.phone_outlined, enabled: _isEditing),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Location
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Location',
                          style: GoogleFonts.syne(
                              fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                      const SizedBox(height: 4),
                      Text('Hotels matching your location are shown on home',
                          style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.textMuted)),
                      const SizedBox(height: 16),
                      if (!_isEditing)
                        _locationDisplay(profile?.country, profile?.state, profile?.city)
                      else
                        _locationDropdowns(),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                if (_isEditing) ...[
                  AppButton(
                    label: 'Save Changes',
                    isLoading: _isLoading,
                    onPressed: _saveProfile,
                  ),
                  const SizedBox(height: 12),
                ],

                // Sign out
                AppButton(
                  label: '🚪  Sign Out',
                  isSecondary: true,
                  onPressed: _logout,
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
        loading: () => const Center(
            child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(AppColors.gold))),
        error: (e, _) => Center(child: Text('Error: $e', style: const TextStyle(color: AppColors.red))),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, IconData icon,
      {bool enabled = true, double opacity = 1.0}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(),
            style: const TextStyle(
                fontSize: 10, fontWeight: FontWeight.w600,
                color: AppColors.textSecondary, letterSpacing: 1.0)),
        const SizedBox(height: 6),
        Opacity(
          opacity: opacity,
          child: TextFormField(
            controller: ctrl,
            enabled: enabled,
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: AppColors.textMuted, size: 18),
            ),
          ),
        ),
      ],
    );
  }

  Widget _locationDisplay(String? country, String? state, String? city) {
    if (country == null && state == null && city == null) {
      return Text('No location set. Tap Edit to add your location.',
          style: GoogleFonts.dmSans(color: AppColors.textMuted, fontSize: 13));
    }
    return Row(children: [
      const Icon(Icons.location_on_outlined, color: AppColors.gold, size: 18),
      const SizedBox(width: 8),
      Text(
        [city, state, country].where((v) => v != null).join(', '),
        style: GoogleFonts.dmSans(color: AppColors.textSecondary, fontSize: 14),
      ),
    ]);
  }

  Widget _locationDropdowns() {
    final states = _country != null ? getStates(_country!) : <String>[];
    final cities = (_country != null && _state != null) ? getCities(_country!, _state!) : <String>[];

    return Column(children: [
      _dropdown('Country', _country, getCountries(), (v) {
        setState(() { _country = v; _state = null; _city = null; });
      }),
      const SizedBox(height: 10),
      _dropdown('State', _state, states, _country == null ? null : (v) {
        setState(() { _state = v; _city = null; });
      }),
      const SizedBox(height: 10),
      _dropdown('City', _city, cities, _state == null ? null : (v) {
        setState(() => _city = v);
      }),
    ]);
  }

  Widget _dropdown(String label, String? value, List<String> items,
      void Function(String?)? onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(),
            style: const TextStyle(
                fontSize: 10, fontWeight: FontWeight.w600,
                color: AppColors.textSecondary, letterSpacing: 1.0)),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface2,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              hint: Text('Select $label',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 14)),
              isExpanded: true,
              dropdownColor: AppColors.surface2,
              icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.textMuted),
              items: items.map((s) => DropdownMenuItem(
                value: s,
                child: Text(s, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14)),
              )).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
