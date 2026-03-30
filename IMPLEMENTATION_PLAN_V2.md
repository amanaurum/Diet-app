# Thali — Full Feature Implementation Plan V2

**Created**: 2026-03-30
**Status**: ALL PHASES COMPLETE

---

## Architecture Overview

```
Flutter App (Dart)
    │
    ├── Supabase (auth + DB + storage)
    ├── FastAPI backend (AI features, complex logic)
    │       ├── Claude claude-sonnet-4-6 (coach, scan, lab parser)
    │       ├── Gemini Flash (free tier — thali multi-scan fallback)
    │       └── Open Food Facts API (barcode lookup, free)
    └── On-device (Google ML Kit, mobile_scanner)
```

---

## Free / Low-Cost AI & Data Sources

| Service | Use | Cost |
|---------|-----|------|
| **Claude API** (Anthropic) | AI Coach, food scan, lab parsing | Pay-per-use (already integrated) |
| **Gemini 1.5 Flash** | Multi-dish thali scan (1500 free req/day) | Free tier |
| **Open Food Facts** | Packaged food barcode DB (50M products) | Completely free |
| **USDA FoodData Central** | Nutrition validation | Free API |
| **Google ML Kit** | On-device food detection, text recognition | Free |
| **Health package** | Apple Health / Google Health Connect | Free |
| **Supabase** | DB, storage, auth | Free tier |

---

## Phase Roadmap (Master)

```
Phase 1 (NOW):    AR portion scanner, recipe builder, cooking oil tracker
Phase 2:          Diabetes/PCOD modes, religious fasting calendar, chai calculator
Phase 3:          AI coach (Claude), lab report PDF parser, family mode
Phase 4:          CGM integration, WhatsApp bot, vernacular NLP
Phase 5:          Dietitian marketplace, community recipes, wearables
Phase 6:          AI Body Scanner (physique analyzer) + Gym Machine Scanner
```

---

## Phase 1 — Build Now (Highest Impact) ✅ COMPLETE

### 1. AI Coach "Annapurna" ⭐⭐⭐⭐⭐ ✅
**Files**: `backend/routers/coach.py`, `backend/services/ai_coach.py`, `app/lib/features/coach/`
- Multi-turn Claude conversation with full user context (last 7 days meals, weight, conditions)
- Quick suggestion chips (pre-built prompts)
- Action cards (e.g. "Adjust today's dinner" tappable result)
- Conversation history persisted in Supabase `conversations` + `messages` tables
- Conversation history drawer (browse + resume past chats)
- System prompt includes: region, conditions, current streak, today's macros

### 2. Recipe Builder ⭐⭐⭐⭐⭐ ✅
**Files**: `app/lib/features/recipes/`
- Add recipe name + servings count
- Search ingredients from `food_items` table
- Set quantity per ingredient
- Auto-calculate total + per-serving macros
- Save to `recipes` Supabase table
- "Log this recipe" button → fills meal log with per-serving nutrition
- AI-name suggestion via Claude (optional)

### 3. Barcode Scanner ⭐⭐⭐⭐ ✅
**Files**: `app/lib/features/meals/screens/barcode_scanner_screen.dart`
- `mobile_scanner` package — device camera, free
- Primary lookup: Open Food Facts API (free, 50M products)
- Fallback: Claude vision scan
- Shows: product name, brand, nutrition per 100g + per serving
- "Add to meal" button → pre-fills food log

### 4. Health Conditions ⭐⭐⭐⭐⭐ ✅
**Files**: `app/lib/features/onboarding/`, `app/lib/features/profile/`
- Conditions: Diabetes/Pre-diabetes, PCOD/PCOS, Hypothyroid, Hypertension, Fatty Liver
- Stored in `users` table as `health_conditions: jsonb`
- Modifies: calorie targets, macro ratios, insight card tips, meal plan priorities
- Adds GI/GL scores to food items for diabetics
- Flags goitrogen-heavy meals for thyroid users
- Sodium tracking emphasis for hypertension

### 5. Fasting Mode ⭐⭐⭐⭐ ✅
**Files**: `app/lib/features/fasting/`
- Types: Intermittent 16:8, 18:6, OMAD, Navratri, Ekadashi, Ramadan/Eid, Custom
- Calendar picker for religious fasts (auto-detect next date)
- Adjusts meal slots visibility + timing labels
- Fasting-appropriate food suggestions (sendha namak, kuttu, sabudana for Navratri)
- Break-fast reminders + pre-fast prep meals

### 6. Exercise Logger ⭐⭐⭐ ✅
**Files**: `app/lib/features/exercise/`
- Indian exercise database: yoga, surya namaskar, walking, cycling, cricket, kabaddi, Zumba
- Duration × MET value → calories burned
- Syncs with Health package (Apple Health / Google Fit)
- Earned calories fed back into daily allowance
- Post-dinner walk nudge at 8:30 PM

### 6b. Cooking Oil Tracker ⭐⭐⭐ ✅
**Files**: `app/lib/features/oil_tracker/screens/oil_tracker_screen.dart`
- 8 Indian oil types (mustard, coconut, ghee, sunflower, groundnut, olive, sesame, rice bran)
- Amount selector (1 tsp to ¼ cup), usage type (tadka, cooking, deep fry, drizzle, paratha)
- Real-time calorie/fat calculation
- ICMR warning if daily oil exceeds 400 kcal
- Logs to `oil_logs` Supabase table
- **Migration**: `backend/database/migration_oil_chai.sql`

### 6c. Chai Calculator ⭐⭐⭐ ✅
**Files**: `app/lib/features/chai_calculator/screens/chai_calculator_screen.dart`
- Cup sizes: cutting (100ml) to kulhad XL (300ml)
- 7 milk types (full cream, toned, double toned, skimmed, oat, almond, black)
- Milk ratio slider (0-80%), 5 sweetener types (sugar, jaggery, honey, stevia, none)
- Add-ins: ginger, cardamom, masala, lemongrass
- Real-time nutrition calc (calories, fat, protein, sugar)
- Health insight messages
- Logs to `chai_logs` Supabase table
- **Migration**: `backend/database/migration_oil_chai.sql`

---

## Phase 2 — Build Next ✅ COMPLETE

### 7. Lab Report Parser ⭐⭐⭐⭐ ✅
**Files**: `backend/routers/lab_reports.py`, `backend/services/lab_parser.py`, `app/lib/features/lab_reports/`
- Upload blood report PDF (file_picker)
- Backend: PyMuPDF extracts text → Claude parses markers
- Extracts: Vitamin D, B12, HbA1c, TSH, ferritin, lipid panel, CBC
- Maps deficiencies to food recommendations
- Timeline chart of lab values over visits
- `lab_reports` Supabase table

### 8. Body Measurements ⭐⭐⭐ ✅
**Files**: `app/lib/features/progress/screens/measurements_screen.dart`, `backend/routers/body_measurements.py`
- Fields: waist, hip, chest, arm circumference
- Waist-to-height ratio (WHtR) — better CVD predictor for South Asians than BMI
- Photo comparison timeline (monthly selfie)
- Progress trends chart per measurement

### 9. Festival Calendar ⭐⭐⭐ ✅
**Files**: `app/lib/features/festivals/`
- Upcoming Indian festivals with food guides
- Pre-built calorie budgets: Diwali sweets chart, Holi thandai, Eid biryani, Onam sadhya
- "Save buffer calories this week" before festival
- Smart notification 3 days before festival

### 10. AR Portion Scanner ⭐⭐⭐⭐ ✅
**Files**: `app/lib/features/ar_scanner/`
- `ar_flutter_plugin_2` for ARKit/ARCore
- Reference object detection (coin/card/katori)
- Monocular depth estimation TFLite model (MiDaS)
- Volume → weight via food density lookup
- Integrates into `_PortionPicker` bottom sheet

---

## Phase 3 — Advanced ✅ COMPLETE

### 11. Family Mode ✅
**Files**: `app/lib/features/family/` (screens, providers, models)
- Multi-profile under one account (CRUD via Supabase `family_members` table)
- "Cook for family" scales recipe to N people with per-person calorie chips
- Age-group-aware defaults (kids, teens, adults, seniors)
- TDEE estimation via Mifflin-St Jeor per member
- 5-meal family plan with grocery list generation
- Active member tracking (switch who you're logging for)
- **Migration**: `backend/database/migration_phase3.sql`

### 12. WhatsApp Bot ✅
**Files**: `backend/services/whatsapp_bot.py`, `backend/routers/whatsapp.py`
- Twilio WhatsApp Business API with signature validation
- Photo → Claude vision scan → auto-log meal
- Text → Hindi/English NLP parsing → auto-log
- Commands: `help`, `today`/`aaj`, `undo`, `calories`, `water N`
- Daily summary generation
- Link WhatsApp number to user account

### 13. Vernacular NLP ✅
**Files**: `backend/services/hindi_nlp.py`, `backend/routers/nlp.py`, `app/lib/features/voice_log/`
- Hindi/English/Hinglish food parsing via Claude with tool_use
- `speech_to_text` Flutter package with `hi_IN` locale
- Quick-log chips for common Indian foods
- Confidence-based auto-logging (≥0.7 auto-logs)
- Meal type inference from Hindi time words (subah → breakfast, etc.)

### 14. CGM Integration ✅
**Files**: `backend/services/cgm_service.py`, `backend/routers/cgm.py`, `app/lib/features/cgm/`
- Manual glucose logging with color-coded ranges
- Dexcom Share + Abbott LibreLink sync stubs (ready for API integration)
- AI meal-glucose correlation analysis via Claude
- Weekly stats: average, time-in-range%, spike detection
- **Migration**: `backend/database/migration_phase4_6.sql`

---

## Phase 5 — Platform ✅ COMPLETE

### 15. Community Recipes ✅
**Files**: `backend/routers/community.py`, `app/lib/features/community/`
- Browse public recipes with tag filtering
- 5-star rating system with comments
- Bookmark/save favorite recipes
- Author attribution
- Tag categories: Breakfast, Lunch, Dinner, Vegan, High Protein, etc.

### 16. Wearables & Activity ✅
**Files**: `backend/routers/wearables.py`, `app/lib/features/wearables/`
- Manual activity logging: steps, sleep, heart rate
- Today's dashboard with animated stats card
- Weekly history with daily breakdowns
- Calorie burn estimation from steps
- Apple Health / Google Fit sync placeholder (ready for SDK integration)

### 17. Dietitian Marketplace ✅
**Files**: `backend/routers/marketplace.py`, `app/lib/features/marketplace/`
- Browse dietitians with speciality/city/rating filters
- Consultation booking flow with price display (₹)
- My Bookings tab with status tracking
- Specialities: Weight Loss, Diabetes, PCOD, Sports Nutrition, Prenatal, Ayurveda, etc.
- Review and rating system

---

## Wellness Hub (Cross-cutting) ✅

**Files**: `app/lib/features/wellness/screens/wellness_screen.dart`, `backend/services/ai_coach.py`
- **Mood tracking** — daily check-in (great/good/okay/low/stressed), stored in `mood_logs` table
- **4-7-8 Pranayama breathing** — guided 4-cycle animated breathing exercise
- **Quick wellness actions** — meditation, stretching, sleep check, body scan
- **Daily wellness tips** — walk after meals, digital sunset, morning pranayama, posture check, hydration
- **AI Coach "Annapurna" enhanced** to be a holistic wellness coach:
  - Nutrition + Physiotherapy + Personal Training + Mental Wellness
  - Pranayama, yoga, stretching, posture correction, emotional eating, sleep hygiene
  - Indian wellness practices (Ayurvedic principles, without unverified claims)
  - New action types: `start_breathing`, `log_mood`, `suggest_stretch`, `open_body_scan`

---

## Phase 6 — AI Vision Killer Features ✅ COMPLETE

### 15. AI Body Scanner (Physique Analyzer) ⭐⭐⭐⭐⭐
**Files**: `backend/routers/body_scan.py`, `backend/services/body_analyzer.py`, `app/lib/features/body_scan/`

Full-body photo analysis using Claude Vision to assess body composition, posture, and problem areas — a personal trainer's eye in your pocket.

#### How It Works
1. User takes 3 photos: **front**, **side**, **back** (guided camera overlay with silhouette)
2. Backend sends all 3 images to Claude Vision with structured tool_use
3. Claude returns a comprehensive body analysis report

#### AI Analysis Output (Structured via tool_use)
- **Body type classification**: Ectomorph / Mesomorph / Endomorph / hybrid
- **Estimated body fat range**: Visual estimate (e.g. "18-22%") with confidence
- **Fat distribution pattern**: Android (apple) / Gynoid (pear) / Even
- **Posture assessment**: Forward head, rounded shoulders, anterior pelvic tilt, lateral imbalance
- **Muscle imbalance flags**: e.g. "left shoulder visibly lower", "chest dominant vs back", "weak glutes indicated by posture"
- **Problem areas** (ranked): List of body zones needing work (e.g. "belly fat", "upper back weakness", "tight hip flexors")
- **Body symmetry score**: 0-10 based on visual left-right comparison
- **South Asian risk flags**: Visceral fat indicators specific to Indian body types (central obesity even at normal BMI)

#### Personalized Output
- **Targeted exercise plan**: 5-7 exercises specifically for identified problem areas
- **Dietary adjustment**: Macro ratio tweaks based on body type (ectomorphs need more carbs, endomorphs need more protein)
- **Priority ranking**: "Fix posture first → then core → then build shoulders" style actionable roadmap
- **Progress tracking**: Compare body scans over weeks/months with side-by-side overlay

#### Technical Implementation
- **Camera screen**: Full-body silhouette overlay (3 poses), countdown timer, auto-capture when aligned
- **Privacy**: Images processed in-memory, never stored unless user explicitly saves to progress photos
- **Backend**: `POST /body-scan/analyze` — accepts 3 base64 images + user profile (height, weight, age, gender)
- **Claude prompt**: Multi-image vision with detailed body analysis system prompt including South Asian anthropometric norms
- **On-device pose detection**: Google ML Kit Pose Detection to validate user is standing correctly before capture
- **Comparison engine**: Side-by-side before/after with date labels and delta highlights

#### Supabase Table
```sql
CREATE TABLE body_scans (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id         UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  body_type       TEXT,                    -- ectomorph, mesomorph, endomorph, hybrid
  body_fat_range  TEXT,                    -- "18-22%"
  fat_distribution TEXT,                   -- android, gynoid, even
  posture_issues  JSONB DEFAULT '[]',      -- ["forward_head", "rounded_shoulders"]
  problem_areas   JSONB DEFAULT '[]',      -- [{"area": "belly", "severity": "high", "recommendation": "..."}]
  symmetry_score  NUMERIC(3,1),            -- 0-10
  exercise_plan   JSONB DEFAULT '[]',      -- targeted exercises
  full_analysis   JSONB NOT NULL,          -- complete Claude response
  front_photo_url TEXT,                    -- optional, only if user saves
  side_photo_url  TEXT,
  back_photo_url  TEXT,
  scanned_at      TIMESTAMPTZ DEFAULT NOW()
);
```

#### Flutter Screens
- `body_scan_camera_screen.dart` — guided 3-pose capture with silhouette overlay + ML Kit pose validation
- `body_scan_result_screen.dart` — body type card, problem areas radar chart, posture diagram, exercise plan
- `body_scan_history_screen.dart` — timeline of scans with progress comparison
- `body_scan_comparison_screen.dart` — side-by-side before/after with swipe

---

### 16. Gym Machine Scanner (Exercise AI Coach) ⭐⭐⭐⭐⭐
**Files**: `backend/routers/gym_scan.py`, `backend/services/gym_machine_analyzer.py`, `app/lib/features/gym_scanner/`

Point your camera at any gym machine and instantly get exercise recommendations, proper form guidance, and workout plans — like having a personal trainer who knows every machine.

#### How It Works
1. User photographs a gym machine (any angle)
2. Claude Vision identifies the machine and its capabilities
3. Returns structured exercise recommendations personalized to user's body scan results + goals

#### AI Analysis Output (Structured via tool_use)
- **Machine identification**: Name, brand (if visible), type (cable, plate-loaded, smith, cardio, etc.)
- **Primary exercises** (3-5): Name, target muscles, sets/reps for user's goal
- **Proper form guide**: Step-by-step text instructions + common mistakes to avoid
- **Muscle groups targeted**: Primary, secondary, stabilizers — mapped to body diagram
- **Difficulty level**: Beginner / Intermediate / Advanced
- **Calories burned estimate**: Per 10 min based on user's weight
- **Alternatives**: "No access to this machine? Try these instead" with bodyweight/dumbbell substitutions

#### Personalized to User Context
- **Body scan integration**: If body scan shows "weak upper back" → prioritize lat pulldown exercises when user scans cable machine
- **Goal-aware**: Fat loss → higher reps, lower rest; Muscle gain → heavier, fewer reps; Toning → moderate with time under tension
- **Injury-aware**: If user has logged "knee pain" in health conditions → skip leg extensions, suggest alternatives
- **Indian context**: "Post-workout: have a glass of chaas or 2 boiled eggs within 30 min" style tips
- **Progressive overload**: If user has logged this exercise before, suggest weight/rep increase

#### Technical Implementation
- **Camera screen**: Simple point-and-shoot (no pose needed), optional flash, gallery picker
- **Backend**: `POST /gym-scan/identify` — accepts base64 image + user profile + latest body scan
- **Claude prompt**: Machine identification + exercise prescription system prompt with fitness science
- **Exercise logging shortcut**: "Start this workout" button → auto-creates exercise log entries
- **Offline cache**: Cache last 20 identified machines locally for quick re-access at user's regular gym

#### Workout Builder Flow
1. User scans 3-5 machines at their gym
2. App assembles a full workout plan from the scanned machines
3. Shows: exercise order, sets, reps, rest time, total duration estimate
4. "Start Workout" → timer mode with exercise-by-exercise guidance
5. Auto-logs completed exercises to exercise_logs

#### Supabase Table
```sql
CREATE TABLE gym_machine_scans (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id         UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  machine_name    TEXT NOT NULL,           -- "Lat Pulldown Machine"
  machine_type    TEXT,                    -- cable, plate_loaded, smith, cardio, free_weight
  exercises       JSONB NOT NULL,          -- [{name, muscles, sets, reps, form_guide, mistakes}]
  alternatives    JSONB DEFAULT '[]',      -- bodyweight/home alternatives
  calories_per_10min INT,
  photo_url       TEXT,                    -- cached machine photo for quick re-ID
  full_analysis   JSONB NOT NULL,          -- complete Claude response
  scanned_at      TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE workout_sessions (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id         UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  exercises       JSONB NOT NULL,          -- [{machine_scan_id, exercise_name, sets_completed, reps, weight_kg}]
  total_duration_min INT,
  total_calories_burned INT,
  started_at      TIMESTAMPTZ NOT NULL,
  completed_at    TIMESTAMPTZ
);
```

#### Flutter Screens
- `gym_scanner_screen.dart` — camera with "Scan Machine" button, recent scans carousel at bottom
- `machine_result_screen.dart` — machine card, exercises list with expandable form guides, muscle diagram
- `workout_builder_screen.dart` — assembled workout from multiple scans, drag to reorder, set rest times
- `active_workout_screen.dart` — timer mode, current exercise card, "Done" per set, auto-advance

---

## New Supabase Tables Required

```sql
-- AI Coach conversations
CREATE TABLE conversations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES auth.users NOT NULL,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE messages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  conversation_id uuid REFERENCES conversations NOT NULL,
  role text CHECK (role IN ('user','assistant')),
  content text NOT NULL,
  created_at timestamptz DEFAULT now()
);

-- Recipes
CREATE TABLE recipes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES auth.users NOT NULL,
  name text NOT NULL,
  servings int DEFAULT 1,
  ingredients jsonb NOT NULL DEFAULT '[]',
  calories_per_serving int,
  protein_g numeric,
  carbs_g numeric,
  fat_g numeric,
  fiber_g numeric,
  is_public bool DEFAULT false,
  created_at timestamptz DEFAULT now()
);

-- Exercise logs
CREATE TABLE exercise_logs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES auth.users NOT NULL,
  exercise_name text NOT NULL,
  duration_min int NOT NULL,
  calories_burned int,
  met_value numeric,
  logged_at timestamptz DEFAULT now()
);

-- Fasting logs
CREATE TABLE fasting_logs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES auth.users NOT NULL,
  fasting_type text NOT NULL,
  start_time timestamptz NOT NULL,
  end_time timestamptz,
  notes text,
  created_at timestamptz DEFAULT now()
);

-- Lab reports
CREATE TABLE lab_reports (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES auth.users NOT NULL,
  report_date date NOT NULL,
  markers jsonb NOT NULL DEFAULT '{}',
  deficiencies jsonb DEFAULT '[]',
  recommendations jsonb DEFAULT '[]',
  raw_text text,
  created_at timestamptz DEFAULT now()
);

-- Body measurements
CREATE TABLE body_measurements (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES auth.users NOT NULL,
  weight_kg numeric,
  height_cm numeric,
  waist_cm numeric,
  hip_cm numeric,
  chest_cm numeric,
  arm_cm numeric,
  body_fat_pct numeric,
  measured_at timestamptz DEFAULT now()
);

-- Oil logs
CREATE TABLE oil_logs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES auth.users NOT NULL,
  oil_type text NOT NULL,
  amount_ml numeric NOT NULL,
  usage_type text,
  calories numeric,
  fat_g numeric,
  logged_at timestamptz DEFAULT now()
);

-- Chai logs
CREATE TABLE chai_logs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES auth.users NOT NULL,
  cup_size_ml int NOT NULL,
  milk_type text,
  milk_pct int,
  sweetener text,
  sweetener_tsp numeric,
  add_ins jsonb DEFAULT '[]',
  calories numeric,
  fat_g numeric,
  protein_g numeric,
  sugar_g numeric,
  logged_at timestamptz DEFAULT now()
);

-- Family members
CREATE TABLE family_members (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id uuid REFERENCES auth.users NOT NULL,
  first_name text NOT NULL,
  emoji text DEFAULT '👤',
  relation text DEFAULT 'other',
  age_group text DEFAULT 'adult',
  age_years int,
  weight_kg numeric,
  height_cm numeric,
  goal text DEFAULT 'maintain',
  diet_preference text DEFAULT 'veg',
  calorie_target int,
  protein_target int,
  is_active boolean DEFAULT false,
  created_at timestamptz DEFAULT now()
);
```

---

## New Routes

```dart
// Features
static const coach        = '/coach';
static const recipes      = '/recipes';
static const recipeNew    = '/recipes/new';
static const barcodeScanner = '/barcode';
static const exercise     = '/exercise';
static const fasting      = '/fasting';
static const labReports   = '/lab-reports';
static const measurements = '/measurements';
static const festivals    = '/festivals';
static const oilTracker   = '/oil-tracker';
static const chaiCalculator = '/chai-calculator';
static const family       = '/family';
static const familyAddMember = '/family/add';
static const familyMealPlan  = '/family/meal-plan';

// Phase 4
static const voiceLog       = '/voice-log';
static const cgm            = '/cgm';

// Phase 5
static const communityRecipes = '/community-recipes';
static const wearables      = '/wearables';
static const marketplace    = '/marketplace';

// Phase 6 — AI Vision
static const bodyScan         = '/body-scan';
static const bodyScanCamera   = '/body-scan/camera';
static const bodyScanResult   = '/body-scan/result';
static const bodyScanHistory  = '/body-scan/history';
static const bodyScanCompare  = '/body-scan/compare';
static const gymScanner       = '/gym-scanner';
static const wellness         = '/wellness';
```

---

## New Packages

```yaml
# Barcode scanning (free, on-device)
mobile_scanner: ^5.2.3

# File picker (PDF lab reports)
file_picker: ^8.0.7

# URL launcher (Open Food Facts links etc)
url_launcher: ^6.3.0

# Speech to text (Hindi voice input - Phase 3)
# speech_to_text: ^6.6.0

# AR (Phase 2)
# ar_flutter_plugin_2: ^0.8.4
```

---

## Backend Files

```
backend/
  routers/
    coach.py              # AI chat + conversation history       ✅
    exercise.py           # exercise CRUD                        ✅
    fasting.py            # fasting mode                         ✅
    lab_reports.py        # PDF parse + Claude                   ✅
    recipes.py            # recipe CRUD                          ✅
    barcode.py            # Open Food Facts proxy                ✅
    body_measurements.py  # body measurements CRUD               ✅
    nudges.py             # Smart nudges                         ✅
    whatsapp.py           # WhatsApp bot webhook                 ✅
    nlp.py                # Vernacular NLP endpoints             ✅
    cgm.py                # Phase 4: Glucose readings + analysis ✅
    community.py          # Phase 5: Community recipes           ✅
    wearables.py          # Phase 5: Activity logging            ✅
    marketplace.py        # Phase 5: Dietitian marketplace       ✅
    body_scan.py          # Phase 6: Body scanner endpoints      ✅
    gym_scan.py           # Phase 6: Gym machine scanner         ✅
  services/
    ai_coach.py           # Claude multi-turn with user context  ✅
    lab_parser.py         # PDF text extraction + Claude parsing  ✅
    open_food_facts.py    # OFacts API client                    ✅
    exercise_db.py        # Indian exercise MET database         ✅
    text_sanitizer.py     # Unicode sanitizer for API calls      ✅
    hindi_nlp.py          # Hindi/Hinglish food parsing          ✅
    nudge_service.py      # Smart daily nudges via Claude        ✅
    meal_planner.py       # AI meal plan generation              ✅
    whatsapp_bot.py       # WhatsApp message processing          ✅
    body_analyzer.py      # Phase 6: Claude vision body analysis ✅
    gym_machine_analyzer.py # Phase 6: Claude vision machine ID  ✅
    cgm_service.py        # Phase 4: CGM glucose analysis        ✅
  database/
    schema.sql            # Master schema                        ✅
    migration_phase2.sql  # Body measurements + lab reports      ✅
    migration_phase3.sql  # Conversations, messages, family      ✅
    migration_oil_chai.sql # Oil logs + chai logs                ✅
    migration_phase4_6.sql # CGM, community, marketplace, scans ✅
```

---

## Status Summary (2026-03-30)

```
Phase 1 ✅  AI Coach, Recipe Builder, Barcode Scanner, Health Conditions,
            Fasting, Exercise, Oil Tracker, Chai Calculator
Phase 2 ✅  Lab Report Parser, Body Measurements, Festival Calendar, AR Scanner
Phase 3 ✅  Family Mode, Coach conversation history
Phase 4 ✅  WhatsApp Bot, Vernacular NLP (Hindi voice), CGM integration
Phase 5 ✅  Community Recipes, Wearables/Activity, Dietitian Marketplace
Phase 6 ✅  AI Body Scanner (Claude Vision), Gym Machine Scanner
Wellness ✅ Mood tracking, Pranayama breathing, Holistic AI Coach (diet+physio+training+mental)
```
