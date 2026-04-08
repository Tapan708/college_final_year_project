// lib/features/hotels/repositories/hotels_repository.dart

import '../../../models/hotel_model.dart';
import '../../../services/supabase_service.dart';

class HotelsRepository {
  final _client = SupabaseService.client;

  /// Load hotels filtered by user's city/state with their active packages
  Future<List<HotelModel>> fetchHotelsForUser({
    String? city,
    String? state,
    String? country,
  }) async {
    var query = _client
        .from('hotels')
        .select('''
          *,
          packages!packages_hotel_id_fkey(
            *,
            package_images(*)
          )
        ''')
        .eq('is_active', true);

    if (city != null && city.isNotEmpty) {
      query = query.eq('city', city);
    } else if (state != null && state.isNotEmpty) {
      query = query.eq('state', state);
    }

    final data = await query.order('created_at', ascending: false);
    return (data as List)
        .map((h) => HotelModel.fromMap(h as Map<String, dynamic>))
        .toList();
  }

  /// Fetch single hotel with all packages
  Future<HotelModel?> fetchHotelById(String hotelId) async {
    final data = await _client
        .from('hotels')
        .select('''
          *,
          packages!packages_hotel_id_fkey(
            *,
            package_images(*)
          )
        ''')
        .eq('id', hotelId)
        .single();
    return HotelModel.fromMap(data);
  }

  /// Fetch single package with images and hotel info
  Future<PackageModel?> fetchPackageById(String packageId) async {
    final data = await _client
        .from('packages')
        .select('''
          *,
          package_images(*),
          hotels(*)
        ''')
        .eq('id', packageId)
        .eq('is_active', true)
        .single();
    return PackageModel.fromMap(data);
  }

  /// Fetch packages from same hotel (for "Other packages" section)
  Future<List<PackageModel>> fetchPackagesByHotel(
      String hotelId, String excludePackageId) async {
    final data = await _client
        .from('packages')
        .select('*, package_images(*)')
        .eq('hotel_id', hotelId)
        .eq('is_active', true)
        .neq('id', excludePackageId)
        .limit(5);
    return (data as List)
        .map((p) => PackageModel.fromMap(p as Map<String, dynamic>))
        .toList();
  }

  /// Search hotels and packages
  Future<List<PackageModel>> searchPackages(String query) async {
    if (query.trim().isEmpty) return [];

    // Search by package name
    final byPackage = await _client
        .from('packages')
        .select('*, package_images(*), hotels(*)')
        .eq('is_active', true)
        .ilike('package_name', '%$query%');

    // Search by hotel name
    final byHotel = await _client
        .from('packages')
        .select('*, package_images(*), hotels!inner(*)')
        .eq('is_active', true)
        .ilike('hotels.hotel_name', '%$query%');

    // Search by city
    final byCity = await _client
        .from('packages')
        .select('*, package_images(*), hotels!inner(*)')
        .eq('is_active', true)
        .ilike('hotels.city', '%$query%');

    final all = <String, PackageModel>{};
    for (final row in [
      ...(byPackage as List),
      ...(byHotel as List),
      ...(byCity as List)
    ]) {
      final pkg = PackageModel.fromMap(row as Map<String, dynamic>);
      all[pkg.id] = pkg;
    }

    return all.values.toList();
  }
}
