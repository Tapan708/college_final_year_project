// lib/features/hotels/providers/hotels_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/hotels_repository.dart';
import '../../../models/hotel_model.dart';
import '../../auth/providers/auth_provider.dart';

final hotelsRepositoryProvider = Provider<HotelsRepository>((ref) {
  return HotelsRepository();
});

// Hotels filtered by user's city
final userHotelsProvider = FutureProvider<List<HotelModel>>((ref) async {
  final profile = await ref.watch(currentProfileProvider.future);
  final repo = ref.read(hotelsRepositoryProvider);
  return repo.fetchHotelsForUser(
    city: profile?.city,
    state: profile?.state,
    country: profile?.country,
  );
});

// Package detail
final packageDetailProvider =
    FutureProvider.family<PackageModel?, String>((ref, packageId) async {
  final repo = ref.read(hotelsRepositoryProvider);
  return repo.fetchPackageById(packageId);
});

// Hotel detail
final hotelDetailProvider =
    FutureProvider.family<HotelModel?, String>((ref, hotelId) async {
  final repo = ref.read(hotelsRepositoryProvider);
  return repo.fetchHotelById(hotelId);
});

// Other packages from same hotel
final otherPackagesProvider =
    FutureProvider.family<List<PackageModel>, Map<String, String>>(
        (ref, params) async {
  final repo = ref.read(hotelsRepositoryProvider);
  return repo.fetchPackagesByHotel(
      params['hotelId']!, params['excludePackageId']!);
});

// Search
final searchQueryProvider = StateProvider<String>((ref) => '');

final searchResultsProvider =
    FutureProvider<List<PackageModel>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  if (query.trim().isEmpty) return [];
  final repo = ref.read(hotelsRepositoryProvider);
  return repo.searchPackages(query);
});
