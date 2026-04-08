// lib/features/auth/providers/auth_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../repositories/auth_repository.dart';
import '../../../models/profile_model.dart';
import '../../../services/supabase_service.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

final authStateProvider = StreamProvider<AuthState>((ref) {
  return SupabaseService.authStateChanges;
});

final currentProfileProvider = FutureProvider<ProfileModel?>((ref) async {
  ref.watch(authStateProvider);
  final repo = ref.read(authRepositoryProvider);
  return repo.getCurrentProfile();
});

// Auth notifier for sign in / sign up actions
class AuthNotifier extends StateNotifier<AsyncValue<void>> {
  AuthNotifier(this._repo) : super(const AsyncValue.data(null));

  final AuthRepository _repo;

  Future<bool> signIn({required String email, required String password}) async {
    state = const AsyncValue.loading();
    try {
      final res = await _repo.signIn(email: email, password: password);
      if (res.user == null) {
        state = AsyncValue.error('Invalid credentials', StackTrace.current);
        return false;
      }
      // Check role
      final profile = await _repo.getCurrentProfile();
      if (profile?.role != 'user') {
        await _repo.signOut();
        state = AsyncValue.error(
          'This app is for hotel guests only. Please use the admin website.',
          StackTrace.current,
        );
        return false;
      }
      state = const AsyncValue.data(null);
      return true;
    } on AuthException catch (e) {
      state = AsyncValue.error(e.message, StackTrace.current);
      return false;
    } catch (e) {
      state = AsyncValue.error(e.toString(), StackTrace.current);
      return false;
    }
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String ownerName,
    required String? phoneNumber,
    required String? country,
    required String? state,
    required String? city,
  }) async {
    this.state = const AsyncValue.loading();
    try {
      await _repo.signUp(
        email: email,
        password: password,
        ownerName: ownerName,
        phoneNumber: phoneNumber,
        country: country,
        state: state,
        city: city,
      );
      this.state = const AsyncValue.data(null);
      return true;
    } on AuthException catch (e) {
      this.state = AsyncValue.error(e.message, StackTrace.current);
      return false;
    } catch (e) {
      this.state = AsyncValue.error(e.toString(), StackTrace.current);
      return false;
    }
  }

  Future<void> signOut() async {
    await _repo.signOut();
    state = const AsyncValue.data(null);
  }
}

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<void>>((ref) {
  return AuthNotifier(ref.read(authRepositoryProvider));
});
