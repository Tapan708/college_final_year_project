// lib/features/payments/repositories/payments_repository.dart

import '../../../models/booking_model.dart';
import '../../../services/supabase_service.dart';

class PaymentsRepository {
  final _client = SupabaseService.client;

  Future<void> createPaymentRecord({
    required String bookingId,
    required String adminId,
    required String hotelId,
    required double amount,
    required String stripePaymentIntentId,
    required String paymentType,
    String? customerName,
    String? customerPhone,
  }) async {
    final userId = SupabaseService.currentUserId!;

    await _client.from('payments').insert({
      'booking_id': bookingId,
      'user_id': userId,
      'admin_id': adminId,
      'hotel_id': hotelId,
      'stripe_payment_intent_id': stripePaymentIntentId,
      'payment_amount': amount,
      'currency': 'INR',
      'payment_type': paymentType,
      'payment_status': 'completed',
      'payment_method': 'card',
      'customer_name': customerName,
      'customer_phone': customerPhone,
    });
  }

  Future<List<PaymentModel>> fetchUserPayments() async {
    final userId = SupabaseService.currentUserId!;

    final data = await _client.from('payments').select('''
          *,
          hotels(hotel_name),
          bookings(start_date, end_date, packages(package_name))
        ''').eq('user_id', userId).order('created_at', ascending: false);

    return (data as List)
        .map((p) => PaymentModel.fromMap(p as Map<String, dynamic>))
        .toList();
  }
}
