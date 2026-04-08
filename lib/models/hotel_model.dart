// lib/models/hotel_model.dart

class HotelModel {
  final String id;
  final String adminId;
  final String hotelName;
  final String? hotelImageUrl;
  final String country;
  final String state;
  final String city;
  final String fullAddress;
  final bool isActive;
  final DateTime createdAt;
  final List<PackageModel> packages;

  HotelModel({
    required this.id,
    required this.adminId,
    required this.hotelName,
    this.hotelImageUrl,
    required this.country,
    required this.state,
    required this.city,
    required this.fullAddress,
    required this.isActive,
    required this.createdAt,
    this.packages = const [],
  });

  factory HotelModel.fromMap(Map<String, dynamic> map) {
    final packagesList = (map['packages'] as List?)
            ?.map((p) => PackageModel.fromMap(p as Map<String, dynamic>))
            .toList() ??
        [];
    return HotelModel(
      id: map['id'] ?? '',
      adminId: map['admin_id'] ?? '',
      hotelName: map['hotel_name'] ?? '',
      hotelImageUrl: map['hotel_image_url'],
      country: map['country'] ?? '',
      state: map['state'] ?? '',
      city: map['city'] ?? '',
      fullAddress: map['full_address'] ?? '',
      isActive: map['is_active'] ?? true,
      createdAt: DateTime.tryParse(map['created_at'] ?? '') ?? DateTime.now(),
      packages: packagesList,
    );
  }

  double get startingPrice {
    if (packages.isEmpty) return 0;
    return packages
        .map((p) => p.pricePerNight)
        .reduce((a, b) => a < b ? a : b);
  }
}

// lib/models/package_model.dart
class PackageModel {
  final String id;
  final String hotelId;
  final String adminId;
  final String packageName;
  final String startTime;
  final String endTime;
  final int sharingCount;
  final List<String> facilities;
  final double pricePerNight;
  final bool isActive;
  final DateTime createdAt;
  final List<PackageImageModel> packageImages;
  final HotelModel? hotel;

  PackageModel({
    required this.id,
    required this.hotelId,
    required this.adminId,
    required this.packageName,
    required this.startTime,
    required this.endTime,
    required this.sharingCount,
    required this.facilities,
    required this.pricePerNight,
    required this.isActive,
    required this.createdAt,
    this.packageImages = const [],
    this.hotel,
  });

  factory PackageModel.fromMap(Map<String, dynamic> map) {
    final imagesList = (map['package_images'] as List?)
            ?.map((i) => PackageImageModel.fromMap(i as Map<String, dynamic>))
            .toList() ??
        [];
    final facilitiesRaw = map['facilities'];
    List<String> facs = [];
    if (facilitiesRaw is List) {
      facs = facilitiesRaw.map((e) => e.toString()).toList();
    }
    return PackageModel(
      id: map['id'] ?? '',
      hotelId: map['hotel_id'] ?? '',
      adminId: map['admin_id'] ?? '',
      packageName: map['package_name'] ?? '',
      startTime: map['start_time'] ?? '',
      endTime: map['end_time'] ?? '',
      sharingCount: map['sharing_count'] ?? 1,
      facilities: facs,
      pricePerNight: double.tryParse(map['price_per_night']?.toString() ?? '0') ?? 0,
      isActive: map['is_active'] ?? true,
      createdAt: DateTime.tryParse(map['created_at'] ?? '') ?? DateTime.now(),
      packageImages: imagesList,
      hotel: map['hotels'] != null
          ? HotelModel.fromMap(map['hotels'] as Map<String, dynamic>)
          : null,
    );
  }

  String get firstImageUrl =>
      packageImages.isNotEmpty ? packageImages.first.imageUrl : '';
}

// lib/models/package_image_model.dart
class PackageImageModel {
  final String id;
  final String packageId;
  final String hotelId;
  final String adminId;
  final String imageUrl;
  final int displayOrder;

  PackageImageModel({
    required this.id,
    required this.packageId,
    required this.hotelId,
    required this.adminId,
    required this.imageUrl,
    required this.displayOrder,
  });

  factory PackageImageModel.fromMap(Map<String, dynamic> map) {
    return PackageImageModel(
      id: map['id'] ?? '',
      packageId: map['package_id'] ?? '',
      hotelId: map['hotel_id'] ?? '',
      adminId: map['admin_id'] ?? '',
      imageUrl: map['image_url'] ?? '',
      displayOrder: map['display_order'] ?? 0,
    );
  }
}
