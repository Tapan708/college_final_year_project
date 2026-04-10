# Quick Start - Stripe Payment Integration

## 🚀 Get Started in 5 Minutes

### Step 1: Get Stripe Test Keys (2 minutes)

1. Go to https://dashboard.stripe.com/register
2. Create a free account
3. Go to https://dashboard.stripe.com/test/apikeys
4. Copy these two keys:
   - **Publishable key**: `pk_test_...`
   - **Secret key**: `sk_test_...`

### Step 2: Update Your Flutter App (1 minute)

**File: `lib/core/constants/supabase_constants.dart`**

Replace this line:
```dart
static const String stripePublishableKey = 'pk_test_YOUR_STRIPE_PUBLISHABLE_KEY';
```

With your actual key:
```dart
static const String stripePublishableKey = 'pk_test_51abc123...'; // Your key here
```

### Step 3: Choose Backend Option (2 minutes)

You have 3 options:

#### ⭐ OPTION A: Quick Test (Easiest - Start Here)

**File: `lib/services/stripe_service.dart`**

Update the secret key:
```dart
static const String _stripeSecretKey = 'sk_test_51abc123...'; // Your secret key
```

**File: `lib/features/bookings/screens/booking_summary_screen.dart`**

The code already uses `createPaymentIntentDirect()` - no changes needed!

⚠️ **Note**: This is for testing only. Don't use in production.

#### 🔥 OPTION B: Supabase Edge Function (Recommended)

1. Install Supabase CLI:
```bash
brew install supabase/tap/supabase
```

2. Login to Supabase:
```bash
supabase login
```

3. Link your project:
```bash
cd /Users/imac/Documents/hotel
supabase link --project-ref YOUR_PROJECT_REF
```

4. Set Stripe secret as environment variable:
```bash
supabase secrets set STRIPE_SECRET_KEY=sk_test_YOUR_KEY
```

5. Deploy the function:
```bash
supabase functions deploy create-payment-intent --no-verify-jwt
```

6. Update `booking_summary_screen.dart`:
```dart
// Change this line:
final clientSecret = await StripeService.createPaymentIntentDirect(

// To this:
final clientSecret = await StripeService.createPaymentIntent(
```

#### 🌐 OPTION C: Node.js Backend

See `STRIPE_SETUP.md` for detailed instructions.

### Step 4: Install Dependencies

```bash
cd /Users/imac/Documents/hotel
flutter pub get
```

### Step 5: Run & Test

```bash
flutter run
```

**Test with these cards:**
- ✅ Success: `4242 4242 4242 4242`
- ❌ Decline: `4000 0000 0000 9995`
- 🔐 3D Secure: `4000 0025 0000 3155`

Use any future expiry date, any 3-digit CVC, any ZIP code.

## 📱 Testing Flow

1. Open app
2. Browse hotels
3. Select a package
4. Choose dates
5. Click "Pay Advance"
6. Enter test card: `4242 4242 4242 4242`
7. Complete payment
8. See "Booking Confirmed!" ✅

## 🔍 Verify Payment

1. Go to https://dashboard.stripe.com/test/payments
2. You'll see your test payment
3. Check your Supabase database:
   - `bookings` table: status = 'confirmed'
   - `payments` table: new payment record

## ⚠️ Common Issues

**"No publishable key"**
- Check you updated `supabase_constants.dart`
- Key should start with `pk_test_`

**"Payment intent creation failed"**
- Check you updated secret key in `stripe_service.dart`
- Key should start with `sk_test_`

**"Stripe not initialized"**
- Run `flutter clean && flutter pub get`
- Restart your app

**Payment sheet doesn't show**
- Make sure you're using test keys (not live keys)
- Check internet connection

## 🎯 Next Steps

Once testing works:

1. ✅ Test on real device (not just simulator)
2. ✅ Test on Android and iOS
3. ✅ Deploy backend (Option B or C)
4. ✅ Remove direct API calls
5. ✅ Test web version
6. ✅ Switch to live keys for production

## 📚 Need Help?

- Read `STRIPE_SETUP.md` for detailed guide
- Check Stripe docs: https://stripe.com/docs
- Flutter Stripe: https://pub.dev/packages/flutter_stripe

## 🎉 You're Done!

Your payment integration is ready. Users can now:
- ✅ Pay advance (50%) via Stripe
- ✅ Get booking confirmation
- ✅ See payment in dashboard
- ✅ Pay remaining at check-in
