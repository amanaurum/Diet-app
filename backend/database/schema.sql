-- ============================================================================
-- Thali App — Supabase PostgreSQL Schema
-- Run in Supabase SQL Editor
-- ============================================================================

-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS pg_trgm;    -- for fuzzy food search

-- ============================================================================
-- USERS (profile, extends auth.users)
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.users (
  id                  UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  phone               TEXT,
  email               TEXT,
  full_name           TEXT NOT NULL,
  age                 SMALLINT NOT NULL CHECK (age BETWEEN 12 AND 100),
  gender              TEXT NOT NULL CHECK (gender IN ('male','female','other')),
  height_cm           NUMERIC(5,1) NOT NULL,
  current_weight_kg   NUMERIC(5,2) NOT NULL,
  target_weight_kg    NUMERIC(5,2),
  activity_level      TEXT NOT NULL DEFAULT 'lightly_active',
  diet_preference     TEXT NOT NULL DEFAULT 'vegetarian',
  region              TEXT NOT NULL DEFAULT 'other',
  goal                TEXT NOT NULL DEFAULT 'lose_weight',
  medical_conditions  TEXT[] DEFAULT '{}',
  allergies           TEXT[] DEFAULT '{}',
  wake_time           TEXT DEFAULT '06:30',
  sleep_time          TEXT DEFAULT '22:30',
  preferred_language  TEXT DEFAULT 'en',
  profile_photo_url   TEXT,
  bmr                 NUMERIC(7,2),
  tdee                NUMERIC(7,2),
  created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================================
-- FOOD ITEMS (nutrition database)
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.food_items (
  id                          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name                        TEXT NOT NULL,
  name_hindi                  TEXT,
  name_regional               JSONB,                -- {'tamil': '...', 'telugu': '...'}
  category                    TEXT NOT NULL,        -- grain, dal, sabzi, meat, dairy, snack, sweet, beverage, fruit
  subcategory                 TEXT,
  region                      TEXT DEFAULT 'pan_india', -- north, south, east, west, pan_india
  is_vegetarian               BOOLEAN DEFAULT TRUE,
  is_vegan                    BOOLEAN DEFAULT FALSE,
  is_jain_friendly            BOOLEAN DEFAULT FALSE,
  is_fasting_food             BOOLEAN DEFAULT FALSE,

  -- Per 100g values (IFCT 2017 / INDB 2024)
  calories_per_100g           NUMERIC(7,2) NOT NULL,
  protein_per_100g            NUMERIC(6,2) NOT NULL DEFAULT 0,
  carbs_per_100g              NUMERIC(6,2) NOT NULL DEFAULT 0,
  fat_per_100g                NUMERIC(6,2) NOT NULL DEFAULT 0,
  fiber_per_100g              NUMERIC(6,2) DEFAULT 0,
  sugar_per_100g              NUMERIC(6,2),
  sodium_mg_per_100g          NUMERIC(7,2),
  iron_mg_per_100g            NUMERIC(6,2),
  calcium_mg_per_100g         NUMERIC(7,2),

  -- Standard serving
  standard_serving_size_g     NUMERIC(6,1) NOT NULL,
  standard_serving_unit       TEXT NOT NULL,        -- katori, piece, cup, plate, glass, tbsp, tsp
  standard_serving_description TEXT NOT NULL,

  -- Cooking style calories per standard serving
  calories_home_cooked        NUMERIC(7,2),
  calories_restaurant         NUMERIC(7,2),

  glycemic_index              SMALLINT,
  data_source                 TEXT DEFAULT 'IFCT_2017',
  confidence_level            TEXT DEFAULT 'lab_verified',
  reference_image_url         TEXT,

  created_at                  TIMESTAMPTZ DEFAULT NOW(),

  -- Full-text search index
  search_vector               TSVECTOR GENERATED ALWAYS AS (
    to_tsvector('english', name || ' ' || COALESCE(name_hindi,'') || ' ' || COALESCE(subcategory,''))
  ) STORED
);

CREATE INDEX IF NOT EXISTS food_items_search_idx ON public.food_items USING GIN (search_vector);
CREATE INDEX IF NOT EXISTS food_items_name_trgm_idx ON public.food_items USING GIN (name gin_trgm_ops);
CREATE INDEX IF NOT EXISTS food_items_category_idx ON public.food_items (category);
CREATE INDEX IF NOT EXISTS food_items_region_idx ON public.food_items (region);

-- ============================================================================
-- MEAL LOGS
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.meal_logs (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id         UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  food_item_id    UUID REFERENCES public.food_items(id),
  meal_type       TEXT NOT NULL,   -- early_morning, breakfast, mid_morning, lunch, high_tea, dinner, post_dinner
  food_name       TEXT NOT NULL,   -- denormalized for AI-scanned items
  quantity        NUMERIC(6,2) NOT NULL DEFAULT 1,
  unit            TEXT DEFAULT 'serving',
  cooking_style   TEXT DEFAULT 'home_cooked',   -- home_cooked | restaurant
  calories        NUMERIC(7,2) NOT NULL DEFAULT 0,
  protein_g       NUMERIC(6,2) DEFAULT 0,
  carbs_g         NUMERIC(6,2) DEFAULT 0,
  fat_g           NUMERIC(6,2) DEFAULT 0,
  fiber_g         NUMERIC(6,2) DEFAULT 0,
  photo_url       TEXT,
  ai_scan_data    JSONB,    -- raw Claude API response
  logged_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  created_at      TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS meal_logs_user_date_idx ON public.meal_logs (user_id, logged_at DESC);

-- ============================================================================
-- WATER LOGS
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.water_logs (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id     UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  amount_ml   INTEGER NOT NULL CHECK (amount_ml > 0),
  logged_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS water_logs_user_date_idx ON public.water_logs (user_id, logged_at DESC);

-- ============================================================================
-- WEIGHT LOGS
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.weight_logs (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id     UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  weight_kg   NUMERIC(5,2) NOT NULL,
  note        TEXT,
  logged_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS weight_logs_user_date_idx ON public.weight_logs (user_id, logged_at DESC);

-- ============================================================================
-- MEAL PLANS (AI-generated)
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.meal_plans (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id         UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  plan_date       DATE NOT NULL,
  is_veg_day      BOOLEAN DEFAULT TRUE,
  is_eating_out   BOOLEAN DEFAULT FALSE,
  is_fasting      BOOLEAN DEFAULT FALSE,
  fasting_type    TEXT,
  plan_data       JSONB NOT NULL,   -- full day meal plan from Claude
  generated_at    TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE (user_id, plan_date)
);

-- ============================================================================
-- ACTIVITY LOGS (steps from HealthKit/Health Connect)
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.activity_logs (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id         UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  log_date        DATE NOT NULL,
  steps           INTEGER DEFAULT 0,
  calories_burned NUMERIC(7,2) DEFAULT 0,
  active_minutes  INTEGER DEFAULT 0,
  source          TEXT DEFAULT 'health_connect',  -- health_connect, healthkit, manual
  UNIQUE (user_id, log_date)
);

-- ============================================================================
-- BODY MEASUREMENTS
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.body_measurements (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id     UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  weight_kg   NUMERIC(5,2),
  height_cm   NUMERIC(5,1),
  waist_cm    NUMERIC(5,1),
  hip_cm      NUMERIC(5,1),
  chest_cm    NUMERIC(5,1),
  arm_cm      NUMERIC(5,1),
  body_fat_pct NUMERIC(4,1),
  measured_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS body_measurements_user_date_idx
  ON public.body_measurements (user_id, measured_at DESC);

-- ============================================================================
-- LAB REPORTS
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.lab_reports (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id         UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  filename        TEXT,
  report_date     DATE NOT NULL DEFAULT CURRENT_DATE,
  markers         JSONB NOT NULL DEFAULT '{}',
  deficiencies    JSONB DEFAULT '[]',
  recommendations JSONB DEFAULT '[]',
  uploaded_at     TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS lab_reports_user_date_idx
  ON public.lab_reports (user_id, report_date DESC);

-- ============================================================================
-- ROW LEVEL SECURITY
-- ============================================================================

ALTER TABLE public.users      ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.meal_logs  ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.water_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.weight_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.meal_plans ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.activity_logs ENABLE ROW LEVEL SECURITY;

-- Users: read/write own row only
CREATE POLICY "users_own" ON public.users FOR ALL USING (auth.uid() = id);

-- Meal logs: read/write own rows
CREATE POLICY "meal_logs_own" ON public.meal_logs FOR ALL USING (auth.uid() = user_id);

-- Water logs: read/write own rows
CREATE POLICY "water_logs_own" ON public.water_logs FOR ALL USING (auth.uid() = user_id);

-- Weight logs: read/write own rows
CREATE POLICY "weight_logs_own" ON public.weight_logs FOR ALL USING (auth.uid() = user_id);

-- Meal plans: read/write own rows
CREATE POLICY "meal_plans_own" ON public.meal_plans FOR ALL USING (auth.uid() = user_id);

-- Activity logs: read/write own rows
CREATE POLICY "activity_logs_own" ON public.activity_logs FOR ALL USING (auth.uid() = user_id);

-- Body measurements: read/write own rows
ALTER TABLE public.body_measurements ENABLE ROW LEVEL SECURITY;
CREATE POLICY "body_measurements_own" ON public.body_measurements FOR ALL USING (auth.uid() = user_id);

-- Lab reports: read/write own rows
ALTER TABLE public.lab_reports ENABLE ROW LEVEL SECURITY;
CREATE POLICY "lab_reports_own" ON public.lab_reports FOR ALL USING (auth.uid() = user_id);

-- Food items: everyone can read, only service_role can write
ALTER TABLE public.food_items ENABLE ROW LEVEL SECURITY;
CREATE POLICY "food_items_read_all" ON public.food_items FOR SELECT USING (TRUE);

-- ============================================================================
-- AUTO-UPDATE updated_at
-- ============================================================================
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN NEW.updated_at = NOW(); RETURN NEW; END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER users_updated_at BEFORE UPDATE ON public.users
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();
