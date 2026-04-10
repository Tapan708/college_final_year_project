-- ============================================================
-- FIX: Add RLS Policy for User Booking Updates
-- This allows users to update their own bookings after payment
-- ============================================================

-- Add policy to allow users to update their own bookings
-- This is needed for payment flow to update advance_paid, payment_status, and booking_status
DROP POLICY IF EXISTS "bookings_update_user_own" ON public.bookings;

CREATE POLICY "bookings_update_user_own"
    ON public.bookings FOR UPDATE
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- Verify the policy was created
SELECT 
    schemaname,
    tablename,
    policyname,
    permissive,
    roles,
    cmd
FROM pg_policies 
WHERE tablename = 'bookings' 
ORDER BY policyname;
