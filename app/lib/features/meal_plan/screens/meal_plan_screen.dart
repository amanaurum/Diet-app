import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';

// ── Data models ────────────────────────────────────────────────────────────────

class _FoodItem {
  final String emoji;
  final String name;
  final int kcal;
  final String portion;
  const _FoodItem(this.emoji, this.name, this.kcal, [this.portion = '']);
}

class _MealSlot {
  final String icon;
  final String label;
  final String time;
  final List<_FoodItem> items;
  const _MealSlot(this.icon, this.label, this.time, this.items);
  int get totalKcal => items.fold(0, (s, i) => s + i.kcal);
}

// ── 7-day Veg plan ─────────────────────────────────────────────────────────────

const List<List<_MealSlot>> _vegPlan = [
  // Monday
  [
    _MealSlot('☀️', 'Breakfast', '7–9 AM', [
      _FoodItem('🥣', 'Poha', 280, '2 katori'),
      _FoodItem('☕', 'Chai with milk', 60, '1 cup'),
    ]),
    _MealSlot('🍎', 'Mid Morning', '10–11 AM', [
      _FoodItem('🍌', 'Banana', 90, '1 medium'),
      _FoodItem('🥛', 'Chaas', 30, '1 glass'),
    ]),
    _MealSlot('🍱', 'Lunch', '12:30–2 PM', [
      _FoodItem('🫓', 'Roti (whole wheat)', 160, '2 pieces'),
      _FoodItem('🍲', 'Dal Tadka', 120, '1 katori'),
      _FoodItem('🥬', 'Aloo Gobi', 145, '1 katori'),
      _FoodItem('🥛', 'Curd', 60, '1 katori'),
    ]),
    _MealSlot('☕', 'High Tea', '4–5 PM', [
      _FoodItem('☕', 'Masala Chai', 60, '1 cup'),
      _FoodItem('🌾', 'Makhana', 100, '1 handful (30g)'),
    ]),
    _MealSlot('🌙', 'Dinner', '7–9 PM', [
      _FoodItem('🫓', 'Roti (whole wheat)', 160, '2 pieces'),
      _FoodItem('🫘', 'Rajma', 180, '1 katori'),
      _FoodItem('🥗', 'Mixed Salad', 30, '1 bowl'),
    ]),
  ],
  // Tuesday
  [
    _MealSlot('☀️', 'Breakfast', '7–9 AM', [
      _FoodItem('🟢', 'Moong Dal Chilla', 220, '2 pieces'),
      _FoodItem('🍅', 'Green Chutney', 20, '1 tbsp'),
      _FoodItem('☕', 'Chai with milk', 60, '1 cup'),
    ]),
    _MealSlot('🍎', 'Mid Morning', '10–11 AM', [
      _FoodItem('🍎', 'Apple', 95, '1 medium'),
      _FoodItem('🥜', 'Almonds', 35, '5 pieces'),
    ]),
    _MealSlot('🍱', 'Lunch', '12:30–2 PM', [
      _FoodItem('🍚', 'Steamed Rice', 170, '1 katori'),
      _FoodItem('🍛', 'Chana Dal', 130, '1 katori'),
      _FoodItem('🥬', 'Bhindi Masala', 130, '1 katori'),
      _FoodItem('🥗', 'Kachumber Salad', 40, '1 bowl'),
    ]),
    _MealSlot('☕', 'High Tea', '4–5 PM', [
      _FoodItem('☕', 'Masala Chai', 60, '1 cup'),
      _FoodItem('🌾', 'Roasted Chana', 110, '30g'),
    ]),
    _MealSlot('🌙', 'Dinner', '7–9 PM', [
      _FoodItem('🫓', 'Roti', 160, '2 pieces'),
      _FoodItem('🟡', 'Paneer Bhurji', 200, '1 katori'),
      _FoodItem('🍅', 'Tomato Raita', 60, '1 katori'),
    ]),
  ],
  // Wednesday
  [
    _MealSlot('☀️', 'Breakfast', '7–9 AM', [
      _FoodItem('🟡', 'Upma', 250, '1 katori'),
      _FoodItem('🍅', 'Coconut Chutney', 40, '1 tbsp'),
      _FoodItem('☕', 'Coffee', 30, '1 cup'),
    ]),
    _MealSlot('🍎', 'Mid Morning', '10–11 AM', [
      _FoodItem('🍊', 'Orange', 70, '1 medium'),
      _FoodItem('🥛', 'Chaas', 30, '1 glass'),
    ]),
    _MealSlot('🍱', 'Lunch', '12:30–2 PM', [
      _FoodItem('🫓', 'Roti', 160, '2 pieces'),
      _FoodItem('🍲', 'Dal Makhani', 180, '1 katori'),
      _FoodItem('🥬', 'Mix Veg Sabzi', 120, '1 katori'),
      _FoodItem('🥛', 'Curd', 60, '1 katori'),
    ]),
    _MealSlot('☕', 'High Tea', '4–5 PM', [
      _FoodItem('☕', 'Masala Chai', 60, '1 cup'),
      _FoodItem('🥐', 'Digestive Biscuit', 70, '2 pieces'),
    ]),
    _MealSlot('🌙', 'Dinner', '7–9 PM', [
      _FoodItem('🍚', 'Dal Khichdi', 320, '1.5 katori'),
      _FoodItem('🧈', 'Ghee', 45, '1 tsp'),
      _FoodItem('🥗', 'Salad', 30, '1 bowl'),
    ]),
  ],
  // Thursday
  [
    _MealSlot('☀️', 'Breakfast', '7–9 AM', [
      _FoodItem('🫓', 'Paratha (no butter)', 210, '1 piece'),
      _FoodItem('🥛', 'Curd', 60, '1 katori'),
      _FoodItem('🥒', 'Pickle', 10, '1 tsp'),
    ]),
    _MealSlot('🍎', 'Mid Morning', '10–11 AM', [
      _FoodItem('🫐', 'Pomegranate', 85, '½ cup arils'),
      _FoodItem('🥜', 'Walnuts', 65, '4 halves'),
    ]),
    _MealSlot('🍱', 'Lunch', '12:30–2 PM', [
      _FoodItem('🍚', 'Rice', 170, '1 katori'),
      _FoodItem('🫘', 'Sambar', 120, '1 katori'),
      _FoodItem('🥬', 'Rasam', 40, '1 katori'),
      _FoodItem('🥛', 'Curd Rice', 120, '1 katori'),
    ]),
    _MealSlot('☕', 'High Tea', '4–5 PM', [
      _FoodItem('☕', 'Green Tea', 5, '1 cup'),
      _FoodItem('🟡', 'Homemade Chivda', 130, '1 handful'),
    ]),
    _MealSlot('🌙', 'Dinner', '7–9 PM', [
      _FoodItem('🫓', 'Roti', 160, '2 pieces'),
      _FoodItem('🟢', 'Palak Paneer', 190, '1 katori'),
      _FoodItem('🥗', 'Salad', 30, '1 bowl'),
    ]),
  ],
  // Friday
  [
    _MealSlot('☀️', 'Breakfast', '7–9 AM', [
      _FoodItem('🍙', 'Idli (steamed)', 160, '3 pieces'),
      _FoodItem('🍲', 'Sambar', 60, '1 katori'),
      _FoodItem('🍅', 'Coconut Chutney', 40, '1 tbsp'),
    ]),
    _MealSlot('🍎', 'Mid Morning', '10–11 AM', [
      _FoodItem('🌴', 'Coconut Water', 45, '1 glass'),
      _FoodItem('🍇', 'Grapes', 65, '1 cup'),
    ]),
    _MealSlot('🍱', 'Lunch', '12:30–2 PM', [
      _FoodItem('🫓', 'Roti', 200, '2.5 pieces'),
      _FoodItem('🟡', 'Kadai Paneer', 200, '1 katori'),
      _FoodItem('🥬', 'Jeera Aloo', 140, '1 katori'),
      _FoodItem('🥛', 'Chaas', 30, '1 glass'),
    ]),
    _MealSlot('☕', 'High Tea', '4–5 PM', [
      _FoodItem('☕', 'Masala Chai', 60, '1 cup'),
      _FoodItem('🌾', 'Makhana', 100, '1 handful'),
    ]),
    _MealSlot('🌙', 'Dinner', '7–9 PM', [
      _FoodItem('🍚', 'Rice', 170, '1 katori'),
      _FoodItem('🍲', 'Dal Fry', 120, '1 katori'),
      _FoodItem('🥬', 'Bhindi Fry', 110, '1 katori'),
    ]),
  ],
  // Saturday
  [
    _MealSlot('☀️', 'Breakfast', '7–9 AM', [
      _FoodItem('🥞', 'Besan Chilla', 230, '2 pieces'),
      _FoodItem('🍅', 'Mint Chutney', 20, '1 tbsp'),
      _FoodItem('☕', 'Chai', 60, '1 cup'),
    ]),
    _MealSlot('🍎', 'Mid Morning', '10–11 AM', [
      _FoodItem('🍋', 'Nimbu Paani', 40, '1 glass'),
      _FoodItem('🥜', 'Roasted Groundnuts', 90, '1 handful'),
    ]),
    _MealSlot('🍱', 'Lunch', '12:30–2 PM', [
      _FoodItem('🍚', 'Jeera Rice', 180, '1 katori'),
      _FoodItem('🫘', 'Rajma', 200, '1 katori'),
      _FoodItem('🥗', 'Kachumber', 40, '1 bowl'),
      _FoodItem('🥛', 'Curd', 60, '1 katori'),
    ]),
    _MealSlot('☕', 'High Tea', '4–5 PM', [
      _FoodItem('☕', 'Masala Chai', 60, '1 cup'),
      _FoodItem('🥐', 'Mathri', 100, '2 pieces'),
    ]),
    _MealSlot('🌙', 'Dinner', '7–9 PM', [
      _FoodItem('🫓', 'Roti', 160, '2 pieces'),
      _FoodItem('🥬', 'Baingan Bharta', 140, '1 katori'),
      _FoodItem('🟡', 'Dal', 100, '½ katori'),
    ]),
  ],
  // Sunday
  [
    _MealSlot('☀️', 'Breakfast', '7–9 AM', [
      _FoodItem('🫓', 'Aloo Paratha (with ghee)', 280, '1 piece'),
      _FoodItem('🥛', 'Lassi (sweet)', 150, '1 glass'),
    ]),
    _MealSlot('🍎', 'Mid Morning', '10–11 AM', [
      _FoodItem('🍌', 'Banana', 90, '1 medium'),
      _FoodItem('🥜', 'Cashews', 50, '5 pieces'),
    ]),
    _MealSlot('🍱', 'Lunch', '12:30–2 PM', [
      _FoodItem('🍚', 'Rice', 170, '1 katori'),
      _FoodItem('🍛', 'Chole', 210, '1 katori'),
      _FoodItem('🥬', 'Aloo Sabzi', 140, '1 katori'),
      _FoodItem('🫓', 'Poori', 120, '2 pieces'),
    ]),
    _MealSlot('☕', 'High Tea', '4–5 PM', [
      _FoodItem('☕', 'Chai', 60, '1 cup'),
      _FoodItem('🟡', 'Sooji Halwa', 180, '1 small katori'),
    ]),
    _MealSlot('🌙', 'Dinner', '7–9 PM', [
      _FoodItem('🫓', 'Roti', 160, '2 pieces'),
      _FoodItem('🟡', 'Paneer Butter Masala (light)', 220, '1 katori'),
      _FoodItem('🥗', 'Salad', 30, '1 bowl'),
    ]),
  ],
];

// ── 7-day Non-Veg plan ────────────────────────────────────────────────────────

const List<List<_MealSlot>> _nonVegPlan = [
  // Monday
  [
    _MealSlot('☀️', 'Breakfast', '7–9 AM', [
      _FoodItem('🥣', 'Poha', 280, '2 katori'),
      _FoodItem('🥚', 'Boiled Eggs', 140, '2 eggs'),
    ]),
    _MealSlot('🍎', 'Mid Morning', '10–11 AM', [
      _FoodItem('🍌', 'Banana', 90, '1 medium'),
      _FoodItem('🥛', 'Chaas', 30, '1 glass'),
    ]),
    _MealSlot('🍱', 'Lunch', '12:30–2 PM', [
      _FoodItem('🍚', 'Rice', 170, '1 katori'),
      _FoodItem('🍗', 'Chicken Curry', 220, '1 katori'),
      _FoodItem('🥬', 'Dal Fry', 120, '1 katori'),
      _FoodItem('🥗', 'Salad', 30, '1 bowl'),
    ]),
    _MealSlot('☕', 'High Tea', '4–5 PM', [
      _FoodItem('☕', 'Masala Chai', 60, '1 cup'),
      _FoodItem('🌾', 'Makhana', 100, '1 handful'),
    ]),
    _MealSlot('🌙', 'Dinner', '7–9 PM', [
      _FoodItem('🫓', 'Roti', 160, '2 pieces'),
      _FoodItem('🥚', 'Egg Bhurji', 180, '2 eggs'),
      _FoodItem('🥗', 'Mixed Salad', 30, '1 bowl'),
    ]),
  ],
  // Tuesday
  [
    _MealSlot('☀️', 'Breakfast', '7–9 AM', [
      _FoodItem('🥚', 'Egg Paratha', 290, '1 piece'),
      _FoodItem('🍅', 'Tomato Chutney', 20, '1 tbsp'),
      _FoodItem('☕', 'Chai', 60, '1 cup'),
    ]),
    _MealSlot('🍎', 'Mid Morning', '10–11 AM', [
      _FoodItem('🍎', 'Apple', 95, '1 medium'),
      _FoodItem('🥜', 'Almonds', 35, '5 pieces'),
    ]),
    _MealSlot('🍱', 'Lunch', '12:30–2 PM', [
      _FoodItem('🫓', 'Roti', 160, '2 pieces'),
      _FoodItem('🐟', 'Fish Curry', 200, '1 katori'),
      _FoodItem('🥬', 'Bhindi Sabzi', 130, '1 katori'),
      _FoodItem('🥛', 'Curd', 60, '1 katori'),
    ]),
    _MealSlot('☕', 'High Tea', '4–5 PM', [
      _FoodItem('☕', 'Chai', 60, '1 cup'),
      _FoodItem('🌾', 'Roasted Chana', 110, '30g'),
    ]),
    _MealSlot('🌙', 'Dinner', '7–9 PM', [
      _FoodItem('🍚', 'Rice', 170, '1 katori'),
      _FoodItem('🍗', 'Chicken Tikka Masala', 240, '1 katori'),
      _FoodItem('🥗', 'Salad', 30, '1 bowl'),
    ]),
  ],
  // Wednesday
  [
    _MealSlot('☀️', 'Breakfast', '7–9 AM', [
      _FoodItem('🥚', 'Omelette (2 eggs)', 200, '2 eggs'),
      _FoodItem('🍞', 'Brown Bread Toast', 120, '2 slices'),
      _FoodItem('☕', 'Coffee', 30, '1 cup'),
    ]),
    _MealSlot('🍎', 'Mid Morning', '10–11 AM', [
      _FoodItem('🍊', 'Orange', 70, '1 medium'),
      _FoodItem('🥛', 'Chaas', 30, '1 glass'),
    ]),
    _MealSlot('🍱', 'Lunch', '12:30–2 PM', [
      _FoodItem('🫓', 'Roti', 160, '2 pieces'),
      _FoodItem('🍗', 'Mughlai Chicken', 270, '1 katori'),
      _FoodItem('🥬', 'Saag', 100, '1 katori'),
      _FoodItem('🥛', 'Curd', 60, '1 katori'),
    ]),
    _MealSlot('☕', 'High Tea', '4–5 PM', [
      _FoodItem('☕', 'Masala Chai', 60, '1 cup'),
      _FoodItem('🥐', 'Digestive Biscuit', 70, '2 pieces'),
    ]),
    _MealSlot('🌙', 'Dinner', '7–9 PM', [
      _FoodItem('🍚', 'Dal Khichdi', 320, '1.5 katori'),
      _FoodItem('🥚', 'Scrambled Eggs', 140, '2 eggs'),
      _FoodItem('🥗', 'Salad', 30, '1 bowl'),
    ]),
  ],
  // Thursday
  [
    _MealSlot('☀️', 'Breakfast', '7–9 AM', [
      _FoodItem('🥣', 'Poha', 280, '2 katori'),
      _FoodItem('🥚', 'Boiled Egg', 70, '1 egg'),
      _FoodItem('☕', 'Chai', 60, '1 cup'),
    ]),
    _MealSlot('🍎', 'Mid Morning', '10–11 AM', [
      _FoodItem('🫐', 'Mixed Fruits', 100, '1 bowl'),
    ]),
    _MealSlot('🍱', 'Lunch', '12:30–2 PM', [
      _FoodItem('🍚', 'Rice', 170, '1 katori'),
      _FoodItem('🐟', 'Fish Fry', 180, '1 piece'),
      _FoodItem('🫘', 'Dal', 120, '1 katori'),
      _FoodItem('🥗', 'Salad', 40, '1 bowl'),
    ]),
    _MealSlot('☕', 'High Tea', '4–5 PM', [
      _FoodItem('☕', 'Green Tea', 5, '1 cup'),
      _FoodItem('🌾', 'Chivda', 130, '1 handful'),
    ]),
    _MealSlot('🌙', 'Dinner', '7–9 PM', [
      _FoodItem('🫓', 'Roti', 160, '2 pieces'),
      _FoodItem('🍗', 'Chicken Keema', 200, '1 katori'),
      _FoodItem('🥗', 'Salad', 30, '1 bowl'),
    ]),
  ],
  // Friday
  [
    _MealSlot('☀️', 'Breakfast', '7–9 AM', [
      _FoodItem('🍙', 'Idli (steamed)', 160, '3 pieces'),
      _FoodItem('🥚', 'Egg Sambar', 150, '1 katori'),
      _FoodItem('🍅', 'Chutney', 40, '1 tbsp'),
    ]),
    _MealSlot('🍎', 'Mid Morning', '10–11 AM', [
      _FoodItem('🌴', 'Coconut Water', 45, '1 glass'),
      _FoodItem('🍇', 'Grapes', 65, '1 cup'),
    ]),
    _MealSlot('🍱', 'Lunch', '12:30–2 PM', [
      _FoodItem('🫓', 'Roti', 200, '2.5 pieces'),
      _FoodItem('🍗', 'Butter Chicken (light)', 230, '1 katori'),
      _FoodItem('🥬', 'Jeera Aloo', 140, '1 katori'),
      _FoodItem('🥛', 'Chaas', 30, '1 glass'),
    ]),
    _MealSlot('☕', 'High Tea', '4–5 PM', [
      _FoodItem('☕', 'Masala Chai', 60, '1 cup'),
      _FoodItem('🌾', 'Makhana', 100, '1 handful'),
    ]),
    _MealSlot('🌙', 'Dinner', '7–9 PM', [
      _FoodItem('🍚', 'Rice', 170, '1 katori'),
      _FoodItem('🥚', 'Egg Curry', 170, '1 katori, 2 eggs'),
      _FoodItem('🥬', 'Dal', 100, '½ katori'),
    ]),
  ],
  // Saturday
  [
    _MealSlot('☀️', 'Breakfast', '7–9 AM', [
      _FoodItem('🥣', 'Upma', 250, '1 katori'),
      _FoodItem('🥚', 'Boiled Eggs', 140, '2 eggs'),
      _FoodItem('☕', 'Chai', 60, '1 cup'),
    ]),
    _MealSlot('🍎', 'Mid Morning', '10–11 AM', [
      _FoodItem('🍋', 'Nimbu Paani', 40, '1 glass'),
      _FoodItem('🥜', 'Groundnuts', 90, '1 handful'),
    ]),
    _MealSlot('🍱', 'Lunch', '12:30–2 PM', [
      _FoodItem('🍚', 'Jeera Rice', 180, '1 katori'),
      _FoodItem('🍗', 'Chicken Curry', 220, '1 katori'),
      _FoodItem('🥗', 'Salad', 40, '1 bowl'),
      _FoodItem('🥛', 'Curd', 60, '1 katori'),
    ]),
    _MealSlot('☕', 'High Tea', '4–5 PM', [
      _FoodItem('☕', 'Masala Chai', 60, '1 cup'),
      _FoodItem('🥐', 'Mathri', 100, '2 pieces'),
    ]),
    _MealSlot('🌙', 'Dinner', '7–9 PM', [
      _FoodItem('🫓', 'Roti', 160, '2 pieces'),
      _FoodItem('🐟', 'Fish Tikka', 190, '2 pieces'),
      _FoodItem('🟡', 'Dal', 100, '½ katori'),
    ]),
  ],
  // Sunday
  [
    _MealSlot('☀️', 'Breakfast', '7–9 AM', [
      _FoodItem('🫓', 'Egg Paratha', 290, '1 piece'),
      _FoodItem('🥛', 'Lassi', 120, '1 glass'),
    ]),
    _MealSlot('🍎', 'Mid Morning', '10–11 AM', [
      _FoodItem('🍌', 'Banana', 90, '1 medium'),
      _FoodItem('🥜', 'Cashews', 50, '5 pieces'),
    ]),
    _MealSlot('🍱', 'Lunch', '12:30–2 PM', [
      _FoodItem('🍚', 'Rice', 170, '1 katori'),
      _FoodItem('🍗', 'Chicken Biryani', 320, '1 katori'),
      _FoodItem('🥗', 'Raita', 60, '1 katori'),
    ]),
    _MealSlot('☕', 'High Tea', '4–5 PM', [
      _FoodItem('☕', 'Chai', 60, '1 cup'),
      _FoodItem('🟡', 'Seviyan Kheer', 150, '1 katori'),
    ]),
    _MealSlot('🌙', 'Dinner', '7–9 PM', [
      _FoodItem('🫓', 'Roti', 160, '2 pieces'),
      _FoodItem('🍗', 'Chicken Tikka', 200, '2 pieces'),
      _FoodItem('🥗', 'Salad', 30, '1 bowl'),
    ]),
  ],
];

// ── Screen ─────────────────────────────────────────────────────────────────────

class MealPlanScreen extends ConsumerStatefulWidget {
  const MealPlanScreen({super.key});

  @override
  ConsumerState<MealPlanScreen> createState() => _MealPlanScreenState();
}

class _MealPlanScreenState extends ConsumerState<MealPlanScreen> {
  late int _selectedDay;
  final List<bool> _isVeg = List.generate(7, (_) => true);
  final List<bool> _isEatingOut = List.generate(7, (_) => false);

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  void initState() {
    super.initState();
    _selectedDay = (DateTime.now().weekday - 1).clamp(0, 6);
  }

  List<_MealSlot> get _currentPlan =>
      (_isVeg[_selectedDay] ? _vegPlan : _nonVegPlan)[_selectedDay];

  int get _totalKcal => _currentPlan.fold(0, (s, slot) => s + slot.totalKcal);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface0,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Meal Plan',
          style: AppTypography.headingLg.copyWith(color: AppColors.textPrimary),
        ),
        actions: [
          TextButton.icon(
            onPressed: _showGenerateSheet,
            icon: const Text('✨', style: TextStyle(fontSize: 16)),
            label: Text(
              'Generate',
              style: AppTypography.labelMd.copyWith(color: AppColors.neon500),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Week selector
          SizedBox(
            height: 76,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              itemCount: 7,
              itemBuilder: (_, i) => _DayChip(
                label: _days[i],
                isToday: i == (DateTime.now().weekday - 1),
                isSelected: i == _selectedDay,
                isVeg: _isVeg[i],
                isEatingOut: _isEatingOut[i],
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _selectedDay = i);
                },
              ),
            ),
          ),
          // Day controls + calorie summary
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Row(
              children: [
                _ToggleChip(
                  label: _isVeg[_selectedDay] ? '🥦 Veg' : '🍗 Non-Veg',
                  color: _isVeg[_selectedDay] ? AppColors.vegGreen : AppColors.nonVegBrown,
                  onTap: () => setState(() => _isVeg[_selectedDay] = !_isVeg[_selectedDay]),
                ),
                const SizedBox(width: 10),
                _ToggleChip(
                  label: _isEatingOut[_selectedDay] ? '🍽️ Eating Out' : '🏠 Home',
                  color: AppColors.turmeric400,
                  isActive: _isEatingOut[_selectedDay],
                  onTap: () => setState(
                      () => _isEatingOut[_selectedDay] = !_isEatingOut[_selectedDay]),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.neon500.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.neon500.withValues(alpha: 0.25)),
                  ),
                  child: Text(
                    '$_totalKcal kcal',
                    style: AppTypography.labelMd.copyWith(color: AppColors.neon500),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: AppColors.surface300),
          // Meal list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
              itemCount: _currentPlan.length,
              itemBuilder: (_, i) => _MealSlotCard(slot: _currentPlan[i]),
            ),
          ),
        ],
      ),
    );
  }

  void _showGenerateSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface100,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.surface300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text('✨', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 16),
            Text('AI Meal Planning',
              style: AppTypography.headingMd.copyWith(color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            Text(
              'Personalised meal plans generated by Claude AI based on your goals, region, and diet type — coming soon!',
              style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            const _FeatureRow(emoji: '🎯', text: 'Calorie-matched to your daily target'),
            const SizedBox(height: 8),
            const _FeatureRow(emoji: '🗺️', text: 'Regional Indian cuisine (North/South/East/West)'),
            const SizedBox(height: 8),
            const _FeatureRow(emoji: '🔄', text: 'Regenerate any meal you don\'t like'),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

// ── Sub-widgets ────────────────────────────────────────────────────────────────

class _DayChip extends StatelessWidget {
  final String label;
  final bool isToday;
  final bool isSelected;
  final bool isVeg;
  final bool isEatingOut;
  final VoidCallback onTap;

  const _DayChip({
    required this.label,
    required this.isToday,
    required this.isSelected,
    required this.isVeg,
    required this.isEatingOut,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 52,
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.neon500
              : isToday
                  ? AppColors.neon500.withValues(alpha: 0.1)
                  : AppColors.surface100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AppColors.neon500
                : isToday
                    ? AppColors.neon500.withValues(alpha: 0.25)
                    : AppColors.surface300,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: AppTypography.labelSm.copyWith(
                color: isSelected ? AppColors.surface0 : AppColors.textSecondary,
                fontWeight: isToday || isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _MiniDot(color: isVeg ? AppColors.vegGreen : AppColors.nonVegBrown),
                if (isEatingOut) ...[
                  const SizedBox(width: 2),
                  _MiniDot(color: AppColors.turmeric400),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniDot extends StatelessWidget {
  final Color color;
  const _MiniDot({required this.color});

  @override
  Widget build(BuildContext context) => Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

class _ToggleChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool isActive;
  final VoidCallback onTap;

  const _ToggleChip({
    required this.label,
    required this.color,
    this.isActive = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? color.withValues(alpha: 0.1) : AppColors.surface100,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isActive ? color : AppColors.surface300,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.labelSm.copyWith(
            color: isActive ? color : AppColors.textTertiary,
          ),
        ),
      ),
    );
  }
}

class _MealSlotCard extends StatefulWidget {
  final _MealSlot slot;
  const _MealSlotCard({required this.slot});

  @override
  State<_MealSlotCard> createState() => _MealSlotCardState();
}

class _MealSlotCardState extends State<_MealSlotCard> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface100,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surface300, width: 0.5),
      ),
      child: Column(
        children: [
          // Header
          GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _expanded = !_expanded);
            },
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Text(widget.slot.icon, style: const TextStyle(fontSize: 18)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.slot.label,
                          style: AppTypography.labelMd.copyWith(color: AppColors.textPrimary)),
                        Text(
                          widget.slot.time,
                          style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.neon500.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${widget.slot.totalKcal} kcal',
                      style: AppTypography.labelSm.copyWith(color: AppColors.neon500),
                    ),
                  ),
                  const SizedBox(width: 4),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(Icons.keyboard_arrow_down_rounded,
                        color: AppColors.textTertiary, size: 20),
                  ),
                ],
              ),
            ),
          ),
          // Items
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 220),
            crossFadeState:
                _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            firstChild: const SizedBox.shrink(),
            secondChild: Column(
              children: [
                Divider(height: 1, color: AppColors.surface300),
                for (int i = 0; i < widget.slot.items.length; i++)
                  _FoodItemRow(
                    item: widget.slot.items[i],
                    isLast: i == widget.slot.items.length - 1,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FoodItemRow extends StatelessWidget {
  final _FoodItem item;
  final bool isLast;

  const _FoodItemRow({required this.item, required this.isLast});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.surface200,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(item.emoji, style: const TextStyle(fontSize: 18)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.name,
                      style: AppTypography.labelMd.copyWith(color: AppColors.textPrimary)),
                    if (item.portion.isNotEmpty)
                      Text(
                        item.portion,
                        style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary),
                      ),
                  ],
                ),
              ),
              Text(
                '${item.kcal} kcal',
                style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        if (!isLast)
          const Divider(height: 1, indent: 60, color: AppColors.neutral100),
      ],
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final String emoji;
  final String text;
  const _FeatureRow({required this.emoji, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(emoji, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
          ),
        ),
      ],
    );
  }
}

