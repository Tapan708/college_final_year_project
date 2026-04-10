# Stripe Payment Integration Setup Guide

## Overview
This guide will help you integrate Stripe payment processing into your HotelOS Flutter app.

## Prerequisites
1. Stripe account (sign up at https://stripe.com)
2. Node.js installed (for backend)
3. Flutter project with flutter_stripe package

## Step 1: Get Stripe API Keys

1. Go to https://dashboard.stripe.com/test/apikeys
2. Copy your **Publishable key** (starts with `pk_test_`)
3. Copy your **Secret key** (starts with `sk_test_`)

## Step 2: Configure Flutter App

### Update Stripe Keys in Flutter

Edit `lib/core/constants/supabase_constants.dart`:

```dart
class AppConstants {
  // Replace with your actual Stripe publishable key
  static const String stripePublishableKey = 'pk_test_YOUR_KEY_HERE';
}
```

### Update Stripe Service

Edit `lib/services/stripe_service.dart`:

**Option A: Using Backend (RECOMMENDED for production)**
```dart
static const String _backendUrl = 'https://your-backend-url.com/create-payment-intent';
```

**Option B: Direct API (ONLY for testing)**
```dart
static const String _stripeSecretKey = 'sk_test_YOUR_SECRET_KEY_HERE';
```

⚠️ **IMPORTANT**: Never use secret keys in production Flutter apps. Always use a backend.

## Step 3: Setup Backend (Recommended)

### Option A: Deploy to Vercel (Easiest)

1. Install Vercel CLI:
```bash
npm install -g vercel
```

2. Navigate to backend folder:
```bash
cd backend
npm install
```

3. Create `vercel.json`:
```json
{
  "version": 2,
  "builds": [
    {
      "src": "server.js",
      "use": "@vercel/node"
    }
  ],
  "routes": [
    {
      "src": "/(.*)",
      "dest": "server.js"
    }
  ]
}
```

4. Deploy:
```bash
vercel
```

5. Update `stripe_service.dart` with your Vercel URL

### Option B: Deploy to AWS Lambda

1. Install Serverless Framework:
```bash
npm install -g serverless
```

2. Create `serverless.yml` in backend folder
3. Deploy with `serverless deploy`

### Option C: Use Supabase Edge Functions

Create a Supabase Edge Function:

```typescript
// supabase/functions/create-payment-intent/index.ts
import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import Stripe from 'https://esm.sh/stripe@14.0.0'

const stripe = new Stripe(Deno.env.get('STRIPE_SECRET_KEY') || '', {
  apiVersion: '2023-10-16',
})

serve(async (req) => {
  try {
    const { amount, currency, metadata } = await req.json()

    const paymentIntent = await stripe.paymentIntents.create({
      amount,
      currency,
      payment_method_types: ['card'],
      metadata,
    })

    return new Response(
      JSON.stringify({ clientSecret: paymentIntent.client_secret }),
      { headers: { "Content-Type": "application/json" } }
    )
  } catch (error) {
    return new Response(
      JSON.stringify({ error: error.message }),
      { status: 400, headers: { "Content-Type": "application/json" } }
    )
  }
})
```

Deploy:
```bash
supabase functions deploy create-payment-intent --no-verify-jwt
```

Update `stripe_service.dart`:
```dart
static const String _backendUrl = 'https://YOUR_PROJECT.supabase.co/functions/v1/create-payment-intent';
```

## Step 4: Database Structure

Your database already has the correct structure:

### Bookings Table
- `id` (uuid, primary key)
- `user_id` (uuid, foreign key)
- `hotel_id` (uuid, foreign key)
- `package_id` (uuid, foreign key)
- `admin_id` (uuid, foreign key)
- `start_date` (date)
- `end_date` (date)
- `booking_status` (text: 'pending', 'confirmed', 'cancelled', 'completed')
- `payment_status` (text: 'unpaid', 'advance_paid', 'fully_paid')
- `advance_paid` (numeric)
- `total_amount` (numeric)
- `special_requests` (text, nullable)
- `created_at` (timestamp)

### Payments Table
- `id` (uuid, primary key)
- `booking_id` (uuid, foreign key)
- `user_id` (uuid, foreign key)
- `admin_id` (uuid, foreign key)
- `hotel_id` (uuid, foreign key)
- `stripe_payment_intent_id` (text)
- `payment_amount` (numeric)
- `currency` (text)
- `payment_date` (timestamp)
- `payment_type` (text: 'advance', 'full', 'remaining')
- `payment_status` (text: 'pending', 'completed', 'failed', 'refunded')
- `payment_method` (text)
- `notes` (text, nullable)
- `created_at` (timestamp)

## Step 5: Testing

### Test Cards (Stripe Test Mode)

**Successful Payment:**
- Card: 4242 4242 4242 4242
- Expiry: Any future date
- CVC: Any 3 digits
- ZIP: Any 5 digits

**Payment Requires Authentication:**
- Card: 4000 0025 0000 3155

**Payment Declined:**
- Card: 4000 0000 0000 9995

## Step 6: Run Your App

1. Install dependencies:
```bash
flutter pub get
```

2. Run the app:
```bash
flutter run
```

3. Test the payment flow:
   - Select a hotel package
   - Fill in booking details
   - Click "Pay Advance"
   - Complete payment with test card
   - Verify booking is confirmed

## Step 7: Web Support

For web support, add to `web/index.html` before `</head>`:

```html
<script src="https://js.stripe.com/v3/"></script>
```

## Step 8: Production Checklist

Before going live:

1. ✅ Replace test keys with live keys (pk_live_ and sk_live_)
2. ✅ Deploy backend to production server
3. ✅ Enable webhook endpoints in Stripe Dashboard
4. ✅ Test with real cards in small amounts
5. ✅ Implement proper error logging
6. ✅ Add refund functionality if needed
7. ✅ Review Stripe's compliance requirements
8. ✅ Enable 3D Secure authentication
9. ✅ Set up proper SSL certificates
10. ✅ Test on all platforms (iOS, Android, Web)

## Payment Flow

1. User clicks "Pay Advance"
2. App creates booking in database (status: pending)
3. App calls backend to create Stripe PaymentIntent
4. Backend returns client_secret
5. App shows Stripe payment sheet
6. User enters card details
7. Stripe processes payment
8. On success: App records payment and updates booking status
9. User sees confirmation dialog

## Troubleshooting

**Error: "No publishable key"**
- Check that you've set the key in `supabase_constants.dart`
- Verify key starts with `pk_test_` or `pk_live_`

**Error: "Payment intent creation failed"**
- Check backend is running and accessible
- Verify secret key is correct
- Check network connectivity

**Payment sheet doesn't appear**
- Ensure flutter_stripe is properly initialized in main.dart
- Check platform-specific setup (iOS/Android)

**Database errors**
- Verify all foreign keys exist
- Check user is authenticated
- Ensure proper RLS policies in Supabase

## Support

- Stripe Documentation: https://stripe.com/docs
- Flutter Stripe Plugin: https://pub.dev/packages/flutter_stripe
- Supabase Documentation: https://supabase.com/docs

## Security Notes

⚠️ **NEVER** commit API keys to version control
⚠️ **NEVER** use secret keys in Flutter app
⚠️ **ALWAYS** validate payments on backend
⚠️ **ALWAYS** use HTTPS for backend endpoints
