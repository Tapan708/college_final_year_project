// lib/features/hotels/screens/package_detail_screen.dart

import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/hotel_model.dart';
import '../../../widgets/app_button.dart';
import '../providers/hotels_provider.dart';

class PackageDetailScreen extends ConsumerStatefulWidget {
  final String packageId;
  const PackageDetailScreen({super.key, required this.packageId});

  @override
  ConsumerState<PackageDetailScreen> createState() => _PackageDetailScreenState();
}





class _PackageDetailScreenState extends ConsumerState<PackageDetailScreen> {
  int _currentImg = 0;

  @override
  Widget build(BuildContext context) {
    final pkgAsync = ref.watch(packageDetailProvider(widget.packageId));

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: pkgAsync.when(
        data: (pkg) {
          if (pkg == null) {
            return const Center(child: Text('Package not found', style: TextStyle(color: AppColors.textSecondary)));
          }
          final hotel = pkg.hotel;
          final images = pkg.packageImages;

          return Stack(
            children: [
              CustomScrollView(
                slivers: [
                  // Image Carousel Header
                  SliverToBoxAdapter(
                    child: Stack(
                      children: [
                        images.isNotEmpty
                            ? CarouselSlider.builder(
                                itemCount: images.length,
                                options: CarouselOptions(
                                  height: 280,
                                  viewportFraction: 1,
                                  enlargeCenterPage: false,
                                  onPageChanged: (i, _) => setState(() => _currentImg = i),
                                ),
                                itemBuilder: (_, i, __) => CachedNetworkImage(
                                  imageUrl: images[i].imageUrl,
                                  width: double.infinity,
                                  height: 280,
                                  fit: BoxFit.cover,
                                  errorWidget: (_, __, ___) => Container(
                                    color: AppColors.surface2,
                                    child: const Center(child: Text('🛏️', style: TextStyle(fontSize: 56))),
                                  ),
                                ),
                              )
                            : Container(
                                height: 280,
                                color: AppColors.surface2,
                                child: const Center(child: Text('🛏️', style: TextStyle(fontSize: 72))),
                              ),
                        // Gradient overlay
                        Positioned(
                          bottom: 0, left: 0, right: 0,
                          child: Container(
                            height: 80,
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [AppColors.bg, Colors.transparent],
                              ),
                            ),
                          ),
                        ),
                        // Back button
                        Positioned(
                          top: MediaQuery.of(context).padding.top + 8,
                          left: 12,
                          child: GestureDetector(
                            onTap: () => context.pop(),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.arrow_back_ios_new, size: 18, color: Colors.white),
                            ),
                          ),
                        ),
                        // Image counter
                        if (images.length > 1)
                          Positioned(
                            bottom: 16,
                            left: 0, right: 0,
                            child: Center(
                              child: AnimatedSmoothIndicator(
                                activeIndex: _currentImg,
                                count: images.length,
                                effect: const ExpandingDotsEffect(
                                  dotWidth: 6,
                                  dotHeight: 6,
                                  activeDotColor: AppColors.gold,
                                  dotColor: AppColors.surface3,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Content
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        // Hotel name
                        if (hotel != null)
                          GestureDetector(
                            onTap: () => context.push('/hotel/${hotel.id}'),
                            child: Row(
                              children: [
                                const Icon(Icons.business, size: 14, color: AppColors.gold),
                                const SizedBox(width: 6),
                                Text(
                                  hotel.hotelName,
                                  style: GoogleFonts.dmSans(
                                    color: AppColors.gold,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const Icon(Icons.chevron_right, size: 14, color: AppColors.gold),
                              ],
                            ),
                          ),
                        const SizedBox(height: 8),

                        // Package name + price
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                pkg.packageName,
                                style: GoogleFonts.syne(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '₹${pkg.pricePerNight.toStringAsFixed(0)}',
                                  style: GoogleFonts.syne(
                                    color: AppColors.gold,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  'per night',
                                  style: GoogleFonts.dmSans(
                                    color: AppColors.textMuted,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Meta chips
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _chip('🕐', '${pkg.startTime} – ${pkg.endTime}'),
                            _chip('👥', '${pkg.sharingCount} guests max'),
                            if (hotel != null) _chip('📍', '${hotel.city}, ${hotel.state}'),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Location
                        if (hotel != null) ...[
                          _sectionTitle('Location'),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.location_on_outlined, color: AppColors.gold, size: 20),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    '${hotel.fullAddress}, ${hotel.city}, ${hotel.state}',
                                    style: GoogleFonts.dmSans(
                                      color: AppColors.textSecondary,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],

                        // Facilities
                        if (pkg.facilities.isNotEmpty) ...[
                          _sectionTitle('Facilities & Amenities'),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: pkg.facilities
                                .map((f) => Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: AppColors.surface,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: AppColors.border2),
                                      ),
                                      child: Text(
                                        f,
                                        style: GoogleFonts.dmSans(
                                          color: AppColors.textSecondary,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ))
                                .toList(),
                          ),
                          const SizedBox(height: 20),
                        ],

                        // Payment info
                        _sectionTitle('Payment Policy'),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.goldDim,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.gold.withOpacity(0.2)),
                          ),
                          child: Column(
                            children: [
                              _policyRow('💳', 'Advance payment', '50% now'),
                              const SizedBox(height: 8),
                              _policyRow('🏨', 'Remaining payment', '50% at check-in'),
                              const SizedBox(height: 8),
                              _policyRow('❌', 'Cancellation refund', 'Non-refundable'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Other packages
                        Consumer(builder: (context, ref, _) {
                          if (hotel == null) return const SizedBox.shrink();
                          final othersAsync = ref.watch(otherPackagesProvider({
                            'hotelId': hotel.id,
                            'excludePackageId': pkg.id,
                          }));
                          return othersAsync.when(
                            data: (others) {
                              if (others.isEmpty) return const SizedBox.shrink();
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _sectionTitle('Other Packages at ${hotel.hotelName}'),
                                  const SizedBox(height: 10),
                                  ...others.map((p) => GestureDetector(
                                        onTap: () => context.push('/package/${p.id}'),
                                        child: Container(
                                          margin: const EdgeInsets.only(bottom: 10),
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: AppColors.surface,
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(color: AppColors.border),
                                          ),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(p.packageName,
                                                        style: GoogleFonts.syne(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                                                    Text('₹${p.pricePerNight.toStringAsFixed(0)}/night',
                                                        style: GoogleFonts.dmSans(color: AppColors.gold, fontSize: 12)),
                                                  ],
                                                ),
                                              ),
                                              const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textMuted),
                                            ],
                                          ),
                                        ),
                                      )),
                                ],
                              );
                            },
                            loading: () => const SizedBox.shrink(),
                            error: (_, __) => const SizedBox.shrink(),
                          );
                        }),
                      ]),
                    ),
                  ),
                ],
              ),

              // Bottom Book button
              Positioned(
                bottom: 0, left: 0, right: 0,
                child: Container(
                  padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).padding.bottom + 16),
                  decoration: BoxDecoration(
                    color: AppColors.bg,
                    border: const Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '₹${pkg.pricePerNight.toStringAsFixed(0)}',
                              style: GoogleFonts.syne(
                                color: AppColors.gold,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'per night',
                              style: GoogleFonts.dmSans(
                                  color: AppColors.textMuted, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: AppButton(
                          label: 'Book Now',
                          onPressed: () => context.push('/book/${pkg.id}'),
                        ),
                      ),
                    ],
                  ),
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

  Widget _chip(String emoji, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 5),
          Text(text, style: GoogleFonts.dmSans(color: AppColors.textSecondary, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _sectionTitle(String t) => Text(
        t,
        style: GoogleFonts.syne(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
      );

  Widget _policyRow(String emoji, String label, String value) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 14)),
        const SizedBox(width: 8),
        Expanded(child: Text(label, style: GoogleFonts.dmSans(color: AppColors.textSecondary, fontSize: 13))),
        Text(value, style: GoogleFonts.syne(color: AppColors.gold, fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
