// lib/features/payments/screens/my_payments_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/booking_model.dart';
import '../../bookings/providers/bookings_provider.dart';

class MyPaymentsScreen extends ConsumerWidget {
  const MyPaymentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentsAsync = ref.watch(userPaymentsProvider);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text('Payment History',
            style: GoogleFonts.syne(fontWeight: FontWeight.w700, fontSize: 18)),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, size: 20),
            onPressed: () => ref.invalidate(userPaymentsProvider),
          ),
        ],
      ),
      body: paymentsAsync.when(
        data: (payments) {
          if (payments.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('💳', style: TextStyle(fontSize: 52)),
                  const SizedBox(height: 16),
                  Text('No payments yet',
                      style: GoogleFonts.syne(
                          fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  const SizedBox(height: 8),
                  Text('Your payment history will appear here after you book.',
                      style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.textSecondary),
                      textAlign: TextAlign.center),
                ],
              ),
            );
          }

          // Summary stats
          final totalPaid = payments
              .where((p) => p.paymentStatus == 'completed' && p.paymentType != 'refund')
              .fold(0.0, (s, p) => s + p.paymentAmount);
          final totalRefunded = payments
              .where((p) => p.paymentType == 'refund')
              .fold(0.0, (s, p) => s + p.paymentAmount);

          return Column(
            children: [
              // Stats banner
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _statItem(
                        '${payments.length}',
                        'Transactions',
                        AppColors.blue,
                      ),
                    ),
                    Container(width: 1, height: 40, color: AppColors.border),
                    Expanded(
                      child: _statItem(
                        '₹${totalPaid.toStringAsFixed(0)}',
                        'Total Paid',
                        AppColors.green,
                      ),
                    ),
                    Container(width: 1, height: 40, color: AppColors.border),
                    Expanded(
                      child: _statItem(
                        '₹${totalRefunded.toStringAsFixed(0)}',
                        'Refunded',
                        AppColors.purple,
                      ),
                    ),
                  ],
                ),
              ),

              // List
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: payments.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => _PaymentCard(payment: payments[i]),
                ),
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

  Widget _statItem(String value, String label, Color color) {
    return Column(
      children: [
        Text(value,
            style: GoogleFonts.syne(
                color: color, fontSize: 16, fontWeight: FontWeight.w800)),
        const SizedBox(height: 3),
        Text(label,
            style: GoogleFonts.dmSans(
                color: AppColors.textMuted, fontSize: 11)),
      ],
    );
  }
}

class _PaymentCard extends StatelessWidget {
  final PaymentModel payment;
  const _PaymentCard({required this.payment});

  @override
  Widget build(BuildContext context) {
    final isRefund = payment.paymentType == 'refund';
    final amountColor =
        isRefund ? AppColors.purple : AppColors.green;
    final amountPrefix = isRefund ? '−' : '+';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              color: isRefund ? AppColors.purpleDim : AppColors.greenDim,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                isRefund ? '↩️' : '💳',
                style: const TextStyle(fontSize: 22),
              ),
            ),
          ),
          const SizedBox(width: 14),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  payment.hotelName ?? 'Hotel',
                  style: GoogleFonts.syne(
                      fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (payment.packageName != null)
                  Text(
                    payment.packageName!,
                    style: GoogleFonts.dmSans(
                        fontSize: 12, color: AppColors.textSecondary),
                  ),
                const SizedBox(height: 4),
                Row(children: [
                  _typeBadge(payment.paymentType),
                  const SizedBox(width: 6),
                  _statusBadge(payment.paymentStatus),
                ]),
              ],
            ),
          ),

          // Amount & date
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$amountPrefix₹${payment.paymentAmount.toStringAsFixed(0)}',
                style: GoogleFonts.syne(
                    color: amountColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                DateFormat('dd MMM yy').format(payment.paymentDate),
                style: GoogleFonts.dmSans(
                    color: AppColors.textMuted, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _typeBadge(String type) {
    final map = {
      'advance': [AppColors.goldDim, AppColors.gold.withOpacity(0.3), AppColors.gold],
      'full': [AppColors.blueDim, AppColors.blue.withOpacity(0.3), AppColors.blue],
      'refund': [AppColors.purpleDim, AppColors.purple.withOpacity(0.3), AppColors.purple],
    };
    final c = map[type] ?? [AppColors.surface3, AppColors.border, AppColors.textMuted];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: c[0], borderRadius: BorderRadius.circular(4),
        border: Border.all(color: c[1]),
      ),
      child: Text(type, style: TextStyle(color: c[2], fontSize: 10, fontWeight: FontWeight.w600)),
    );
  }

  Widget _statusBadge(String status) {
    final map = {
      'completed': [AppColors.greenDim, AppColors.green.withOpacity(0.3), AppColors.green],
      'pending': [AppColors.goldDim, AppColors.gold.withOpacity(0.3), AppColors.gold],
      'failed': [AppColors.redDim, AppColors.red.withOpacity(0.3), AppColors.red],
    };
    final c = map[status] ?? [AppColors.surface3, AppColors.border, AppColors.textMuted];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: c[0], borderRadius: BorderRadius.circular(4),
        border: Border.all(color: c[1]),
      ),
      child: Text(status, style: TextStyle(color: c[2], fontSize: 10, fontWeight: FontWeight.w600)),
    );
  }
}
