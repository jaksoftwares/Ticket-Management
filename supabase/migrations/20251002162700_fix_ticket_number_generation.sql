-- Fix generate_ticket_number function to run with elevated privileges
-- This allows anonymous users to call the function for ticket submission

CREATE OR REPLACE FUNCTION generate_ticket_number()
RETURNS text
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  year text;
  count_tickets int;
  ticket_num text;
BEGIN
  year := EXTRACT(YEAR FROM now())::text;

  SELECT COUNT(*) INTO count_tickets
  FROM tickets
  WHERE EXTRACT(YEAR FROM created_at) = EXTRACT(YEAR FROM now());

  ticket_num := 'DDS-' || year || '-' || LPAD((count_tickets + 1)::text, 4, '0');

  RETURN ticket_num;
END;
$$;

-- Drop existing policies to avoid conflicts
DROP POLICY IF EXISTS "Anyone can submit tickets" ON tickets;
DROP POLICY IF EXISTS "Authenticated users can submit tickets" ON tickets;

-- Allow any user (anonymous or authenticated) to submit tickets
CREATE POLICY "Anyone can submit tickets"
  ON tickets FOR INSERT
  TO public
  WITH CHECK (true);

-- Allow users to create their own admin profile during signup
CREATE POLICY "Users can create their own admin profile"
  ON admin_users FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = id);