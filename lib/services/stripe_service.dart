// lib/services/stripe_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/supabase_constants.dart';
import 'supabase_service.dart';

class StripeService {
  // OPTION 1: Use Supabase Edge Function (RECOMMENDED for production)
  // Deploy the function in supabase/functions/create-payment-intent
  // Then this will automatically use your Supabase URL
  static String get _backendUrl {
    final supabaseUrl = SupabaseConstants.supabaseUrl;
    return '$supabaseUrl/functions/v1/create-payment-intent';
  }
  
  // OPTION 2: Use your own backend server
  // static const String _backendUrl = 'https://your-backend-url.com/create-payment-intent';
  
  // OPTION 3: Direct Stripe API (Currently active for testing)
  static String get _stripeSecretKey => AppConstants.stripeSecretKey;

  /// Creates a payment intent via backend (for production)
  /// Returns the client secret needed for Stripe payment sheet
  static Future<String> createPaymentIntent({
    required double amount,
    required String currency,
    required String bookingId,
    required String userId,
  }) async {
    try {
      final int amountInPaise = (amount * 100).toInt();
      final anonKey = SupabaseConstants.supabaseAnonKey;

      final response = await http.post(
        Uri.parse(_backendUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $anonKey',
        },
        body: jsonEncode({
          'amount': amountInPaise,
          'currency': currency.toLowerCase(),
          'metadata': {
            'booking_id': bookingId,
            'user_id': userId,
          },
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['clientSecret'] as String;
      } else {
        throw Exception('Failed to create payment intent: ${response.body}');
      }
    } catch (e) {
      throw Exception('Payment intent creation failed: $e');
    }
  }

  /// Direct Stripe API call (Currently used for testing)
  /// This uses your test secret key directly
  static Future<String> createPaymentIntentDirect({
    required double amount,
    required String currency,
    required String bookingId,
    required String userId,
  }) async {
    try {
      final int amountInPaise = (amount * 100).toInt();

      final response = await http.post(
        Uri.parse('https://api.stripe.com/v1/payment_intents'),
        headers: {
          'Authorization': 'Bearer $_stripeSecretKey',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'amount': amountInPaise.toString(),
          'currency': currency.toLowerCase(),
          'payment_method_types[]': 'card',
          'metadata[booking_id]': bookingId,
          'metadata[user_id]': userId,
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['client_secret'] as String;
      } else {
        throw Exception('Failed to create payment intent: ${response.body}');
      }
    } catch (e) {
      throw Exception('Payment intent creation failed: $e');
    }
  }
}
