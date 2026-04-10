// lib/features/bookings/screens/booking_summary_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hotel/models/booking_model.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/hotel_model.dart';
import '../../../widgets/app_button.dart';
import '../../../services/stripe_service.dart';
import '../../../services/supabase_service.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/bookings_provider.dart';

class BookingSummaryScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> data;
  const BookingSummaryScreen({super.key, required this.data});

  @override
  ConsumerState<BookingSummaryScreen> createState() =>
      _BookingSummaryScreenState();
}

class _BookingSummaryScreenState extends ConsumerState<BookingSummaryScreen> {
  bool _isProcessing = false;

  PackageModel get _pkg => widget.data['package'] as PackageModel;
  DateTime get _startDate => widget.data['startDate'] as DateTime;
  DateTime get _endDate => widget.data['endDate'] as DateTime;
  int get _nights => widget.data['nights'] as int;
  double get _totalAmount => (widget.data['totalAmount'] as num).toDouble();
  double get _advancePaid => (widget.data['advancePaid'] as num).toDouble();
  String get _specialRequests =>
      widget.data['specialRequests'] as String? ?? '';

  Future<void> _proceedToPayment() async {
    setState(() => _isProcessing = true);

    BookingModel? booking;
    String? paymentIntentId;

    try {
      // Get current user profile for customer details
      final profile = await ref.read(currentProfileProvider.future);
      final customerName = profile?.ownerName;
      final customerPhone = profile?.phoneNumber;

      // 1. Create booking in Supabase first (status: pending, payment: unpaid)
      booking = await ref.read(bookingNotifierProvider.notifier).createBooking(
            hotelId: _pkg.hotelId,
            packageId: _pkg.id,
            adminId: _pkg.adminId,
            startDate: _startDate,
            endDate: _endDate,
            totalAmount: _totalAmount,
            advancePaid: _advancePaid,
            specialRequests:
                _specialRequests.isNotEmpty ? _specialRequests : null,
            customerName: customerName,
            customerPhone: customerPhone,
          );

      if (booking == null) {
        _showError('Failed to create booking. Please try again.');
        return;
      }

      // 2. Create Stripe Payment Intent
      final userId = SupabaseService.currentUserId!;
      final clientSecret = await StripeService.createPaymentIntentDirect(
        amount: _advancePaid,
        currency: 'INR',
        bookingId: booking.id,
        userId: userId,
      );

      // 3. Initialize Stripe Payment Sheet
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: 'RoomSync',
          style: ThemeMode.dark,
          appearance: const PaymentSheetAppearance(
            colors: PaymentSheetAppearanceColors(
              primary: Color(0xFFD4AF37),
              background: Color(0xFF1A1A1A),
            ),
          ),
          billingDetails: BillingDetails(
            address: Address(
              country: 'IN',
              city: '',
              line1: '',
              line2: '',
              postalCode: '',
              state: ''
            ),
          ),
          allowsDelayedPaymentMethods: false,
        ),
      );

      // 4. Present Payment Sheet to user
      await Stripe.instance.presentPaymentSheet();

      // 5. Payment successful - extract payment intent ID
      paymentIntentId = clientSecret.split('_secret_').first;

      // 6. Record payment & update booking status in database
      final recorded =
          await ref.read(bookingNotifierProvider.notifier).recordPayment(
                bookingId: booking.id,
                adminId: _pkg.adminId,
                hotelId: _pkg.hotelId,
                amount: _advancePaid,
                stripePaymentIntentId: paymentIntentId,
                customerName: customerName,
                customerPhone: customerPhone,
              );

      if (recorded) {
        if (mounted) _showSuccess(booking.id);
      } else {
        _showError(
            'Payment successful but booking update failed. Contact support with booking ID: ${booking.id}');
      }
    } on StripeException catch (e) {
      // Handle Stripe-specific errors
      if (e.error.code == FailureCode.Canceled) {
        _showError('Payment cancelled');
      } else {
        _showError(
            'Payment failed: ${e.error.localizedMessage ?? "Unknown error"}');
      }

      // If booking was created but payment failed, you might want to cancel it
      if (booking != null) {
        // Optionally: Cancel the booking or mark it as failed
        // await ref.read(bookingNotifierProvider.notifier).cancelBooking(booking.id);
      }
    } catch (e) {
      _showError('Error: ${e.toString()}');

      // If booking was created but payment failed
      if (booking != null) {
        // Optionally: Cancel the booking
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSuccess(String bookingId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.greenDim,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.green.withOpacity(0.3)),
              ),
              child: const Center(
                  child: Text('✅', style: TextStyle(fontSize: 36))),
            ),
            const SizedBox(height: 16),
            Text('Booking Confirmed!',
                style: GoogleFonts.syne(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            Text(
              'Your booking at ${_pkg.hotel?.hotelName ?? ''} is confirmed.\nAdvance of ₹${_advancePaid.toStringAsFixed(0)} paid successfully.',
              style: GoogleFonts.dmSans(
                  color: AppColors.textSecondary, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            AppButton(
              label: 'View My Bookings',
              onPressed: () {
                ref.read(bookingNotifierProvider.notifier).reset();
                ref.invalidate(userBookingsProvider);
                Navigator.pop(context);
                context.go('/my-bookings');
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text('Booking Summary',
            style: GoogleFonts.syne(fontWeight: FontWeight.w700, fontSize: 17)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 18),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hotel & Package
            _sectionTitle('Booking Details'),
            const SizedBox(height: 12),
            _infoCard([
              _row('Hotel', _pkg.hotel?.hotelName ?? '—'),
              _row('Package', _pkg.packageName),
              _row('Location',
                  '${_pkg.hotel?.city ?? ''}, ${_pkg.hotel?.state ?? ''}'),
              _row('Address', _pkg.hotel?.fullAddress ?? '—'),
              _row('Check-in Time', _pkg.startTime),
              _row('Check-out Time', _pkg.endTime),
              _row('Max Guests', '${_pkg.sharingCount}'),
            ]),
            const SizedBox(height: 20),

            // Dates
            _sectionTitle('Stay Duration'),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _dateCard('🟢 Check-in', _startDate)),
              const SizedBox(width: 12),
              Expanded(child: _dateCard('🔴 Check-out', _endDate)),
            ]),
            const SizedBox(height: 8),
            Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.goldDim,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$_nights Night${_nights != 1 ? 's' : ''}',
                  style: GoogleFonts.syne(
                      color: AppColors.gold,
                      fontWeight: FontWeight.w700,
                      fontSize: 13),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Pricing
            _sectionTitle('Payment Breakdown'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(children: [
                _payRow(
                    '₹${_pkg.pricePerNight.toStringAsFixed(0)} × $_nights nights',
                    '₹${_totalAmount.toStringAsFixed(0)}'),
                const Divider(color: AppColors.border, height: 20),
                _payRow('Advance to pay now (50%)',
                    '₹${_advancePaid.toStringAsFixed(0)}',
                    highlight: true),
                const SizedBox(height: 8),
                _payRow('Pay at check-in (50%)',
                    '₹${(_totalAmount - _advancePaid).toStringAsFixed(0)}'),
              ]),
            ),
            const SizedBox(height: 16),

            // Cancellation policy
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.redDim,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.red.withOpacity(0.2)),
              ),
              child: Row(children: [
                const Text('⚠️', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Cancellation Policy: Non-refundable. Advance payment will not be returned upon cancellation.',
                    style:
                        GoogleFonts.dmSans(color: AppColors.red, fontSize: 12),
                  ),
                ),
              ]),
            ),

            if (_specialRequests.isNotEmpty) ...[
              const SizedBox(height: 20),
              _sectionTitle('Special Requests'),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  _specialRequests,
                  style: GoogleFonts.dmSans(
                      color: AppColors.textSecondary, fontSize: 13),
                ),
              ),
            ],

            const SizedBox(height: 32),

            // Pay button
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Amount to Pay',
                        style: GoogleFonts.dmSans(
                            color: AppColors.textSecondary, fontSize: 14)),
                    Text(
                      '₹${_advancePaid.toStringAsFixed(0)}',
                      style: GoogleFonts.syne(
                          color: AppColors.gold,
                          fontSize: 22,
                          fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                AppButton(
                  label:
                      '💳  Pay ₹${_advancePaid.toStringAsFixed(0)} (Advance)',
                  isLoading: _isProcessing,
                  onPressed: _proceedToPayment,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.lock_outline,
                        size: 12, color: AppColors.textMuted),
                    const SizedBox(width: 4),
                    Text(
                      'Secured by Stripe · All payments encrypted',
                      style: GoogleFonts.dmSans(
                          color: AppColors.textMuted, fontSize: 11),
                    ),
                  ],
                ),
              ]),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String t) => Text(
        t,
        style: GoogleFonts.syne(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary),
      );

  Widget _infoCard(List<Widget> rows) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(children: rows),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: GoogleFonts.dmSans(
                    color: AppColors.textMuted, fontSize: 12)),
          ),
          Expanded(
            child: Text(value,
                style: GoogleFonts.dmSans(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }

  Widget _dateCard(String label, DateTime date) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style:
                GoogleFonts.dmSans(color: AppColors.textMuted, fontSize: 11)),
        const SizedBox(height: 4),
        Text(
          DateFormat('EEE, dd MMM').format(date),
          style: GoogleFonts.syne(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600),
        ),
        Text(DateFormat('yyyy').format(date),
            style: GoogleFonts.dmSans(
                color: AppColors.textSecondary, fontSize: 11)),
      ]),
    );
  }

  Widget _payRow(String label, String value, {bool highlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(label,
              style: GoogleFonts.dmSans(
                  color: AppColors.textSecondary,
                  fontSize: highlight ? 14 : 13)),
        ),
        Text(value,
            style: GoogleFonts.syne(
              color: highlight ? AppColors.gold : AppColors.textPrimary,
              fontSize: highlight ? 18 : 13,
              fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
            )),
      ],
    );
  }
}
