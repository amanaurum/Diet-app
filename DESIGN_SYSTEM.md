# DIET App — Design System

## App Name Recommendation

**"Thali"** — The word is universally understood across India, represents a complete, balanced Indian meal, and carries warmth and cultural pride. It positions the app as the one complete solution for Indian nutrition — your daily digital thali.

Alternative names considered:
- **Satvic** — Pure, clean, health-focused (Ayurvedic resonance)
- **Poshan** (Hindi: nutrition) — Direct, meaningful
- **DIET** — Retained as subtitle/tagline: "Thali by DIET"

Final recommendation: Use **Thali** as the consumer-facing brand name, with the legal entity or internal name remaining DIET.

---

## 1. Brand Foundation

### 1.1 Brand Personality
- Warm, encouraging, never judgmental
- Culturally intelligent — understands Indian food, Indian bodies, Indian lifestyles
- Premium but accessible — feels like a personal nutritionist, not a gym bro
- Scientific backbone with an approachable surface
- Celebrates food rather than demonising it

### 1.2 Brand Voice
- Encouraging: "You're doing great. Your body is responding."
- Culturally aware: "Navratri fasting plan ready for you."
- Non-restrictive: "Enjoy your biryani — we've adjusted dinner."
- Personal: Uses the user's first name frequently

---

## 2. Color System

### 2.1 Primary Palette

| Token | Hex | Usage |
|---|---|---|
| `--color-saffron-500` | `#F4880A` | Primary CTA buttons, active states, key accents |
| `--color-saffron-400` | `#F7A030` | Hover states, secondary highlights |
| `--color-saffron-300` | `#FAC06A` | Progress rings, warm backgrounds |
| `--color-saffron-100` | `#FEF3E2` | Card tints, section backgrounds |
| `--color-saffron-50` | `#FFFAF3` | Page background (light mode) |

### 2.2 Secondary Palette (Leaf Green)

| Token | Hex | Usage |
|---|---|---|
| `--color-leaf-600` | `#2D7D46` | Veg indicators, success states, healthy badges |
| `--color-leaf-500` | `#3A9A57` | Macro protein bar, positive streaks |
| `--color-leaf-400` | `#5CB874` | Secondary CTA, toggles |
| `--color-leaf-100` | `#E8F6ED` | Veg food card tints |
| `--color-leaf-50` | `#F3FBF5` | Subtle green backgrounds |

### 2.3 Accent Palette (Turmeric Yellow)

| Token | Hex | Usage |
|---|---|---|
| `--color-turmeric-500` | `#D4A017` | Badges, streaks, premium features |
| `--color-turmeric-400` | `#E8BC3A` | Star ratings, highlight counts |
| `--color-turmeric-100` | `#FBF4DC` | Achievement card backgrounds |

### 2.4 Semantic Colors

| Token | Hex | Usage |
|---|---|---|
| `--color-error-500` | `#E53535` | Errors, allergen warnings |
| `--color-error-100` | `#FEECEC` | Error background tints |
| `--color-warning-500` | `#F59E0B` | Calorie over-limit warning |
| `--color-warning-100` | `#FFFBEB` | Warning backgrounds |
| `--color-info-500` | `#3B82F6` | Informational tooltips |
| `--color-info-100` | `#EFF6FF` | Info backgrounds |

### 2.5 Neutral Palette

| Token | Hex | Usage |
|---|---|---|
| `--color-neutral-900` | `#1A1A1A` | Primary text, headings |
| `--color-neutral-700` | `#3D3D3D` | Body text |
| `--color-neutral-500` | `#737373` | Secondary text, placeholders |
| `--color-neutral-300` | `#B3B3B3` | Disabled states, dividers |
| `--color-neutral-100` | `#E8E8E8` | Borders, hairlines |
| `--color-neutral-50` | `#F5F5F5` | Input backgrounds |
| `--color-white` | `#FFFFFF` | Card surfaces, modals |

### 2.6 Dark Mode Palette

| Light Token | Dark Equivalent | Hex |
|---|---|---|
| Page background | `--color-dark-bg` | `#0F0F0F` |
| Card surface | `--color-dark-surface` | `#1C1C1E` |
| Elevated surface | `--color-dark-elevated` | `#2C2C2E` |
| Primary text | `--color-dark-text-primary` | `#F2F2F7` |
| Secondary text | `--color-dark-text-secondary` | `#8E8E93` |
| Dividers | `--color-dark-divider` | `#3A3A3C` |
| Saffron (dark adapted) | `--color-saffron-dark` | `#FF9F0A` |
| Leaf (dark adapted) | `--color-leaf-dark` | `#30D158` |

### 2.7 Non-Veg Indicator
| Token | Hex | Usage |
|---|---|---|
| `--color-nonveg-500` | `#C0392B` | Non-veg dot/badge (FSSAI standard red) |
| `--color-nonveg-100` | `#FDECEA` | Non-veg card tint |

### 2.8 Color Usage Rules
- Never use saffron text on white — minimum ratio 4.5:1 (check at `--color-saffron-600` `#C96A00` for text)
- Veg indicator: always green filled square with green dot (FSSAI standard)
- Non-veg indicator: always red filled square with red dot (FSSAI standard)
- Progress rings: saffron for calories, leaf for protein, blue for carbs, orange for fat

---

## 3. Typography

### 3.1 Type Stack

**Primary Font: Plus Jakarta Sans**
- Reasoning: Excellent Latin readability, modern geometric feel, free on Google Fonts, pairs beautifully with Devanagari
- Weights used: 400 (Regular), 500 (Medium), 600 (SemiBold), 700 (Bold), 800 (ExtraBold)

**Devanagari / Regional Script Font: Noto Sans Devanagari**
- Used when language is set to Hindi, Marathi, or other Devanagari languages
- Maintains consistent visual weight with Plus Jakarta Sans

**Regional Fonts (loaded on demand by language setting):**
- Tamil: Noto Sans Tamil
- Telugu: Noto Sans Telugu
- Kannada: Noto Sans Kannada
- Malayalam: Noto Sans Malayalam
- Bengali: Noto Sans Bengali
- Gujarati: Noto Sans Gujarati

**Monospace (nutritional data): JetBrains Mono**
- Used only for calorie numbers in the tracker ring for technical precision feel

### 3.2 Type Scale

| Token | Size | Line Height | Weight | Usage |
|---|---|---|---|---|
| `--text-display-xl` | 32px | 40px | 800 | Splash screen hero |
| `--text-display-lg` | 28px | 36px | 700 | Section heroes, onboarding titles |
| `--text-heading-xl` | 24px | 32px | 700 | Screen titles |
| `--text-heading-lg` | 20px | 28px | 600 | Card titles, modal headers |
| `--text-heading-md` | 18px | 26px | 600 | Section headers |
| `--text-heading-sm` | 16px | 24px | 600 | Subsection labels |
| `--text-body-lg` | 16px | 24px | 400 | Primary body text |
| `--text-body-md` | 14px | 22px | 400 | Secondary body, descriptions |
| `--text-body-sm` | 13px | 20px | 400 | Captions, timestamps |
| `--text-label-lg` | 14px | 20px | 500 | Form labels, tab labels |
| `--text-label-md` | 12px | 18px | 500 | Chip labels, badges |
| `--text-label-sm` | 11px | 16px | 500 | Tiny labels, indicators |
| `--text-number-xl` | 40px | 48px | 700 | Calorie ring center number |
| `--text-number-lg` | 28px | 36px | 700 | Weight on progress screen |

### 3.3 Typography Rules
- Minimum body text size: 14px (never below 12px for any interactive element)
- Line length: 45–75 characters for body text
- Heading/body ratio: maintain clear hierarchy — never two consecutive sizes within 2px
- Letter spacing: headings at -0.02em, body at 0, labels at +0.01em
- All monetary/numeric data uses tabular figures

---

## 4. Spacing & Layout

### 4.1 Base Unit
4px grid system. All spacing values are multiples of 4.

| Token | Value | Common Use |
|---|---|---|
| `--space-1` | 4px | Inline micro gaps |
| `--space-2` | 8px | Icon-label gaps, tight padding |
| `--space-3` | 12px | Compact card padding |
| `--space-4` | 16px | Standard padding, list item height |
| `--space-5` | 20px | Section internal padding |
| `--space-6` | 24px | Card padding |
| `--space-8` | 32px | Section vertical gap |
| `--space-10` | 40px | Screen horizontal padding (safe area) |
| `--space-12` | 48px | Large section spacing |
| `--space-16` | 64px | Hero section padding |

### 4.2 Layout Grid
- Mobile screen assumed: 390px wide (iPhone 14 base)
- Safe horizontal margin: 20px each side
- Content width: 350px
- Column gutter: 12px
- 2-column grid: (350 - 12) / 2 = 169px per column
- 3-column grid: (350 - 24) / 3 = 108.67px per column

### 4.3 Safe Areas
- Top safe area: respect iOS Dynamic Island / Android status bar (44–60px)
- Bottom safe area: respect home indicator (34px on iOS)
- Bottom navigation bar height: 56px + safe area
- FAB clearance: 80px from bottom of screen content

---

## 5. Shape & Elevation

### 5.1 Border Radius

| Token | Value | Usage |
|---|---|---|
| `--radius-sm` | 8px | Chips, small badges, tags |
| `--radius-md` | 12px | Input fields, small cards |
| `--radius-lg` | 16px | Standard cards |
| `--radius-xl` | 20px | Large cards, bottom sheets |
| `--radius-2xl` | 24px | Modal sheets, onboarding cards |
| `--radius-3xl` | 32px | Hero image containers |
| `--radius-full` | 9999px | Pills, avatar badges, toggles |

### 5.2 Elevation / Shadow System

| Level | CSS Shadow | Usage |
|---|---|---|
| `--elevation-0` | none | Flat elements, dividers |
| `--elevation-1` | `0 1px 3px rgba(0,0,0,0.08), 0 1px 2px rgba(0,0,0,0.04)` | Subtle cards, input fields |
| `--elevation-2` | `0 4px 12px rgba(0,0,0,0.10), 0 2px 4px rgba(0,0,0,0.06)` | Standard cards, modals |
| `--elevation-3` | `0 8px 24px rgba(0,0,0,0.12), 0 4px 8px rgba(0,0,0,0.06)` | Floating elements, FAB |
| `--elevation-4` | `0 16px 48px rgba(0,0,0,0.16), 0 8px 16px rgba(0,0,0,0.08)` | Bottom sheets, dialogs |
| `--elevation-saffron` | `0 8px 24px rgba(244,136,10,0.24)` | Primary CTA buttons |
| `--elevation-leaf` | `0 8px 20px rgba(58,154,87,0.20)` | Success/veg action buttons |

Dark mode shadows replace opacity with subtle glow: `0 4px 12px rgba(0,0,0,0.40)`

---

## 6. Icon System

### 6.1 Icon Library
**Primary: Phosphor Icons** (2,000+ icons, multiple weights, React Native compatible)
- Style: Regular weight for navigation, Bold weight for active states, Light for decorative use
- Reason: Better Indian food iconography coverage than Feather; consistent optical sizing

**Food-specific custom icon set** (commission 40–50 custom icons):
- Roti / Chapati
- Katori (small bowl)
- Thali (plate)
- Kadhai (wok)
- Tiffin box
- Lassi glass
- Chai cup
- Water matka (pot)
- Dumbbell (slightly stylised)
- Yoga pose silhouette

### 6.2 Icon Sizes
| Size | Px | Usage |
|---|---|---|
| `--icon-xs` | 16px | Inline text icons, badges |
| `--icon-sm` | 20px | List item icons, form icons |
| `--icon-md` | 24px | Navigation bar icons (standard) |
| `--icon-lg` | 28px | Header action icons |
| `--icon-xl` | 32px | Feature icons in cards |
| `--icon-2xl` | 40px | Empty state icons |
| `--icon-hero` | 64px | Onboarding illustrations |

### 6.3 Icon Touch Targets
All interactive icons: minimum 44x44px touch target regardless of visual size.

---

## 7. Imagery & Illustration

### 7.1 Photography Guidelines
- Food photography: warm, natural lighting, slight warmth grade (+10 temperature)
- Avoid cold blue/grey food photography
- Backgrounds: terracotta, warm wood, banana leaf textures, brass/copper props
- Human photography: diverse skin tones, specifically including South Asian representation
- Aspect ratios: 4:3 for food cards, 1:1 for ingredient chips, 16:9 for meal plan hero

### 7.2 Illustration Style
- Semi-flat illustration with subtle shadow
- Color palette drawn from brand palette
- Characters: South Asian features, various body types, non-idealized
- Food illustrations: slightly stylized, bright, appetizing
- Empty states: warm, encouraging, never cold/sterile

### 7.3 Gradient System

| Token | Value | Usage |
|---|---|---|
| `--gradient-saffron` | `linear-gradient(135deg, #F4880A 0%, #FAC06A 100%)` | CTA buttons, progress fills |
| `--gradient-leaf` | `linear-gradient(135deg, #2D7D46 0%, #5CB874 100%)` | Veg badges, success cards |
| `--gradient-warm` | `linear-gradient(180deg, #FEF3E2 0%, #FFFAF3 100%)` | Screen backgrounds |
| `--gradient-card-overlay` | `linear-gradient(180deg, transparent 40%, rgba(0,0,0,0.60) 100%)` | Food card image overlays |
| `--gradient-ring-track` | `conic-gradient(...)` | Progress rings (computed per component) |

---

## 8. Motion & Animation

### 8.1 Timing Functions

| Token | Curve | Usage |
|---|---|---|
| `--ease-default` | `cubic-bezier(0.25, 0.46, 0.45, 0.94)` | Most transitions |
| `--ease-spring` | `cubic-bezier(0.34, 1.56, 0.64, 1)` | Bouncy elements, FAB |
| `--ease-decelerate` | `cubic-bezier(0.0, 0.0, 0.2, 1)` | Elements entering screen |
| `--ease-accelerate` | `cubic-bezier(0.4, 0.0, 1, 1)` | Elements leaving screen |
| `--ease-sharp` | `cubic-bezier(0.4, 0.0, 0.6, 1)` | Quick state toggles |

### 8.2 Duration Standards

| Token | Value | Usage |
|---|---|---|
| `--duration-instant` | 80ms | Immediate feedback (tap highlight) |
| `--duration-fast` | 150ms | Button state changes, toggle |
| `--duration-normal` | 250ms | Card expand, sheet open |
| `--duration-slow` | 350ms | Screen transitions, modal appear |
| `--duration-slower` | 500ms | Progress ring fill, number count-up |
| `--duration-celebration` | 800ms | Streak achievement, goal reached |

### 8.3 Key Micro-interactions

**Calorie Ring Count-up**
When dashboard loads: number animates from 0 to current value over 600ms using `--ease-decelerate`. Ring arc draws simultaneously using stroke-dashoffset animation.

**Meal Logged Confirmation**
On successful log: card scales to 1.05 then back to 1.0 over 300ms with `--ease-spring`. Green checkmark appears with a 200ms pop. Brief haptic feedback (medium impact).

**Water Glass Fill**
Tapping a glass: fill animation ripples upward over 400ms. Completed glasses show a gentle wave loop animation (2s, loops while visible).

**Streak Counter Increment**
On day completion: fire emoji (or flame icon) pulses with scale 1.0 → 1.3 → 1.0 over 600ms. Number increments with a flip animation (like a mechanical counter).

**Navigation Tab Transition**
Active tab indicator slides horizontally with a pill shape, 200ms `--ease-default`. Icons scale 1.0 → 0.9 → 1.0 during transition for tactile feel.

**Progress Photo Comparison Reveal**
Swipe-based reveal: drag handle with spring physics. Reveal line has a faint glow effect in saffron.

**Food Scan Overlay**
AI scan mode: scanning corners animate with a draw-on effect (dash offset), looping at 1.5s. On recognition: corners snap to food boundary with `--ease-spring`, then a success pulse.

**Goal Achievement**
Full-screen confetti burst using Indian motifs (small diyas, stars, dots in brand palette). Particle physics: 1.2s animation, begins at top center, gravity pull.

### 8.4 Accessibility Motion
All animations respect `prefers-reduced-motion`. When enabled:
- Replace all scale/translate animations with opacity crossfades
- Duration reduced to 150ms maximum
- Progress rings draw instantly
- Confetti replaced with a simple success banner

---

## 9. Component Specifications

### 9.1 Buttons

**Primary Button (Saffron)**
```
Height: 52px
Border radius: --radius-full (pill shape)
Background: --gradient-saffron
Shadow: --elevation-saffron
Text: --text-label-lg, white, letter-spacing: 0.01em
Horizontal padding: 32px
Min width: 200px
Press state: opacity 0.88, scale 0.98
```

**Secondary Button (Outlined)**
```
Height: 52px
Border radius: --radius-full
Border: 1.5px solid --color-saffron-500
Background: transparent
Text: --text-label-lg, --color-saffron-500
Press state: background --color-saffron-50
```

**Ghost Button**
```
Height: 44px
Border radius: --radius-full
Background: transparent
Text: --text-label-lg, --color-neutral-700
Press state: background --color-neutral-50
```

**Destructive Button**
```
Same dimensions as Primary
Background: --color-error-500
Shadow: 0 8px 24px rgba(229,53,53,0.24)
```

**Icon Button**
```
Size: 44x44px touch target
Visual: 36x36px container, --radius-full
Background: --color-neutral-50 (or dark elevated)
Icon: --icon-md (24px)
```

**Social Login Button (Google/Apple/Phone)**
```
Height: 52px
Border radius: --radius-lg
Border: 1px solid --color-neutral-100
Background: --color-white
Shadow: --elevation-1
Logo: 20px, left-aligned with text
Text: --text-label-lg, --color-neutral-700
```

### 9.2 Input Fields

**Standard Text Input**
```
Height: 52px
Border radius: --radius-md
Background: --color-neutral-50
Border: 1.5px solid --color-neutral-100
Focus border: 1.5px solid --color-saffron-500
Focus shadow: 0 0 0 3px rgba(244,136,10,0.12)
Padding: 0 16px
Label: floats above on focus (12px, --color-saffron-500)
Placeholder: --color-neutral-300
Error state border: --color-error-500
```

**OTP Input (6 cells)**
```
Cell size: 48x56px
Border radius: --radius-md
Individual focus animation
Auto-advance on character entry
Shake animation on wrong OTP
```

**Slider Input (Height/Weight)**
```
Track height: 4px, --color-neutral-100
Fill: --gradient-saffron
Thumb: 24px circle, white, --elevation-2
Active thumb: 28px with saffron ring
Labels below: current value, min, max
Haptic tick every unit
```

**Segmented Control**
```
Background: --color-neutral-100
Active segment: white, --elevation-1
Border radius: --radius-sm inside --radius-md container
Text: --text-label-md
Active text: --color-neutral-900
Transition: 200ms
```

### 9.3 Cards

**Standard Card**
```
Background: --color-white
Border radius: --radius-lg (16px)
Shadow: --elevation-2
Padding: --space-6 (24px)
```

**Food Item Card (horizontal)**
```
Height: 72px
Left: 56x56px food image, --radius-md
Center: name (--text-body-md bold), macro summary (--text-body-sm, muted)
Right: calorie count (--text-heading-sm, saffron), + button
Border radius: --radius-md
```

**Meal Card (vertical, dashboard)**
```
Width: full
Left border: 3px colored stripe (meal-type color)
Top: meal type + time (small, muted)
Body: food items list, truncated to 2 lines
Bottom: total calories chip
Press state: scale 0.99, shadow increases
```

**Progress Stat Card (2-up grid)**
```
Height: 100px
Icon top-left: 32px in colored circle
Value center: --text-number-lg
Label below: --text-body-sm, muted
Trend arrow: small, right of value
```

### 9.4 Navigation

**Bottom Tab Bar**
```
Height: 56px + safe area
Background: --color-white / --color-dark-surface
Border top: 1px --color-neutral-100
Tabs: 5 (Home, Meals, Log, Progress, Profile)
Active icon: Bold weight, saffron color
Active label: --text-label-sm, saffron
Inactive: neutral-300
Center tab (Log): elevated circular button 56x56px, saffron gradient, white camera icon
Blur background: backdrop-filter blur(20px) with slight transparency
```

**Top Navigation Bar**
```
Height: 52px
Left: Back button or hamburger (44x44px touch target)
Center: Screen title (--text-heading-md)
Right: Action icons
Background: transparent over scroll, fills with white at y > 0 (sticky behavior)
```

### 9.5 Progress Ring (Calorie Tracker)

**Large Ring (Dashboard hero)**
```
Outer diameter: 180px
Ring stroke width: 14px
Track color: --color-neutral-100
Fill: animated conic-gradient (saffron to amber)
Center: calorie number (--text-number-xl, monospace)
Below number: "of {target} kcal" (--text-body-sm, muted)
Outer label positions: 4 macro dots at 12/3/6/9 o'clock as mini arcs
```

### 9.6 Chips & Badges

**Filter Chip**
```
Height: 32px
Padding: 0 12px
Border radius: --radius-full
Default: border 1px --color-neutral-200, neutral-700 text
Active: --color-saffron-100 background, --color-saffron-500 border, saffron text
```

**Nutrient Badge**
```
Height: 24px
Padding: 0 8px
Border radius: --radius-sm
Protein: leaf-100 background, leaf-600 text
Carbs: blue-100 background, blue-600 text
Fat: orange-100 background, orange-600 text
Fiber: turmeric-100 background, turmeric-600 text
```

**Veg/Non-veg Indicator (FSSAI standard)**
```
Square container: 16x16px
Border radius: 2px
Border: 1.5px solid (green for veg, red for non-veg)
Inner dot: 8x8px circle, filled (same color as border)
```

### 9.7 Bottom Sheets

**Standard bottom sheet**
```
Border radius: --radius-2xl --radius-2xl 0 0
Background: white / dark-surface
Drag handle: 36x4px, --color-neutral-300, --radius-full, centered, 12px from top
Padding: 24px
Shadow: --elevation-4
Dim overlay: rgba(0,0,0,0.50)
Spring snap: 3 positions (collapsed/half/full)
```

---

## 10. Accessibility Standards

### 10.1 Color Contrast Requirements
- Normal text (< 18px): minimum 4.5:1 ratio (WCAG AA)
- Large text (>= 18px or 14px bold): minimum 3:1 ratio
- Interactive elements (non-text): minimum 3:1 against adjacent colors
- Focus indicators: minimum 3:1 against adjacent background

### 10.2 Touch Targets
- All interactive elements: minimum 44x44px (Apple HIG)
- Spacing between adjacent targets: minimum 8px
- Form elements: minimum 48x48px (Material You standard)

### 10.3 Text Legibility
- Body text minimum: 14sp
- Scale support: app must support system font size 85%–200%
- Dynamic Type support (iOS) / Text scaling (Android)
- No text truncation in critical information paths

### 10.4 Screen Reader Support
- All images: meaningful alt text
- Progress rings: aria-label with percentage value
- Custom components: ARIA roles defined
- Focus order: logical, left-to-right, top-to-bottom
- Swipe actions have button alternatives

### 10.5 Motor Accessibility
- No time-limited interactions without extension option
- All swipe gestures have tap alternatives
- Long press actions have accessible alternatives
- Back navigation always available via button

### 10.6 Cognitive Accessibility
- Maximum 5-7 items per list without grouping
- Progress indicators on all multi-step flows
- Confirmation dialogs for destructive actions
- Undo available for 5 seconds after food log deletion
- Error messages explain the problem and solution

---

## 11. Localization & Internationalization

### 11.1 Supported Languages (Phase 1)
1. English
2. Hindi (हिंदी)
3. Tamil (தமிழ்)
4. Telugu (తెలుగు)
5. Kannada (ಕನ್ನಡ)
6. Malayalam (മലയാളം)
7. Bengali (বাংলা)
8. Marathi (मराठी)
9. Gujarati (ગુજરાતી)
10. Punjabi (ਪੰਜਾਬੀ)

### 11.2 Layout Considerations
- No RTL languages in Phase 1 (Urdu deferred)
- String expansion budget: +40% for Hindi translations
- Never hardcode string widths — all containers flex
- Numbers: Indian numbering system (lakh, crore) for large calorie databases

### 11.3 Cultural Localisation
- Food database: region-specific defaults (South Indian user sees idli/dosa first)
- Meal names: dinner vs. "raat ka khana" — use culturally native terms in each language
- Festivals: auto-suggest fasting meal plans during Navratri, Karva Chauth, Ramadan, etc.
- Units: kg/cm default (no pounds/inches default) — toggle available

---

## 12. Design Tokens Export Format

Tokens are exported in three formats:
1. CSS custom properties (web preview/Storybook)
2. JSON (Style Dictionary) for multi-platform
3. Swift/Kotlin constants for native implementation

Token categories:
- `color.*`
- `typography.*` (size, weight, line-height, family)
- `spacing.*`
- `radius.*`
- `elevation.*`
- `duration.*`
- `easing.*`
