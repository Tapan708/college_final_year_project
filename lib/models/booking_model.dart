// lib/models/booking_model.dart

class BookingModel {
  final String id;
  final String userId;
  final String hotelId;
  final String packageId;
  final String adminId;
  final DateTime bookingDate;
  final DateTime startDate;
  final DateTime endDate;
  final String bookingStatus;
  final String paymentStatus;
  final double advancePaid;
  final double totalAmount;
  final String? specialRequests;
  final String? customerName;
  final String? customerPhone;
  final DateTime createdAt;

  // Joined fields
  final String? hotelName;
  final String? packageName;
  final String? hotelImageUrl;
  final String? packageImageUrl;
  final String? city;
  final String? state;

  BookingModel({
    required this.id,
    required this.userId,
    required this.hotelId,
    required this.packageId,
    required this.adminId,
    required this.bookingDate,
    required this.startDate,
    required this.endDate,
    required this.bookingStatus,
    required this.paymentStatus,
    required this.advancePaid,
    required this.totalAmount,
    this.specialRequests,
    this.customerName,
    this.customerPhone,
    required this.createdAt,
    this.hotelName,
    this.packageName,
    this.hotelImageUrl,
    this.packageImageUrl,
    this.city,
    this.state,
  });

  factory BookingModel.fromMap(Map<String, dynamic> map) {
    return BookingModel(
      id: map['id'] ?? '',
      userId: map['user_id'] ?? '',
      hotelId: map['hotel_id'] ?? '',
      packageId: map['package_id'] ?? '',
      adminId: map['admin_id'] ?? '',
      bookingDate:
          DateTime.tryParse(map['booking_date'] ?? '') ?? DateTime.now(),
      startDate: DateTime.tryParse(map['start_date'] ?? '') ?? DateTime.now(),
      endDate: DateTime.tryParse(map['end_date'] ?? '') ?? DateTime.now(),
      bookingStatus: map['booking_status'] ?? 'pending',
      paymentStatus: map['payment_status'] ?? 'unpaid',
      advancePaid: double.tryParse(map['advance_paid']?.toString() ?? '0') ?? 0,
      totalAmount: double.tryParse(map['total_amount']?.toString() ?? '0') ?? 0,
      specialRequests: map['special_requests'],
      customerName: map['customer_name'],
      customerPhone: map['customer_phone'],
      createdAt: DateTime.tryParse(map['created_at'] ?? '') ?? DateTime.now(),
      hotelName: map['hotels']?['hotel_name'],
      hotelImageUrl: map['hotels']?['hotel_image_url'],
      city: map['hotels']?['city'],
      state: map['hotels']?['state'],
      packageName: map['packages']?['package_name'],
      packageImageUrl: null,
    );
  }

  int get nightCount => endDate.difference(startDate).inDays;

  double get remainingAmount => totalAmount - advancePaid;

  bool get isUpcoming =>
      startDate.isAfter(DateTime.now()) && bookingStatus != 'cancelled';

  bool get isCompleted =>
      endDate.isBefore(DateTime.now()) || bookingStatus == 'completed';

  bool get isActive =>
      startDate.isBefore(DateTime.now()) &&
      endDate.isAfter(DateTime.now()) &&
      bookingStatus == 'confirmed';
}

// lib/models/payment_model.dart
class PaymentModel {
  final String id;
  final String bookingId;
  final String userId;
  final String adminId;
  final String hotelId;
  final String? stripePaymentIntentId;
  final double paymentAmount;
  final String currency;
  final DateTime paymentDate;
  final String paymentType;
  final String paymentStatus;
  final String? paymentMethod;
  final String? notes;
  final String? customerName;
  final String? customerPhone;
  final DateTime createdAt;

  // Joined
  final String? hotelName;
  final String? packageName;
  final DateTime? bookingStartDate;
  final DateTime? bookingEndDate;

  PaymentModel({
    required this.id,
    required this.bookingId,
    required this.userId,
    required this.adminId,
    required this.hotelId,
    this.stripePaymentIntentId,
    required this.paymentAmount,
    required this.currency,
    required this.paymentDate,
    required this.paymentType,
    required this.paymentStatus,
    this.paymentMethod,
    this.notes,
    this.customerName,
    this.customerPhone,
    required this.createdAt,
    this.hotelName,
    this.packageName,
    this.bookingStartDate,
    this.bookingEndDate,
  });

  factory PaymentModel.fromMap(Map<String, dynamic> map) {
    return PaymentModel(
      id: map['id'] ?? '',
      bookingId: map['booking_id'] ?? '',
      userId: map['user_id'] ?? '',
      adminId: map['admin_id'] ?? '',
      hotelId: map['hotel_id'] ?? '',
      stripePaymentIntentId: map['stripe_payment_intent_id'],
      paymentAmount:
          double.tryParse(map['payment_amount']?.toString() ?? '0') ?? 0,
      currency: map['currency'] ?? 'INR',
      paymentDate:
          DateTime.tryParse(map['payment_date'] ?? '') ?? DateTime.now(),
      paymentType: map['payment_type'] ?? 'advance',
      paymentStatus: map['payment_status'] ?? 'pending',
      paymentMethod: map['payment_method'],
      notes: map['notes'],
      customerName: map['customer_name'],
      customerPhone: map['customer_phone'],
      createdAt: DateTime.tryParse(map['created_at'] ?? '') ?? DateTime.now(),
      hotelName: map['hotels']?['hotel_name'],
      packageName: map['bookings']?['packages']?['package_name'],
      bookingStartDate: DateTime.tryParse(map['bookings']?['start_date'] ?? ''),
      bookingEndDate: DateTime.tryParse(map['bookings']?['end_date'] ?? ''),
    );
  }
}
