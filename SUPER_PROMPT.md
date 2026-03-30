# SUPER PROMPT: Build "Thali" — The AI-Powered Indian Diet & Weight Loss App

> **Instructions**: This is a complete specification for building an Indian diet and weight loss mobile application. It contains all research, technical architecture, UI/UX design, database schemas, API specs, and implementation details. Use this as the single source of truth. Reference the companion files `DESIGN_SYSTEM.md`, `UI_UX_SPECIFICATION.md`, and `COMPONENT_LIBRARY.md` for pixel-level UI details.

---

## TABLE OF CONTENTS

1. [App Vision & Core Features](#1-app-vision--core-features)
2. [Indian Diet Deep Research](#2-indian-diet-deep-research)
3. [Technical Architecture](#3-technical-architecture)
4. [Database Schema](#4-database-schema)
5. [AI Food Scanning Pipeline](#5-ai-food-scanning-pipeline)
6. [Meal Planning Algorithm](#6-meal-planning-algorithm)
7. [User Onboarding & Calculations](#7-user-onboarding--calculations)
8. [API Endpoints](#8-api-endpoints)
9. [Screen-by-Screen Implementation](#9-screen-by-screen-implementation)
10. [Indian Food Nutrition Database](#10-indian-food-nutrition-database)
11. [Tracking Systems](#11-tracking-systems)
12. [Notifications & Engagement](#12-notifications--engagement)
13. [Premium Features & Monetization](#13-premium-features--monetization)
14. [Testing & Quality](#14-testing--quality)

---

## 1. APP VISION & CORE FEATURES

### 1.1 Vision Statement

**"Thali"** — Your complete Indian nutrition guide. A mobile app that understands Indian food, Indian bodies, and Indian lifestyles. Users photograph their meals, the AI identifies the food and estimates nutrition, and the app generates personalized Indian meal plans for weight loss, muscle gain, or maintenance.

**Brand voice**: Warm, encouraging, never judgmental. Celebrates food rather than demonizing it. "Enjoy your biryani — we've adjusted dinner."

### 1.2 Core Features

| # | Feature | Description |
|---|---------|-------------|
| 1 | **AI Meal Scanner** | Photograph any Indian meal, AI identifies dishes, estimates calories, protein, fiber, carbs, fat |
| 2 | **6-Meal Daily Tracking** | Track Breakfast, Lunch, Snack, High Tea, Dinner, Post-Dinner with photo + manual entry |
| 3 | **Water Intake Tracker** | Visual glass/bottle tracker with reminders, personalized to body weight |
| 4 | **Step Count & Calories** | Auto-sync from Apple Health / Health Connect; calculate calories burned |
| 5 | **Personalized Meal Plans** | Weekly Indian meal plans based on goals, preferences (veg/non-veg), region |
| 6 | **Eating Out Mode** | Mark upcoming meals as "eating out", app adjusts other meals and adds calorie buffer |
| 7 | **Calendar Alterations** | Toggle veg/non-veg per day, mark eating out days, weekly plan auto-adjusts |
| 8 | **Progress Dashboard** | Weight graph, body measurements, photo comparison, nutrition trends, streaks |
| 9 | **User Profile & Goals** | Weight, height, age, activity level, medical conditions, target weight, timeline |
| 10 | **Regional Indian Diets** | North, South, East, West Indian meal templates and food databases |

### 1.3 Target Users

- Primary: Indian adults (25-45) wanting to lose weight with home-cooked Indian food
- Secondary: Indian fitness enthusiasts tracking macros
- Tertiary: NRIs/diaspora wanting Indian diet plans
- Platform: iOS and Android (Flutter cross-platform)

---

## 2. INDIAN DIET DEEP RESEARCH

### 2.1 Indian Meal Structure

India follows a 6-7 meal pattern throughout the day:

| Meal | Time | Character |
|------|------|-----------|
| Early Morning (Bed Tea) | 6:00-7:00 AM | Light — warm water, soaked nuts, jeera water, tea |
| Breakfast | 7:30-9:00 AM | Moderate — paratha, idli, poha, upma, eggs |
| Mid-Morning Snack | 10:30-11:00 AM | Light — fruit, buttermilk, roasted chana |
| Lunch | 12:30-2:00 PM | **Largest meal** — roti/rice + dal + sabzi + salad + curd |
| Evening Snack / High Tea | 4:00-5:30 PM | Moderate — chai + snack, makhana, sprouts |
| Dinner | 7:30-9:30 PM | Moderate — similar to lunch but lighter |
| Post-Dinner | 10:00-10:30 PM | Light — warm milk with turmeric, fruit |

**Cultural note**: India eats dinner late (9-10 PM urban). Ayurveda prescribes largest meal at solar noon, lightest at sunset.

### 2.2 Regional Meal Variations

#### NORTH INDIA (Punjab, Haryana, UP, Delhi, Rajasthan)
- **Staple**: Wheat roti (dominates over rice)
- **Cooking fat**: Ghee and butter heavily used
- **Dairy**: Central role — paneer, dahi, lassi, chaach
- **Breakfast**: Paratha with butter/pickle, poori-sabzi, bread-omelette
- **Lunch**: 2-4 rotis + dal (arhar/chana) + sabzi + curd/raita + salad
- **Notable**: Rajma-chawal, chole-bhature, sarson da saag, dal baati churma

#### SOUTH INDIA (Tamil Nadu, Karnataka, Andhra, Kerala)
- **Staple**: Rice (rice-based foods dominate everything)
- **Cooking fat**: Coconut oil (Kerala, Karnataka)
- **Breakfast**: Idli-sambar, dosa, uttapam, pongal, appam, puttu, medu vada
- **Lunch**: Rice + rasam + sambar + 2-3 kootu/poriyal + curd rice
- **Notable**: Kerala sadhya (20+ dishes on banana leaf), Andhra spice levels

#### EAST INDIA (Bengal, Odisha, Bihar, Northeast)
- **Staple**: Rice (2-3 servings per meal)
- **Cooking fat**: Mustard oil
- **Protein**: Fish is near-daily (even "vegetarians" may eat fish in Bengal)
- **Breakfast**: Puffed rice (muri), luchi, chira with curd
- **Notable**: Mustard paste gravies, mishti doi, rasgulla

#### WEST INDIA (Maharashtra, Gujarat, Goa)
- **Staple**: Varied — poha (Maharashtra), thepla (Gujarat), rice (Goa)
- **Cooking fat**: Groundnut oil
- **Gujarat**: Sweet + salty + sour simultaneously; chaas mandatory
- **Maharashtra**: Bhakri (jowar/bajra roti), misal pav, vada pav
- **Goa**: Seafood + coconut milk curries, rice-based

### 2.3 ICMR-NIN 2024 Dietary Guidelines (Official Framework)

The 17 core guidelines from ICMR-NIN (India's authoritative nutrition body):

1. Eat wholesome and varied foods for a balanced diet
2. Eat plenty of vegetables and legumes (4-5 servings/day)
3. Use oils/fats in moderation; rotate oil types
4. Obtain good-quality proteins through food combinations (dal+rice = complete protein)
5. Adopt a healthy lifestyle to prevent abdominal obesity
6. Exercise regularly
7. Restrict salt; avoid ultra-processed and HFSS foods
8. Drink adequate water (8-10 glasses/day)
9. Read food labels

**Key warning**: Unhealthy diets contribute to 56.4% of India's disease burden.

### 2.4 Caloric Requirements (ICMR-NIN 2020 RDA)

| Group | Sedentary | Moderate | Heavy |
|-------|-----------|----------|-------|
| Men 19-39 | 2,110 kcal | 2,710 kcal | 3,470 kcal |
| Women 19-39 | 1,660 kcal | 2,130 kcal | 2,720 kcal |
| Men 40-59 | ~2,000 kcal | ~2,550 kcal | — |
| Women 40-59 | ~1,600 kcal | ~2,050 kcal | — |
| Men 60+ | ~1,825 kcal | — | — |
| Women 60+ | ~1,500 kcal | — | — |

**Weight loss**: Apply 300-500 kcal/day deficit. Never below 1,200 kcal (women) or 1,500 kcal (men).

### 2.5 Protein Requirements

- **ICMR RDA**: 0.83 g/kg/day (Men: 54g, Women: 46g)
- **Weight loss target**: 1.2-1.6 g/kg/day to preserve muscle during deficit
- **Vegetarian challenge**: Average Indian veg diet provides only 40-50g/day — app must flag protein gaps

**Complete Protein Combinations in Indian Diet**:
| Combination | Why It Works | Examples |
|---|---|---|
| Dal + Rice | Lysine + Methionine complementarity | Dal chawal, khichdi, idli/dosa batter |
| Dal + Roti | Same complementarity | Everyday North Indian meal |
| Rajma/Chole + Rice | Legume-grain complementarity | Rajma chawal, chole rice |
| Curd + Any grain | Dairy = complete protein | Dahi-roti, curd rice |
| Soy + Anything | Soy = only complete plant protein | Soya chunk curry with roti |

### 2.6 Water Intake

- **Formula**: 30-40 ml per kg body weight per day
- **Men**: 3.0-3.5 L/day; **Women**: 2.5-3.0 L/day
- **Add**: +300-500 ml for every 30 min exercise; +500 ml in Indian summers
- **Pre-meal**: 500 ml water 30 min before meals reduces intake by ~13% (evidence-backed)
- **Default for app**: 35 ml/kg/day + exercise bonus

### 2.7 Cooking Oil & Ghee (Critical for Calorie Tracking)

**ALL oils are ~120 kcal/tbsp**. The volume matters more than the type.

| Oil | Saturated % | Best For | Smoke Point |
|-----|------------|----------|-------------|
| Mustard Oil | 11% | North/East India, frying | 250C |
| Coconut Oil | 86% | Kerala/South coastal | 177C |
| Groundnut Oil | 17% | Gujarat, Maharashtra | 230C |
| Ghee | 65% | Finishing, tadka, rotis | 250C |
| Rice Bran Oil | 20% | High-heat, heart-healthy | 254C |

**App insight**: A 2-tablespoon difference in oil = 240 kcal difference for the same dish. App MUST prompt for oil quantity or use low/normal/restaurant modifiers.

### 2.8 Common Nutritional Deficiencies

| Deficiency | Prevalence | App Action |
|---|---|---|
| Iron | 54-60% | Flag low-iron days; suggest iron-rich foods + Vitamin C pairing |
| Vitamin B12 | 47-53% | Alert vegetarian users; recommend supplementation |
| Vitamin D | 50-94% | Suggest sunlight + supplementation |
| Calcium | 85% below RDA | Suggest ragi, dairy, sesame seeds |
| Omega-3 | Widespread | Suggest flaxseeds, walnuts, fatty fish |

### 2.9 Indian BMI Standards (WHO Revised for South Asians)

| Category | Standard WHO | South Asian (Use This) |
|---|---|---|
| Normal | 18.5-24.9 | 18.5-22.9 |
| Overweight | 25.0-29.9 | **23.0-27.4** |
| Obese | 30.0+ | **27.5+** |

### 2.10 Indian Superfoods for Weight Loss

| Superfood | Mechanism | How to Use |
|---|---|---|
| Turmeric (Haldi) | Anti-inflammatory, insulin sensitivity | 1/2-1 tsp in cooking, golden milk + black pepper |
| Moringa (Drumstick) | Protein-rich, iron, calcium, B vitamins | Powder in smoothie, leaves in dal |
| Amla | Highest Vitamin C (600-900mg/100g) | 1 fresh amla/day, amla juice |
| Methi (Fenugreek) | Reduces insulin resistance, appetite | Seeds soaked overnight, leaves as sabzi |
| Jeera (Cumin) | 3x greater fat reduction in studies | Jeera water, tadka |
| Dalchini (Cinnamon) | Improves insulin sensitivity | 1/2 tsp in chai |
| Ajwain (Carom) | Digestive, appetite suppressant | Ajwain water, paratha dough |

### 2.11 Step Count & Activity

| Goal | Steps/Day |
|------|-----------|
| Minimum health | 7,000-8,200 |
| Standard (WHO) | 10,000 |
| Weight loss | 12,000-15,000 |

**Steps-to-calories**: kcal = steps x 0.04 x (body_weight_kg / 65)

**Calories burned per 30 min (75 kg person)**:
- Walking brisk: 162 kcal
- Running 8km/h: 288 kcal
- Yoga: 100 kcal
- Surya Namaskar (12 rounds): 150 kcal
- HIIT: 312 kcal
- Badminton: 200 kcal
- Stairs climbing: 250 kcal

### 2.12 Eating Out — Restaurant vs. Home Cooked

**Critical rule**: Restaurant food has 30-50% more calories than home-cooked equivalent due to extra oil, cream, butter.

| Restaurant Dish | Calories | Healthier Alternative |
|---|---|---|
| Butter Chicken | 450-600 | Tandoori Chicken (180-220) |
| Butter Naan | 280-320 | Tandoori Roti (120-150) |
| Dal Makhani | 280-380 | Dal Tadka (130-150) |
| Chicken Biryani | 600-800 | Chicken Tikka + Roti |
| Paneer Butter Masala | 350-450 | Palak Paneer (200-250) |

**App behavior**: When "eating out" is toggled, apply 1.3x calorie multiplier to estimated values and reduce other meals by 20%.

### 2.13 Fasting Patterns (Cultural Feature)

Indian users frequently fast. The app must support:
- **Ekadashi** (twice monthly): Fruits, milk, sabudana, sendha namak only
- **Navratri** (9 days): No grains, no onion/garlic; sabudana, kuttu atta, singhara atta, fruits
- **Monday/Thursday fasting**: Common in Hindu practice
- **Ramadan** (30 days): Pre-dawn and post-sunset meals only
- **Jain diet**: No root vegetables (onion, garlic, potato, ginger)

### 2.14 The Chai Problem

**A typical cutting chai**: full-fat milk + 2 tsp sugar = 80-120 kcal per cup
**4-6 cups/day (very common)**: 320-720 kcal/day just from chai
**The app MUST track chai separately** with a dedicated quick-add button.

---

## 3. TECHNICAL ARCHITECTURE

### 3.1 Tech Stack

| Layer | Technology | Rationale |
|---|---|---|
| **Mobile** | Flutter (Dart) | Cross-platform iOS+Android; 60fps on mid-range Android (India's market); single health package for HealthKit + Health Connect |
| **Backend API** | Python + FastAPI | Async, auto-docs, Pydantic validation; natural language for ML pipeline |
| **Database** | PostgreSQL via Supabase | Relational queries for nutrition data; real-time subscriptions; row-level security; built-in auth |
| **AI/ML** | Claude API (claude-sonnet-4-6) + Custom CNN | Claude for food verification + meal plan generation; CNN for food classification |
| **Food Recognition** | EfficientNetV2 fine-tuned on Khana dataset (131K images, 80 classes) | Best open dataset for Indian food |
| **Image Storage** | Cloudinary (MVP), S3+CloudFront (scale) | Built-in CDN + image transformation |
| **Cache** | Redis | Nutrition lookups, session data |
| **Background Jobs** | Celery + Redis | Plateau detection, weekly plan generation, notifications |
| **Push Notifications** | Firebase Cloud Messaging (FCM) | Only use Firebase for notifications |
| **Health Data** | Flutter health package | Unified HealthKit + Health Connect API |
| **State Management** | Riverpod (Flutter) | Compile-safe, testable, scales well |

### 3.2 Architecture Diagram

```
  FLUTTER APP (iOS + Android)
  |- Camera Module
  |- Health Sync (HealthKit / Health Connect)
  |- UI Screens (20+ screens)
  |- Riverpod State Management
  |--- REST API calls --->
                            FASTAPI BACKEND (Python)
                            |- API Router: /auth /user /meals /scan /plan /track
                            |- Auth Service (Supabase Auth)
                            |- User Service
                            |- Meal Scan Service
                            |   |- Stage 1: CNN (EfficientNetV2)
                            |   |- Stage 2: Claude API (verification + portions)
                            |   |- Stage 3: Nutrition DB lookup
                            |- Plan Generator Service
                            |   |- Constraint solver (OR-Tools)
                            |   |- Claude API (meal plan generation)
                            |   |- Adaptive TDEE calculator
                            |- Background Jobs (Celery + Redis)
                            |--- Database --->
                                              PostgreSQL (Supabase)
                                              |- Users, Profiles
                                              |- Food Items (2000+)
                                              |- Food Logs
                                              |- Water Logs
                                              |- Activity Logs
                                              |- Meal Plans
                                              |- Recipes
                                              Redis (Cache + Queue)
                                              Cloudinary (Meal Photos)
```

### 3.3 Food Scanning Pipeline (3-Stage)

```
User takes photo
  |
  v
STAGE 1: CNN Classification
  EfficientNetV2 fine-tuned on Khana dataset
  Returns top-3 dish predictions with confidence scores
  |
  v
STAGE 2: LLM Verification + Estimation
  Claude API with structured prompt:
  "Given this image, the CNN suggests [X, Y, Z].
   Confirm the dish, estimate portion size in Indian
   units (katori, roti count, cups), and estimate
   whether this is home-cooked or restaurant-style."
  |
  v
STAGE 3: Database Lookup
  Look up confirmed dish in nutrition database
  Apply portion multiplier + cooking style modifier
  Return: calories, protein, carbs, fat, fiber
```

---

## 4. DATABASE SCHEMA

### 4.1 Core Tables

```sql
-- Users
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    phone VARCHAR(15) UNIQUE,
    email VARCHAR(255) UNIQUE,
    full_name VARCHAR(100) NOT NULL,
    age INTEGER NOT NULL,
    gender VARCHAR(10) CHECK (gender IN ('male', 'female', 'other')),
    height_cm DECIMAL(5,1) NOT NULL,
    current_weight_kg DECIMAL(5,1) NOT NULL,
    target_weight_kg DECIMAL(5,1),
    activity_level VARCHAR(20) CHECK (activity_level IN (
        'sedentary', 'lightly_active', 'moderately_active',
        'very_active', 'extremely_active'
    )),
    diet_preference VARCHAR(20) CHECK (diet_preference IN (
        'vegetarian', 'non_vegetarian', 'eggetarian', 'vegan', 'jain'
    )),
    region VARCHAR(20) CHECK (region IN ('north', 'south', 'east', 'west', 'other')),
    goal VARCHAR(20) CHECK (goal IN ('lose_weight', 'gain_muscle', 'maintain')),
    medical_conditions TEXT[],
    allergies TEXT[],
    wake_time TIME DEFAULT '06:30',
    sleep_time TIME DEFAULT '22:30',
    preferred_language VARCHAR(10) DEFAULT 'en',
    bmr DECIMAL(7,1),
    tdee DECIMAL(7,1),
    daily_calorie_target DECIMAL(7,1),
    daily_protein_target DECIMAL(5,1),
    daily_water_target_ml INTEGER,
    profile_photo_url TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Body Measurements (tracked over time)
CREATE TABLE body_measurements (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    weight_kg DECIMAL(5,1) NOT NULL,
    waist_cm DECIMAL(5,1),
    hip_cm DECIMAL(5,1),
    chest_cm DECIMAL(5,1),
    body_fat_percentage DECIMAL(4,1),
    photo_front_url TEXT,
    photo_side_url TEXT,
    measured_at DATE NOT NULL DEFAULT CURRENT_DATE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Food Items (master nutrition database)
CREATE TABLE food_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(200) NOT NULL,
    name_hindi VARCHAR(200),
    name_regional JSONB,
    category VARCHAR(50),
    subcategory VARCHAR(50),
    region VARCHAR(20),
    is_vegetarian BOOLEAN DEFAULT true,
    is_vegan BOOLEAN DEFAULT false,
    is_jain_friendly BOOLEAN DEFAULT false,
    is_fasting_food BOOLEAN DEFAULT false,
    -- Nutrition per 100g (base unit)
    calories_per_100g DECIMAL(6,1),
    protein_per_100g DECIMAL(5,1),
    carbs_per_100g DECIMAL(5,1),
    fat_per_100g DECIMAL(5,1),
    fiber_per_100g DECIMAL(5,1),
    sugar_per_100g DECIMAL(5,1),
    sodium_mg_per_100g DECIMAL(6,1),
    iron_mg_per_100g DECIMAL(5,2),
    calcium_mg_per_100g DECIMAL(6,1),
    vitamin_b12_mcg_per_100g DECIMAL(5,2),
    vitamin_d_iu_per_100g DECIMAL(6,1),
    -- Standard serving info
    standard_serving_size_g DECIMAL(6,1),
    standard_serving_unit VARCHAR(30),
    standard_serving_description VARCHAR(100),
    -- Cooking style variants
    calories_home_cooked DECIMAL(6,1),
    calories_restaurant DECIMAL(6,1),
    glycemic_index INTEGER,
    data_source VARCHAR(50),
    confidence_level VARCHAR(20) DEFAULT 'verified',
    reference_image_url TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Daily Food Logs
CREATE TABLE food_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    food_item_id UUID REFERENCES food_items(id),
    custom_food_name VARCHAR(200),
    meal_type VARCHAR(20) NOT NULL CHECK (meal_type IN (
        'early_morning', 'breakfast', 'mid_morning',
        'lunch', 'high_tea', 'dinner', 'post_dinner'
    )),
    log_date DATE NOT NULL DEFAULT CURRENT_DATE,
    log_time TIME,
    quantity DECIMAL(5,2) DEFAULT 1,
    serving_unit VARCHAR(30),
    estimated_weight_g DECIMAL(6,1),
    calories DECIMAL(7,1),
    protein_g DECIMAL(5,1),
    carbs_g DECIMAL(5,1),
    fat_g DECIMAL(5,1),
    fiber_g DECIMAL(5,1),
    is_eating_out BOOLEAN DEFAULT false,
    cooking_style VARCHAR(20) DEFAULT 'home_cooked',
    photo_url TEXT,
    ai_scan_result JSONB,
    ai_confidence DECIMAL(3,2),
    user_confirmed BOOLEAN DEFAULT false,
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Water Intake Logs
CREATE TABLE water_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    log_date DATE NOT NULL DEFAULT CURRENT_DATE,
    log_time TIME DEFAULT CURRENT_TIME,
    amount_ml INTEGER NOT NULL,
    source VARCHAR(20) DEFAULT 'water',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Daily Activity / Step Count
CREATE TABLE activity_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    log_date DATE NOT NULL DEFAULT CURRENT_DATE,
    step_count INTEGER DEFAULT 0,
    active_calories_burned DECIMAL(7,1) DEFAULT 0,
    total_calories_burned DECIMAL(7,1) DEFAULT 0,
    exercises JSONB,
    data_source VARCHAR(20) DEFAULT 'manual',
    synced_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Meal Plans
CREATE TABLE meal_plans (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    plan_date DATE NOT NULL,
    status VARCHAR(20) DEFAULT 'active',
    diet_type_override VARCHAR(20),
    is_eating_out_breakfast BOOLEAN DEFAULT false,
    is_eating_out_lunch BOOLEAN DEFAULT false,
    is_eating_out_dinner BOOLEAN DEFAULT false,
    is_fasting_day BOOLEAN DEFAULT false,
    fasting_type VARCHAR(30),
    breakfast JSONB,
    mid_morning JSONB,
    lunch JSONB,
    high_tea JSONB,
    dinner JSONB,
    post_dinner JSONB,
    planned_calories DECIMAL(7,1),
    planned_protein_g DECIMAL(5,1),
    planned_carbs_g DECIMAL(5,1),
    planned_fat_g DECIMAL(5,1),
    planned_fiber_g DECIMAL(5,1),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(user_id, plan_date)
);

-- Daily Summary (aggregated)
CREATE TABLE daily_summaries (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    summary_date DATE NOT NULL,
    total_calories_consumed DECIMAL(7,1) DEFAULT 0,
    total_protein_g DECIMAL(5,1) DEFAULT 0,
    total_carbs_g DECIMAL(5,1) DEFAULT 0,
    total_fat_g DECIMAL(5,1) DEFAULT 0,
    total_fiber_g DECIMAL(5,1) DEFAULT 0,
    meals_logged INTEGER DEFAULT 0,
    total_water_ml INTEGER DEFAULT 0,
    total_steps INTEGER DEFAULT 0,
    total_calories_burned DECIMAL(7,1) DEFAULT 0,
    calorie_balance DECIMAL(7,1),
    calorie_target DECIMAL(7,1),
    adherence_score DECIMAL(3,2),
    logging_streak_days INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(user_id, summary_date)
);

-- Recipes
CREATE TABLE recipes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(200) NOT NULL,
    name_hindi VARCHAR(200),
    region VARCHAR(20),
    meal_type TEXT[],
    diet_type VARCHAR(20),
    is_jain_friendly BOOLEAN DEFAULT false,
    is_fasting_recipe BOOLEAN DEFAULT false,
    prep_time_min INTEGER,
    cook_time_min INTEGER,
    servings INTEGER DEFAULT 2,
    difficulty VARCHAR(10),
    ingredients JSONB,
    instructions TEXT[],
    calories_per_serving DECIMAL(6,1),
    protein_per_serving DECIMAL(5,1),
    carbs_per_serving DECIMAL(5,1),
    fat_per_serving DECIMAL(5,1),
    fiber_per_serving DECIMAL(5,1),
    image_url TEXT,
    video_url TEXT,
    tags TEXT[],
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes
CREATE INDEX idx_food_logs_user_date ON food_logs(user_id, log_date);
CREATE INDEX idx_food_logs_meal_type ON food_logs(user_id, log_date, meal_type);
CREATE INDEX idx_water_logs_user_date ON water_logs(user_id, log_date);
CREATE INDEX idx_activity_logs_user_date ON activity_logs(user_id, log_date);
CREATE INDEX idx_meal_plans_user_date ON meal_plans(user_id, plan_date);
CREATE INDEX idx_daily_summaries_user_date ON daily_summaries(user_id, summary_date);
CREATE INDEX idx_food_items_category ON food_items(category);
CREATE INDEX idx_food_items_region ON food_items(region);
CREATE INDEX idx_food_items_name ON food_items USING gin(to_tsvector('english', name));
CREATE INDEX idx_body_measurements_user ON body_measurements(user_id, measured_at);
```

---

## 5. AI FOOD SCANNING PIPELINE

### 5.1 Claude API Prompt for Food Analysis

```
SYSTEM PROMPT:
You are an expert Indian food nutritionist AI. Analyze food photographs to identify
Indian dishes and estimate their nutritional content.

IMPORTANT RULES:
1. Always identify food in Indian context first (a flat bread is more likely roti/chapati
   than a tortilla)
2. Use Indian portion units: katori (small bowl ~150ml), piece/count for roti/idli/vada,
   cup for rice, plate for thali
3. Distinguish between home-cooked and restaurant preparation
4. If multiple dishes visible (thali), identify each separately
5. Account for visible oil/ghee/cream - adjust calories accordingly
6. If uncertain, provide your top 3 guesses with confidence scores
7. NEVER hallucinate nutrition data - if unsure, say so

RESPOND IN THIS EXACT JSON FORMAT:
{
  "dishes": [
    {
      "name": "dish name in English",
      "name_hindi": "Hindi name",
      "confidence": 0.85,
      "portion_estimate": "2 medium rotis",
      "portion_grams": 70,
      "cooking_style": "home_cooked",
      "is_vegetarian": true,
      "nutrition_estimate": {
        "calories": 200,
        "protein_g": 6,
        "carbs_g": 38,
        "fat_g": 2,
        "fiber_g": 3
      },
      "notes": "Appears to be whole wheat chapati with minimal oil"
    }
  ],
  "meal_type_guess": "lunch",
  "overall_assessment": "A balanced North Indian lunch with good protein from dal",
  "suggestions": ["Add a side of curd for calcium and probiotics"]
}
```

### 5.2 Meal Plan Generation Prompt

```
SYSTEM PROMPT:
You are an expert Indian dietitian creating personalized weekly meal plans.
You understand Indian regional cuisines, cooking practices, and dietary patterns deeply.

USER PROFILE:
- Age: {age}, Gender: {gender}
- Current Weight: {weight}kg, Target: {target_weight}kg
- Height: {height}cm
- Activity: {activity_level}
- Diet: {diet_preference}
- Region: {region} India
- Medical conditions: {conditions}
- Allergies: {allergies}
- Daily calorie target: {calorie_target} kcal
- Daily protein target: {protein_target}g

CONSTRAINTS:
1. All meals must be common Indian dishes from the {region} region
2. Respect diet preference strictly (veg/non-veg/eggetarian/vegan/jain)
3. Hit calorie target within +/-50 kcal per day
4. Hit protein target within +/-5g per day
5. Include at least one complete protein combination per day for vegetarians
6. No dish should repeat within 3 consecutive days
7. Include 2-3 servings of vegetables per day minimum
8. Account for these eating out days: {eating_out_days}
9. Account for fasting days: {fasting_days}
10. Keep recipes practical — prep+cook under 45 min for weekdays

EATING OUT RULES:
- For eating out meals, suggest healthier restaurant options
- Compensate by making other meals of that day lighter
- Add 30% calorie buffer to eating out meal estimates

RESPOND IN JSON FORMAT FOR EACH DAY:
{
  "day": "Monday",
  "date": "2026-03-30",
  "is_fasting": false,
  "meals": {
    "early_morning": {"items": [...], "calories": 40, "protein": 2},
    "breakfast": {"items": [...], "calories": 280, "protein": 10},
    "mid_morning": {"items": [...], "calories": 70, "protein": 1},
    "lunch": {"items": [...], "calories": 480, "protein": 18, "is_eating_out": false},
    "high_tea": {"items": [...], "calories": 150, "protein": 5},
    "dinner": {"items": [...], "calories": 380, "protein": 14},
    "post_dinner": {"items": [...], "calories": 100, "protein": 4}
  },
  "daily_totals": {"calories": 1500, "protein": 54, "carbs": 200, "fat": 45, "fiber": 25},
  "grocery_items": ["moong dal", "spinach", "chicken breast"]
}
```

---

## 6. MEAL PLANNING ALGORITHM

### 6.1 TDEE Calculation (Mifflin-St Jeor)

```python
def calculate_bmr(weight_kg, height_cm, age, gender):
    """Mifflin-St Jeor BMR calculation"""
    bmr = (10 * weight_kg) + (6.25 * height_cm) - (5 * age)
    if gender == 'male':
        bmr += 5
    else:
        bmr -= 161
    return bmr

def calculate_tdee(bmr, activity_level):
    """TDEE = BMR x Activity Multiplier"""
    multipliers = {
        'sedentary': 1.2,
        'lightly_active': 1.375,
        'moderately_active': 1.55,
        'very_active': 1.725,
        'extremely_active': 1.9
    }
    return bmr * multipliers[activity_level]

def calculate_targets(tdee, goal, weight_kg):
    """Calculate daily targets based on goal"""
    if goal == 'lose_weight':
        calorie_target = max(tdee - 500, 1200)
        protein_target = weight_kg * 1.4
    elif goal == 'gain_muscle':
        calorie_target = tdee + 300
        protein_target = weight_kg * 1.8
    else:
        calorie_target = tdee
        protein_target = weight_kg * 1.0

    protein_calories = protein_target * 4
    fat_calories = calorie_target * 0.25
    carb_calories = calorie_target - protein_calories - fat_calories

    return {
        'calorie_target': round(calorie_target),
        'protein_target': round(protein_target),
        'carb_target': round(carb_calories / 4),
        'fat_target': round(fat_calories / 9),
        'fiber_target': 25,
        'water_target_ml': round(weight_kg * 35)
    }
```

### 6.2 Adaptive TDEE (Plateau Detection)

```python
def detect_plateau(weight_history, calorie_history, expected_weekly_loss):
    """
    Detect weight loss plateau using 14-day rolling analysis.
    Uses exponential moving average to smooth daily fluctuations.
    """
    if len(weight_history) < 14:
        return {"is_plateau": False, "message": "Need 14+ days of data"}

    weights = [w for _, w in weight_history[-14:]]
    ema = exponential_moving_average(weights, span=7)

    actual_loss = ema[0] - ema[-1]
    actual_weekly_rate = actual_loss / 2

    avg_intake = sum(c for _, c in calorie_history[-14:]) / 14
    empirical_tdee = avg_intake + (actual_loss * 7700 / 14)

    # Check logging completeness first
    days_with_full_logs = sum(1 for _, c in calorie_history[-14:] if c > 500)
    logging_rate = days_with_full_logs / 14

    if logging_rate < 0.7:
        return {
            "is_plateau": False,
            "message": "Track meals more consistently before adjusting"
        }

    if actual_weekly_rate < expected_weekly_loss * 0.3:
        return {
            "is_plateau": True,
            "empirical_tdee": empirical_tdee,
            "recommendation": "reduce_by_150_kcal",
            "message": "Your body has adapted. Reducing by 150 kcal/day."
        }

    return {"is_plateau": False, "on_track": True}
```

### 6.3 Weekly Plan Adjustment (Eating Out / Diet Changes)

When user marks eating out or changes veg/non-veg for specific days:
1. For eating out meals: allocate 40% of daily calories, reduce other meals
2. For diet changes: swap non-veg items with equivalent-calorie veg items
3. Redistribute weekly nutrient totals across remaining meals
4. Regenerate grocery list for modified plan

---

## 7. USER ONBOARDING & CALCULATIONS

### 7.1 Onboarding Flow (4 Steps)

**Step 1 - Basic Info**: Name, Age, Gender, Height (with ft/in toggle), Current Weight
**Step 2 - Goals & Preferences**: Goal (lose/gain/maintain), Target Weight, Diet (veg/non-veg/eggetarian/vegan/jain), Region, Activity Level
**Step 3 - Health & Restrictions**: Medical conditions (multi-select: diabetes, thyroid, PCOS, cholesterol, BP), Allergies, Medications affecting weight
**Step 4 - Daily Routine**: Wake time, Sleep time, Meal time preferences, Cups of chai/coffee per day

### 7.2 Post-Onboarding Calculation

After onboarding, immediately calculate and display:
1. BMR using Mifflin-St Jeor
2. TDEE based on activity level
3. Daily calorie target (with deficit for weight loss)
4. Daily protein target
5. Daily water target
6. Estimated time to reach goal weight
7. South Asian BMI category

Show a "Your Personalized Plan" summary screen before entering the app.

---

## 8. API ENDPOINTS

### 8.1 Authentication
```
POST /auth/send-otp          - Send OTP to phone number
POST /auth/verify-otp        - Verify OTP and get JWT
POST /auth/google             - Google OAuth login
POST /auth/apple              - Apple Sign-In
POST /auth/refresh            - Refresh JWT token
DELETE /auth/account          - Delete account (GDPR)
```

### 8.2 User Profile
```
POST /users/onboarding       - Complete onboarding (all 4 steps)
GET /users/me                 - Get current user profile
PATCH /users/me               - Update profile
GET /users/me/targets         - Get calculated targets
POST /users/me/recalculate    - Recalculate targets after weight update
```

### 8.3 Food Logging
```
POST /meals/scan              - Upload photo, AI scan, return nutrition
POST /meals/log               - Log a meal (with or without photo)
GET /meals/log?date=YYYY-MM-DD - Get all meals for a date
PATCH /meals/log/:id          - Edit a logged meal
DELETE /meals/log/:id         - Delete a logged meal
GET /meals/search?q=paneer    - Search food database
GET /meals/recent             - Recently logged foods (quick-add)
GET /meals/favorites          - User's favorite foods
POST /meals/favorites/:food_id - Add food to favorites
```

### 8.4 Water Tracking
```
POST /water/log               - Log water intake
GET /water/log?date=YYYY-MM-DD - Get water logs for a date
GET /water/summary?date=YYYY-MM-DD - Daily water total
DELETE /water/log/:id          - Delete a water log
```

### 8.5 Activity / Steps
```
POST /activity/sync           - Sync health data from device
GET /activity?date=YYYY-MM-DD - Get activity for a date
POST /activity/exercise        - Log manual exercise
```

### 8.6 Meal Plans
```
POST /plans/generate           - Generate new weekly meal plan
GET /plans/week?start=YYYY-MM-DD - Get meal plan for a week
PATCH /plans/:date             - Update day's plan (eating out, diet change)
POST /plans/:date/swap/:meal   - Swap a meal with alternatives
GET /plans/grocery?start=&end= - Grocery list for date range
```

### 8.7 Progress & Analytics
```
GET /progress/weight           - Weight history with trend line
GET /progress/measurements     - Body measurement history
POST /progress/weight          - Log new weight
POST /progress/measurement     - Log body measurement
POST /progress/photo           - Upload progress photo
GET /progress/summary?period=week|month|all - Aggregated summary
GET /progress/streak           - Current logging streak
GET /progress/plateau-check    - Check for weight loss plateau
```

### 8.8 Recipes
```
GET /recipes?meal_type=lunch&diet=veg&region=south - Search recipes
GET /recipes/:id              - Full recipe with ingredients
GET /recipes/suggestions       - AI-suggested based on nutrition gaps
```

---

## 9. SCREEN-BY-SCREEN IMPLEMENTATION

> Detailed pixel-level specs are in UI_UX_SPECIFICATION.md. Below is the implementation summary.

### 9.1 Screen List

| # | Screen | Route | Key Features |
|---|--------|-------|-------------|
| 1 | Splash | / | Logo animation, auto-login check |
| 2 | Login/Signup | /auth | Google, Apple, Phone OTP |
| 3 | OTP Verification | /auth/otp | 6-digit, auto-fill, countdown |
| 4 | Onboarding Step 1 | /onboarding/1 | Name, Age, Gender, Height, Weight |
| 5 | Onboarding Step 2 | /onboarding/2 | Goal, Target, Diet, Region, Activity |
| 6 | Onboarding Step 3 | /onboarding/3 | Medical, Allergies |
| 7 | Onboarding Step 4 | /onboarding/4 | Schedule, Chai count |
| 8 | Plan Summary | /onboarding/summary | BMR, TDEE, targets displayed |
| 9 | **Home Dashboard** | /home | Calorie ring, macros, water, steps, meal cards, FAB |
| 10 | Meal Log | /meals/log | Camera, gallery, manual search, portion selector |
| 11 | AI Scan Result | /meals/scan-result | Detected foods, confirm/edit, nutrition |
| 12 | Food Search | /meals/search | Search bar, categories, recent, favorites |
| 13 | Meal Detail | /meals/:id | Full nutrition breakdown, edit, delete |
| 14 | **Weekly Meal Plan** | /plan | Calendar, daily cards, swap, veg/non-veg toggle |
| 15 | Recipe Detail | /recipes/:id | Ingredients, steps, nutrition, cook timer |
| 16 | Grocery List | /plan/grocery | Checklist from meal plan |
| 17 | **Water Tracker** | /water | Visual glasses, quick-add, history |
| 18 | **Progress** | /progress | Weight graph, measurements, photos, trends |
| 19 | Profile | /profile | Edit details, update goals |
| 20 | Settings | /settings | Language, notifications, dark mode, data export |

### 9.2 Home Dashboard - The Hero Screen

**Layout** (top to bottom):
1. **Greeting bar**: "Good morning, Priya" + date + settings gear
2. **Calorie Ring**: Circular progress showing consumed/target. Green (<80%), Yellow (80-100%), Red (>100%)
3. **Macro Bars**: 4 horizontal bars - Protein (green), Carbs (blue), Fat (orange), Fiber (purple)
4. **Quick Stats Row**: Steps | Calories Burned | Water (3 columns)
5. **Today's Meals**: Scrollable cards for each meal slot. Logged meals show food + calories. Empty slots show "Add [meal]" with camera icon
6. **FAB**: Saffron circle with camera icon. Tap to scan, long-press for Camera/Gallery/Manual options
7. **Streak badge**: Bottom - streak count

### 9.3 Meal Scanning Flow

1. User taps FAB -> Camera opens with overlay guide
2. User takes photo -> Loading: "Analyzing your meal..."
3. AI returns results -> Scan Result Screen:
   - Photo with detected items labeled
   - List of dishes with portions
   - Tap each to edit name, portion, or remove
   - Macro summary at bottom
   - "Confirm & Log" button
4. If confidence < 60% -> Show top 3, user picks
5. Logged -> Return to Dashboard with updated calories

### 9.4 Weekly Meal Plan Screen

1. **Week selector**: Left/right arrows, current week highlighted
2. **Day tabs**: Mon-Sun horizontal scroll, today with dot
3. **Day config row**: Veg/Non-veg toggle (FSSAI style), Eating out dropdown, Fasting toggle
4. **Meal cards**: Each meal with food items, calories, "Swap" button, "View Recipe" link
5. **Daily totals footer**: Cal, Protein, Carbs, Fat
6. **"Generate Grocery List"** button

---

## 10. INDIAN FOOD NUTRITION DATABASE (Seed Data)

### 10.1 Staples & Grains

| Name | Hindi | Serving | Cal | Protein | Carbs | Fat | Fiber |
|------|-------|---------|-----|---------|-------|-----|-------|
| Wheat Roti (plain) | Chapati | 1 medium (35g) | 92 | 2.7 | 18 | 0.5 | 1.8 |
| Wheat Roti (with ghee) | Ghee Roti | 1 medium | 120 | 2.7 | 18 | 4 | 1.8 |
| Multigrain Roti | Multigrain Roti | 1 medium (35g) | 100 | 3.5 | 17 | 1.5 | 2.7 |
| Bajra Roti | Bajra Roti | 1 medium (35g) | 102 | 2.8 | 19 | 1.7 | 2.5 |
| Jowar Roti | Jowar Bhakri | 1 medium (35g) | 93 | 2.7 | 18.5 | 1 | 2.5 |
| Plain Paratha | Paratha | 1 medium (50g) | 165 | 3.5 | 23.5 | 6 | 1.7 |
| Aloo Paratha | Aloo Paratha | 1 piece (80g) | 220 | 4.5 | 32 | 8.5 | 2.5 |
| Puri (deep fried) | Poori | 1 piece (25g) | 110 | 2 | 15 | 5 | 0.9 |
| Steamed White Rice | Chawal | 1 cup (200g) | 210 | 4.5 | 45 | 0.4 | 0.8 |
| Brown Rice | Brown Chawal | 1 cup (200g) | 220 | 4.7 | 45 | 1.7 | 3.5 |
| Biryani (veg) | Veg Biryani | 1 cup (250g) | 340 | 8.5 | 55 | 10 | 3.5 |
| Biryani (chicken) | Chicken Biryani | 1 cup (250g) | 415 | 20 | 51 | 15 | 2.5 |
| Butter Naan | Butter Naan | 1 piece (80g) | 300 | 7 | 42 | 11 | 2 |
| Tandoori Roti | Tandoori Roti | 1 piece (50g) | 135 | 4 | 25 | 2 | 2 |

### 10.2 Dal Varieties

| Name | Hindi | Serving (1 katori) | Cal | Protein | Carbs | Fat | Fiber |
|------|-------|---------------------|-----|---------|-------|-----|-------|
| Arhar/Toor Dal | Arhar Dal | 150g | 140 | 8.5 | 23 | 1.5 | 4.5 |
| Moong Dal | Moong Dal | 150g | 112 | 7.5 | 19 | 0.7 | 4.5 |
| Masoor Dal | Masoor Dal | 150g | 130 | 9.5 | 21 | 0.7 | 4.5 |
| Chana Dal | Chana Dal | 150g | 170 | 10 | 27 | 2.5 | 6.5 |
| Dal Makhani | Dal Makhani | 150g | 225 | 10 | 23.5 | 12 | 5.5 |
| Rajma | Rajma | 150g | 170 | 10 | 29 | 1.5 | 7 |
| Chole | Chole | 150g | 175 | 10 | 28.5 | 4 | 7 |
| Sambar | Sambar | 160g | 85 | 3.5 | 13.5 | 2.5 | 3.5 |

### 10.3 Sabzi (Vegetable Dishes)

| Name | Serving (1 katori) | Cal | Protein | Carbs | Fat | Fiber |
|------|---------------------|-----|---------|-------|-----|-------|
| Aloo Sabzi (dry) | 150g | 200 | 3.5 | 30 | 7.5 | 3.5 |
| Palak Paneer | 150g | 225 | 11.5 | 9 | 16 | 3.5 |
| Paneer Butter Masala | 150g | 315 | 13.5 | 13.5 | 24 | 2.5 |
| Bhindi Masala | 150g | 125 | 3.5 | 11.5 | 7.5 | 4.5 |
| Baingan Bharta | 150g | 135 | 3.5 | 13 | 7 | 4 |
| Lauki Sabzi | 150g | 80 | 2.5 | 9 | 4 | 2.5 |
| Mixed Veg | 150g | 115 | 3.5 | 13.5 | 6 | 3.5 |
| Matar Paneer | 150g | 245 | 11.5 | 16 | 17.5 | 4.5 |

### 10.4 Breakfast Items

| Name | Serving | Cal | Protein | Carbs | Fat | Fiber |
|------|---------|-----|---------|-------|-----|-------|
| Idli (plain) | 2 pcs (115g) | 145 | 4.5 | 30 | 0.7 | 1.5 |
| Plain Dosa | 1 pc (85g) | 155 | 3.5 | 30 | 3 | 1.2 |
| Masala Dosa | 1 pc (180g) | 360 | 8 | 51.5 | 12.5 | 3.5 |
| Poha (with peanuts) | 1 bowl (200g) | 270 | 6.5 | 48.5 | 8 | 3.5 |
| Upma (rava) | 1 bowl (200g) | 220 | 5.5 | 37.5 | 7 | 2.5 |
| Khichdi | 1 bowl (200g) | 240 | 8 | 42.5 | 4.5 | 3 |
| Dhokla | 2 pcs (80g) | 115 | 5.5 | 20 | 2 | 1.7 |

### 10.5 Non-Vegetarian Items

| Name | Serving | Cal | Protein | Carbs | Fat | Fiber |
|------|---------|-----|---------|-------|-----|-------|
| Chicken Curry (home) | 1 katori (150g) | 240 | 20 | 8 | 13 | 1.5 |
| Butter Chicken | 1 katori (150g) | 360 | 25 | 12.5 | 22 | 1.5 |
| Tandoori Chicken | 2 pcs (150g) | 200 | 30 | 5 | 8 | 0.7 |
| Fish Curry (home) | 1 katori (150g) | 190 | 20 | 6.5 | 11 | 1.2 |
| Mutton Curry | 1 katori (150g) | 290 | 20 | 6.5 | 19 | 1.2 |
| Boiled Egg | 1 large (50g) | 75 | 6.5 | 0.5 | 5 | 0 |
| Egg Bhurji | 2 eggs (120g) | 230 | 15 | 5 | 16 | 0.7 |

### 10.6 Snacks

| Name | Serving | Cal | Protein | Carbs | Fat | Fiber |
|------|---------|-----|---------|-------|-----|-------|
| Samosa (large) | 1 pc (65g) | 225 | 3.5 | 28 | 12 | 2.5 |
| Bhel Puri | 1 plate (150g) | 205 | 5.5 | 35 | 6.5 | 3.5 |
| Pav Bhaji | 1 serving | 415 | 11 | 61.5 | 16 | 7 |
| Vada Pav | 1 pc | 305 | 7 | 47 | 12 | 3.5 |
| Roasted Chana | 30g | 120 | 7.5 | 19 | 2.5 | 4.5 |
| Makhana | 30g | 110 | 4.5 | 21 | 0.7 | 0.7 |
| Sprouts (moong) | 100g | 45 | 3.5 | 6 | 0.5 | 2.5 |

### 10.7 Beverages

| Name | Serving | Cal | Protein |
|------|---------|-----|---------|
| Chai (milk + 2 tsp sugar) | 1 cup (150ml) | 95 | 2 |
| Chai (no sugar) | 1 cup (150ml) | 50 | 2 |
| Black Coffee | 1 cup | 5 | 0.3 |
| Sweet Lassi | 1 glass (200ml) | 180 | 5 |
| Chaas (buttermilk) | 1 glass (200ml) | 40 | 2.5 |
| Nimbu Pani | 1 glass | 45 | 0.2 |
| Coconut Water | 1 glass (200ml) | 45 | 0.7 |

---

## 11. TRACKING SYSTEMS

### 11.1 Water Tracking

**Visual**: Show glasses/bottles filling up throughout the day
**Quick-add**: +1 glass (250ml), +1 bottle (500ml), +1 sip (100ml)
**Alternate beverages** (hydration credit):
- Coconut water, Chaas: 100%
- Green tea: 90%
- Chai: 70%
- Coffee: 60%

**Reminders**: Every 2 hours. Extra 30 min before meals.

### 11.2 Step Count & Activity

**Auto-sync**: HealthKit (iOS) / Health Connect (Android) on app open + every 30 min
**Exercise logging**: Manual for workouts not captured by pedometer
**Calorie formula**: kcal = steps x 0.04 x (weight_kg / 65) + exercise burns

### 11.3 Weight Tracking

**Frequency**: Weekly recommended (not daily)
**Graph**: Line chart with EMA trend line
**Celebrate**: Every 1 kg lost, every 5% of goal

### 11.4 Streak System

Track consecutive days with complete logging (3+ meals + water)
- 7 days: "One Week Warrior"
- 30 days: "Consistent Champion"
- 100 days: "Century Star"
- Allow 1 grace day per week

---

## 12. NOTIFICATIONS & ENGAGEMENT

### 12.1 Push Notification Schedule

| Time | Notification | Condition |
|------|-------------|-----------|
| Wake time | "Start with warm water" | Daily |
| 30 min before breakfast | "Time for breakfast!" | Not logged |
| 10:30 AM | "Stay hydrated" | Water < 500ml |
| 12:30 PM | "Lunch time! Photo your meal" | Not logged |
| 3:00 PM | "Steps update: {steps} so far" | Steps < 50% goal |
| 4:30 PM | "High tea suggestion: {snack}" | On meal plan |
| 7:00 PM | "{remaining_cal} calories left today" | Daily |
| 9:30 PM | "Log your dinner!" | Not logged |
| Sunday | "Weekly: Lost {x}kg!" | Weekly summary |

### 12.2 Smart Nudges

- **Protein gap**: "28g protein today (target: 54g). Add paneer or dal to dinner."
- **Calorie overshoot**: "200 over budget. A 30-min walk could balance it."
- **Eating out**: "Restaurant lunch logged! Dinner adjusted: dal + roti + salad."
- **Plateau**: "Weight steady 2 weeks. Normal! Plan adjusted."

---

## 13. PREMIUM FEATURES & MONETIZATION

### 13.1 Free Tier (Generous)
- AI meal scanning (5/day)
- Manual food logging (unlimited)
- Water tracking
- Step count sync
- Daily calorie/macro dashboard
- Basic weekly meal plan
- Weight tracking
- 30-day history

### 13.2 Premium (Rs 299/month or Rs 1,999/year)
- Unlimited AI scans
- Advanced meal plans with swap/customization
- Eating out mode with restaurant suggestions
- Grocery list generation
- Recipe details
- Progress photos & body measurements
- Nutrition gap analysis
- Plateau detection & adaptive TDEE
- Unlimited history
- Export data
- Ad-free

### 13.3 Strategy
- Generous free tier (India is price-sensitive)
- No ads for first 30 days
- Annual plan saves 44%
- Family plan: Rs 3,499/year for 4 members

---

## 14. TESTING & QUALITY

### 14.1 Testing Strategy

| Type | Tool | Target |
|------|------|--------|
| Unit Tests (Dart) | flutter_test | 80%+ business logic |
| Widget Tests | flutter_test | Key screens |
| Integration Tests | integration_test | Full flows |
| API Tests | pytest + httpx | All endpoints |
| AI Accuracy | Custom benchmark | 70%+ top-1 recognition |
| Performance | Flutter DevTools | <3s cold start |
| Accessibility | Accessibility Inspector | WCAG 2.1 AA |

### 14.2 Performance Targets

| Metric | Target |
|--------|--------|
| Cold start | <3 seconds |
| Photo scan to result | <5 seconds |
| Food search | <500ms |
| Screen transitions | <300ms |
| Offline logging | Supported |
| App size | <50MB APK, <80MB IPA |
| Battery impact | <5% per day |

---

## APPENDIX A: SAMPLE 7-DAY MEAL PLAN (Vegetarian, North Indian, 1,500 kcal)

### Monday
| Meal | Items | Cal | Protein |
|------|-------|-----|---------|
| Early Morning | Warm water + 5 almonds + 1 walnut | 55 | 2g |
| Breakfast | 2 moong dal chilla + mint chutney | 240 | 12g |
| Mid-Morning | 1 apple | 72 | 0.4g |
| Lunch | 2 roti + 1 katori rajma + lauki sabzi + salad | 460 | 17g |
| High Tea | Sugar-free chai + 20g makhana | 115 | 4g |
| Dinner | 1 katori khichdi + dahi + palak | 340 | 14g |
| Post-Dinner | Haldi milk (low-fat) | 85 | 4g |
| **Total** | | **1,367** | **53g** |

### Tuesday
| Meal | Items | Cal | Protein |
|------|-------|-----|---------|
| Early Morning | Jeera water + 5 almonds | 45 | 2g |
| Breakfast | Besan chilla + curd + 1 tbsp flax | 260 | 14g |
| Mid-Morning | 1 guava | 68 | 2.5g |
| Lunch | 2 roti + chole + cucumber raita + salad | 480 | 18g |
| High Tea | Green tea + sprout salad (50g) | 70 | 4g |
| Dinner | Dal rice (1 katori each) + bhindi masala | 420 | 16g |
| Post-Dinner | 1 small banana | 90 | 1g |
| **Total** | | **1,433** | **57g** |

### Wednesday (Eating Out - Lunch)
| Meal | Items | Cal | Protein |
|------|-------|-----|---------|
| Early Morning | Methi water + 4 almonds | 40 | 1.5g |
| Breakfast | 2 idli + sambar + chutney | 210 | 7g |
| Mid-Morning | 1 orange | 62 | 1g |
| **Lunch (OUT)** | Paneer tikka (6 pcs) + tandoori roti + salad | 520 | 22g |
| High Tea | Sugar-free chai + 15g roasted chana | 90 | 5g |
| Dinner | Moong dal + 1 roti + palak (light) | 310 | 14g |
| Post-Dinner | Herbal tea | 5 | 0g |
| **Total** | | **1,237** | **50g** |

---

## APPENDIX B: KEY TECHNICAL REFERENCES

| Resource | Source | Use |
|----------|--------|-----|
| IFCT 2017 | ifct2017.github.io | Base Indian food nutrition |
| INDB 2024 | PMC:11277795 | Indian recipe nutrition |
| ICMR-NIN 2024 | ICMR official | Dietary guidelines |
| Khana Dataset | arXiv:2509.06006 | 131K Indian food images |
| Flutter health | pub.dev/packages/health | HealthKit + Health Connect |
| Nutritionix API | nutritionix.com | Fallback nutrition |
| Claude API | docs.anthropic.com | Food analysis + plans |
| Supabase | supabase.com | Backend DB + auth |

---

## APPENDIX C: COMPETITIVE DIFFERENTIATION

| Feature | HealthifyMe | MyFitnessPal | **Thali (Us)** |
|---------|------------|-------------|----------------|
| Indian food DB | 150K items | Poor coverage | Curated 2K+ IFCT |
| AI food scanning | Basic | No | 3-stage CNN + Claude |
| Indian portions | Limited | No (grams) | Katori, roti, piece |
| Regional plans | Generic | No | N/S/E/W specific |
| Eating out mode | No | No | **Yes** |
| Veg/NV calendar | No | No | **Yes - per day** |
| Fasting support | No | No | **Navratri, Ekadashi** |
| Chai tracking | Manual | Manual | **Quick-add button** |
| Oil estimation | No | No | **3 cooking styles** |
| Price (India) | Rs 499/mo | Rs 1,649/mo | **Rs 299/mo** |

---

---

## 15. ALTERNATE BUILD: YOLOV8 + LOCAL LLM + REACT NATIVE

> This section provides an alternative architecture using YOLOv8 for food detection,
> local LLMs via Ollama, and React Native (Expo) as the frontend. Use this if you
> prefer open-source ML models and want to avoid cloud API costs.

### 15.1 Alternative Design System (Premium Minimal)

```
COLORS:
  Primary:     #1B5E20 (Deep Green)
  Accent:      #FF9933 (Saffron)
  Background:  #F8F9F6
  Card:        #FFFFFF
  Text Primary:   #1A1A1A
  Text Secondary: #6B7280

TYPOGRAPHY:
  Heading: Inter Bold (20-28px)
  Body:    Inter Regular (14-16px)
  Small:   12px

STYLE:
  - Minimal, premium (Apple Health / Calm inspired)
  - Soft shadows + glassmorphism
  - Warm Indian tones
  - Progress rings with gradient fills
  - Smooth spring animations on all transitions
```

### 15.2 YOLOv8 Food Detection Model

**Model**: YOLOv8n (nano — fast inference on mobile)

**Initial Classes** (expandable):
```
roti, rice, dal, paneer, sabzi, dosa, idli, poha, biryani, samosa,
chapati, paratha, curd, raita, pickle, papad, naan, chicken_curry,
fish_curry, egg, kheer, halwa, chai, lassi, salad, sprouts
```

**Training Command**:
```bash
yolo task=detect mode=train model=yolov8n.pt data=indian_food.yaml epochs=50 imgsz=640
```

**Dataset Sources**:
- Khana Dataset (131K images, 80 classes) — PRIMARY
- Food-101 (Western + some Indian overlap)
- UEC FOOD256 (Japanese/Asian, useful for rice/curry detection)
- Indian Food Dataset (Kaggle: nehaprabhavalkar/indian-food-101)
- Custom scraped + manually labeled images

**Labeling Rules**:
- Label only food items, ignore plates/background/hands
- Tight bounding boxes around each food item
- For thali: label each item separately (not the entire plate)
- Use LabelImg or Roboflow for annotation

**data.yaml**:
```yaml
train: ./data/train/images
val: ./data/val/images
nc: 26  # number of classes
names: ['roti', 'rice', 'dal', 'paneer', 'sabzi', 'dosa', 'idli', 'poha',
        'biryani', 'samosa', 'chapati', 'paratha', 'curd', 'raita', 'pickle',
        'papad', 'naan', 'chicken_curry', 'fish_curry', 'egg', 'kheer',
        'halwa', 'chai', 'lassi', 'salad', 'sprouts']
```

**Deployment Options**:
- **Server-side**: Run YOLOv8 on FastAPI backend (GPU instance)
- **On-device**: Export to TFLite/CoreML for edge inference (lower accuracy, faster)
- **Hybrid**: Run lightweight detection on device, send to server for verification

### 15.3 Local LLM Meal Planner (Ollama)

**Setup**:
```bash
# Install Ollama
curl -fsSL https://ollama.com/install.sh | sh

# Pull model
ollama pull mistral:7b
# OR
ollama pull llama3:8b
```

**System Prompt for Local LLM**:
```
You are a nutritionist specializing in Indian diets.

Rules:
- Calorie deficit of 300-500 kcal below TDEE
- Protein: 1.2-1.8 g/kg body weight
- Fiber: 25-40g/day
- Use realistic, affordable Indian meals
- Respect diet type: {vegetarian/non_vegetarian/eggetarian/jain}
- Account for regional preferences: {north/south/east/west}
- If eating out: suggest healthier restaurant options for that meal

Output format (JSON):
{
  "breakfast": {"items": "Moong dal chilla + curd", "calories": 250, "protein": 14},
  "lunch": {"items": "2 roti + dal + sabzi", "calories": 450, "protein": 16},
  "snack": {"items": "Roasted chana + green tea", "calories": 130, "protein": 8},
  "dinner": {"items": "Paneer bhurji + salad", "calories": 320, "protein": 18},
  "reasoning": "Protein intake was low yesterday, increased paneer and dal portions"
}
```

**API Call (Python)**:
```python
import requests

def generate_meal_plan(user_data: dict, daily_intake: dict) -> dict:
    prompt = f"""
    User: {user_data['weight']}kg, Goal: {user_data['goal']}, Diet: {user_data['diet_type']}
    Yesterday's intake: {daily_intake['calories']} cal, {daily_intake['protein']}g protein, {daily_intake['fiber']}g fiber
    Eating out today: {user_data.get('eating_out', 'no')}

    Generate today's Indian meal plan.
    """

    response = requests.post('http://localhost:11434/api/generate', json={
        'model': 'mistral:7b',
        'prompt': prompt,
        'system': SYSTEM_PROMPT,
        'stream': False
    })
    return response.json()
```

**Claude API vs Local LLM Decision Matrix**:
| Factor | Claude API | Local LLM (Ollama) |
|--------|-----------|-------------------|
| Accuracy | Higher (better reasoning) | Good for structured tasks |
| Cost | Per-token pricing | Free after hardware |
| Latency | 2-5s (network) | 3-10s (depends on GPU) |
| Vision | Built-in image analysis | No — needs separate model |
| Recommended for | Food photo analysis, complex plans | Simple daily plan generation |

**Recommended hybrid**: Use Claude API for food photo scanning (vision capability needed), use local LLM for daily meal plan generation (structured output, no vision needed).

### 15.4 React Native (Expo) Frontend Alternative

If choosing React Native over Flutter:

**Setup**:
```bash
npx create-expo-app ThaliApp --template blank-typescript
cd ThaliApp
npx expo install expo-camera expo-image-picker
npm install @react-navigation/native @react-navigation/bottom-tabs
npm install react-native-reanimated react-native-gesture-handler
npm install react-native-health react-native-health-connect
npm install @supabase/supabase-js
```

**Project Structure**:
```
src/
  screens/
    OnboardingScreen.tsx
    HomeScreen.tsx
    MealUploadScreen.tsx
    AnalysisScreen.tsx
    MealPlanScreen.tsx
    ProgressScreen.tsx
    WaterScreen.tsx
    ProfileScreen.tsx
    SettingsScreen.tsx
  components/
    CalorieRing.tsx
    MacroCard.tsx
    MealCard.tsx
    WaterTracker.tsx
    StepCounter.tsx
    PortionSelector.tsx
    FoodSearchBar.tsx
    NutritionBreakdown.tsx
  services/
    api.ts
    auth.ts
    healthKit.ts
    foodScanner.ts
    mealPlanner.ts
    notifications.ts
  hooks/
    useAuth.ts
    useNutrition.ts
    useMealPlan.ts
    useHealthData.ts
  store/
    userStore.ts
    mealStore.ts
    waterStore.ts
  utils/
    calculations.ts  (BMR, TDEE, targets)
    nutrition.ts      (macro calculations)
    constants.ts      (food database, portions)
  theme/
    colors.ts
    typography.ts
    spacing.ts
```

### 15.5 Complete User Flow

```
1. ONBOARD
   User opens app → Splash (800ms) → Sign Up (Phone OTP / Google)
   → Profile Setup (Name, Age, Height, Weight, Goal, Diet Type, Region)
   → BMR/TDEE Calculated → "Your Plan" Summary → Home Dashboard

2. DAILY TRACKING
   Home Dashboard shows: Calorie Ring + Macros + Water + Steps + Meal Timeline
   → User taps "Upload Meal" FAB
   → Camera opens (full-screen with meal type selector bottom sheet)
   → Takes photo → "Analyzing..." loading
   → AI returns detected foods + nutrition
   → User confirms/edits → "Save Meal"
   → Dashboard updates in real-time

3. WATER TRACKING
   Quick-add buttons on dashboard: +Glass (250ml) +Bottle (500ml)
   → Visual progress fills up
   → Reminders every 2 hours

4. STEP COUNT
   Auto-syncs from Apple Health / Health Connect
   → Shows on dashboard with daily goal progress
   → Calories burned calculated

5. MEAL PLAN
   Each evening: AI generates next day's meal plan
   → Based on today's intake gaps
   → User can toggle: Eating Out (ON/OFF) per meal
   → User can toggle: Veg/Non-Veg per day
   → Plan adjusts automatically
   → Grocery list available for the week

6. WEEKLY REVIEW
   Every Sunday: Weekly progress summary
   → Weight trend graph
   → Average calories, protein trends
   → AI insight: "Protein improved 20%"
   → PDF report (premium)

7. ADAPTIVE LOOP
   System tracks 14-day rolling averages
   → Detects plateau (weight stall > 2 weeks)
   → Adjusts calorie target by -150 kcal
   → Or suggests diet break (maintenance for 1 week)
```

---

## 16. EDGE CASES & ERROR HANDLING

### 16.1 Image Recognition Edge Cases

| Scenario | Handling |
|----------|---------|
| **Blurry image** | Detect blur score; if < threshold, ask user to retake: "Image is unclear. Please take a sharper photo." |
| **Thali / mixed plate** | Use instance segmentation to identify each item separately; label each with bounding box |
| **Street food** | Apply 1.4x calorie multiplier (more oil than restaurant); flag to user: "Street food estimated — calories may vary" |
| **Cheat meal** | Log normally, show encouraging message: "Enjoy! We'll balance tomorrow." No guilt messaging |
| **No food detected** | "We couldn't identify food in this image. Try manual entry or take another photo." |
| **Packaged food** | Offer barcode scanner as alternative; read FSSAI nutrition label |
| **Same dish different names** | Regional synonym mapping: "bhaji" = "sabzi" = "curry"; "roti" = "chapati" = "phulka" |
| **Very large portions** | If estimated portion > 2x standard serving, confirm with user: "That looks like a large serving. Is this about 3 rotis?" |
| **Multiple people's food** | Ask: "Is this your plate or a shared meal?" Adjust portions accordingly |
| **Dark/night photos** | Apply brightness enhancement before sending to AI; inform user if quality too low |

### 16.2 Data Edge Cases

| Scenario | Handling |
|----------|---------|
| **No internet** | Queue food logs locally; sync when back online; offline food search from cached DB |
| **Missing meals** | End-of-day prompt: "You logged 2 of 6 meals today. Add the rest?" |
| **Weight fluctuation** | Use 7-day EMA; ignore single-day spikes > 1.5kg; show trend not daily |
| **User stops logging** | Day 3 no activity: gentle nudge. Day 7: "We miss you! One meal log takes 10 seconds" |
| **Extreme calorie days** | If logged < 500 or > 5000 kcal, flag: "This seems unusual. Would you like to review?" |

---

## 17. DATA SCIENCE INSIGHTS (INDIA-SPECIFIC)

### 17.1 Common Indian Diet Problems (What the AI Must Optimize For)

1. **Low protein**: Average Indian veg diet = 40-50g/day (RDA is 54g for men). The app must aggressively recommend protein-rich alternatives.

2. **Hidden oil calories**: Indian cooking uses 2-4 tbsp oil per dish. A "healthy" home-cooked meal can be 300+ kcal just from oil. App must track oil separately.

3. **Carb-heavy meals**: Typical lunch = 3-4 rotis + rice = 500-700 kcal from carbs alone. Suggest reducing to 2 rotis OR 1 katori rice (not both).

4. **Chai tax**: 4-6 cups of sugary chai = 320-720 kcal/day invisible calories. Dedicated chai counter is critical.

5. **Late dinner**: 9-10 PM dinners with heavy food. Nudge toward lighter, earlier dinners.

6. **Weekend binges**: Chole bhature, biryani, street food on weekends. App must handle gracefully — no guilt, just adjustment.

7. **Festival overload**: Diwali mithai, Holi gujiya, Eid biryani. Festival-aware mode with realistic logging.

### 17.2 AI Optimization Strategies

```
FOR LOW PROTEIN DAYS:
  → Suggest: paneer, dal, soy chunks, eggs, Greek yogurt, sprouts
  → In meal plan: increase protein-dense items by 20%
  → Nudge: "Add 2 boiled eggs to breakfast for +13g protein"

FOR HIGH OIL USAGE:
  → Ask cooking style on every log (home/restaurant)
  → Show: "This meal has ~3 tbsp oil (360 kcal). Air-fry version saves 200 kcal"
  → Meal plan: prefer steamed/grilled/baked over fried

FOR CARB OVERLOAD:
  → Flag when carbs > 60% of daily calories
  → Suggest: cauliflower rice, bajra roti (lower GI), reduce portion
  → Show carb visual on dashboard prominently

FOR PORTION CONTROL:
  → Indian portion system (katori = 150ml, roti = piece count)
  → Visual plate guide: 50% vegetables, 25% protein, 25% grain
  → "You logged 4 rotis. Reducing to 2 + more sabzi saves 200 kcal"
```

---

## 18. ADVANCED FEATURES (V2+)

### 18.1 Weekly PDF Report
- Auto-generated every Sunday
- Contains: weight trend, calorie/protein averages, top foods logged, AI insights
- Downloadable + emailable
- Premium feature

### 18.2 Grocery List Generator
- Generated from weekly meal plan
- Organized by category: Vegetables, Dal/Grains, Dairy, Spices, Meat/Fish
- Quantities calculated from recipes
- Checklist format (tap to mark bought)

### 18.3 Festival-Aware Diet Mode
- Auto-detect upcoming festivals from Indian calendar
- Navratri: Switch to vrat-friendly foods (kuttu atta, sabudana, fruits)
- Diwali: "Mithai budget" tracker — allocate 300 kcal for sweets
- Ramadan: Sehri + Iftar meal plans
- Eid/Christmas/Pongal: Regional celebration meals with calorie estimates

### 18.4 Voice Input (Hindi + English)
- "Maine aaj subah 2 paratha khaye" → logs 2 parathas for breakfast
- "I had dal rice for lunch" → logs dal + rice for lunch
- Uses speech-to-text + NLP intent parsing
- Supports Hinglish (mixed Hindi-English)

### 18.5 Family Mode
- Track meals for family members
- Shared grocery list
- Cook for the family: "Making dinner for 4 — show per-person portions"

### 18.6 Smartwatch Companion
- Apple Watch / WearOS app
- Quick water logging from wrist
- Step count glanceable
- Meal reminder haptics

---

## 19. 60-DAY ACCELERATED DEVELOPMENT ROADMAP

### Phase 1: Design & Setup (Days 1-10)
- [ ] Finalize Figma designs for all 20+ screens
- [ ] Set up project repository (monorepo: mobile + backend)
- [ ] Initialize Flutter/React Native project
- [ ] Set up Supabase (database + auth)
- [ ] Run database migrations
- [ ] Implement design system (colors, typography, components)
- [ ] Build splash screen + onboarding flow
- [ ] Deploy FastAPI skeleton to cloud

### Phase 2: Core UI + Food Detection (Days 11-30)
- [ ] Build Home Dashboard (calorie ring, macros, meal timeline)
- [ ] Build camera integration + meal upload screen
- [ ] Train YOLOv8 model on Indian food dataset (or integrate Claude Vision)
- [ ] Build AI analysis screen (detected foods + nutrition)
- [ ] Implement nutrition database (seed 200+ Indian foods)
- [ ] Build food search with Indian portion selector
- [ ] Implement manual meal logging
- [ ] Build water tracker screen
- [ ] Implement step count sync (HealthKit / Health Connect)
- [ ] Build /upload-meal, /daily-summary API endpoints

### Phase 3: LLM Integration + Meal Planner (Days 31-45)
- [ ] Set up Ollama with Mistral 7B (or Claude API)
- [ ] Implement meal plan generation with Indian diet constraints
- [ ] Build meal planner screen (calendar view)
- [ ] Implement eating out mode + veg/non-veg toggle
- [ ] Build plan adjustment algorithm
- [ ] Build recipe detail screen
- [ ] Implement grocery list generation
- [ ] Build /generate-plan API endpoint
- [ ] Implement fasting day support

### Phase 4: Tracking + Testing + Deploy (Days 46-60)
- [ ] Build progress screen (weight graph, trends, streaks)
- [ ] Implement plateau detection algorithm
- [ ] Build push notifications
- [ ] Implement premium subscription (in-app purchase)
- [ ] Add dark mode
- [ ] Write unit tests (80%+ coverage)
- [ ] Integration testing for critical flows
- [ ] Performance optimization
- [ ] Security audit
- [ ] Beta test with 20-50 users
- [ ] App Store + Play Store submission
- [ ] Production deployment

---

## 20. PRODUCTION DEPLOYMENT CHECKLIST

### Infrastructure
- [ ] FastAPI backend deployed (Railway / AWS / GCP)
- [ ] PostgreSQL production database (Supabase Pro or dedicated)
- [ ] Redis cache deployed
- [ ] Cloudinary / S3 for image storage
- [ ] SSL certificates configured
- [ ] API rate limiting enabled
- [ ] Error monitoring (Sentry)
- [ ] Analytics (Mixpanel / PostHog)

### Security
- [ ] JWT tokens with refresh rotation
- [ ] Row-level security on all Supabase tables
- [ ] Input validation on all API endpoints
- [ ] Image upload size limits (10MB max)
- [ ] DPDPA (India's data protection) compliance
- [ ] No PII in logs
- [ ] Encryption at rest for health data

### App Store
- [ ] App screenshots (6.7" + 5.5" iPhone, various Android)
- [ ] App description with keywords (diet, Indian food, calorie tracker)
- [ ] Privacy policy URL
- [ ] Terms of service URL
- [ ] Health disclaimer: "Not a substitute for medical advice"
- [ ] FSSAI food safety compliance note

---

> **END OF SUPER PROMPT**
>
> This document + DESIGN_SYSTEM.md + UI_UX_SPECIFICATION.md + COMPONENT_LIBRARY.md = everything needed to build the AI Indian Diet Coach from scratch. Whether you choose Flutter or React Native, Claude API or local LLMs, this spec covers all paths to production.
