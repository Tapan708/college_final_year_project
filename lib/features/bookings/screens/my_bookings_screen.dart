// lib/features/bookings/screens/my_bookings_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/booking_model.dart';
import '../../../widgets/app_button.dart';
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
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookingsAsync = ref.watch(userBookingsProvider);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text('My Bookings',
            style: GoogleFonts.syne(fontWeight: FontWeight.w700, fontSize: 18)),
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
          labelStyle: GoogleFonts.syne(fontWeight: FontWeight.w600, fontSize: 13),
          tabs: const [
            Tab(text: 'Upcoming'),
            Tab(text: 'Active'),
            Tab(text: 'Completed'),
          ],
        ),
      ),
      body: bookingsAsync.when(
        data: (bookings) {
          final upcoming = bookings.where((b) => b.isUpcoming).toList();
          final active = bookings.where((b) => b.isActive).toList();
          final completed = bookings
              .where((b) => b.isCompleted || b.bookingStatus == 'cancelled')
              .toList();

          return TabBarView(
            controller: _tabCtrl,
            children: [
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
                bookings: completed,
                emptyEmoji: '✅',
                emptyTitle: 'No completed stays',
                emptyDesc: 'Your past stays will appear here',
              ),
            ],
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation(AppColors.gold)),
        ),
        error: (e, _) => Center(
          child: Text('Error: $e', style: const TextStyle(color: AppColors.red)),
        ),
      ),
    );
  }
}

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
            Text(emptyTitle,
                style: GoogleFonts.syne(
                    fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            Text(emptyDesc,
                style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.textSecondary),
                textAlign: TextAlign.center),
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

class _BookingCard extends StatelessWidget {
  final BookingModel booking;
  const _BookingCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.goldDim,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Center(child: Text('🏨', style: TextStyle(fontSize: 22))),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.hotelName ?? 'Hotel',
                        style: GoogleFonts.syne(
                            fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        booking.packageName ?? 'Package',
                        style: GoogleFonts.dmSans(
                            fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                _statusBadge(booking.bookingStatus),
              ],
            ),
          ),

          // Details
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
                        '💰 Total Amount',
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
                        '🏨 Remaining',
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
                          Text('💳 Payment',
                              style: GoogleFonts.dmSans(
                                  color: AppColors.textMuted, fontSize: 11)),
                          const SizedBox(height: 3),
                          _statusBadge(booking.paymentStatus),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Location
          if (booking.city != null)
            Container(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Row(
                children: [
                  const Icon(Icons.location_on_outlined,
                      size: 13, color: AppColors.textMuted),
                  const SizedBox(width: 4),
                  Text(
                    '${booking.city}, ${booking.state}',
                    style: GoogleFonts.dmSans(
                        color: AppColors.textMuted, fontSize: 12),
                  ),
                  const Spacer(),
                  Text(
                    'Booked ${DateFormat('dd MMM').format(booking.bookingDate)}',
                    style: GoogleFonts.dmSans(
                        color: AppColors.textMuted, fontSize: 11),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _detailItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: GoogleFonts.dmSans(color: AppColors.textMuted, fontSize: 11)),
        const SizedBox(height: 3),
        Text(value,
            style: GoogleFonts.syne(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _statusBadge(String status) {
    Color bg, border, text;
    switch (status.toLowerCase()) {
      case 'confirmed':
      case 'completed':
      case 'fully_paid':
        bg = AppColors.greenDim; border = AppColors.green.withOpacity(0.3); text = AppColors.green;
        break;
      case 'pending':
      case 'advance_paid':
        bg = AppColors.goldDim; border = AppColors.gold.withOpacity(0.3); text = AppColors.gold;
        break;
      case 'cancelled':
      case 'failed':
      case 'unpaid':
        bg = AppColors.redDim; border = AppColors.red.withOpacity(0.3); text = AppColors.red;
        break;
      default:
        bg = AppColors.surface3; border = AppColors.border; text = AppColors.textMuted;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Text(
        status.replaceAll('_', ' '),
        style: TextStyle(color: text, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}
