-- Add customer name/phone to bookings and payments for admin visibility
alter table if exists public.bookings
  add column if not exists customer_name text,
  add column if not exists customer_phone text;

alter table if exists public.payments
  add column if not exists customer_name text,
  add column if not exists customer_phone text;
