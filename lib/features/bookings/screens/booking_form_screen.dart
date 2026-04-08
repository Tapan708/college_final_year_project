// lib/features/bookings/screens/booking_form_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/supabase_constants.dart';
import '../../../widgets/app_button.dart';
import '../../hotels/providers/hotels_provider.dart';

class BookingFormScreen extends ConsumerStatefulWidget {
  final String packageId;
  const BookingFormScreen({super.key, required this.packageId});

  @override
  ConsumerState<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends ConsumerState<BookingFormScreen> {
  DateTime? _startDate;
  DateTime? _endDate;
  DateTime _focusedDay = DateTime.now();
  final _specialReqCtrl = TextEditingController();

  @override
  void dispose() {
    _specialReqCtrl.dispose();
    super.dispose();
  }

  void _onDaySelected(DateTime selected, DateTime focused) {
    setState(() {
      _focusedDay = focused;
      if (_startDate == null || (_startDate != null && _endDate != null)) {
        _startDate = selected;
        _endDate = null;
      } else if (selected.isAfter(_startDate!)) {
        _endDate = selected;
      } else {
        _startDate = selected;
        _endDate = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final pkgAsync = ref.watch(packageDetailProvider(widget.packageId));

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text('Select Dates', style: GoogleFonts.syne(fontWeight: FontWeight.w700, fontSize: 17)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 18),
          onPressed: () => context.pop(),
        ),
      ),
      body: pkgAsync.when(
        data: (pkg) {
          if (pkg == null) return const Center(child: Text('Package not found'));
          final nights = (_startDate != null && _endDate != null)
              ? _endDate!.difference(_startDate!).inDays
              : 0;
          final totalAmount = nights * pkg.pricePerNight;
          final advance = totalAmount * AppConstants.advancePaymentPercent;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Package summary
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48, height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.goldDim,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Center(child: Text('🛏️', style: TextStyle(fontSize: 24))),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(pkg.packageName,
                                style: GoogleFonts.syne(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                            Text(pkg.hotel?.hotelName ?? '',
                                style: GoogleFonts.dmSans(color: AppColors.textSecondary, fontSize: 12)),
                          ],
                        ),
                      ),
                      Text('₹${pkg.pricePerNight.toStringAsFixed(0)}/night',
                          style: GoogleFonts.syne(color: AppColors.gold, fontSize: 13, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                Text('Select Check-in & Check-out',
                    style: GoogleFonts.syne(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                const SizedBox(height: 4),
                Text('Tap to select check-in, tap again to select check-out',
                    style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.textMuted)),
                const SizedBox(height: 12),

                // Calendar
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: TableCalendar(
                    firstDay: DateTime.now(),
                    lastDay: DateTime.now().add(const Duration(days: 365)),
                    focusedDay: _focusedDay,
                    selectedDayPredicate: (day) =>
                        isSameDay(day, _startDate) || isSameDay(day, _endDate),
                    rangeStartDay: _startDate,
                    rangeEndDay: _endDate,
                    rangeSelectionMode: RangeSelectionMode.toggledOn,
                    onDaySelected: _onDaySelected,
                    onRangeSelected: (start, end, focused) {
                      setState(() {
                        _startDate = start;
                        _endDate = end;
                        _focusedDay = focused;
                      });
                    },
                    onPageChanged: (focused) =>
                        setState(() => _focusedDay = focused),
                    calendarStyle: CalendarStyle(
                      defaultTextStyle: const TextStyle(color: AppColors.textPrimary),
                      weekendTextStyle: const TextStyle(color: AppColors.textSecondary),
                      outsideTextStyle: const TextStyle(color: AppColors.textMuted),
                      selectedDecoration: const BoxDecoration(
                        color: AppColors.gold, shape: BoxShape.circle,
                      ),
                      selectedTextStyle: const TextStyle(color: AppColors.bg, fontWeight: FontWeight.w700),
                      rangeStartDecoration: const BoxDecoration(color: AppColors.gold, shape: BoxShape.circle),
                      rangeEndDecoration: const BoxDecoration(color: AppColors.gold, shape: BoxShape.circle),
                      rangeHighlightColor: AppColors.goldDim,
                      todayDecoration: BoxDecoration(
                        color: AppColors.gold.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      todayTextStyle: const TextStyle(color: AppColors.gold),
                      disabledTextStyle: const TextStyle(color: AppColors.textMuted),
                    ),
                    headerStyle: HeaderStyle(
                      titleTextStyle: GoogleFonts.syne(
                          color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                      formatButtonVisible: false,
                      leftChevronIcon: const Icon(Icons.chevron_left, color: AppColors.textPrimary),
                      rightChevronIcon: const Icon(Icons.chevron_right, color: AppColors.textPrimary),
                    ),
                    daysOfWeekStyle: const DaysOfWeekStyle(
                      weekdayStyle: TextStyle(color: AppColors.textMuted, fontSize: 12),
                      weekendStyle: TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Date summary
                if (_startDate != null) ...[
                  Row(
                    children: [
                      Expanded(child: _dateBox('Check-in', _startDate, pkg.startTime)),
                      const SizedBox(width: 12),
                      Expanded(child: _dateBox('Check-out', _endDate, pkg.endTime)),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],

                // Amount summary
                if (nights > 0) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.goldDim,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.gold.withOpacity(0.2)),
                    ),
                    child: Column(
                      children: [
                        _amtRow('Duration', '$nights night${nights > 1 ? 's' : ''}'),
                        const SizedBox(height: 8),
                        _amtRow('Total Amount', '₹${totalAmount.toStringAsFixed(0)}'),
                        const Divider(color: AppColors.border, height: 20),
                        _amtRow('Advance (50%)', '₹${advance.toStringAsFixed(0)}', isHighlight: true),
                        const SizedBox(height: 4),
                        _amtRow('At Check-in (50%)', '₹${(totalAmount - advance).toStringAsFixed(0)}'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // Special requests
                Text('Special Requests (optional)',
                    style: GoogleFonts.syne(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                const SizedBox(height: 8),
                TextField(
                  controller: _specialReqCtrl,
                  maxLines: 3,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Any special requests or preferences...',
                    hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.gold),
                    ),
                    filled: true,
                    fillColor: AppColors.surface,
                    contentPadding: const EdgeInsets.all(14),
                  ),
                ),
                const SizedBox(height: 28),

                AppButton(
                  label: 'Continue to Summary →',
                  onPressed: (_startDate == null || _endDate == null)
                      ? null
                      : () {
                          context.push('/booking-summary', extra: {
                            'package': pkg,
                            'startDate': _startDate,
                            'endDate': _endDate,
                            'nights': nights,
                            'totalAmount': totalAmount,
                            'advancePaid': advance,
                            'specialRequests': _specialReqCtrl.text.trim(),
                          });
                        },
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(AppColors.gold))),
        error: (e, _) => Center(child: Text('Error: $e', style: const TextStyle(color: AppColors.red))),
      ),
    );
  }

  Widget _dateBox(String label, DateTime? date, String time) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: date != null ? AppColors.gold : AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: GoogleFonts.dmSans(color: AppColors.textMuted, fontSize: 11)),
          const SizedBox(height: 4),
          Text(
            date != null ? DateFormat('dd MMM yyyy').format(date) : 'Not selected',
            style: GoogleFonts.syne(
              color: date != null ? AppColors.textPrimary : AppColors.textMuted,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(time, style: GoogleFonts.dmSans(color: AppColors.gold, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _amtRow(String label, String value, {bool isHighlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.dmSans(color: AppColors.textSecondary, fontSize: 13)),
        Text(
          value,
          style: GoogleFonts.syne(
            color: isHighlight ? AppColors.gold : AppColors.textPrimary,
            fontSize: isHighlight ? 16 : 13,
            fontWeight: isHighlight ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
