# 💳 Payment Flow Diagram

## Complete Payment Process

```
┌─────────────────────────────────────────────────────────────────┐
│                    USER INTERACTION                              │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
                    ┌──────────────────┐
                    │  User clicks      │
                    │  "Pay Advance"    │
                    └──────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                    BOOKING CREATION                              │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
                    ┌──────────────────┐
                    │  Create Booking  │
                    │  in Database     │
                    │                  │
                    │  Status: pending │
                    │  Payment: unpaid │
                    └──────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                    PAYMENT INTENT CREATION                       │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
                    ┌──────────────────┐
                    │  Call Backend    │
                    │  (Supabase Edge  │
                    │   Function or    │
                    │   Custom Server) │
                    └──────────────────┘
                              │
                              ▼
                    ┌──────────────────┐
                    │  Backend calls   │
                    │  Stripe API      │
                    │  Creates Payment │
                    │  Intent          │
                    └──────────────────┘
                              │
                              ▼
                    ┌──────────────────┐
                    │  Returns         │
                    │  client_secret   │
                    └──────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                    PAYMENT PROCESSING                            │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
                    ┌──────────────────┐
                    │  Initialize      │
                    │  Stripe Payment  │
                    │  Sheet           │
                    └──────────────────┘
                              │
                              ▼
                    ┌──────────────────┐
                    │  Show Payment    │
                    │  Sheet to User   │
                    │                  │
                    │  [Card Input UI] │
                    └──────────────────┘
                              │
                              ▼
                    ┌──────────────────┐
                    │  User enters     │
                    │  card details    │
                    └──────────────────┘
                              │
                              ▼
                    ┌──────────────────┐
                    │  Stripe securely │
                    │  processes       │
                    │  payment         │
                    └──────────────────┘
                              │
                    ┌─────────┴─────────┐
                    │                   │
                    ▼                   ▼
            ┌──────────────┐    ┌──────────────┐
            │   SUCCESS    │    │    FAILED    │
            └──────────────┘    └──────────────┘
                    │                   │
                    ▼                   ▼
┌─────────────────────────────────────────────────────────────────┐
│                    DATABASE UPDATE                               │
└─────────────────────────────────────────────────────────────────┘
                    │                   │
                    ▼                   ▼
        ┌──────────────────┐    ┌──────────────┐
        │  Record Payment  │    │  Show Error  │
        │  in payments     │    │  Message     │
        │  table           │    │              │
        │                  │    │  Keep booking│
        │  payment_status: │    │  as pending  │
        │  'completed'     │    └──────────────┘
        └──────────────────┘
                    │
                    ▼
        ┌──────────────────┐
        │  Update Booking  │
        │                  │
        │  booking_status: │
        │  'confirmed'     │
        │                  │
        │  payment_status: │
        │  'advance_paid'  │
        │                  │
        │  advance_paid:   │
        │  [amount]        │
        └──────────────────┘
                    │
                    ▼
┌─────────────────────────────────────────────────────────────────┐
│                    USER FEEDBACK                                 │
└─────────────────────────────────────────────────────────────────┘
                    │
                    ▼
        ┌──────────────────┐
        │  Show Success    │
        │  Dialog          │
        │                  │
        │  ✅ Booking      │
        │  Confirmed!      │
        └──────────────────┘
                    │
                    ▼
        ┌──────────────────┐
        │  Redirect to     │
        │  "My Bookings"   │
        │  page            │
        └──────────────────┘
```

## Database Tables Structure

### Bookings Table
```
┌─────────────────────────────────────────────────────────────┐
│                      BOOKINGS TABLE                          │
├─────────────────────────────────────────────────────────────┤
│  id                  UUID (PK)                               │
│  user_id             UUID (FK → profiles)                    │
│  hotel_id            UUID (FK → hotels)                      │
│  package_id          UUID (FK → packages)                    │
│  admin_id            UUID (FK → profiles)                    │
│  start_date          DATE                                    │
│  end_date            DATE                                    │
│  booking_status      TEXT (pending/confirmed/completed)      │
│  payment_status      TEXT (unpaid/advance_paid/fully_paid)   │
│  advance_paid        NUMERIC                                 │
│  total_amount        NUMERIC                                 │
│  special_requests    TEXT (nullable)                         │
│  booking_date        TIMESTAMP                               │
│  created_at          TIMESTAMP                               │
└─────────────────────────────────────────────────────────────┘
```

### Payments Table
```
┌─────────────────────────────────────────────────────────────┐
│                      PAYMENTS TABLE                          │
├─────────────────────────────────────────────────────────────┤
│  id                        UUID (PK)                         │
│  booking_id                UUID (FK → bookings)              │
│  user_id                   UUID (FK → profiles)              │
│  admin_id                  UUID (FK → profiles)              │
│  hotel_id                  UUID (FK → hotels)                │
│  stripe_payment_intent_id  TEXT (unique)                     │
│  payment_amount            NUMERIC                           │
│  currency                  TEXT (INR)                        │
│  payment_date              TIMESTAMP                         │
│  payment_type              TEXT (advance/full/remaining)     │
│  payment_status            TEXT (completed/failed/refunded)  │
│  payment_method            TEXT (card)                       │
│  notes                     TEXT (nullable)                   │
│  created_at                TIMESTAMP                         │
└─────────────────────────────────────────────────────────────┘
```

## Status Flow

### Booking Status Flow
```
pending ──────► confirmed ──────► completed
   │                                   │
   └───────────────► cancelled ◄───────┘
```

### Payment Status Flow
```
unpaid ──────► advance_paid ──────► fully_paid
```

## Code Flow

### 1. booking_summary_screen.dart
```dart
_proceedToPayment() {
  ├─ Create booking (pending, unpaid)
  ├─ Create payment intent via backend
  ├─ Show Stripe payment sheet
  ├─ Process payment
  └─ On success:
      ├─ Record payment
      └─ Update booking (confirmed, advance_paid)
}
```

### 2. stripe_service.dart
```dart
createPaymentIntent() {
  ├─ Convert amount to paise
  ├─ Call backend endpoint
  ├─ Backend calls Stripe API
  └─ Return client_secret
}
```

### 3. bookings_provider.dart
```dart
createBooking() {
  └─ Call bookingsRepository.createBooking()
      └─ Insert into bookings table

recordPayment() {
  ├─ Call paymentsRepository.createPaymentRecord()
  │   └─ Insert into payments table
  └─ Call bookingsRepository.updateBookingAfterPayment()
      └─ Update bookings table
}
```

## Security Flow

```
Flutter App                Backend              Stripe
    │                         │                   │
    │  1. Request payment     │                   │
    ├────────────────────────►│                   │
    │                         │  2. Create intent │
    │                         ├──────────────────►│
    │                         │  3. Return secret │
    │                         │◄──────────────────┤
    │  4. Return secret       │                   │
    │◄────────────────────────┤                   │
    │                         │                   │
    │  5. Show payment sheet  │                   │
    │  (with client_secret)   │                   │
    │                         │                   │
    │  6. Process payment     │                   │
    ├─────────────────────────────────────────────►│
    │  7. Payment result      │                   │
    │◄─────────────────────────────────────────────┤
    │                         │                   │
    │  8. Update database     │                   │
    │                         │                   │
```

## Error Handling

```
Payment Attempt
      │
      ├─ Success ──────► Record payment ──► Update booking ──► Show success
      │
      ├─ Declined ─────► Show error ──────► Keep booking pending
      │
      ├─ Cancelled ────► Show message ────► Keep booking pending
      │
      └─ Network Error ► Show error ──────► Keep booking pending
```

## Test Cards Flow

```
4242 4242 4242 4242 ──► ✅ Immediate success
4000 0025 0000 3155 ──► 🔐 3D Secure challenge ──► Success
4000 0000 0000 9995 ──► ❌ Declined
```

## Production vs Test Mode

```
Test Mode (pk_test_, sk_test_)
  ├─ Use test cards
  ├─ No real money
  ├─ Stripe test dashboard
  └─ Safe for development

Production Mode (pk_live_, sk_live_)
  ├─ Real cards only
  ├─ Real money transactions
  ├─ Stripe live dashboard
  └─ Requires compliance
```
