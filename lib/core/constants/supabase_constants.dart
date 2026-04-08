// lib/core/constants/supabase_constants.dart

class SupabaseConstants {
  static const String supabaseUrl = 'https://ppmgvgumakroppvdvafg.supabase.co';
  static const String supabaseAnonKey =
      'sb_publishable_J_EgWIq_-s5PuwTHMzcpyQ_g4uNjqP2';
}

class AppConstants {
  // Stripe
  static const String stripePublishableKey =
      'pk_test_YOUR_STRIPE_PUBLISHABLE_KEY'; // Replace with your Stripe key

  // Tables
  static const String profilesTable = 'profiles';
  static const String hotelsTable = 'hotels';
  static const String packagesTable = 'packages';
  static const String packageImagesTable = 'package_images';
  static const String bookingsTable = 'bookings';
  static const String paymentsTable = 'payments';

  // Storage Buckets
  static const String hotelImagesBucket = 'hotel-images';
  static const String packageImagesBucket = 'package-images';

  // Payment
  static const double advancePaymentPercent = 0.5; // 50% advance
}
