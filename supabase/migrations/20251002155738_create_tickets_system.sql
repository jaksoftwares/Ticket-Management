/*
  # Dovepeak Digital Solutions Ticketing System

  ## Overview
  Creates a comprehensive ticketing system for managing customer service requests
  with admin authentication and email notifications.

  ## New Tables
  
  ### `tickets`
  - `id` (uuid, primary key) - Unique ticket identifier
  - `ticket_number` (text, unique) - Human-readable ticket number (e.g., DDS-2024-0001)
  - `name` (text) - Customer full name
  - `email` (text) - Customer email address
  - `phone` (text, optional) - Customer phone number
  - `subject` (text) - Brief description of the issue
  - `description` (text) - Detailed description of the service request
  - `priority` (text) - Priority level: low, medium, high, urgent
  - `status` (text) - Current status: open, in_progress, resolved, closed
  - `created_at` (timestamptz) - Timestamp of ticket creation
  - `updated_at` (timestamptz) - Timestamp of last update
  - `resolved_at` (timestamptz, optional) - Timestamp when ticket was resolved
  - `admin_notes` (text, optional) - Internal notes from admin
  
  ### `admin_users`
  - `id` (uuid, primary key, references auth.users)
  - `email` (text) - Admin email
  - `full_name` (text) - Admin full name
  - `created_at` (timestamptz) - Account creation timestamp

  ## Security
  
  ### Tickets Table
  - Enable RLS on `tickets` table
  - Public can INSERT tickets (for submitting requests)
  - Only authenticated admins can SELECT, UPDATE tickets
  - No one can DELETE tickets (data preservation)
  
  ### Admin Users Table
  - Enable RLS on `admin_users` table
  - Only authenticated users can read their own admin profile
  
  ## Indexes
  - Index on ticket_number for fast lookups
  - Index on email for customer ticket history
  - Index on status for filtering
  - Index on created_at for sorting
*/

-- Create tickets table
CREATE TABLE IF NOT EXISTS tickets (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  ticket_number text UNIQUE NOT NULL,
  name text NOT NULL,
  email text NOT NULL,
  phone text,
  subject text NOT NULL,
  description text NOT NULL,
  priority text NOT NULL DEFAULT 'medium' CHECK (priority IN ('low', 'medium', 'high', 'urgent')),
  status text NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'in_progress', 'resolved', 'closed')),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now(),
  resolved_at timestamptz,
  admin_notes text
);

-- Create admin_users table
CREATE TABLE IF NOT EXISTS admin_users (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email text UNIQUE NOT NULL,
  full_name text NOT NULL,
  created_at timestamptz DEFAULT now()
);

-- Create indexes for performance
CREATE INDEX IF NOT EXISTS idx_tickets_ticket_number ON tickets(ticket_number);
CREATE INDEX IF NOT EXISTS idx_tickets_email ON tickets(email);
CREATE INDEX IF NOT EXISTS idx_tickets_status ON tickets(status);
CREATE INDEX IF NOT EXISTS idx_tickets_created_at ON tickets(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_tickets_priority ON tickets(priority);

-- Enable Row Level Security
ALTER TABLE tickets ENABLE ROW LEVEL SECURITY;
ALTER TABLE admin_users ENABLE ROW LEVEL SECURITY;

-- RLS Policies for tickets table

-- Allow anyone to insert tickets (public submission)
CREATE POLICY "Anyone can submit tickets"
  ON tickets FOR INSERT
  TO anon
  WITH CHECK (true);

-- Allow authenticated admins to view all tickets
CREATE POLICY "Admins can view all tickets"
  ON tickets FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM admin_users
      WHERE admin_users.id = auth.uid()
    )
  );

-- Allow authenticated admins to update tickets
CREATE POLICY "Admins can update tickets"
  ON tickets FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM admin_users
      WHERE admin_users.id = auth.uid()
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM admin_users
      WHERE admin_users.id = auth.uid()
    )
  );

-- RLS Policies for admin_users table

-- Admins can view their own profile
CREATE POLICY "Admins can view own profile"
  ON admin_users FOR SELECT
  TO authenticated
  USING (auth.uid() = id);

-- Create function to generate ticket numbers
CREATE OR REPLACE FUNCTION generate_ticket_number()
RETURNS text
LANGUAGE plpgsql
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

-- Create function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger for updated_at
CREATE TRIGGER update_tickets_updated_at
  BEFORE UPDATE ON tickets
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();