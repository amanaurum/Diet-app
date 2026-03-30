-- Gamification system: streaks, XP, levels, achievements
-- Run after existing migrations

-- Streaks tracking
CREATE TABLE IF NOT EXISTS streaks (
    user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    current_streak INT NOT NULL DEFAULT 0,
    longest_streak INT NOT NULL DEFAULT 0,
    last_logged_date DATE,
    created_at TIMESTAMPTZ DEFAULT now(),
    updated_at TIMESTAMPTZ DEFAULT now()
);

-- XP event log
CREATE TABLE IF NOT EXISTS xp_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    action TEXT NOT NULL,
    xp_amount INT NOT NULL,
    earned_at TIMESTAMPTZ DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_xp_logs_user ON xp_logs(user_id, earned_at DESC);

-- Achievement definitions
CREATE TABLE IF NOT EXISTS achievements (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    description TEXT NOT NULL,
    icon TEXT NOT NULL DEFAULT '🏆',
    category TEXT NOT NULL DEFAULT 'general',
    condition_type TEXT NOT NULL,
    condition_value INT NOT NULL DEFAULT 1,
    xp_reward INT NOT NULL DEFAULT 50,
    created_at TIMESTAMPTZ DEFAULT now()
);

-- User unlocked achievements
CREATE TABLE IF NOT EXISTS user_achievements (
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    achievement_id TEXT NOT NULL REFERENCES achievements(id) ON DELETE CASCADE,
    unlocked_at TIMESTAMPTZ DEFAULT now(),
    PRIMARY KEY (user_id, achievement_id)
);

-- Enable RLS
ALTER TABLE streaks ENABLE ROW LEVEL SECURITY;
ALTER TABLE xp_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_achievements ENABLE ROW LEVEL SECURITY;

CREATE POLICY streaks_own ON streaks FOR ALL USING (auth.uid() = user_id);
CREATE POLICY xp_logs_own ON xp_logs FOR ALL USING (auth.uid() = user_id);
CREATE POLICY user_achievements_own ON user_achievements FOR ALL USING (auth.uid() = user_id);
CREATE POLICY achievements_read ON achievements FOR SELECT USING (true);

-- Seed achievements
INSERT INTO achievements (id, name, description, icon, category, condition_type, condition_value, xp_reward) VALUES
    ('first_meal',      'First Bite',        'Log your first meal',                   '🍽️', 'meals',    'meals_logged',     1,    25),
    ('meals_10',        'Regular Eater',     'Log 10 meals',                          '🥄', 'meals',    'meals_logged',     10,   50),
    ('meals_50',        'Meal Master',       'Log 50 meals',                          '👨‍🍳', 'meals',    'meals_logged',     50,   150),
    ('meals_100',       'Century Chef',      'Log 100 meals',                         '💯', 'meals',    'meals_logged',     100,  300),
    ('streak_3',        'Getting Started',   'Maintain a 3-day logging streak',       '🔥', 'streaks',  'streak_days',      3,    50),
    ('streak_7',        'Week Warrior',      'Maintain a 7-day logging streak',       '🔥', 'streaks',  'streak_days',      7,    100),
    ('streak_14',       'Fortnight Focus',   'Maintain a 14-day logging streak',      '🔥', 'streaks',  'streak_days',      14,   200),
    ('streak_30',       'Monthly Marvel',    'Maintain a 30-day logging streak',      '🏆', 'streaks',  'streak_days',      30,   500),
    ('protein_hit',     'Protein Champion',  'Hit your protein target 5 times',       '💪', 'macros',   'protein_target',   5,    100),
    ('water_hero',      'Hydration Hero',    'Hit water target 7 days in a row',      '💧', 'water',    'water_streak',     7,    100),
    ('first_scan',      'AI Explorer',       'Scan your first meal with AI',          '📸', 'scans',    'scans_done',       1,    25),
    ('scans_10',        'Scan Specialist',   'Scan 10 meals with AI',                 '🤖', 'scans',    'scans_done',       10,   100),
    ('body_scan',       'Body Aware',        'Complete your first body scan',         '📐', 'wellness', 'body_scans',       1,    50),
    ('exercise_5',      'Active Life',       'Log exercise 5 times',                  '🏃', 'exercise', 'exercise_logged',  5,    75),
    ('recipe_create',   'Recipe Creator',    'Create your first custom recipe',       '📖', 'recipes',  'recipes_created',  1,    50)
ON CONFLICT (id) DO NOTHING;
