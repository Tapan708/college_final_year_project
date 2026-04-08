// lib/features/bookings/providers/bookings_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/bookings_repository.dart';
import '../../payments/repositories/payments_repository.dart';
import '../../../models/booking_model.dart';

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

// State for booking flow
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
  }) {
    return BookingState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      createdBooking: createdBooking ?? this.createdBooking,
    );
  }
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
  }) async {
    try {
      await _paymentsRepo.createPaymentRecord(
        bookingId: bookingId,
        adminId: adminId,
        hotelId: hotelId,
        amount: amount,
        stripePaymentIntentId: stripePaymentIntentId,
        paymentType: 'advance',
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

  void reset() => state = const BookingState();
}

final bookingNotifierProvider =
    StateNotifierProvider<BookingNotifier, BookingState>((ref) {
  return BookingNotifier(
    ref.read(bookingsRepositoryProvider),
    ref.read(paymentsRepositoryProvider),
  );
});
