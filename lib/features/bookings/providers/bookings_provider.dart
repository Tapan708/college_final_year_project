// lib/features/bookings/providers/bookings_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/bookings_repository.dart';
import '../../payments/repositories/payments_repository.dart';
import '../../../models/booking_model.dart';
// import '../../../models/payment_model.dart';

final bookingsRepositoryProvider = Provider<BookingsRepository>((ref) {
  return BookingsRepository();
});

final paymentsRepositoryProvider = Provider<PaymentsRepository>((ref) {
  return PaymentsRepository();
});

final userBookingsProvider = FutureProvider<List<BookingModel>>((ref) async {
  final repo = ref.read(bookingsRepositoryProvider);
  return repo.fetchUserBookings();
});

final userPaymentsProvider = FutureProvider<List<PaymentModel>>((ref) async {
  final repo = ref.read(paymentsRepositoryProvider);
  return repo.fetchUserPayments();
});

class BookingState {
  final bool isLoading;
  final String? error;
  final BookingModel? createdBooking;

  const BookingState({
    this.isLoading = false,
    this.error,
    this.createdBooking,
  });

  BookingState copyWith({
    bool? isLoading,
    String? error,
    BookingModel? createdBooking,
  }) =>
      BookingState(
        isLoading: isLoading ?? this.isLoading,
        error: error,
        createdBooking: createdBooking ?? this.createdBooking,
      );
}

class BookingNotifier extends StateNotifier<BookingState> {
  BookingNotifier(this._bookingsRepo, this._paymentsRepo)
      : super(const BookingState());

  final BookingsRepository _bookingsRepo;
  final PaymentsRepository _paymentsRepo;

  Future<BookingModel?> createBooking({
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
    state = state.copyWith(isLoading: true, error: null);
    try {
      final booking = await _bookingsRepo.createBooking(
        hotelId: hotelId,
        packageId: packageId,
        adminId: adminId,
        startDate: startDate,
        endDate: endDate,
        totalAmount: totalAmount,
        advancePaid: advancePaid,
        specialRequests: specialRequests,
        customerName: customerName,
        customerPhone: customerPhone,
      );
      state = state.copyWith(isLoading: false, createdBooking: booking);
      return booking;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return null;
    }
  }

  Future<bool> recordPayment({
    required String bookingId,
    required String adminId,
    required String hotelId,
    required double amount,
    required String stripePaymentIntentId,
    String? customerName,
    String? customerPhone,
  }) async {
    try {
      await _paymentsRepo.createPaymentRecord(
        bookingId: bookingId,
        adminId: adminId,
        hotelId: hotelId,
        amount: amount,
        stripePaymentIntentId: stripePaymentIntentId,
        paymentType: 'advance',
        customerName: customerName,
        customerPhone: customerPhone,
      );
      await _bookingsRepo.updateBookingAfterPayment(
        bookingId: bookingId,
        advancePaid: amount,
      );
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  // ── Called from my_bookings_screen when user taps Cancel ──
  // Sets booking_status = 'cancelled', payment_status unchanged (0% refund)
  Future<bool> cancelBooking(String bookingId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _bookingsRepo.cancelBooking(bookingId);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<void> deletePendingBooking(String bookingId) async {
    await _bookingsRepo.deletePendingBooking(bookingId);
  }

  void reset() => state = const BookingState();
}

final bookingNotifierProvider =
    StateNotifierProvider<BookingNotifier, BookingState>((ref) {
  return BookingNotifier(
    ref.read(bookingsRepositoryProvider),
    ref.read(paymentsRepositoryProvider),
  );
});
