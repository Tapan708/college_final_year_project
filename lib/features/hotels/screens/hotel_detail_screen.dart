// lib/features/hotels/screens/hotel_detail_screen.dart

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/hotel_model.dart';
import '../providers/hotels_provider.dart';

class HotelDetailScreen extends ConsumerWidget {
  final String hotelId;
  const HotelDetailScreen({super.key, required this.hotelId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hotelAsync = ref.watch(hotelDetailProvider(hotelId));

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: hotelAsync.when(
        data: (hotel) {
          if (hotel == null) {
            return const Center(child: Text('Hotel not found'));
          }
          final activePackages = hotel.packages.where((p) => p.isActive).toList();
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 240,
                pinned: true,
                backgroundColor: AppColors.surface,
                leading: Padding(
                  padding: const EdgeInsets.all(8),
                  child: GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black45,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new, size: 18, color: Colors.white),
                    ),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: hotel.hotelImageUrl != null
                      ? CachedNetworkImage(
                          imageUrl: hotel.hotelImageUrl!,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          color: AppColors.surface2,
                          child: const Center(child: Text('🏨', style: TextStyle(fontSize: 72))),
                        ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Text(hotel.hotelName,
                        style: GoogleFonts.syne(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                    const SizedBox(height: 8),
                    Row(children: [
                      const Icon(Icons.location_on_outlined, color: AppColors.textMuted, size: 15),
                      const SizedBox(width: 4),
                      Expanded(child: Text('${hotel.fullAddress}, ${hotel.city}, ${hotel.state}',
                          style: GoogleFonts.dmSans(color: AppColors.textSecondary, fontSize: 13))),
                    ]),
                    const SizedBox(height: 24),
                    Text('Available Packages (${activePackages.length})',
                        style: GoogleFonts.syne(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    const SizedBox(height: 12),
                    ...activePackages.map((pkg) => _PackageListCard(package: pkg)),
                  ]),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(AppColors.gold))),
        error: (e, _) => Center(child: Text('Error: $e', style: const TextStyle(color: AppColors.red))),
      ),
    );
  }
}

class _PackageListCard extends StatelessWidget {
  final PackageModel package;
  const _PackageListCard({required this.package});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/package/${package.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            if (package.firstImageUrl.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: CachedNetworkImage(
                  imageUrl: package.firstImageUrl,
                  width: 80,
                  height: 70,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(
                    width: 80, height: 70,
                    color: AppColors.surface2,
                    child: const Center(child: Text('🛏️', style: TextStyle(fontSize: 24))),
                  ),
                ),
              )
            else
              Container(
                width: 80, height: 70,
                decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(10)),
                child: const Center(child: Text('🛏️', style: TextStyle(fontSize: 24))),
              ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(package.packageName,
                      style: GoogleFonts.syne(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  const SizedBox(height: 4),
                  Text('👥 ${package.sharingCount} guests · 🕐 ${package.startTime}–${package.endTime}',
                      style: GoogleFonts.dmSans(color: AppColors.textSecondary, fontSize: 12)),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('₹${package.pricePerNight.toStringAsFixed(0)}/night',
                          style: GoogleFonts.syne(color: AppColors.gold, fontWeight: FontWeight.w700, fontSize: 14)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [AppColors.gold, AppColors.goldLight]),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text('Book', style: GoogleFonts.syne(color: AppColors.bg, fontSize: 12, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
