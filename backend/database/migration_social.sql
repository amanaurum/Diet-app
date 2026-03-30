-- Social & Competition system: friends, challenges, leaderboard
-- Run after migration_gamification.sql

-- Friendships (bidirectional, status-based)
CREATE TABLE IF NOT EXISTS friendships (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_a UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    user_b UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'accepted', 'blocked')),
    created_at TIMESTAMPTZ DEFAULT now(),
    UNIQUE (user_a, user_b)
);
CREATE INDEX IF NOT EXISTS idx_friendships_users ON friendships(user_a, user_b, status);

-- Challenges
CREATE TABLE IF NOT EXISTS challenges (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    creator_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    type TEXT NOT NULL CHECK (type IN ('calories', 'steps', 'streak', 'protein', 'water')),
    target INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'completed', 'cancelled')),
    created_at TIMESTAMPTZ DEFAULT now()
);

-- Challenge participants
CREATE TABLE IF NOT EXISTS challenge_participants (
    challenge_id UUID NOT NULL REFERENCES challenges(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    progress INT NOT NULL DEFAULT 0,
    rank INT,
    joined_at TIMESTAMPTZ DEFAULT now(),
    PRIMARY KEY (challenge_id, user_id)
);

-- Enable RLS
ALTER TABLE friendships ENABLE ROW LEVEL SECURITY;
ALTER TABLE challenges ENABLE ROW LEVEL SECURITY;
ALTER TABLE challenge_participants ENABLE ROW LEVEL SECURITY;

CREATE POLICY friendships_own ON friendships FOR ALL
    USING (auth.uid() = user_a OR auth.uid() = user_b);
CREATE POLICY challenges_read ON challenges FOR SELECT USING (true);
CREATE POLICY challenges_create ON challenges FOR INSERT WITH CHECK (auth.uid() = creator_id);
CREATE POLICY participants_own ON challenge_participants FOR ALL
    USING (auth.uid() = user_id);
