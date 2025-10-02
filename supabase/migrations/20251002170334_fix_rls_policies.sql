-- Fix RLS policies to allow ticket submissions
-- Drop existing INSERT policies that may be causing issues
DROP POLICY IF EXISTS "Anyone can submit tickets" ON tickets;
DROP POLICY IF EXISTS "Authenticated users can submit tickets" ON tickets;
DROP POLICY IF EXISTS "Public can submit tickets" ON tickets;

-- Allow anonymous users to submit tickets
CREATE POLICY "Anonymous users can submit tickets"
  ON tickets FOR INSERT
  TO anon
  WITH CHECK (true);

-- Allow authenticated users to submit tickets
CREATE POLICY "Authenticated users can submit tickets"
  ON tickets FOR INSERT
  TO authenticated
  WITH CHECK (true);

-- Ensure admins can still view and update
-- (These should already exist from previous migrations)