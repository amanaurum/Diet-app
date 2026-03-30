-- ============================================================================
-- Oil Tracker + Chai Calculator Tables
-- Run in Supabase SQL Editor
-- ============================================================================

-- ── Oil Logs ────────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS public.oil_logs (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id     UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  oil_type    TEXT NOT NULL,
  amount_ml   NUMERIC(6,1) NOT NULL,
  usage_type  TEXT,
  calories    NUMERIC(6,1),
  fat_g       NUMERIC(5,1),
  logged_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.oil_logs ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users manage own oil logs"
  ON public.oil_logs FOR ALL
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE INDEX idx_oil_logs_user_date ON public.oil_logs (user_id, logged_at DESC);

-- ── Chai Logs ───────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS public.chai_logs (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id       UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  cup_size_ml   INTEGER NOT NULL,
  milk_type     TEXT,
  milk_pct      INTEGER,
  sweetener     TEXT,
  sweetener_tsp NUMERIC(3,1),
  add_ins       JSONB DEFAULT '[]'::jsonb,
  calories      NUMERIC(6,1),
  fat_g         NUMERIC(5,1),
  protein_g     NUMERIC(5,1),
  sugar_g       NUMERIC(5,1),
  logged_at     TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.chai_logs ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users manage own chai logs"
  ON public.chai_logs FOR ALL
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE INDEX idx_chai_logs_user_date ON public.chai_logs (user_id, logged_at DESC);
