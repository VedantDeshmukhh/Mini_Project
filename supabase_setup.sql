-- ============================================================
-- Smart Medicine Reminder App — Supabase SQL Setup Script
-- Run this in: Supabase Dashboard → SQL Editor → New Query
-- ============================================================

-- 1. USERS TABLE
-- Stores user profile info linked to Supabase Auth user ID.
CREATE TABLE IF NOT EXISTS public.users (
    id          UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    full_name   TEXT NOT NULL DEFAULT '',
    age         INTEGER NOT NULL DEFAULT 0,
    phone       TEXT NOT NULL DEFAULT '',
    email       TEXT NOT NULL DEFAULT '',
    caretaker_phone1 TEXT NOT NULL DEFAULT '',
    caretaker_phone2 TEXT NOT NULL DEFAULT '',
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Enable Row Level Security (RLS) — users can only see their own data
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own profile"
    ON public.users FOR SELECT
    USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile"
    ON public.users FOR INSERT
    WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can update own profile"
    ON public.users FOR UPDATE
    USING (auth.uid() = id);

-- ============================================================

-- 2. MEDICINES TABLE
-- Each medicine belongs to one user (One-to-Many).
CREATE TABLE IF NOT EXISTS public.medicines (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id     UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    name        TEXT NOT NULL DEFAULT '',
    dosage      TEXT NOT NULL DEFAULT '',
    type        TEXT NOT NULL DEFAULT 'After Food', -- Before Food / After Food / With Food
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.medicines ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage own medicines"
    ON public.medicines FOR ALL
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- ============================================================

-- 3. REMINDERS TABLE
-- Each reminder belongs to one medicine (One-to-Many).
CREATE TABLE IF NOT EXISTS public.reminders (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    medicine_id UUID NOT NULL REFERENCES public.medicines(id) ON DELETE CASCADE,
    time        TEXT NOT NULL DEFAULT '',   -- e.g. "08:00 AM"
    status      TEXT NOT NULL DEFAULT 'pending', -- pending / taken / missed
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.reminders ENABLE ROW LEVEL SECURITY;

-- Reminders are accessible by the user who owns the medicine
CREATE POLICY "Users can manage own reminders"
    ON public.reminders FOR ALL
    USING (
        auth.uid() = (
            SELECT user_id FROM public.medicines WHERE id = medicine_id
        )
    )
    WITH CHECK (
        auth.uid() = (
            SELECT user_id FROM public.medicines WHERE id = medicine_id
        )
    );

-- ============================================================

-- 4. HEART_RATES TABLE
-- Stores heart rate readings linked to a user (One-to-Many).
CREATE TABLE IF NOT EXISTS public.heart_rates (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id     UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    bpm         INTEGER NOT NULL DEFAULT 72,
    timestamp   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.heart_rates ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage own heart rates"
    ON public.heart_rates FOR ALL
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- ============================================================

-- 5. PRESCRIPTIONS TABLE
-- Stores scanned prescription records for a user.
CREATE TABLE IF NOT EXISTS public.prescriptions (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    image_url       TEXT NOT NULL DEFAULT '',
    extracted_text  TEXT NOT NULL DEFAULT '',
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.prescriptions ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage own prescriptions"
    ON public.prescriptions FOR ALL
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- ============================================================
-- DONE! All 5 tables created with RLS policies.
-- ============================================================
