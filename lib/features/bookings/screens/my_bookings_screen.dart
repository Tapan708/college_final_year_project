// lib/features/bookings/screens/my_bookings_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/booking_model.dart';
import '../providers/bookings_provider.dart';

class MyBookingsScreen extends ConsumerStatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  ConsumerState<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends ConsumerState<MyBookingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    // 4 tabs: Pending | Upcoming | Active | Previous
    _tabCtrl = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookingsAsync = ref.watch(userBookingsProvider);
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text(
          'My Bookings',
          style: GoogleFonts.syne(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, size: 20),
            onPressed: () => ref.invalidate(userBookingsProvider),
          ),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: AppColors.gold,
          labelColor: AppColors.gold,
          unselectedLabelColor: AppColors.textMuted,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          labelStyle:
              GoogleFonts.syne(fontWeight: FontWeight.w600, fontSize: 13),
          tabs: const [
            Tab(text: 'Pending'),
            Tab(text: 'Upcoming'),
            Tab(text: 'Active'),
            Tab(text: 'Previous'),
          ],
        ),
      ),
      body: bookingsAsync.when(
        data: (bookings) {
          // ── Pending: waiting for admin to accept/reject ──────────
          final pending =
              bookings.where((b) => b.bookingStatus == 'pending').toList();

          // ── Upcoming: confirmed + check-in is in the future ──────
          final upcoming = bookings
              .where((b) =>
                  b.bookingStatus == 'confirmed' &&
                  DateTime(b.startDate.year, b.startDate.month, b.startDate.day)
                      .isAfter(todayDate))
              .toList();

          // ── Active: confirmed + today is between check-in/check-out
          final active = bookings
              .where((b) =>
                  b.bookingStatus == 'confirmed' &&
                  !DateTime(
                          b.startDate.year, b.startDate.month, b.startDate.day)
                      .isAfter(todayDate) &&
                  !DateTime(b.endDate.year, b.endDate.month, b.endDate.day)
                      .isBefore(todayDate))
              .toList();

          // ── Previous: checkout passed OR cancelled/rejected/completed
          final previous = bookings
              .where((b) =>
                  b.bookingStatus == 'cancelled' ||
                  b.bookingStatus == 'rejected' ||
                  b.bookingStatus == 'completed' ||
                  DateTime(b.endDate.year, b.endDate.month, b.endDate.day)
                      .isBefore(todayDate))
              .toList();

          return TabBarView(
            controller: _tabCtrl,
            children: [
              _BookingsList(
                bookings: pending,
                emptyEmoji: '⏳',
                emptyTitle: 'No pending bookings',
                emptyDesc:
                    'Bookings waiting for hotel confirmation appear here',
              ),
              _BookingsList(
                bookings: upcoming,
                emptyEmoji: '📅',
                emptyTitle: 'No upcoming bookings',
                emptyDesc: 'Your confirmed future bookings will appear here',
              ),
              _BookingsList(
                bookings: active,
                emptyEmoji: '🏨',
                emptyTitle: 'No active stays',
                emptyDesc: 'Bookings for today will appear here',
              ),
              _BookingsList(
                bookings: previous,
                emptyEmoji: '📋',
                emptyTitle: 'No previous bookings',
                emptyDesc:
                    'Completed, cancelled, and rejected bookings appear here',
              ),
            ],
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation(AppColors.gold),
          ),
        ),
        error: (e, _) => Center(
          child: Text(
            'Error: $e',
            style: const TextStyle(color: AppColors.red),
          ),
        ),
      ),
    );
  }
}

// ── List wrapper ───────────────────────────────────────────
class _BookingsList extends StatelessWidget {
  final List<BookingModel> bookings;
  final String emptyEmoji;
  final String emptyTitle;
  final String emptyDesc;

  const _BookingsList({
    required this.bookings,
    required this.emptyEmoji,
    required this.emptyTitle,
    required this.emptyDesc,
  });

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emptyEmoji, style: const TextStyle(fontSize: 52)),
            const SizedBox(height: 16),
            Text(
              emptyTitle,
              style: GoogleFonts.syne(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                emptyDesc,
                style: GoogleFonts.dmSans(
                    fontSize: 13, color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) => _BookingCard(booking: bookings[i]),
    );
  }
}

// ── Individual booking card ────────────────────────────────
class _BookingCard extends ConsumerWidget {
  final BookingModel booking;
  const _BookingCard({required this.booking});

  // A booking is cancellable only if it hasn't started yet and
  // the hotel hasn't already rejected/cancelled it.
  bool get _isCancellable {
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final startDate = DateTime(
      booking.startDate.year,
      booking.startDate.month,
      booking.startDate.day,
    );
    return (booking.bookingStatus == 'confirmed' ||
            booking.bookingStatus == 'pending') &&
        startDate.isAfter(todayDate);
  }

  // Visually dim cancelled / rejected cards
  bool get _isDimmed =>
      booking.bookingStatus == 'cancelled' ||
      booking.bookingStatus == 'rejected';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Opacity(
      opacity: _isDimmed ? 0.55 : 1.0,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _isDimmed
                ? AppColors.border
                : _borderColorFor(booking.bookingStatus),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.goldDim,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Center(
                      child: Text('🏨', style: TextStyle(fontSize: 22)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          booking.hotelName ?? 'Hotel',
                          style: GoogleFonts.syne(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          booking.packageName ?? 'Package',
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _statusBadge(booking.bookingStatus),
                ],
              ),
            ),

            // ── Body details ────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _detailItem(
                          '📅 Check-in',
                          DateFormat('dd MMM yyyy').format(booking.startDate),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _detailItem(
                          '📅 Check-out',
                          DateFormat('dd MMM yyyy').format(booking.endDate),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _detailItem(
                          '💰 Total',
                          '₹${booking.totalAmount.toStringAsFixed(0)}',
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _detailItem(
                          '✅ Advance Paid',
                          booking.advancePaid > 0
                              ? '₹${booking.advancePaid.toStringAsFixed(0)}'
                              : '—',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _detailItem(
                          '⏳ Remaining',
                          booking.advancePaid > 0
                              ? '₹${booking.remainingAmount.toStringAsFixed(0)}'
                              : '₹${booking.totalAmount.toStringAsFixed(0)}',
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '💳 Payment',
                              style: GoogleFonts.dmSans(
                                color: AppColors.textMuted,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 3),
                            _statusBadge(booking.paymentStatus),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // ── Rejected notice ──────────────────────
                  if (booking.bookingStatus == 'rejected') ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.greenDim,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.green.withOpacity(0.25),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Text('💚', style: TextStyle(fontSize: 14)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Rejected by hotel — 100% refund issued to your account.',
                              style: GoogleFonts.dmSans(
                                color: AppColors.green,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // ── Cancelled notice ─────────────────────
                  if (booking.bookingStatus == 'cancelled') ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.redDim,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.red.withOpacity(0.25),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Text('⚠️', style: TextStyle(fontSize: 14)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Cancelled by you — no refund as per policy.',
                              style: GoogleFonts.dmSans(
                                color: AppColors.red,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // ── Footer: location + cancel button ────────────
            Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  if (booking.city != null) ...[
                    const Icon(Icons.location_on_outlined,
                        size: 13, color: AppColors.textMuted),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${booking.city}, ${booking.state}',
                        style: GoogleFonts.dmSans(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ] else
                    const Spacer(),

                  // ── Cancel button (only for cancellable) ──
                  if (_isCancellable) _CancelButton(bookingId: booking.id),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _borderColorFor(String status) {
    switch (status) {
      case 'confirmed':
        return AppColors.gold.withOpacity(0.3);
      case 'pending':
        return AppColors.textMuted.withOpacity(0.3);
      default:
        return AppColors.border;
    }
  }

  Widget _detailItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style:
                GoogleFonts.dmSans(color: AppColors.textMuted, fontSize: 11)),
        const SizedBox(height: 3),
        Text(
          value,
          style: GoogleFonts.syne(
            color: AppColors.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _statusBadge(String status) {
    Color bg, border, text;
    String label = status.replaceAll('_', ' ');

    switch (status.toLowerCase()) {
      case 'confirmed':
        bg = AppColors.goldDim;
        border = AppColors.gold.withOpacity(0.3);
        text = AppColors.gold;
        break;
      case 'completed':
      case 'fully_paid':
        bg = AppColors.greenDim;
        border = AppColors.green.withOpacity(0.3);
        text = AppColors.green;
        break;
      case 'pending':
      case 'advance_paid':
        bg = AppColors.surface3;
        border = AppColors.border;
        text = AppColors.textSecondary;
        break;
      case 'cancelled':
        bg = AppColors.redDim;
        border = AppColors.red.withOpacity(0.3);
        text = AppColors.red;
        break;
      case 'rejected':
        bg = AppColors.redDim;
        border = AppColors.red.withOpacity(0.3);
        text = AppColors.red;
        label = 'rejected by hotel';
        break;
      default:
        bg = AppColors.surface3;
        border = AppColors.border;
        text = AppColors.textMuted;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        style:
            TextStyle(color: text, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}

// ── Cancel button — its own ConsumerWidget so it handles its
// own loading state without rebuilding the whole list ─────────
class _CancelButton extends ConsumerStatefulWidget {
  final String bookingId;
  const _CancelButton({required this.bookingId});

  @override
  ConsumerState<_CancelButton> createState() => _CancelButtonState();
}

class _CancelButtonState extends ConsumerState<_CancelButton> {
  bool _loading = false;

  Future<void> _onCancel() async {
    // ── Step 1: Confirm dialog ───────────────────────────────
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          'Cancel Booking?',
          style: GoogleFonts.syne(
            fontWeight: FontWeight.w800,
            fontSize: 18,
            color: AppColors.textPrimary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Refund policy warning
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.redDim,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.red.withOpacity(0.25)),
              ),
              child: Row(
                children: [
                  const Text('⚠️', style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Non-refundable: You will receive 0% refund on cancellation.',
                      style: GoogleFonts.dmSans(
                        color: AppColors.red,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Your advance payment will not be returned. Are you sure you want to cancel?',
              style: GoogleFonts.dmSans(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Keep Booking',
              style: GoogleFonts.syne(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'Yes, Cancel',
              style: GoogleFonts.syne(
                color: AppColors.red,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    // ── Step 2: Call cancel ──────────────────────────────────
    setState(() => _loading = true);

    final success = await ref
        .read(bookingNotifierProvider.notifier)
        .cancelBooking(widget.bookingId);

    if (!mounted) return;
    setState(() => _loading = false);

    if (success) {
      // Invalidate so the list refreshes and the card moves to Previous tab
      ref.invalidate(userBookingsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Booking cancelled.'),
          backgroundColor: AppColors.surface,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not cancel. Please try again.'),
          backgroundColor: AppColors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _loading ? null : _onCancel,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.redDim,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.red.withOpacity(0.3)),
        ),
        child: _loading
            ? const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(AppColors.red),
                ),
              )
            : Text(
                'Cancel Booking',
                style: GoogleFonts.syne(
                  color: AppColors.red,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}
