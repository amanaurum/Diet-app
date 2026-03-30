-- ============================================================================
-- Phase 2 Migration — Body Measurements + Lab Reports
-- Run in Supabase SQL Editor
-- ============================================================================

-- ── Body Measurements ───────────────────────────────────────────────────────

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

ALTER TABLE public.body_measurements ENABLE ROW LEVEL SECURITY;
CREATE POLICY "body_measurements_own" ON public.body_measurements
  FOR ALL USING (auth.uid() = user_id);

-- ── Lab Reports ─────────────────────────────────────────────────────────────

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

ALTER TABLE public.lab_reports ENABLE ROW LEVEL SECURITY;
CREATE POLICY "lab_reports_own" ON public.lab_reports
  FOR ALL USING (auth.uid() = user_id);
