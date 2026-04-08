// lib/features/auth/repositories/auth_repository.dart

import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../services/supabase_service.dart';
import '../../../models/profile_model.dart';

class AuthRepository {
  final _client = SupabaseService.client;

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String ownerName,
    required String? phoneNumber,
    required String? country,
    required String? state,
    required String? city,
  }) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
      data: {
        'owner_name': ownerName,
        'role': 'user',
        'phone_number': phoneNumber,
      },
    );

    if (response.user != null) {
      // Upsert profile with additional location fields
      await _client.from('profiles').upsert({
        'id': response.user!.id,
        'owner_name': ownerName,
        'email': email,
        'phone_number': phoneNumber,
        'role': 'user',
        'country': country,
        'state': state,
        'city': city,
      });
    }

    return response;
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<ProfileModel?> getCurrentProfile() async {
    final uid = SupabaseService.currentUserId;
    if (uid == null) return null;

    final data = await _client
        .from('profiles')
        .select()
        .eq('id', uid)
        .single();

    return ProfileModel.fromMap(data);
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    final uid = SupabaseService.currentUserId;
    if (uid == null) return;

    await _client.from('profiles').update(data).eq('id', uid);
  }

  Future<void> updatePassword(String newPassword) async {
    await _client.auth.updateUser(UserAttributes(password: newPassword));
  }
}
