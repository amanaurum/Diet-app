-- ============================================================================
-- Phase 4-6 Migration — CGM, Community, Wearables, Marketplace, Body Scan, Gym
-- Run in Supabase SQL Editor
-- ============================================================================

-- ══════════════════════════════════════════════════════════════════════════════
-- PHASE 4 — CGM
-- ══════════════════════════════════════════════════════════════════════════════

CREATE TABLE IF NOT EXISTS public.cgm_readings (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id       UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  glucose_mg_dl NUMERIC(5,1) NOT NULL,
  source        TEXT NOT NULL DEFAULT 'manual',  -- manual, dexcom, libre
  measured_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.cgm_readings ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users manage own CGM readings"
  ON public.cgm_readings FOR ALL
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);
CREATE INDEX idx_cgm_user_date ON public.cgm_readings (user_id, measured_at DESC);

-- ══════════════════════════════════════════════════════════════════════════════
-- PHASE 5 — Community Recipes
-- ══════════════════════════════════════════════════════════════════════════════

CREATE TABLE IF NOT EXISTS public.community_recipes (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id     UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  recipe_id   UUID REFERENCES public.recipes(id),
  name        TEXT NOT NULL,
  description TEXT,
  author_name TEXT,
  tags        JSONB DEFAULT '[]'::jsonb,
  servings    INTEGER DEFAULT 1,
  calories    INTEGER,
  protein_g   NUMERIC(5,1),
  is_public   BOOLEAN DEFAULT true,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.community_recipes ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Anyone can read public community recipes"
  ON public.community_recipes FOR SELECT USING (is_public = true);
CREATE POLICY "Users manage own community recipes"
  ON public.community_recipes FOR ALL
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);
CREATE INDEX idx_community_recipes_date ON public.community_recipes (created_at DESC);

CREATE TABLE IF NOT EXISTS public.recipe_ratings (
  id        UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id   UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  recipe_id UUID NOT NULL REFERENCES public.community_recipes(id) ON DELETE CASCADE,
  score     INTEGER NOT NULL CHECK (score >= 1 AND score <= 5),
  comment   TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(user_id, recipe_id)
);

ALTER TABLE public.recipe_ratings ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Anyone can read ratings"
  ON public.recipe_ratings FOR SELECT USING (true);
CREATE POLICY "Users manage own ratings"
  ON public.recipe_ratings FOR ALL
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE TABLE IF NOT EXISTS public.saved_recipes (
  id        UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id   UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  recipe_id UUID NOT NULL REFERENCES public.community_recipes(id) ON DELETE CASCADE,
  saved_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(user_id, recipe_id)
);

ALTER TABLE public.saved_recipes ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users manage own saved recipes"
  ON public.saved_recipes FOR ALL
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- ══════════════════════════════════════════════════════════════════════════════
-- PHASE 5 — Wearables (activity_logs already exists, add missing columns)
-- ══════════════════════════════════════════════════════════════════════════════

ALTER TABLE public.activity_logs
  ADD COLUMN IF NOT EXISTS heart_rate_avg INTEGER,
  ADD COLUMN IF NOT EXISTS sleep_hours NUMERIC(3,1);

-- ══════════════════════════════════════════════════════════════════════════════
-- PHASE 5 — Dietitian Marketplace
-- ══════════════════════════════════════════════════════════════════════════════

CREATE TABLE IF NOT EXISTS public.dietitians (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name            TEXT NOT NULL,
  speciality      TEXT,
  city            TEXT,
  bio             TEXT,
  photo_url       TEXT,
  experience_years INTEGER DEFAULT 0,
  rating          NUMERIC(2,1) DEFAULT 0,
  price_inr       INTEGER DEFAULT 500,
  is_active       BOOLEAN DEFAULT true,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.dietitians ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Anyone can read active dietitians"
  ON public.dietitians FOR SELECT USING (is_active = true);
CREATE INDEX idx_dietitians_rating ON public.dietitians (rating DESC);

CREATE TABLE IF NOT EXISTS public.bookings (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id       UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  dietitian_id  UUID NOT NULL REFERENCES public.dietitians(id) ON DELETE CASCADE,
  slot_time     TIMESTAMPTZ,
  status        TEXT NOT NULL DEFAULT 'pending',  -- pending, confirmed, cancelled, completed
  notes         TEXT,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.bookings ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users manage own bookings"
  ON public.bookings FOR ALL
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);
CREATE INDEX idx_bookings_user ON public.bookings (user_id, slot_time DESC);

CREATE TABLE IF NOT EXISTS public.dietitian_reviews (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id       UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  dietitian_id  UUID NOT NULL REFERENCES public.dietitians(id) ON DELETE CASCADE,
  score         INTEGER NOT NULL CHECK (score >= 1 AND score <= 5),
  comment       TEXT,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(user_id, dietitian_id)
);

ALTER TABLE public.dietitian_reviews ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Anyone can read reviews"
  ON public.dietitian_reviews FOR SELECT USING (true);
CREATE POLICY "Users manage own reviews"
  ON public.dietitian_reviews FOR ALL
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- ══════════════════════════════════════════════════════════════════════════════
-- PHASE 6 — Body Scans
-- ══════════════════════════════════════════════════════════════════════════════

CREATE TABLE IF NOT EXISTS public.body_scans (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id         UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  body_type       TEXT,
  body_fat_range  TEXT,
  fat_distribution TEXT,
  posture_issues  JSONB DEFAULT '[]'::jsonb,
  muscle_imbalances JSONB DEFAULT '[]'::jsonb,
  problem_areas   JSONB DEFAULT '[]'::jsonb,
  symmetry_score  NUMERIC(3,1),
  exercise_plan   JSONB DEFAULT '[]'::jsonb,
  dietary_adjustments JSONB DEFAULT '[]'::jsonb,
  south_asian_risk_flags JSONB DEFAULT '[]'::jsonb,
  full_analysis   JSONB NOT NULL,
  front_photo_url TEXT,
  side_photo_url  TEXT,
  back_photo_url  TEXT,
  scanned_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.body_scans ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users manage own body scans"
  ON public.body_scans FOR ALL
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);
CREATE INDEX idx_body_scans_user ON public.body_scans (user_id, scanned_at DESC);

-- ══════════════════════════════════════════════════════════════════════════════
-- PHASE 6 — Workout Logs (Gym Scanner)
-- ══════════════════════════════════════════════════════════════════════════════

CREATE TABLE IF NOT EXISTS public.workout_logs (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id         UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  machine_name    TEXT,
  exercise_name   TEXT NOT NULL,
  target_muscles  JSONB DEFAULT '[]'::jsonb,
  sets            INTEGER,
  reps            TEXT,
  weight_kg       NUMERIC(5,1),
  logged_at       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.workout_logs ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users manage own workout logs"
  ON public.workout_logs FOR ALL
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);
CREATE INDEX idx_workout_logs_user_date ON public.workout_logs (user_id, logged_at DESC);

-- ══════════════════════════════════════════════════════════════════════════════
-- WELLNESS — Mood Logs
-- ══════════════════════════════════════════════════════════════════════════════

CREATE TABLE IF NOT EXISTS public.mood_logs (
  id        UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id   UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  mood      TEXT NOT NULL,       -- great, good, okay, low, stressed
  score     INTEGER NOT NULL CHECK (score >= 1 AND score <= 5),
  notes     TEXT,
  logged_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.mood_logs ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users manage own mood logs"
  ON public.mood_logs FOR ALL
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);
CREATE INDEX idx_mood_logs_user_date ON public.mood_logs (user_id, logged_at DESC);
