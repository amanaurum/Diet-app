# DIET App ("Thali") — UI/UX Screen Specification

> Reference the DESIGN_SYSTEM.md for all tokens, colors, typography, and spacing values.
> All measurements assume 390px device width (1x logical pixels). Screen height: 844px.

---

## SECTION 1 — ONBOARDING FLOW

### Screen 1.1 — Splash / Welcome Screen

**Purpose:** Create an immediate emotional connection and communicate the app's cultural identity.

**Layout (full screen, no navigation chrome):**

Background:
- Warm gradient: `--gradient-warm` fills full screen
- Subtle background pattern: faint mandala/rangoli geometric outline in `--color-saffron-100` at 30% opacity, centered, 320px diameter — decorative only, not interactive

Visual Center (vertically centered at 45% from top):
- App logo mark: Thali icon (stylized circular plate with a small diya flame) — 80x80px, `--color-saffron-500`
- App name "Thali" — `--text-display-xl` (32px), `--color-neutral-900`, letter-spacing -0.03em, 12px below logo
- Tagline "Your complete Indian nutrition guide" — `--text-body-md`, `--color-neutral-500`, 8px below name

Bottom Section (pinned to bottom, 80px from bottom edge):
- "Get Started" CTA button — primary saffron pill, full width (350px), 52px height
- "I already have an account" text link — `--text-body-md`, `--color-saffron-500`, 16px below button

**Entry Animation Sequence (total 1.4s):**
1. Logo scales from 0.6 to 1.0 over 500ms with `--ease-spring` (0ms delay)
2. "Thali" text fades in + slides up 8px over 400ms `--ease-decelerate` (200ms delay)
3. Tagline fades in over 300ms (400ms delay)
4. Buttons fade in over 300ms (600ms delay)
5. Background mandala pattern slowly rotates 5° over 4s loop (ambient)

**Returning User Behavior:**
- If user is logged in, splash screen shows for 800ms then transitions directly to Home Dashboard
- Show user's first name on splash: "Welcome back, Priya" replaces tagline

---

### Screen 1.2 — Sign Up / Login

**Purpose:** Low-friction entry. Three clear options, phone OTP being the primary Indian use case.

**Layout:**

Top section (top 35% of screen):
- Back button: top-left, 20px from edge, 44x44px ghost icon button
- Illustration: warm watercolor-style illustration of a diverse group eating together, 200px wide, centered, `--radius-2xl`
- "Join Thali" — `--text-display-lg` (28px), bold, centered, 20px below illustration
- "Track your health the Indian way" — `--text-body-md`, `--color-neutral-500`, centered, 8px below heading

Social Login Buttons (stacked vertically, each 52px, full width, 12px gap):
1. "Continue with Google" — Google logo + text, white background, `--elevation-1`
2. "Continue with Apple" — Apple logo + text, black background, white text (iOS only, Android hides this)

Divider:
- Horizontal line with "OR" text in center — `--color-neutral-200` line, `--text-label-md` neutral-400 text

Phone Login Section:
- Country code picker: Flag + "+91" in a 80px wide bordered box
- Phone number input: remaining width, 10-digit placeholder
- Combined: side by side, 52px height, `--radius-md`
- "Send OTP" primary button: full width, 52px, 16px below input

Legal micro-copy (bottom, above home indicator):
- "By continuing, you agree to our Terms of Service and Privacy Policy" — `--text-body-sm`, `--color-neutral-400`, centered, linked text in saffron

**OTP Verification Sub-screen (slides up as bottom sheet):**
- "Verify your number" — `--text-heading-xl`
- "We sent a 6-digit code to +91 XXXXX XXXXX" — `--text-body-md`, muted, with "Edit" inline link
- 6 OTP input boxes: 48x56px each, 8px gap, auto-focus first box, auto-advance
- Auto-fill from SMS (both iOS and Android)
- Countdown: "Resend OTP in 0:45" — `--text-body-md`, counts down live
- "Resend OTP" link appears when timer reaches 0
- Verify button: primary, full width
- Wrong OTP: all 6 boxes shake simultaneously (8px horizontal shake, 3 oscillations), turn red border

---

### Screen 1.3 — Profile Setup (Multi-step, Step 1 of 4)

**Progress Indicator (top of all profile setup screens):**
- 4 segment progress bar: 16px height, `--radius-full`
- Filled segments: `--gradient-saffron`
- Unfilled: `--color-neutral-100`
- "Step 1 of 4" label: `--text-label-md`, right-aligned, `--color-neutral-500`
- Total progress bar width: 350px

**Step 1 — Basic Info**

Header:
- "Tell us about yourself" — `--text-display-lg`, 32px below progress bar
- "We'll personalize your nutrition plan" — `--text-body-md`, muted, 8px below

Form Fields (vertical stack, 16px gap between fields):

1. Full Name
   - Label: "Your name"
   - Input: standard text, "Priya Sharma" placeholder

2. Date of Birth (or Age)
   - Toggle: "Date of birth" / "Enter age directly" — segmented control
   - Date picker: custom drum-roller with day/month/year
   - Calculated age shown: "You are 28 years old" — `--text-body-sm`, leaf-600, appears below picker

3. Gender
   - Label: "Gender"
   - Horizontal chip selector: Woman | Man | Non-binary | Prefer not to say
   - Chips: 4-up horizontal scroll if needed

4. Profile Photo (optional)
   - Circular placeholder 80px with camera icon center
   - Tap: system photo picker or camera
   - "Skip for now" below in muted text

Bottom:
- "Continue" primary button, full width, pinned 24px above keyboard / 40px above home indicator
- Keyboard avoidance: scroll view adjusts, button always visible

---

### Screen 1.3b — Profile Setup Step 2 — Body Metrics

Header:
- "Your body stats" — `--text-display-lg`
- "Used to calculate your calorie goals accurately" — `--text-body-md`, muted

**Height Input:**
- Toggle at top: "ft / in" | "cm" (segmented control, remembers selection)
- ft/in mode: two side-by-side drum pickers (feet: 4–7, inches: 0–11)
- cm mode: single large drum picker (100–250cm) OR horizontal slider
- Visual reference: silhouette illustration that scales proportionally as values change (subtle delight)
- Current value displayed large: "5 ft 6 in" or "167 cm" in `--text-number-lg`, saffron

**Weight Input:**
- Unit toggle: "kg" | "lbs" (with a note: "We use kg internally")
- Large drum picker or thumb slider 30–200kg
- Current value: "68 kg" large, centered
- BMI preview appears immediately: "Your BMI: 24.5 — Normal range" with color indicator (leaf for normal, warning for over/under)

**Target Weight:**
- "What's your goal weight?" sub-header
- Same slider/picker as current weight
- Difference shown: "You want to lose 8 kg" in leaf-600 or "gain X kg" context-aware
- Realistic timeline preview: "At a healthy pace, this could take ~10–14 weeks" in muted text

**Activity Level:**
- "How active are you?" sub-header
- 5 illustrated card options in a 2-row scroll:
  1. Sedentary (desk job, little exercise) — sitting figure icon
  2. Lightly Active (walks, light activity) — walking figure
  3. Moderately Active (exercise 3x/week) — cycling figure
  4. Very Active (exercise 5-6x/week) — running figure
  5. Extra Active (physical job or 2x/day training) — weightlifting figure
- Cards: 100px wide, 80px tall, icon top, label bottom, selectable with saffron active state

---

### Screen 1.3c — Profile Setup Step 3 — Food Preferences

Header:
- "Your food preferences" — `--text-display-lg`
- "We respect your choices" — `--text-body-md`, muted

**Diet Type (required):**
- "I am" label
- 4 large selectable cards in 2x2 grid (each 163px wide, 100px tall):
  1. Vegetarian — green dot icon, description "No meat, fish, or eggs"
  2. Non-Vegetarian — red dot icon, "Includes meat, fish, eggs"
  3. Eggetarian — "Veg + eggs only"
  4. Vegan — leaf icon, "No animal products"
- Selected state: saffron border + `--color-saffron-50` background
- Mutual exclusion (radio behavior)

**Regional Cuisine Preference:**
- "Which cuisine are you most familiar with?"
- Horizontal scroll chips (multi-select, up to 3):
  North Indian | South Indian | Bengali | Gujarati | Maharashtrian | Punjabi | Rajasthani | Coastal | Continental | Pan-Asian
- Note below: "We'll prioritize these in your meal plans"

**Food Allergies:**
- "Any food allergies?" label + info icon (taps to explain why we ask)
- Multi-select chips in wrapped flow layout:
  Nuts | Dairy | Gluten | Shellfish | Soy | Eggs | Sesame | None
- "None" deselects all others; selecting others deselects "None"

**Medical Conditions (highly sensitive — careful UX):**
- "Any health conditions we should know about?" label
- Info tooltip: "This helps us avoid certain foods and suggest appropriate options. We do not share this data."
- Multi-select chips:
  Type 2 Diabetes | Pre-Diabetes | Hypothyroidism | Hyperthyroidism | PCOS / PCOD | High Cholesterol | High Blood Pressure | IBS / Digestive Issues | Prefer not to say | None
- When "Diabetes" selected: a subtle info card appears: "We'll highlight low-GI foods and track carb distribution for you."
- When "PCOS" selected: "We'll include anti-inflammatory foods and flag high-GI items."

---

### Screen 1.3d — Profile Setup Step 4 — Goals & Routine

Header:
- "Set your goals" — `--text-display-lg`
- "Let's make a plan that fits your life" — `--text-body-md`, muted

**Primary Goal:**
- 3 large illustrated cards (full width, 80px each, horizontal):
  1. "Lose Weight" — downward trend line + weighing scale illustration
  2. "Gain Muscle" — upward muscle illustration
  3. "Maintain & Stay Healthy" — balanced scale illustration
- Selecting "Lose Weight" reveals:
  - "How fast?" pace selector: Conservative (0.25kg/week) | Moderate (0.5kg/week) | Aggressive (0.75kg/week)
  - Note: "We recommend Moderate for sustainable results"

**Daily Routine:**
- "Help us time your meals" sub-header
- Wake up time: time picker, default 7:00 AM
- Sleep time: time picker, default 11:00 PM
- "Meals per day" segmented: 3 | 4 | 5 | 6
- Meal time preferences appear based on selection:
  - Breakfast: default auto-calculated (wake + 30min)
  - Lunch: 1:00 PM default
  - Evening Snack: 4:30 PM (if 4+ meals)
  - High Tea: 5:30 PM (if 5+ meals)
  - Dinner: 8:00 PM default

**Body Measurements (optional, skip-able):**
- "Optional: Add body measurements for better tracking"
- Expandable section (chevron toggle)
- Fields: Waist (cm), Hips (cm), Chest (cm)
- These feed into the Progress screen's body measurement tracker
- "You can add these later from your profile" in muted text

**Completion:**
- "Create My Plan" primary button
- Tapping triggers a 2-second loading animation:
  - Full screen overlay with Thali logo pulsing
  - Animated text cycling: "Analyzing your profile..." → "Building your meal plan..." → "Calculating your goals..." → "All done!"
  - Then transitions to:

---

### Screen 1.4 — Welcome to Thali (Post-setup Payoff Screen)

**Purpose:** Celebrate completion and set expectations. One of the most important screens for app retention.

**Layout (full screen, no navigation):**

Background: Rich saffron-to-amber gradient, full screen

Top (25% of screen):
- Large celebration illustration: beautiful thali with colorful dishes arranged around it, slight 3D style — 220px wide

Center:
- "Your Thali is ready, Priya!" — `--text-display-xl`, white, bold, centered
- 16px gap
- Summary card (white, `--radius-2xl`, 32px padding):
  - Calorie goal: "1,650 kcal/day" in saffron large text
  - Below in 3-column mini stats: "126g Protein" | "185g Carbs" | "55g Fat"
  - Divider
  - "Goal: Lose 8 kg in ~12 weeks"

Bottom (pinned above home indicator, 40px):
- "Explore My Dashboard" primary button (white background, saffron text for contrast on gradient)
- Button leads to main app

**Micro-interaction on arrival:**
- Confetti burst (Indian motifs: small rangoli dots, stars) for 1.5s
- Thali illustration has a gentle rotation reveal (spins in from 0° to final position over 600ms)
- Stats count up from 0

---

## SECTION 2 — HOME DASHBOARD

### Screen 2.1 — Home Dashboard

**Navigation:** Bottom tab bar, "Home" tab active (house icon)

**Layout: ScrollView (vertically scrollable), sticky header**

---

**Sticky Top Bar (collapsible):**
- Left: "Good morning, Priya" — `--text-heading-lg`, neutral-900
- Left sub: Date "Sunday, 29 March" — `--text-body-sm`, neutral-500
- Right: Notification bell (unread dot badge in saffron)
- Right: Profile avatar (32px circle) — taps to profile
- Background: transparent at top, fills white with `--elevation-1` shadow after 10px scroll

---

**Card 1 — Daily Calorie Ring (Hero Card)**

Full width card, `--elevation-2`, `--radius-xl`, saffron-50 background, 24px padding.

Left side (40% width):
- Large progress ring: 140px diameter, 12px stroke width
- Ring fill: animated conic gradient (saffron)
- Center number: "1,240" — `--text-number-xl` (40px), monospace
- Below number: "of 1,650 kcal" — `--text-body-sm`, neutral-500
- Below that: "410 remaining" — `--text-label-md`, leaf-600

Right side (60% width, vertical stack):
- "Today's Macros" — `--text-heading-sm`, bold
- 4 horizontal progress bars (each bar: label + bar + value):
  - Protein: leaf-600 fill, "86 / 126g"
  - Carbs: blue-400 fill, "142 / 185g"
  - Fat: orange-400 fill, "38 / 55g"
  - Fiber: turmeric-400 fill, "14 / 25g"
  - Bar track: neutral-100, 6px height, `--radius-full`
  - Labels: `--text-label-sm`, neutral-500
  - Values: `--text-label-sm`, neutral-700

Bottom of card:
- "Add food" ghost chip button — centered, saffron text, saffron border

---

**Card 2 — Water Intake Tracker**

Full width card, `--elevation-1`, `--radius-lg`, white.

Top row: "Water Intake" label left, "2.4 / 3.0 L" right in leaf-600

Visual: 8 water glass icons in a row (each 36x48px)
- Filled glasses: solid blue-400 glass with wave fill animation
- Empty glasses: outline only, neutral-200
- Tapping a glass: fills it with a ripple animation, adds 300ml
- Long pressing a glass: offers undo (unfill)

Below glasses: horizontal bar showing 80% (2.4L of 3L), `--color-info-500` fill
"Add water" quick buttons below: [+1 glass] [+500ml] [+1L] — three chips in a row

---

**Card 3 — Daily Steps**

Half-width card (sits in a 2-column grid with Card 4)

Left: circular mini-ring (80px) in blue-400
Center of ring: "6,240"
Below ring: "of 8,000 steps" muted
Bottom: "78%" in bold leaf-600

---

**Card 4 — Streak Counter**

Half-width card, turmeric-100 background

Top: flame icon in turmeric-500, 32px
Center: "14" — `--text-number-lg`, neutral-900
Below: "day streak" — `--text-body-sm`, neutral-500
Bottom: mini calendar dots for last 7 days (filled = completed, outlined = missed)

---

**Section: Today's Meals**

Section header: "Today's Meals" left + "View plan" link right (saffron)

5 meal cards stacked vertically (each 80px tall, full width, white card, `--elevation-1`, `--radius-lg`):

**Meal Card Structure:**
- Left colored stripe (4px wide, full height): color-coded by meal type
  - Breakfast: amber/orange `#F59E0B`
  - Lunch: saffron `#F4880A`
  - Snack: turmeric `#D4A017`
  - High Tea: purple `#8B5CF6`
  - Dinner: leaf `#2D7D46`
- Left content area (padding 12px left):
  - Meal type + time: "Breakfast · 8:00 AM" — `--text-label-sm`, neutral-500
  - Food summary: "Poha, Chai" — `--text-body-md`, neutral-900, bold — truncated at 1 line
  - Calorie chip: "340 kcal" — pill chip, saffron-100 bg, saffron-600 text
- Right: status indicator
  - Logged: green checkmark circle (leaf-500)
  - Pending: clock icon (neutral-300)
  - Skipped: X circle (neutral-300)
  - Over-calorie: orange warning triangle

**Interaction states:**
- Tapping a meal card expands inline (300ms `--ease-decelerate`) to show food items as a list
- Each food item has a checkmark to toggle logged/unlogged
- "Add food to this meal" chip at bottom of expanded card

---

**FAB — Quick Food Log Button**

Positioned: bottom-right, 80px from screen bottom, 20px from right edge
Size: 56x56px, `--radius-full`
Background: `--gradient-saffron`
Shadow: `--elevation-saffron`
Icon: camera icon, white, 24px
Press interaction: scale 0.95 then spring back to 1.05 then 1.0
On tap: expands into a speed dial with 3 options:
  1. Camera Scan (camera icon) — slides up-right
  2. Search Food (search icon) — slides up
  3. Barcode Scan (barcode icon) — slides up-left
  Each option: 44x44px floating circle with label

---

**Section: Today's Tip**

Full width card, leaf-50 background, leaf-600 left border (4px)
Left: lightbulb icon in leaf-500, 24px
Right content: tip title (bold) + 2-line tip text
"Source: Nutritionist approved" badge in tiny text

---

## SECTION 3 — MEAL LOGGING SCREEN

### Screen 3.1 — Meal Logging Hub

**Entry points:** FAB camera button, tapping "Add food" on a meal card, tapping meal in dashboard

**Layout: Full-screen modal (slides up from bottom) or pushed navigation screen**

---

**Top Bar:**
- "X" close button left (44x44px)
- "Log Meal" — `--text-heading-xl`, center
- Meal type selector right: "Breakfast" chip with chevron-down — tapping opens meal type picker sheet

**Meal Type Picker (bottom sheet):**
6 options with time defaults:
Breakfast (8:00 AM) | Lunch (1:00 PM) | Snack (4:30 PM) | High Tea (5:30 PM) | Dinner (8:00 PM) | Post-dinner (9:30 PM)
Each row: meal icon (colored per meal) + name + default time
"Eating out" toggle at bottom of sheet (see below)

---

**Logging Method Selector (Segmented Control or Tab Row):**
3 tabs: [Camera AI] [Search] [Recents]

---

**Tab: Camera AI**

Full-height camera view (below the top bar, above bottom controls)

Camera overlay:
- 4 animated corner brackets (60px each side) — saffron color
- Brackets slowly pulse (opacity 0.7 → 1.0 → 0.7, 1.5s loop)
- Center guide text: "Point at your food" — white, centered, bottom third of view
- On detection: corners animate to snap around detected food region (300ms spring)

Bottom control row (floating above camera):
- Left: Photo gallery button (thumbnail of last photo, 44x44px rounded)
- Center: Shutter button (72px circle, white outer ring, saffron inner circle)
- Right: Flip camera (44x44px ghost)

**Post-capture flow:**
1. Photo freezes, loading indicator (rotating ring) for 1–3s
2. AI result appears as overlay panel sliding up from bottom (50% height bottom sheet):
   - Food name detected: "Masala Dosa" — `--text-heading-lg`
   - Confidence: "98% confident" — leaf-600 if high, warning if low
   - Nutrition table: Calories | Protein | Carbs | Fat in a 4-column grid with values
   - Portion selector (see below)
   - "Not right? Search manually" link
   - "Add to Meal" primary button

3. On low confidence: shows top 3 guesses as selectable cards

---

**Portion Size Selector (Indian-specific, critical feature):**

This is a key differentiator. Avoid Western "gram" only approach.

Default portions shown per food type (contextually appropriate):
- **Roti / Chapati:** counter [−] [2 rotis] [+], with gram equivalent "~60g total" shown below
- **Rice:** Katori selector — [Half katori] [1 katori] [1.5 katori] [2 katori]; with ml/gram shown
- **Dal / Curry / Subzi:** [Half katori] [1 katori] [2 katori]
- **Dosa:** [1 Dosa] [2 Dosa] (also small/medium/large qualifier)
- **Poha/Upma:** [Small plate] [Medium plate] [Large plate]
- **Milk / Chai / Lassi:** [Small cup 100ml] [Regular cup 200ml] [Large glass 300ml]
- **Salad:** [Small bowl] [Medium bowl]
- **Snacks (Namkeen, Biscuits):** gram input with common portion chips [25g] [50g] [100g]

Visual: After portion selection, a small circular plate illustration shows the portion visually (e.g., 2 rotis drawn on a plate).

---

**Tab: Search Food**

Search bar: full width, 52px, magnifier icon left, clear X right, auto-focus
Recent searches: chips row below
"Barcode scan" shortcut: in search bar as a trailing icon

Search results list:
- Each result: 64px row
- Left: food thumbnail (40x40px, `--radius-md`)
- Center: food name (bold) + serving size (muted) + brand if applicable
- Right: calorie count + [+] button
- Branded/packaged food badge: blue "PACKAGED" chip
- Home-cooked badge: leaf "HOMEMADE" chip
- Restaurant food badge: orange "RESTAURANT" chip

**No result state:**
"Can't find '[search term]'?" with two options:
1. "Add it manually" — opens custom food creation form
2. "Use AI Camera" — switches to camera tab

**Custom food creation form:**
- Food name (required)
- Serving size (g/ml or Indian measure) (required)
- Calories per serving (required)
- Protein (optional) / Carbs (optional) / Fat (optional)
- "Save to My Foods" toggle
- "Save & Add" button

---

**Tab: Recents**

Grouped sections:
1. "Last meal" — shows entire previous meal as a re-log option
   "Re-log last breakfast" one-tap button at top
2. "Frequently logged" — top 6 items in 2x3 grid, food image cards
3. "My saved meals" — custom meals saved by user

---

**Eating Out Toggle:**

When enabled (available from meal type selector):
- Calorie estimates shift to restaurant-portion assumptions (+20–30% buffer)
- A small orange "Eating Out" badge appears on the meal card in dashboard
- Search shows restaurant chain menu items prioritized
- Portion sizes switch to "Restaurant portion" as default
- A note: "We add a buffer for restaurant portions which are typically larger"

---

**Nutrition Breakdown Card (after food added):**

Slides up after each item is added. Shows:
- Item added: food name + portion
- Running total nutrition for this meal:
  - Donut chart showing macro split for the entire meal logged so far
  - Protein / Carbs / Fat / Fiber breakdown
  - Traffic light: green if within meal target, amber if close, red if over
- "Keep adding" vs "Done — Save Meal" buttons

---

## SECTION 4 — MEAL PLAN SCREEN

### Screen 4.1 — Meal Plan Main Screen

**Navigation:** "Meals" tab in bottom bar

**Layout: Vertical scroll with sticky elements**

---

**Top: Week Calendar Strip (sticky)**

7-day horizontal strip (full width):
- Each day: 40px wide, containing:
  - Day letter (M, T, W, T, F, S, S)
  - Date number
  - Compliance dot (3 small dots below date = 3 logged meals, colored leaf-500 / neutral-200 unlogged)
- Selected day: saffron rounded rect background, white text
- Today: underline indicator if not selected
- Scroll left/right to see next/previous week
- "< Week" and "Week >" arrows at the sides

---

**Date Header (below calendar):**
"Sunday, 29 March" — `--text-heading-xl`
"1,640 kcal planned · 92g protein" — `--text-body-md`, muted

---

**Meal Cards for Selected Day:**

5 meal sections, each expandable:

**Expanded Meal Card Structure (e.g., Breakfast):**

Card: full width, white, `--elevation-2`, `--radius-xl`, 20px padding

Header row:
- Left: meal color dot + "Breakfast" — `--text-heading-md`
- Left sub: "8:00 AM · 340 kcal" — `--text-body-sm`, muted
- Right: swap icon (double-arrow) — `--color-saffron-500`, 44x44px touch target

Food items within card:
Each food item row:
- Left: food image thumbnail (44x44px, `--radius-md`)
- Center: name + quantity ("2 rotis · 120g") — `--text-body-md`
- Right: calorie count ("240 kcal") — `--text-body-sm`, neutral-500

Bottom of card:
- Macro strip: 4 colored pill chips (P: 12g | C: 45g | F: 8g | Fi: 4g)
- Row of action chips: [Logged ✓] [Swap] [Recipe] [Skip]
  - Logged chip: if logged, shows green checkmark filled
  - Swap chip: triggers meal swap flow
  - Recipe chip: opens recipe detail sheet
  - Skip chip: marks meal as skipped (calorie budget redistributed)

---

**Meal Swap Flow (bottom sheet):**

"Swap Breakfast" — heading

"Why do you want to swap?" options:
- Don't have ingredients
- Not feeling like it today
- Going out for breakfast
- Want fewer calories
- Want more protein

Based on answer, shows 3 alternative meals:
- Each option: food image (80x80px) + name + macros + swap button
- "More options" loads 3 more
- Swapping animates: old card fades out, new one slides in from right

---

**Section: Veg/Non-Veg Toggle per Day**

Below the weekly calendar:
- "Today's plan type:" label
- Toggle: [Veg] [Non-Veg] — segmented, 160px wide
- Changing this: shows a confirmation: "Switch to Veg plan for Sunday? This will regenerate meals." [Cancel] [Switch]

---

**Eating Out Marker:**

On any meal card, tap the "⋯" overflow menu → "Mark as eating out"
- Meal card gets an orange fork-and-knife badge
- Calorie estimate adjusts to restaurant portion assumption
- Nutritional values show as "~estimated" with tilde prefix

---

**Section: Grocery List**

Floating "Grocery List" button at bottom of meal plan screen:
- Opens a full-screen modal
- Layout: grouped by ingredient category
  - Vegetables (6 items): Spinach (100g), Tomatoes (200g), Onion (150g)...
  - Grains & Pulses (4 items): Moong dal (200g), Toor dal (100g)...
  - Dairy (3 items): Curd (500ml), Paneer (100g)...
  - Spices (auto-hidden as "assumed in pantry" with expand toggle)
- Each item: checkbox (for in-store checking off), quantity, ingredient
- Top action: "Share list" → system share sheet (WhatsApp/copy to clipboard)
- "7-day list" | "This week" toggle at top
- Items from "eating out" meals are excluded

---

### Screen 4.2 — Recipe Detail Screen

**Entry:** Tapping "Recipe" chip on a meal card

**Layout: Navigation push (full screen)**

Top: Food image hero (full width, 240px height, with gradient overlay at bottom)
Overlay (bottom of image): Food name in white large text + calorie/serving info

Below image — scrollable content:

**Quick Stats Row (4 columns):**
Prep time | Cook time | Servings | Difficulty level
Each: icon + value + label, centered in column

**Ingredients Section:**
- "Ingredients" heading
- Default servings: 2 (adjustable with [−] [+] counter)
- All quantities scale proportionally with serving count
- Each ingredient row: quantity (bold) + ingredient name
- Tap any ingredient: opens a "substitute" tooltip with 2–3 alternatives
- "Add to grocery list" button at bottom of section

**Method Section:**
- "How to make it" heading
- Numbered steps (1, 2, 3...)
- Each step: step number in saffron circle + text description
- Key action words bolded: "fry", "stir", "simmer"
- Step timing callout: small timer chip on steps with specific durations

**Nutrition Panel:**
- Full macro/micro breakdown in a clean table
- Per serving and per 100g toggle

**Bottom Action:**
- "Add to Meal Plan" primary button (saffron, full width, pinned bottom)

---

## SECTION 5 — PROGRESS SCREEN

### Screen 5.1 — Progress Main Screen

**Navigation:** "Progress" tab in bottom bar

**Layout: Vertical scroll with segmented filter at top**

---

**Top: Time Period Filter**

Segmented control: [Week] [Month] [3 Months] [All Time]
Affects all charts below.

---

**Card 1 — Weight Graph**

Full width card, white, `--elevation-2`, `--radius-xl`, 20px padding

Header row: "Weight" left | Current weight "64.2 kg" right in leaf-600 bold
Sub-header: "Lost 3.8 kg since you started" — `--text-body-md`, muted with a leaf-500 down-arrow

Graph:
- Line chart, full card width, 160px height
- Line: smooth bezier curve, saffron/amber gradient fill below the line
- Y-axis: weight labels, right-aligned, muted
- X-axis: date labels, bottom, muted
- Data points: small circles, saffron fill, white border
- Tap a data point: tooltip appears showing "Mar 25 · 64.8 kg"
- Target weight: dashed horizontal line in leaf-400 with "Goal: 60 kg" label
- Grid lines: neutral-50, hairline

Below graph:
- 3 stat chips in a row:
  - Lowest: 64.2 kg (achieved date)
  - Highest: 68.0 kg (start)
  - Average: 65.8 kg

"Log weight" chip — leaf outline, right side → opens quick weight log bottom sheet

---

**Quick Weight Log Bottom Sheet:**
- "Log today's weight" heading
- Large drum picker (same style as onboarding)
- "Weigh yourself first thing in the morning for accuracy" muted tip
- "Save" primary button

---

**Card 2 — Body Measurements**

Full width card, white, `--elevation-1`, `--radius-xl`

Header: "Body Measurements" + "Add" chip right
3 measurements: Waist | Hips | Chest
Each: label + current value + trend indicator (down arrow in leaf for loss)
"View history" link opens a full measurement history screen with a line chart per measurement.

---

**Card 3 — Photo Comparison**

Full width card, saffron-50 background, `--elevation-1`, `--radius-xl`, 20px padding

Header: "Body Photos" + "Add photo" chip right

Layout: Two photo frames side by side (each 155px wide, 200px tall, `--radius-lg`)
- Left: "Before" label below, photo or placeholder
- Right: "Now" label below, most recent photo or placeholder
- Drag handle bar between them for interactive reveal comparison

If no photos added:
- Both frames show placeholder with camera icon and date
- Encouragement copy: "Progress photos help you see changes your weight can't always show"
- "Add first photo" primary chip (centered)

Privacy note (below):
"Photos are stored only on your device and never uploaded to servers" — `--text-body-sm`, muted, lock icon

---

**Card 4 — Nutrition Trends**

Full width card, white, `--elevation-1`, `--radius-xl`

Tabs: [Calories] [Protein] [Carbs] [Fat] [Fiber]
Each tab shows a bar chart:
- Daily bars for selected period
- Bars colored by macro (saffron/calories, leaf/protein, etc.)
- Target line overlaid
- Bars that exceed target: colored saffron-400 (mild warning, not alarming)
- Average shown: "Avg: 1,580 kcal/day" below chart

---

**Card 5 — Streak & Consistency**

Full width card, turmeric-50 background, `--elevation-1`, `--radius-xl`

Top: "Your consistency" heading

Calendar heatmap (GitHub-style contribution graph):
- 12 weeks × 7 days grid
- Cells 20x20px, 3px gap, `--radius-sm`
- Color intensity: neutral-100 (no log) → saffron-100 → saffron-300 → saffron-500 (full day logged)
- Current streak: flame icon + "14 days"
- Longest streak: trophy icon + "21 days"

Micro-stats row (3 columns):
- Days logged / Total days
- Meals logged %
- On-target days %

---

## SECTION 6 — PROFILE & SETTINGS

### Screen 6.1 — Profile Screen

**Navigation:** Profile tab (rightmost in bottom bar, shows avatar)

**Layout: Scroll view with header**

---

**Profile Header Card:**

Full width, saffron gradient background, 180px height
- Left: Avatar image (72px circle, white border 3px)
- Center: "Priya Sharma" — `--text-heading-xl`, white
- Below name: "Goal: Lose 8 kg · 14-day streak" — `--text-body-md`, white 80% opacity
- Right: Edit icon (pencil, white, 44x44px)

Below header: calorie goal pill + plan type pill (e.g., "1,650 kcal" | "Vegetarian")

---

**Stats Row:**
3-column grid of stat cards:
- Current Weight: "64.2 kg"
- BMI: "23.1" with status label "Normal"
- Active Days: "14 / 30 days"

---

**Menu Sections (card-based list groups):**

**My Health**
- Edit Profile (name, age, gender, photo)
- Update Body Stats (height, weight, measurements)
- Update Goals
- Update Diet Preferences
- Medical Conditions

**App Preferences**
- Notification Settings → Sub-screen
- Language Selection → Sub-screen
- Units (kg/lb, cm/ft) → Inline segmented toggles
- Dark Mode → Inline toggle with moon icon

**Data & Privacy**
- Export My Data (CSV download)
- Delete Account (destructive — red text)
- Privacy Policy
- Terms of Service

**Help & Support**
- FAQs
- Chat with Nutritionist (premium feature, locked with badge)
- Report a Problem

**About**
- App Version: 1.0.0
- Rate the App
- Share with Friends

---

### Screen 6.2 — Notification Settings

Toggle groups (each with label + description + iOS-style toggle):

**Daily Reminders:**
- Meal reminders (with time pickers for each meal)
- Water intake reminders (frequency: every hour / every 2 hours / off)
- Weight logging reminder (weekly, specific day + time)

**Progress & Motivation:**
- Weekly progress summary (Sunday morning)
- Streak reminder (if about to break streak)
- Goal milestone alerts

**Meal Planning:**
- New meal plan ready notification
- Grocery list reminder
- Recipe of the day

---

### Screen 6.3 — Language Selection

Full screen list, searchable
Each language row: language name in English + native script + radio button
Active: saffron radio fill
"Restart required to apply changes" note at bottom (appears only when selection differs from current)
"Save" button: primary, full width, pinned bottom

---

## SECTION 7 — TRANSIENT STATES & EMPTY STATES

### 7.1 First-time Empty States

**Home Dashboard (Day 1, no data yet):**
- Calorie ring: empty ring with "Log your first meal" in center (instead of "0")
- Meal cards: all showing "Plan your meal →" action chips
- Warm illustration: cartoon nutritionist figure waving
- Banner: "Welcome! Complete your first day to start your streak."

**Progress (No data):**
- Weight card: illustration of a plant sprouting from soil
- Copy: "Your progress journey starts today. Log your first weight below."
- CTA: "Log starting weight" — leaf outlined button

**Photos (No photos):**
- Split frame with illustrated silhouettes
- "Your future self will thank you for starting today"

### 7.2 Network/Error States

**No internet (cached data):**
- Subtle top banner: orange stripe, "Offline mode — showing cached data"
- New logs are queued and sync when online
- Clear indication which data may be stale

**Food not found in database:**
- Warm illustration: a confused chef
- "We couldn't find '[food]'" in large text
- 2 options: "Add manually" and "Scan barcode"
- Note: "Help us grow! Your addition helps millions of Indian users"

**AI scan failed:**
- "Couldn't recognize this dish" with confused AI robot illustration
- "Try better lighting" tip
- "Search manually" button prominent

### 7.3 Celebration / Achievement States

**Calorie Goal Hit:**
- Brief confetti burst (1s, non-blocking)
- Toast notification at top: "Goal hit! Great job today, Priya." with leaf checkmark

**Streak Milestone (7, 14, 30, 60, 90 days):**
- Full-screen celebration modal
- Large number "14" in turmeric gradient, with flame icon
- Share button: "Share my streak on WhatsApp/Instagram"
- Dimissable by tapping anywhere

**Weight Goal Reached:**
- Full-screen celebration with thali illustration
- "You reached your goal weight!" in display-xl
- Shows before/after weight
- "Set a new goal" and "Maintain" options

---

## SECTION 8 — NAVIGATION ARCHITECTURE

### 8.1 Tab Bar Structure

5 tabs (left to right):
1. Home (house icon) → Dashboard
2. Meals (fork-plate icon) → Meal Plan
3. Log (camera icon, center elevated) → Meal logging modal
4. Progress (trend-up icon) → Progress screen
5. Profile (person icon) → Profile screen

The center "Log" tab is a raised circular button (not a tab but a FAB integrated into tab bar), 56x56px, saffron gradient, camera icon. It does NOT have a label. It opens the meal logging screen as a modal.

### 8.2 Navigation Patterns

**Push navigation:** Profile sub-screens, Recipe detail, Settings sub-screens
**Modal/sheet:** Meal logging (full screen modal), Grocery list, Celebration screens
**Bottom sheet:** Portion selector, Meal swap, Quick log, Food detail
**Tab switch:** Primary navigation (no animation when tapping same tab)

### 8.3 Gesture Navigation

- Swipe down to dismiss modals and bottom sheets
- Swipe left-right on weekly calendar
- Swipe left on meal items for quick delete (with undo toast)
- Swipe left-right on progress photo comparison
- Pull to refresh on dashboard

### 8.4 Deep Link Structure

- `thali://log?meal=breakfast` — opens meal log pre-set to breakfast
- `thali://progress/weight` — opens weight graph
- `thali://plan/today` — opens today's meal plan
- Used for notification deep-links

---

## SECTION 9 — ACCESSIBILITY ANNOTATIONS

### 9.1 Focus Order (Screen Reader)
Dashboard:
1. Page title ("Good morning, Priya, Sunday March 29")
2. Calorie ring ("1240 of 1650 calories consumed, 75% of daily goal")
3. Macro breakdown (each bar announced with percentage)
4. Water tracker ("2.4 of 3 litres consumed, 8 glasses")
5. Steps ("6,240 of 8,000 steps, 78% of goal")
6. Streak ("14 day streak")
7. Meal cards (each announced with name, calories, and logged status)
8. FAB ("Quick add food")
9. Bottom navigation

### 9.2 Voice Control Labels
All unlabeled icon buttons must have `accessibilityLabel` set:
- FAB: "Log food quickly"
- Camera button: "Scan food with camera"
- Swap meal: "Swap this meal with alternatives"
- Water glass: "Mark glass 3 of 8 as drunk"

### 9.3 Dynamic Type Behavior
At accessibility font sizes (>135%):
- Calorie ring: moves to top of its card, macros move below
- Meal cards: expand to accommodate text
- Tab bar labels: always visible (never clipped)
- Progress charts: larger touch targets on data points

---

## SECTION 10 — INTERACTION DETAILS & EDGE CASES

### 10.1 Portion Entry Validation
- Entering 0 portions: auto-set to minimum 0.5
- Very large portions (> 10 rotis): show confirmation "Are you sure? 10 rotis is 1,200 kcal"
- Manual gram entry: allow range 1–5000g with bounds validation

### 10.2 Offline Behavior
- All previously loaded meal plans cached locally
- Food search available offline (last 500 searched items cached)
- Photos taken offline queued for AI processing
- Weight logs saved locally, synced on next connection
- Badge on profile icon when sync is pending: small clock badge

### 10.3 Festival & Special Diet Support
Auto-detected Indian festivals (from device calendar + user region):
- Navratri: prompts "Switch to fasting mode for the next 9 days?"
- Fasting mode: removes onion/garlic/non-veg, adds sabudana/vrat foods
- Ramadan/Eid: adds Sehri and Iftar as meal slots
- Christmas: adds festive meal options
- Diwali: adds sweets tracker with a "mithai budget" feature (delightful!)

### 10.4 Barcode Scanner
Overlay: camera viewfinder with rectangle guide frame
On scan:
- Haptic feedback (success)
- Packaged food data loads: brand, serving size, full nutritional label
- Packaged foods show FSSAI "green dot" or "red dot" prominently
- Added food shows "Packaged food" badge on log entry

### 10.5 Smart Suggestions
- "You usually log dahi with lunch — add it?" toast suggestion
- "It's dinner time. Ready to log?" push notification with direct deep-link
- "You're 200 kcal under today — a small snack would hit your goal" suggestion card
- "You haven't logged water in 3 hours" gentle reminder

### 10.6 Premium Features (Subscription Gating)
Clearly marked with a turmeric "PRO" badge, not hidden:
- Chat with nutritionist
- AI-powered food insights reports (weekly)
- Custom meal plan generation (free: use templates)
- Advanced macro targets (custom protein/carb splits)
- Ad-free experience
- Family account (track family members)

Free features remain genuinely useful. The app avoids dark patterns in premium upselling.
