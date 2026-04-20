-- Run this script in the Supabase SQL Editor to update your tables with the new features:

-- 1. Add 'frequency' column to medicines table so we can track daily doses (1x, 2x, 3x, custom)
ALTER TABLE public.medicines 
ADD COLUMN IF NOT EXISTS frequency INTEGER NOT NULL DEFAULT 1;

-- No other table structure changes are required for this update.
