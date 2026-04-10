// lib/features/bookings/repositories/bookings_repository.dart

import '../../../models/booking_model.dart';
import '../../../services/supabase_service.dart';

class BookingsRepository {
  final _client = SupabaseService.client;

  Future<BookingModel> createBooking({
    required String hotelId,
    required String packageId,
    required String adminId,
    required DateTime startDate,
    required DateTime endDate,
    required double totalAmount,
    required double advancePaid,
    String? specialRequests,
    String? customerName,
    String? customerPhone,
  }) async {
    final userId = SupabaseService.currentUserId!;

    final data = await _client
        .from('bookings')
        .insert({
          'user_id': userId,
          'hotel_id': hotelId,
          'package_id': packageId,
          'admin_id': adminId,
          'start_date': startDate.toIso8601String().split('T')[0],
          'end_date': endDate.toIso8601String().split('T')[0],
          'booking_status': 'pending',
          'payment_status': 'unpaid',
          'advance_paid': 0,
          'total_amount': totalAmount,
          'special_requests': specialRequests,
          'customer_name': customerName,
          'customer_phone': customerPhone,
        })
        .select()
        .single();

    return BookingModel.fromMap(data as Map<String, dynamic>);
  }

  Future<void> updateBookingAfterPayment({
    required String bookingId,
    required double advancePaid,
  }) async {
    await _client.from('bookings').update({
      'advance_paid': advancePaid,
      'payment_status': 'advance_paid',
      'booking_status': 'confirmed',
    }).eq('id', bookingId);
  }

  // ── Cancel booking by user — 0% refund, payment_status stays advance_paid ──
  // booking_status → 'cancelled'
  // payment_status stays as-is (advance_paid / unpaid — no refund given)
  // RLS ensures only the booking owner (user_id = auth.uid()) can cancel
  Future<void> cancelBooking(String bookingId) async {
    await _client
        .from('bookings')
        .update({'booking_status': 'cancelled'})
        .eq('id', bookingId)
        .eq('user_id', SupabaseService.currentUserId!); // extra safety
  }

  Future<List<BookingModel>> fetchUserBookings() async {
    final userId = SupabaseService.currentUserId!;

    final data = await _client.from('bookings').select('''
          *,
          hotels(hotel_name, hotel_image_url, city, state),
          packages(package_name)
        ''').eq('user_id', userId).order('created_at', ascending: false);

    return (data as List)
        .map((b) => BookingModel.fromMap(b as Map<String, dynamic>))
        .toList();
  }

  Future<void> deletePendingBooking(String bookingId) async {
    if (bookingId.isEmpty) return;
    try {
      await _client
          .from('bookings')
          .delete()
          .eq('id', bookingId)
          .eq('booking_status', 'pending');
    } catch (_) {}
  }
}
