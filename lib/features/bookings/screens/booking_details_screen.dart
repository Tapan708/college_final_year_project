// lib/features/bookings/screens/booking_details_screen.dart

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/booking_model.dart';
import '../../../models/hotel_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../../hotels/providers/hotels_provider.dart';

class BookingDetailsScreen extends ConsumerWidget {
  final BookingModel booking;

  const BookingDetailsScreen({super.key, required this.booking});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hotelAsync = ref.watch(hotelDetailProvider(booking.hotelId));

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text(
          'Booking Details',
          style: GoogleFonts.syne(fontWeight: FontWeight.w700, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hotel Image
            if (booking.hotelImageUrl != null)
              SizedBox(
                height: 220,
                width: double.infinity,
                child: CachedNetworkImage(
                  imageUrl: booking.hotelImageUrl!,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(
                    color: AppColors.surface2,
                    child: const Center(
                      child: Text('🏨', style: TextStyle(fontSize: 64)),
                    ),
                  ),
                  errorWidget: (_, __, ___) => Container(
                    color: AppColors.surface2,
                    child: const Center(
                      child: Text('🏨', style: TextStyle(fontSize: 64)),
                    ),
                  ),
                ),
              ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status Badge
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          booking.hotelName ?? 'Hotel',
                          style: GoogleFonts.syne(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      _statusBadge(booking.bookingStatus),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Location
                  if (booking.city != null)
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            color: AppColors.gold, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          '${booking.city}, ${booking.state}',
                          style: GoogleFonts.dmSans(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),

                  const SizedBox(height: 24),

                  // Booking Information Card
                  _sectionCard(
                    title: 'Booking Information',
                    children: [
                      _infoRow('📦 Package', booking.packageName ?? '—'),
                      const SizedBox(height: 12),
                      _infoRow('📅 Check-in',
                          DateFormat('dd MMM yyyy').format(booking.startDate)),
                      const SizedBox(height: 12),
                      _infoRow('📅 Check-out',
                          DateFormat('dd MMM yyyy').format(booking.endDate)),
                      const SizedBox(height: 12),
                      _infoRow('🌙 Nights', '${booking.nightCount}'),
                      const SizedBox(height: 12),
                      _infoRow('📆 Booked on',
                          DateFormat('dd MMM yyyy').format(booking.bookingDate)),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Payment Information Card
                  _sectionCard(
                    title: 'Payment Information',
                    children: [
                      _infoRow('💰 Total Amount',
                          '₹${booking.totalAmount.toStringAsFixed(0)}'),
                      const SizedBox(height: 12),
                      _infoRow('✅ Advance Paid',
                          '₹${booking.advancePaid.toStringAsFixed(0)}'),
                      const SizedBox(height: 12),
                      _infoRow('⏳ Remaining',
                          '₹${booking.remainingAmount.toStringAsFixed(0)}'),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(
                            '💳 Payment Status',
                            style: GoogleFonts.dmSans(
                              color: AppColors.textMuted,
                              fontSize: 13,
                            ),
                          ),
                          const Spacer(),
                          _statusBadge(booking.paymentStatus),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Special Requests
                  if (booking.specialRequests != null &&
                      booking.specialRequests!.isNotEmpty)
                    _sectionCard(
                      title: 'Special Requests',
                      children: [
                        Text(
                          booking.specialRequests!,
                          style: GoogleFonts.dmSans(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),

                  if (booking.specialRequests != null &&
                      booking.specialRequests!.isNotEmpty)
                    const SizedBox(height: 16),

                  // Hotel Contact Information
                  hotelAsync.when(
                    data: (hotel) {
                      if (hotel == null) return const SizedBox.shrink();
                      return _hotelContactCard(hotel);
                        // hotel: hotel,
                        // adminId: booking.adminId,
                      // );
                    },
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                  ),

                  // Status Messages
                  if (booking.bookingStatus == 'rejected') ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.greenDim,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.green.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Text('💚', style: TextStyle(fontSize: 18)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Rejected by hotel — 100% refund issued to your account.',
                              style: GoogleFonts.dmSans(
                                color: AppColors.green,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  if (booking.bookingStatus == 'cancelled') ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.redDim,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.red.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Text('⚠️', style: TextStyle(fontSize: 18)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Cancelled by you — no refund as per policy.',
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
                  ],

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionCard({required String title, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.syne(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _hotelContactCard(HotelModel hotel) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hotel Contact',
            style: GoogleFonts.syne(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () async {
              // Static location for demo - Thane, Maharashtra
              const double latitude = 19.2183;
              const double longitude = 72.9781;
              
              final Uri googleMapsUrl = Uri.parse(
                'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude'
              );
              
              if (await canLaunchUrl(googleMapsUrl)) {
                await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
              }
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface2,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.gold.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.location_on,
                      color: AppColors.gold, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hotel.fullAddress,
                          style: GoogleFonts.dmSans(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.navigation,
                                color: AppColors.gold, size: 12),
                            const SizedBox(width: 4),
                            Text(
                              'Tap to open in Google Maps',
                              style: GoogleFonts.dmSans(
                                color: AppColors.gold,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios,
                      color: AppColors.gold, size: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.dmSans(
            color: AppColors.textMuted,
            fontSize: 13,
          ),
        ),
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        style: TextStyle(color: text, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}
