# DIET App ("Thali") — Component Library & Reuse Catalog

> This document catalogs every reusable UI component, its variants, states, and usage rules.
> Cross-reference DESIGN_SYSTEM.md for all token values.
> **Design system**: Dark-first premium with neon green primary, glassmorphism, gradient glows.

---

## How to Use This Document

Each component entry includes:
- **Visual description** of the component
- **All variants** (type, size, state)
- **Interaction model**
- **Accessibility requirements**
- **Do / Don't** usage rules

---

## 0. Premium Components (Phase 2)

### 0.1 GlassCard (`glass_card.dart`)

Premium glassmorphism card with backdrop blur, gradient border, and inner glow.

**Props:**
```
blur: double (default 24.0)
backgroundColor: Color (default 10% white)
borderGradient: Gradient (default glassBorderGradient)
borderRadius: double (default radiusXL)
glow: List<BoxShadow>? (optional outer glow)
padding: EdgeInsets (default 20px)
onTap: VoidCallback? (enables press animation)
```

**Visual:**
- `ClipRRect` → `BackdropFilter(ImageFilter.blur)` → semi-transparent container
- Gradient border via `ShaderMask` on outer container
- Inner glow: 5% white radial gradient from top-left

**Tap animation:** Scale to 0.97 over 150ms with haptic feedback (via `_TappableGlassCard`)

**Do:** Use for hero cards, dashboard sections, premium content containers
**Don't:** Use for every card — reserve for emphasis. Use `ThaliCard` for standard cards.

---

### 0.2 GlowButton (`glow_button.dart`)

Premium gradient button with outer glow, press animation, and haptic feedback.

**Props:**
```
label: String
onTap: VoidCallback?
icon: IconData?
gradient: Gradient (default neonGradient)
glow: List<BoxShadow> (default neonGlow)
height: double (default 56px)
isLoading: bool
expand: bool (full width)
```

**Variants:**
- **Filled** (default): Neon gradient background + outer glow shadows
- **Outline** (`GlowButton.outline`): Transparent bg, neon500 border, no glow

**States:**
- Default: Full gradient + glow
- Pressed: Scale 0.95, haptic lightImpact
- Loading: 22px spinner replaces label
- Disabled: Opacity 0.5, no interaction, no glow

**Do:** Use as the primary CTA on premium screens (scan result, achievements)
**Don't:** Mix with ThaliButton on the same screen

---

### 0.3 CalorieRing (`calorie_ring.dart`)

Premium 3D-feel calorie ring — the hero widget of the home dashboard.

**Props:**
```
consumed: int
target: int
size: double (default 220px)
strokeWidth: double (default 14px)
```

**Visual layers (CustomPainter):**
1. Track: `surface200` stroke with inner shadow (depth via `MaskFilter.blur(BlurStyle.inner)`)
2. Progress arc: Gradient stroke (`calorieRingGradient` or `overTargetGradient`)
3. Glow along arc: Same gradient, +6px width, normal blur mask
4. Bright dot at tip: White core (35% stroke radius) + outer glow (80% stroke radius)
5. Container: Outer glow shadow (neon500 at 8% or error500 pulsing)

**Animations:**
- Ring fill: 1200ms `easeOutCubic` on mount and value change
- Count-up: `TweenAnimationBuilder<int>` for center number, 800ms
- Over-target pulse: 2000ms repeating controller, modulates glow opacity

**Center content:**
- Consumed number: `numericHero` style (52px, w800) with text shadow glow
- "kcal eaten" label
- Remaining badge: Rounded pill with neon/error coloring

---

### 0.4 ProgressRing (`progress_ring.dart`)

Mini gradient progress ring for macros (protein, carbs, fat, fiber).

**Props:**
```
progress: double (0.0 to 1.5)
size: double (default 56px)
strokeWidth: double (default 5px)
gradient: Gradient (default neonGradient)
trackColor: Color (default #1A1A24)
label: String?
value: String?
showLabel: bool (default true)
duration: Duration (default 1200ms)
```

**Visual:**
- Track circle in dark color
- Gradient arc via `Paint()..shader`
- Glow dot at tip (white, 80% opacity, 3px blur)
- Center: value text (`numericSm`) + label text (`labelSm`, tertiary color)

**Animation:** `TweenAnimationBuilder<double>` from 0 to progress, easeOutCubic

---

### 0.5 AnimatedCounter (`animated_counter.dart`)

Animated number counter that smoothly counts up/down to a target value.

**Props:**
```
value: num (int or double)
style: TextStyle (default numericLg)
duration: Duration (default 800ms)
curve: Curve (default easeOutCubic)
formatter: Function(num)?
prefix: String?
suffix: String?
```

**Named constructors:**
- `AnimatedCounter.integer` — Forces integer display (no decimals)

**Usage:** Calories, steps, macros, XP — any number that should feel alive

---

## 1. Atomic Components

### 1.1 ThaliButton

A multi-variant button component covering all interactive action triggers in the app.

**Variants:**
```
variant: primary | secondary | ghost | destructive | social
size:    sm (40px) | md (52px) | lg (60px)
state:   default | hover | pressed | loading | disabled
```

**Primary (neon gradient pill)**
- Default: neon gradient, surface0 text, neon glow shadow (35% opacity, 16px blur)
- Pressed: scale 0.96 (150ms spring), haptic lightImpact
- Loading: text replaced with 22px spinning ring (surface0), button width stays fixed
- Disabled: neutral-100 background, neutral-300 text, no shadow, no interaction

**Secondary (neon outlined pill)**
- Default: transparent background, neon-500 border (1.5px), neon-500 text
- Pressed: scale 0.96
- Disabled: neutral-100 border, neutral-300 text

**Ghost (text only)**
- Default: no border, no background, textSecondary color
- Pressed: scale 0.96
- Used for: "Skip", "Cancel", secondary navigation

**Destructive (red filled)**
- For irreversible actions only: Delete Account, Clear All Data
- Must be preceded by a confirmation dialog
- Label must explicitly state the consequence ("Delete my account permanently")

**Social Login (brand-specific)**
- Google: white background, Google color logo, "Continue with Google"
- Apple: black background, white Apple logo, white text (iOS only)
- Phone: saffron-50 background, phone icon in saffron

**Do:**
- Use primary for the single most important action per screen
- Use secondary when offering an alternative action of similar importance
- Use ghost for dismissal or low-priority actions

**Don't:**
- Place two primary buttons on the same screen
- Use primary button for destructive actions
- Use loading state longer than 5 seconds without feedback

---

### 1.2 ThaliInput

**Variants:**
```
type: text | number | password | phone | otp | date | search
state: default | focused | filled | error | disabled | readonly
```

**Standard Text Input (52px height)**
- Floating label animation: on focus, label shrinks from 14px to 12px and moves to top with a smooth 200ms transition
- Focus ring: 3px offset, saffron at 12% opacity (non-destructive visual)
- Error state: red border, red error text below (with icon), label turns red
- Helper text: appears below input in neutral-500, replaces error message when no error
- Character count: right-aligned below if maxLength is set

**OTP Input (6-cell)**
- Cell size: 48x56px
- Behavior: auto-advance on entry, backspace moves back
- Paste handling: auto-populate all cells from clipboard
- Error state: all cells shake + turn red border simultaneously
- Success state: cells turn leaf-100 background with checkmark overlay

**Phone Input (combo: flag + country code + number)**
- Flag + country code: 80px fixed width left segment, bordered right
- Number field: remaining width
- Country code picker: tap flag/code to open searchable country list bottom sheet
- Defaults to India (+91) and Indian phone validation (10 digits)

**Accessibility:**
- All inputs have explicit labels (not just placeholders)
- Error messages linked via aria-describedby
- Keyboard type matches input type (numeric keyboard for number inputs)

---

### 1.3 ThaliToggle

iOS-style toggle switch.

**States:** off | on | disabled
**Colors:**
- On: saffron-500 track
- Off: neutral-200 track
- Disabled-on: saffron-200
- Disabled-off: neutral-100
- Thumb: always white, with elevation-1 shadow

**Animation:** thumb slides 150ms `--ease-sharp`, track color crossfades simultaneously

**Usage:** All boolean settings in Profile/Settings screen

---

### 1.4 ThaliChip

**Variants:**
```
type: filter | selection | info | removable
state: default | active | disabled
```

**Filter Chip** (single-select or deselectable)
- Default: surface200 background, textSecondary text, no border
- Active: neon500 at 12% bg, neon500 border, neon500 text
- With icon: icon left of text, 16px, same color as text

**Selection Chip** (multi-select)
- Same visual as filter chip
- Active state additionally shows checkmark icon left of text

**Info Chip** (read-only, non-interactive)
- Protein: leaf500 at 15% bg, leaf500 text
- Carbs: electric500 at 15% bg, electric500 text
- Fat: saffron500 at 15% bg, saffron500 text
- Fiber: turmeric500 at 15% bg, turmeric500 text
- Calories: neon500 at 12% bg, neon500 text

**Removable Chip** (tag with X)
- Shows X button right of label
- Tapping X removes the chip with a scale-out + fade animation (150ms)

---

### 1.5 ThaliProgressRing

SVG-based animated circular progress indicator.

**Props:**
```
size: sm (80px) | md (120px) | lg (180px)
value: 0–100 (percentage)
color: saffron | leaf | info | warning
showLabel: boolean
centerContent: ReactNode (custom center content)
animated: boolean (default true)
```

**Large Ring (Dashboard hero):**
- Outer diameter: 180px
- Stroke width: 14px
- Track: neutral-100
- Fill: conic-gradient animated via stroke-dashoffset
- Center: custom slot (calorie number + unit text)
- Animation on mount: fill draws from 0 to value over 600ms `--ease-decelerate`
- Over 100%: ring color shifts to warning-500, gentle pulse animation

**Small Ring (Steps widget, quick stats):**
- Diameter: 80px, stroke 8px
- Only percentage shown in center
- No custom slot content

**Micro Ring (Macro indicators):**
- Diameter: 16px, stroke 3px
- Used inline next to macro labels
- No animation (performance, many visible simultaneously)

---

### 1.6 ThaliProgressBar

Horizontal fill bar for macro tracking.

**Variants:**
```
size: sm (4px) | md (8px) | lg (12px)
color: any brand color token
animated: boolean
showLabel: boolean
value: 0–100+ (allows overflow for over-target)
```

**Over-target behavior:**
- 0–90%: normal fill color
- 90–100%: fill color, pulsing animation
- 100%+: warning-500 color for the overflow portion

**Macro Bar (Dashboard):**
- Track: neutral-100, 4px height, radius-full
- Fill: colored per macro
- Animation: width animates from 0 to target on mount (500ms `--ease-decelerate`)

---

### 1.7 ThaliAvatar

User or food item avatar with fallback states.

**Variants:**
```
size: xs (24px) | sm (32px) | md (48px) | lg (72px) | xl (96px)
shape: circle | rounded (radius-md)
```

**Image loaded:** Shows image with appropriate border radius
**Image loading:** Neutral-100 shimmer skeleton
**Image error / No image:** Initials fallback (first letter of name) on a saffron gradient background
**Badge support:** Small badge overlay (notification dot, verification mark, premium crown)

---

### 1.8 ThaliSkeleton

Loading placeholder for content not yet loaded.

**Shapes available:** line | circle | rect | card

**Animation:** shimmer sweep (gradient slides left-to-right at 1.5s loop, neutral-50 to neutral-100 to neutral-50)

**Usage rules:**
- Use skeleton for content known to be loading (not indefinite loading — use spinner for that)
- Match skeleton dimensions to expected content dimensions
- Skeleton screens always preferred over full-page spinners
- Do not use skeleton for less than 300ms loads (causes flicker)

---

## 2. Composed Components

### 2.1 ThaliMealCard

A rich card representing a single meal (Breakfast, Lunch, etc.).

**Props:**
```
mealType: breakfast | lunch | snack | highTea | dinner | postDinner
items: FoodItem[]
totalCalories: number
totalMacros: MacroSet
status: pending | logged | skipped | eatingOut
time: string
onLog: function
onSwap: function
onExpand: function
```

**Collapsed state (80px height):**
- Left: 4px colored stripe (meal type color)
- Content: meal type + time (small), food summary (1 line), calorie chip
- Right: status icon (check/clock/x)
- Tap: expands to full state

**Expanded state (dynamic height):**
- Header stays, body animates in (200ms height animation)
- Food item rows (each 48px)
- Macro summary strip
- Action chips row: [Log] [Swap] [Recipe] [Skip]

**Status variants:**
- Pending: clock icon, neutral styling
- Logged: green checkmark, subtle leaf-50 tint on card
- Skipped: X icon, neutral-200 tint, dashed border
- Eating out: orange fork badge, "~estimated" calories label

---

### 2.2 ThaliFoodItemRow

A single food item in a list (search results, meal detail, logged items).

**Props:**
```
food: FoodItem
quantity: PortionAmount
showNutrition: boolean
interactive: boolean (adds + button or checkbox)
onAdd: function
onRemove: function
```

**Standard (search result):**
- 72px height
- Left: food image 48x48px, radius-md (fallback: colored circle with food emoji)
- Center: food name (bold, 1 line), brand/type (muted, small), serving size (muted)
- Right: calorie count (bold) + [+] add button (44x44px, saffron circle)

**Compact (in meal detail):**
- 56px height
- Left: veg/nonveg indicator dot (16px) + food name
- Right: quantity + calories

**Deletable (in logged list):**
- Swipe left to reveal red Delete action (70px wide)
- Undo toast appears for 5 seconds after deletion

---

### 2.3 ThaliNutritionTable

Displays macro/micronutrient breakdown.

**Variants:**
```
density: compact | standard | detailed
orientation: horizontal | vertical
```

**Compact (4 macros only, horizontal row):**
Used in: food card bottom strip, scan result summary
4 chips: P: 12g | C: 45g | F: 8g | Fi: 4g

**Standard (all macros, vertical list):**
Used in: meal plan card, recipe page
Each row: macro name | amount | daily % target | colored mini bar

**Detailed (full micronutrients):**
Used in: food detail page, recipe full page
Grouped sections: Macronutrients | Vitamins | Minerals | Other
Collapsible groups (vitamins/minerals collapsed by default on mobile)

---

### 2.4 ThaliPortionSelector

Contextual Indian portion picker. The most uniquely Indian component.

**Props:**
```
food: FoodItem
onPortionChange: function
defaultPortion: PortionAmount
```

**Logic (food-type detection drives UI):**

| Food category | Portion unit options |
|---|---|
| Roti / Chapati / Paratha | Count: [1] [2] [3] [4] [Custom] |
| Rice (cooked) | Katori: [½] [1] [1½] [2] [3] |
| Dal / Curry / Raita | Katori: [½] [1] [1½] [2] |
| Dosa / Uttapam | Count: [1] [2] [3] |
| Idli | Count: [1] [2] [3] [4] |
| Vada | Count: [1] [2] [3] |
| Paratha (stuffed) | Count: [1] [2] [3] |
| Chai / Coffee / Lassi | Cup: [Small] [Regular] [Large] |
| Milk | ml: [100] [200] [250] [300] |
| Fruit | Size: [Small] [Medium] [Large] |
| Salad | Bowl: [Small] [Medium] [Large] |
| Packaged snack | g: [25] [50] [75] [100] |
| Default | g: free input + [+10g] [+25g] [-10g] controls |

Below portion selector:
- Equivalent weight in grams: "~120g" — muted, small
- Live calorie update: "= 240 kcal" — saffron, bold

Visual plate illustration (optional enhancement):
A small circular "plate" illustration (80px) updates to show the relative portion size visually. This is an SVG illustration set, not a photo.

---

### 2.5 ThaliWeightGraph

Line chart for weight trend tracking.

**Props:**
```
data: WeightEntry[]  // { date: Date, weight: number }[]
targetWeight: number
period: 'week' | 'month' | 'quarter' | 'all'
onDataPointPress: function
```

**Visual elements:**
- SVG line chart with bezier smoothing
- Gradient fill below line: saffron at 30% opacity fading to 0%
- Target weight: horizontal dashed line in leaf-400
- Data points: 8px circles, saffron fill, 2px white border, `--elevation-1`
- Today's data point: larger (12px), with ring pulse
- X axis: dates formatted contextually (Mon/Tue for week view, "Jan 1" for month+)
- Y axis: weight values, floating labels right-aligned
- Touch area: full chart height per data point column (not just the circle)

**Tooltip on press:**
Rounded rect tooltip (neutral-900 background, white text):
- Date (formatted)
- Weight value
- Delta from previous entry (with colored arrow)
Tooltip dismisses on tap elsewhere.

---

### 2.6 ThaliWaterTracker

Visual water intake tracking component.

**Props:**
```
consumed: number  // in ml
target: number    // in ml
glasses: GlassEntry[]  // array of logged entries with timestamps
onAddWater: function
```

**Layout:**
8-glass grid (4+4 two rows, or 8 in a single row — adapts to container width)
Each glass: 36px wide, 48px tall, SVG illustration

**Glass states:**
- Empty: outline glass, neutral-200 stroke
- Filled: solid glass with animated fill, info-400 color
- Current (most recently added): subtle shimmer/wave animation plays for 2s then settles

**Quick add row:**
3 pill chips: [1 glass · 250ml] [Bottle · 500ml] [Large bottle · 1L]
Each chip: info-100 background, info-600 text, info-300 border

**Progress bar:**
Below glasses: horizontal bar (8px, info-400 fill, neutral-100 track)
Label right: "2.4L / 3L · 80%"

---

### 2.7 ThaliBottomSheet

Draggable bottom sheet container.

**Props:**
```
snapPoints: number[]  // e.g. [0.3, 0.6, 1.0] as fraction of screen height
initialSnap: number
onClose: function
showDragHandle: boolean
backgroundDim: boolean
```

**Structure:**
- Drag handle: 36x4px centered pill, neutral-300, 12px from top
- Content: scrollable inside the sheet
- Dim overlay: rgba(0,0,0,0.50), tap to close
- Spring snap: transitions between snap points with physics-based animation

**Variants:**
- Standard (backgroundDim true): for menus, pickers, confirmations
- Overlay (backgroundDim false): for contextual tooltips, subtle additions
- Full-screen (snapPoints [1.0]): for complex flows (meal logging)

---

### 2.8 ThaliStreakCounter

Displays the user's daily logging streak.

**Props:**
```
currentStreak: number
longestStreak: number
todayCompleted: boolean
recentDays: boolean[]  // last 7 days completion array
```

**Layout (card):**
Top: flame icon (animated: flickers gently when streak > 0)
Center: streak number in `--text-number-lg`, turmeric-500
Below: "day streak" label
Bottom: 7-day dot row (filled leaf / outlined neutral per day)

**Milestone states:**
- 0 days: sleeping crescent moon icon (grey) + "Start your streak today!"
- 1–6 days: single flame
- 7 days: double flame (turmeric + saffron), animated pulse
- 14 days: triple flame or crown badge
- 30+ days: trophy icon alongside flame

**Streak broken state:**
- If streak was broken yesterday: card dims, shows "Streak ended · Was 14 days"
- Motivational copy: "Start a new streak today — you've done it before!"
- Gentle (not shame-inducing) visual treatment

---

### 2.9 ThaliCalendarStrip

7-day horizontal calendar for weekly navigation.

**Props:**
```
selectedDate: Date
onDateSelect: function
dateComplianceData: { [dateString]: number }  // 0–5 meals logged per day
```

**Each day cell (40px wide):**
- Row 1: Day letter (M/T/W...) — `--text-label-sm`, neutral-500
- Row 2: Date number — `--text-body-md`, neutral-900
- Row 3: 3 compliance dots (each 5px circle): leaf-500 if logged, neutral-200 if not
  - Up to 5 possible meals = 5 dots

**States:**
- Default: flat, neutral
- Selected: saffron-500 rounded rect background (28x56px), white text for day+date
- Today (not selected): underline indicator below date number
- Future dates: neutral-300 text, compliance dots hidden
- Past dates with missed meals: compliance dots show empty (shame-free — no red)

**Swipe behavior:**
- Drag left/right to navigate between weeks
- Week transition: slides horizontally with a 200ms `--ease-default` transition
- Show current month name above strip when month changes (fades in/out)

---

## 3. Screen-Level Templates

### 3.1 OnboardingScreenTemplate

Shared template for all Profile Setup screens (steps 1–4).

**Structure:**
```
StatusBar
ProgressBar (step indicator)
BackButton (44x44, top-left)
ScrollView
  HeadingBlock (title + subtitle)
  FormContent (slot, varies per step)
ContinueButton (pinned above keyboard)
```

**Keyboard behavior:** ScrollView adjusts with `KeyboardAvoidingView`. Continue button always remains visible above keyboard.

**Back navigation:** Back button goes to previous step. On step 1, back goes to Sign Up screen.

**Step transitions:** Slide left/right between steps (like a horizontal pager). Not a push navigation stack.

---

### 3.2 DashboardSectionTemplate

Consistent section container for Dashboard cards.

**Structure:**
```
SectionHeader (title left, action link right)
Content (slot)
```

**SectionHeader props:**
- title: string
- actionLabel: string (optional)
- onAction: function (optional)

---

### 3.3 SettingsGroupTemplate

Grouped settings section used throughout Profile screen.

**Structure:**
```
GroupHeader (section title)
[SettingsRow, ...]
```

**SettingsRow variants:**
- Navigation (chevron right): label + optional icon + chevron
- Toggle: label + optional description + ThaliToggle
- Segmented: label + segmented control (inline)
- Destructive: red label, no icon

---

## 4. Animation Components

### 4.1 ThaliConfetti

Full-screen celebration particle burst.

**Particle types:** small circles, diamond shapes, tiny star shapes
**Colors:** saffron, turmeric, leaf, white
**Behavior:**
- Bursts from center-top of screen
- Gravity simulation: particles fall with varied velocities
- Duration: 1.5s
- Auto-dismisses
- `prefers-reduced-motion`: disabled, replaced with a static banner

---

### 4.2 ThaliNumberCountUp

Animates a number from a start value to an end value.

**Props:**
```
from: number
to: number
duration: number  // ms
formatter: function  // e.g., (n) => `${n} kcal`
easing: string  // CSS easing token
```

**Usage:** Calorie ring center, progress stats on dashboard mount, payoff screen after onboarding

---

### 4.3 ThaliFoodScanOverlay

AR-style overlay for the camera scan screen.

**Elements:**
- 4 corner L-brackets (SVG, 60px per side, 3px stroke, saffron)
- Center guide text (animated fade in/out)
- Detection state: brackets animate to detected food bounding box
- Scanning animation: subtle horizontal sweep line (opacity 0.3, saffron)

---

## 5. Component Naming Conventions

All components are prefixed with "Thali" for the library namespace.

**File naming (React Native):**
`ThaliButton.tsx`, `ThaliInput.tsx`, `ThaliFoodItemRow.tsx`, etc.

**Prop naming:**
- Boolean props: `isDisabled`, `isLoading`, `showLabel` (not `disabled`, `loading`)
- Handler props: `onPress`, `onChange`, `onSelect` (not `handleClick`, `handleChange`)
- Style override: `style` prop always accepted as last prop
- Test IDs: `testID` prop always supported for automated testing

**Story naming (Storybook):**
`ThaliButton/Primary`, `ThaliButton/Secondary`, `ThaliButton/Loading` etc.

---

## 6. Design Handoff Annotations Checklist

For each component, ensure the following are documented before developer handoff:

- [ ] All states (default, hover, pressed, focused, loading, disabled, error)
- [ ] All variants with visual examples
- [ ] Exact token references (no hardcoded hex values in specs)
- [ ] Animation duration + easing function
- [ ] Haptic feedback type (if any): light / medium / heavy / selection / error
- [ ] Accessibility: role, label, focus behavior, screen reader announcement
- [ ] Platform differences (iOS vs Android) if any
- [ ] Edge cases: empty state, very long text, very small/large numbers
- [ ] Minimum/maximum dimensions
- [ ] Touch target size (must be 44x44px minimum)
