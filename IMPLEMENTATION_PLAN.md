# Implementation Plan: Thali App

**Generated**: 2026-03-29
**Estimated Duration**: 12-16 weeks (1 developer + AI assistance)
**Complexity**: High

---

## Sprint 1: Foundation (Week 1-2)
**Goal**: Project setup, auth, onboarding, database

### Tasks
- [ ] Initialize Flutter project with folder structure
- [ ] Set up Supabase project (PostgreSQL + Auth)
- [ ] Run database migration (all tables from schema)
- [ ] Implement design system in Flutter (colors, typography, spacing tokens)
- [ ] Build reusable component library (ThaliButton, ThaliInput, ThaliCard, etc.)
- [ ] Implement Splash screen with animation
- [ ] Build Login/Signup screen (Google, Apple, Phone OTP)
- [ ] Build 4-step onboarding flow
- [ ] Implement BMR/TDEE calculation logic
- [ ] Build "Your Personalized Plan" summary screen
- [ ] Set up FastAPI backend with auth middleware
- [ ] Implement /auth endpoints (OTP, Google, Apple, refresh)
- [ ] Implement /users endpoints (onboarding, profile, targets)

**Demo**: User can sign up, complete onboarding, see calculated targets

---

## Sprint 2: Food Database & Manual Logging (Week 3-4)
**Goal**: Seed food database, build meal logging

### Tasks
- [ ] Seed 200+ Indian food items into database (from nutrition tables)
- [ ] Build food search API with full-text search
- [ ] Build Home Dashboard screen (calorie ring, macro bars, meal cards)
- [ ] Build Food Search screen with categories, recent, favorites
- [ ] Build Indian Portion Selector component (katori, roti count, cups)
- [ ] Implement manual meal logging flow
- [ ] Build Meal Detail screen (nutrition breakdown, edit, delete)
- [ ] Implement daily summary aggregation (background job)
- [ ] Implement /meals endpoints (log, search, recent, favorites)
- [ ] Build bottom navigation (Home, Plan, Water, Progress, Profile)

**Demo**: User can search Indian foods, log meals manually, see daily calories

---

## Sprint 3: AI Food Scanning (Week 5-7)
**Goal**: Camera integration, AI food recognition pipeline

### Tasks
- [ ] Integrate Flutter camera package with scan overlay
- [ ] Build photo upload to Cloudinary
- [ ] Set up EfficientNetV2 model fine-tuning pipeline on Khana dataset
- [ ] Train and deploy CNN model (or use Claude Vision as primary)
- [ ] Implement 3-stage scan pipeline (CNN -> Claude verification -> DB lookup)
- [ ] Build Claude API integration with food analysis prompt
- [ ] Build AI Scan Result screen (detected foods, confirm/edit, nutrition)
- [ ] Handle low-confidence results (top-3 suggestions)
- [ ] Implement cooking style modifiers (home/restaurant/street food)
- [ ] Add photo gallery picker as alternative to camera
- [ ] Implement /meals/scan endpoint
- [ ] Active learning: store user corrections for future training

**Demo**: User photographs a meal, AI identifies dishes and estimates nutrition

---

## Sprint 4: Water & Activity Tracking (Week 8-9)
**Goal**: Water tracker, step count sync, activity logging

### Tasks
- [ ] Build Water Tracker screen (visual glasses, quick-add)
- [ ] Implement water reminders (every 2 hours)
- [ ] Integrate Flutter health package (HealthKit + Health Connect)
- [ ] Auto-sync step count and calories burned
- [ ] Build activity display on Home Dashboard
- [ ] Implement manual exercise logging
- [ ] Implement /water and /activity endpoints
- [ ] Add chai/coffee quick-add with dedicated tracking
- [ ] Build hydration credit system for alternate beverages

**Demo**: Water tracking works, step count syncs from phone/watch

---

## Sprint 5: Meal Planning & Calendar (Week 10-11)
**Goal**: AI meal plan generation, weekly calendar, eating out mode

### Tasks
- [ ] Implement Claude-based meal plan generation
- [ ] Build Weekly Meal Plan screen (calendar, day tabs, meal cards)
- [ ] Implement veg/non-veg toggle per day
- [ ] Implement "eating out" mode (mark meals, auto-adjust others)
- [ ] Build meal swap feature (3 alternatives per meal)
- [ ] Implement fasting day support (Navratri, Ekadashi templates)
- [ ] Build Grocery List screen (generated from weekly plan)
- [ ] Build Recipe Detail screen (ingredients, steps, nutrition)
- [ ] Implement plan adjustment algorithm
- [ ] Implement /plans and /recipes endpoints
- [ ] Seed 100+ Indian recipes into database

**Demo**: Full weekly meal plan generated, user can toggle eating out and see adjustments

---

## Sprint 6: Progress & Analytics (Week 12-13)
**Goal**: Weight tracking, progress photos, plateau detection

### Tasks
- [ ] Build Progress screen (weight graph, measurements, photos)
- [ ] Implement weight logging with EMA trend line
- [ ] Build body measurement tracker
- [ ] Implement progress photo capture and before/after comparison
- [ ] Build nutrition trends charts (weekly/monthly)
- [ ] Implement streak system with badges
- [ ] Implement adaptive TDEE and plateau detection algorithm
- [ ] Build smart nudges (protein gaps, calorie overshoot)
- [ ] Implement /progress endpoints
- [ ] Add celebration animations for milestones

**Demo**: Full progress tracking with graphs, streaks, and plateau alerts

---

## Sprint 7: Polish & Launch Prep (Week 14-16)
**Goal**: Premium features, notifications, performance, testing

### Tasks
- [ ] Implement push notifications (FCM) with smart scheduling
- [ ] Build premium subscription flow (in-app purchase)
- [ ] Implement free tier limits (5 AI scans/day)
- [ ] Add dark mode support
- [ ] Add multi-language support (Hindi, Tamil, Telugu)
- [ ] Performance optimization (<3s cold start, <5s scan)
- [ ] Offline support for manual food logging
- [ ] Write unit tests (80%+ coverage for business logic)
- [ ] Write integration tests for critical flows
- [ ] Build Settings screen (language, notifications, data export)
- [ ] Security audit (auth, data privacy, DPDPA compliance)
- [ ] App Store and Play Store submission prep
- [ ] Beta testing with 50 users

**Demo**: Complete app ready for store submission

---

## Risk Mitigation

| Risk | Mitigation |
|------|-----------|
| AI food recognition accuracy | Start with Claude Vision as primary (no CNN training needed for MVP); add custom CNN in v2 |
| Indian food nutrition accuracy | Use IFCT 2017 verified data; flag user-submitted data separately |
| HealthKit/Health Connect permissions | Graceful degradation — manual entry always available |
| Supabase scaling | PostgreSQL scales well; move to dedicated instance if needed |
| Claude API costs | Cache common food lookups in Redis; batch meal plan generation |
| Store rejection | Follow Apple/Google guidelines strictly; avoid health claims |
