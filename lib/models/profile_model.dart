// lib/models/profile_model.dart

class ProfileModel {
  final String id;
  final String ownerName;
  final String email;
  final String? phoneNumber;
  final String role;
  final String? country;
  final String? state;
  final String? city;
  final DateTime createdAt;

  ProfileModel({
    required this.id,
    required this.ownerName,
    required this.email,
    this.phoneNumber,
    required this.role,
    this.country,
    this.state,
    this.city,
    required this.createdAt,
  });

  factory ProfileModel.fromMap(Map<String, dynamic> map) {
    return ProfileModel(
      id: map['id'] ?? '',
      ownerName: map['owner_name'] ?? '',
      email: map['email'] ?? '',
      phoneNumber: map['phone_number'],
      role: map['role'] ?? 'user',
      country: map['country'],
      state: map['state'],
      city: map['city'],
      createdAt: DateTime.tryParse(map['created_at'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'owner_name': ownerName,
      'email': email,
      'phone_number': phoneNumber,
      'role': role,
      'country': country,
      'state': state,
      'city': city,
    };
  }

  ProfileModel copyWith({
    String? ownerName,
    String? phoneNumber,
    String? country,
    String? state,
    String? city,
  }) {
    return ProfileModel(
      id: id,
      ownerName: ownerName ?? this.ownerName,
      email: email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      role: role,
      country: country ?? this.country,
      state: state ?? this.state,
      city: city ?? this.city,
      createdAt: createdAt,
    );
  }
}
