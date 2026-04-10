#!/bin/bash

# Supabase Edge Function Deployment Script
# This script deploys the Stripe payment intent function to Supabase

echo "🚀 Deploying Stripe Payment Function to Supabase..."
echo ""

# Check if Supabase CLI is installed
if ! command -v supabase &> /dev/null
then
    echo "❌ Supabase CLI not found!"
    echo "Install it with: brew install supabase/tap/supabase"
    echo "Or visit: https://supabase.com/docs/guides/cli"
    exit 1
fi

echo "✅ Supabase CLI found"
echo ""

# Check if logged in
echo "Checking Supabase login status..."
if ! supabase projects list &> /dev/null
then
    echo "❌ Not logged in to Supabase"
    echo "Run: supabase login"
    exit 1
fi

echo "✅ Logged in to Supabase"
echo ""

# Prompt for Stripe secret key
echo "Enter your Stripe SECRET key (starts with sk_test_ or sk_live_):"
read -r STRIPE_KEY

if [[ ! $STRIPE_KEY =~ ^sk_(test|live)_ ]]; then
    echo "❌ Invalid Stripe key format"
    exit 1
fi

echo ""
echo "Setting Stripe secret key..."
supabase secrets set STRIPE_SECRET_KEY="$STRIPE_KEY"

if [ $? -eq 0 ]; then
    echo "✅ Secret key set successfully"
else
    echo "❌ Failed to set secret key"
    exit 1
fi

echo ""
echo "Deploying function..."
supabase functions deploy create-payment-intent --no-verify-jwt

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Function deployed successfully!"
    echo ""
    echo "Your function URL:"
    echo "https://YOUR_PROJECT_REF.supabase.co/functions/v1/create-payment-intent"
    echo ""
    echo "Next steps:"
    echo "1. Update stripe_service.dart to use createPaymentIntent() instead of createPaymentIntentDirect()"
    echo "2. Test the payment flow in your app"
    echo "3. Check function logs: supabase functions logs create-payment-intent"
else
    echo "❌ Deployment failed"
    exit 1
fi
