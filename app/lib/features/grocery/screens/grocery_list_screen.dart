import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../models/grocery_item.dart';

// ── Ingredient database ───────────────────────────────────────────────────────
// Quantities represent base amounts for 7 days, 1 person.
// These are derived from the meal_plan_screen veg + non-veg plans.

List<GroceryItem> _buildDatabase({required bool includeNonVeg}) {
  final all = [
    // Grains & Flours
    GroceryItem(name: 'Whole wheat flour (atta)', category: GroceryCategory.grains, unit: 'kg', qtyPerPersonPerWeek: 1.0),
    GroceryItem(name: 'Rice (basmati)', category: GroceryCategory.grains, unit: 'kg', qtyPerPersonPerWeek: 0.75),
    GroceryItem(name: 'Poha (flattened rice)', category: GroceryCategory.grains, unit: 'g', qtyPerPersonPerWeek: 300),
    GroceryItem(name: 'Semolina (sooji/rava)', category: GroceryCategory.grains, unit: 'g', qtyPerPersonPerWeek: 200),
    GroceryItem(name: 'Besan (gram flour)', category: GroceryCategory.grains, unit: 'g', qtyPerPersonPerWeek: 300),
    GroceryItem(name: 'Idli rice / idli batter', category: GroceryCategory.grains, unit: 'g', qtyPerPersonPerWeek: 400),

    // Dal & Legumes
    GroceryItem(name: 'Arhar / Toor dal', category: GroceryCategory.dal, unit: 'g', qtyPerPersonPerWeek: 400),
    GroceryItem(name: 'Moong dal', category: GroceryCategory.dal, unit: 'g', qtyPerPersonPerWeek: 300),
    GroceryItem(name: 'Chana dal', category: GroceryCategory.dal, unit: 'g', qtyPerPersonPerWeek: 200),
    GroceryItem(name: 'Rajma (kidney beans)', category: GroceryCategory.dal, unit: 'g', qtyPerPersonPerWeek: 300),
    GroceryItem(name: 'Chole (chickpeas)', category: GroceryCategory.dal, unit: 'g', qtyPerPersonPerWeek: 250),
    GroceryItem(name: 'Dal Makhani lentils (sabut urad)', category: GroceryCategory.dal, unit: 'g', qtyPerPersonPerWeek: 150),
    GroceryItem(name: 'Roasted chana', category: GroceryCategory.dal, unit: 'g', qtyPerPersonPerWeek: 150),
    GroceryItem(name: 'Sambar powder + sambar base', category: GroceryCategory.dal, unit: 'g', qtyPerPersonPerWeek: 100),

    // Vegetables
    GroceryItem(name: 'Onions', category: GroceryCategory.vegetables, unit: 'kg', qtyPerPersonPerWeek: 1.0),
    GroceryItem(name: 'Tomatoes', category: GroceryCategory.vegetables, unit: 'kg', qtyPerPersonPerWeek: 0.75),
    GroceryItem(name: 'Potatoes (aloo)', category: GroceryCategory.vegetables, unit: 'kg', qtyPerPersonPerWeek: 0.75),
    GroceryItem(name: 'Spinach (palak)', category: GroceryCategory.vegetables, unit: 'bunch', qtyPerPersonPerWeek: 1),
    GroceryItem(name: 'Cauliflower (gobi)', category: GroceryCategory.vegetables, unit: 'head', qtyPerPersonPerWeek: 1),
    GroceryItem(name: 'Okra / Bhindi', category: GroceryCategory.vegetables, unit: 'g', qtyPerPersonPerWeek: 300),
    GroceryItem(name: 'Brinjal (baingan)', category: GroceryCategory.vegetables, unit: 'pieces', qtyPerPersonPerWeek: 2),
    GroceryItem(name: 'Green chillies', category: GroceryCategory.vegetables, unit: 'g', qtyPerPersonPerWeek: 50),
    GroceryItem(name: 'Ginger', category: GroceryCategory.vegetables, unit: 'g', qtyPerPersonPerWeek: 100),
    GroceryItem(name: 'Garlic', category: GroceryCategory.vegetables, unit: 'g', qtyPerPersonPerWeek: 50),
    GroceryItem(name: 'Cucumber (kheera)', category: GroceryCategory.vegetables, unit: 'pieces', qtyPerPersonPerWeek: 3),
    GroceryItem(name: 'Mixed salad greens / lettuce', category: GroceryCategory.vegetables, unit: 'bunch', qtyPerPersonPerWeek: 1),
    GroceryItem(name: 'Karela (bitter gourd)', category: GroceryCategory.vegetables, unit: 'g', qtyPerPersonPerWeek: 200),

    // Dairy
    GroceryItem(name: 'Milk (full fat)', category: GroceryCategory.dairy, unit: 'L', qtyPerPersonPerWeek: 3.5),
    GroceryItem(name: 'Curd / Dahi', category: GroceryCategory.dairy, unit: 'g', qtyPerPersonPerWeek: 700),
    GroceryItem(name: 'Paneer', category: GroceryCategory.dairy, unit: 'g', qtyPerPersonPerWeek: 400),
    GroceryItem(name: 'Ghee', category: GroceryCategory.dairy, unit: 'g', qtyPerPersonPerWeek: 100),
    GroceryItem(name: 'Butter', category: GroceryCategory.dairy, unit: 'g', qtyPerPersonPerWeek: 50),
    GroceryItem(name: 'Lassi / Chaas base', category: GroceryCategory.dairy, unit: 'L', qtyPerPersonPerWeek: 0.5),

    // Protein (non-veg)
    GroceryItem(name: 'Chicken (curry cut)', category: GroceryCategory.protein, unit: 'g', qtyPerPersonPerWeek: 400, nonVegOnly: true),
    GroceryItem(name: 'Fish (as preferred)', category: GroceryCategory.protein, unit: 'g', qtyPerPersonPerWeek: 300, nonVegOnly: true),
    GroceryItem(name: 'Eggs', category: GroceryCategory.protein, unit: 'pieces', qtyPerPersonPerWeek: 10, nonVegOnly: true),

    // Fruits
    GroceryItem(name: 'Bananas', category: GroceryCategory.fruits, unit: 'pieces', qtyPerPersonPerWeek: 6),
    GroceryItem(name: 'Apples', category: GroceryCategory.fruits, unit: 'pieces', qtyPerPersonPerWeek: 4),
    GroceryItem(name: 'Oranges', category: GroceryCategory.fruits, unit: 'pieces', qtyPerPersonPerWeek: 3),
    GroceryItem(name: 'Seasonal mixed fruit', category: GroceryCategory.fruits, unit: 'kg', qtyPerPersonPerWeek: 0.5),
    GroceryItem(name: 'Pomegranate (anar)', category: GroceryCategory.fruits, unit: 'pieces', qtyPerPersonPerWeek: 2),
    GroceryItem(name: 'Grapes', category: GroceryCategory.fruits, unit: 'g', qtyPerPersonPerWeek: 300),
    GroceryItem(name: 'Coconut water (tender coconut)', category: GroceryCategory.fruits, unit: 'pieces', qtyPerPersonPerWeek: 2),

    // Spices & Condiments
    GroceryItem(name: 'Mustard seeds (rai)', category: GroceryCategory.spices, unit: 'g', qtyPerPersonPerWeek: 50),
    GroceryItem(name: 'Cumin seeds (jeera)', category: GroceryCategory.spices, unit: 'g', qtyPerPersonPerWeek: 50),
    GroceryItem(name: 'Turmeric (haldi)', category: GroceryCategory.spices, unit: 'g', qtyPerPersonPerWeek: 30),
    GroceryItem(name: 'Red chilli powder', category: GroceryCategory.spices, unit: 'g', qtyPerPersonPerWeek: 30),
    GroceryItem(name: 'Coriander powder (dhania)', category: GroceryCategory.spices, unit: 'g', qtyPerPersonPerWeek: 50),
    GroceryItem(name: 'Garam masala', category: GroceryCategory.spices, unit: 'g', qtyPerPersonPerWeek: 20),
    GroceryItem(name: 'Asafoetida (hing)', category: GroceryCategory.spices, unit: 'g', qtyPerPersonPerWeek: 10),
    GroceryItem(name: 'Dried mango powder (amchur)', category: GroceryCategory.spices, unit: 'g', qtyPerPersonPerWeek: 20),
    GroceryItem(name: 'Tea leaves (chai patti)', category: GroceryCategory.spices, unit: 'g', qtyPerPersonPerWeek: 50),
    GroceryItem(name: 'Fresh coriander (dhaniya patta)', category: GroceryCategory.spices, unit: 'bunch', qtyPerPersonPerWeek: 2),
    GroceryItem(name: 'Lemon / Nimbu', category: GroceryCategory.spices, unit: 'pieces', qtyPerPersonPerWeek: 6),
    GroceryItem(name: 'Pickle (achar)', category: GroceryCategory.spices, unit: 'g', qtyPerPersonPerWeek: 100),

    // Snacks & extras
    GroceryItem(name: 'Makhana (fox nuts)', category: GroceryCategory.grains, unit: 'g', qtyPerPersonPerWeek: 150),
    GroceryItem(name: 'Almonds', category: GroceryCategory.protein, unit: 'g', qtyPerPersonPerWeek: 100),
    GroceryItem(name: 'Walnuts', category: GroceryCategory.protein, unit: 'g', qtyPerPersonPerWeek: 80),
    GroceryItem(name: 'Cashews', category: GroceryCategory.protein, unit: 'g', qtyPerPersonPerWeek: 80),
    GroceryItem(name: 'Groundnuts / Moongphali', category: GroceryCategory.protein, unit: 'g', qtyPerPersonPerWeek: 100),

    // Oils
    GroceryItem(name: 'Mustard oil / refined oil', category: GroceryCategory.oils, unit: 'ml', qtyPerPersonPerWeek: 400),
    GroceryItem(name: 'Coconut oil', category: GroceryCategory.oils, unit: 'ml', qtyPerPersonPerWeek: 100),
  ];

  if (!includeNonVeg) {
    return all.where((item) => !item.nonVegOnly).toList();
  }
  return all;
}

// ── Provider ──────────────────────────────────────────────────────────────────

class _GroceryListState {
  final bool generated;
  final bool isVeg;
  final int servings;
  final List<GroceryItem> items;

  const _GroceryListState({
    this.generated = false,
    this.isVeg = true,
    this.servings = 1,
    this.items = const [],
  });

  _GroceryListState copyWith({
    bool? generated,
    bool? isVeg,
    int? servings,
    List<GroceryItem>? items,
  }) =>
      _GroceryListState(
        generated: generated ?? this.generated,
        isVeg: isVeg ?? this.isVeg,
        servings: servings ?? this.servings,
        items: items ?? this.items,
      );
}

class _GroceryListNotifier extends StateNotifier<_GroceryListState> {
  _GroceryListNotifier() : super(const _GroceryListState());

  void setVeg(bool isVeg) => state = state.copyWith(isVeg: isVeg);

  void setServings(int count) => state = state.copyWith(servings: count.clamp(1, 10));

  void generate() {
    final base = _buildDatabase(includeNonVeg: !state.isVeg);
    // Scale quantities by servings, create fresh copies
    final scaled = base
        .map((item) => GroceryItem(
              name: item.name,
              category: item.category,
              unit: item.unit,
              qtyPerPersonPerWeek: item.qtyPerPersonPerWeek * state.servings,
              nonVegOnly: item.nonVegOnly,
              isChecked: false,
            ))
        .toList();
    // Sort by category then name
    scaled.sort((a, b) {
      final catCompare = a.category.sortOrder.compareTo(b.category.sortOrder);
      if (catCompare != 0) return catCompare;
      return a.name.compareTo(b.name);
    });
    state = state.copyWith(generated: true, items: scaled);
  }

  void toggleItem(int index) {
    final newItems = [...state.items];
    final old = newItems[index];
    newItems[index] = GroceryItem(
      name: old.name,
      category: old.category,
      unit: old.unit,
      qtyPerPersonPerWeek: old.qtyPerPersonPerWeek,
      nonVegOnly: old.nonVegOnly,
      isChecked: !old.isChecked,
    );
    state = state.copyWith(items: newItems);
  }

  void clearChecked() {
    final newItems = state.items
        .map((item) => GroceryItem(
              name: item.name,
              category: item.category,
              unit: item.unit,
              qtyPerPersonPerWeek: item.qtyPerPersonPerWeek,
              nonVegOnly: item.nonVegOnly,
              isChecked: false,
            ))
        .toList();
    state = state.copyWith(items: newItems);
  }

  void reset() => state = const _GroceryListState();
}

final _groceryListProvider =
    StateNotifierProvider.autoDispose<_GroceryListNotifier, _GroceryListState>(
  (_) => _GroceryListNotifier(),
);

// ── Screen ────────────────────────────────────────────────────────────────────

class GroceryListScreen extends ConsumerWidget {
  const GroceryListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(_groceryListProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _GroceryAppBar(state: state),
      body: state.generated ? _GeneratedList(state: state) : _GeneratorSetup(state: state),
      floatingActionButton: state.generated
          ? _ShareFab(items: state.items, servings: state.servings)
          : null,
    );
  }
}

// ── App Bar ───────────────────────────────────────────────────────────────────

class _GroceryAppBar extends ConsumerWidget implements PreferredSizeWidget {
  final _GroceryListState state;
  const _GroceryAppBar({required this.state});

  @override
  Size get preferredSize {
    final hasChecked = state.items.any((i) => i.isChecked);
    return Size.fromHeight(state.generated && hasChecked ? 108 : 60);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasChecked = state.items.any((i) => i.isChecked);
    final checkedCount = state.items.where((i) => i.isChecked).length;

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: state.generated
          ? IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
              onPressed: () => ref.read(_groceryListProvider.notifier).reset(),
            )
          : null,
      title: Row(
        children: [
          Text('\u{1F6D2} Grocery List', style: AppTypography.headingMd),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.saffron100,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'For 7 days',
              style: AppTypography.labelSm.copyWith(color: AppColors.saffron600),
            ),
          ),
        ],
      ),
      bottom: state.generated && hasChecked
          ? PreferredSize(
              preferredSize: const Size.fromHeight(48),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: AppColors.neutral100)),
                  color: Colors.white,
                ),
                child: Row(
                  children: [
                    Text(
                      '$checkedCount item${checkedCount == 1 ? '' : 's'} in cart',
                      style: AppTypography.bodySm.copyWith(color: AppColors.leaf600),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        ref.read(_groceryListProvider.notifier).clearChecked();
                      },
                      child: Text(
                        'Clear checked',
                        style: AppTypography.labelSm.copyWith(color: AppColors.saffron600),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : const PreferredSize(
              preferredSize: Size.fromHeight(1),
              child: Divider(height: 1, color: AppColors.neutral100),
            ),
    );
  }
}

// ── Generator Setup ───────────────────────────────────────────────────────────

class _GeneratorSetup extends ConsumerWidget {
  final _GroceryListState state;
  const _GeneratorSetup({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(_groceryListProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hero card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.warmGradient,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.saffron200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('\u{1F4CB} Generate from your meal plan',
                    style: AppTypography.headingMd),
                const SizedBox(height: 6),
                Text(
                  'Based on your 7-day plan for ${state.servings} ${state.servings == 1 ? 'person' : 'people'}',
                  style: AppTypography.bodyMd.copyWith(color: AppColors.neutral600),
                ),
                const SizedBox(height: 20),

                // Veg / Non-veg toggle
                Text('Diet type', style: AppTypography.labelMd.copyWith(color: AppColors.neutral500)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _ToggleChip(
                      label: '\u{1F7E2} Vegetarian',
                      isSelected: state.isVeg,
                      onTap: () => notifier.setVeg(true),
                    ),
                    const SizedBox(width: 10),
                    _ToggleChip(
                      label: '\u{1F357} Non-veg',
                      isSelected: !state.isVeg,
                      onTap: () => notifier.setVeg(false),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Servings stepper
                Text('Servings (people)', style: AppTypography.labelMd.copyWith(color: AppColors.neutral500)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _StepperBtn(
                      icon: Icons.remove_rounded,
                      onTap: state.servings > 1 ? () => notifier.setServings(state.servings - 1) : null,
                    ),
                    const SizedBox(width: 20),
                    Text(
                      '${state.servings}',
                      style: AppTypography.numericMd,
                    ),
                    const SizedBox(width: 20),
                    _StepperBtn(
                      icon: Icons.add_rounded,
                      onTap: state.servings < 10 ? () => notifier.setServings(state.servings + 1) : null,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      state.servings == 1 ? 'person' : 'people',
                      style: AppTypography.bodyMd.copyWith(color: AppColors.neutral500),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Generate button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      notifier.generate();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.saffron500,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                      elevation: 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.shopping_cart_rounded, size: 20),
                        const SizedBox(width: 8),
                        Text('Generate List', style: AppTypography.labelLg.copyWith(color: Colors.white)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Preview section
          Text('What to expect', style: AppTypography.headingMd),
          const SizedBox(height: 12),
          ...[
            '\u{1F33E} Grains, flours & rice quantities',
            '\u{1FAD8} All dal & legumes for the week',
            '\u{1F96C} Fresh vegetables per day',
            '\u{1F95B} Dairy essentials',
            '\u{1F34E} Seasonal fruits',
            '\u{1F336}\uFE0F Spices & pantry staples',
            if (!state.isVeg) '\u{1F357} Chicken, fish & eggs (non-veg)',
          ].map((line) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.saffron500,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(line, style: AppTypography.bodyMd),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

// ── Generated List ────────────────────────────────────────────────────────────

class _GeneratedList extends ConsumerWidget {
  final _GroceryListState state;
  const _GeneratedList({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Group items by category, unchecked first
    final grouped = <GroceryCategory, List<MapEntry<int, GroceryItem>>>{};
    for (var i = 0; i < state.items.length; i++) {
      final item = state.items[i];
      grouped.putIfAbsent(item.category, () => []).add(MapEntry(i, item));
    }
    // Sort each group: unchecked first
    for (final key in grouped.keys) {
      grouped[key]!.sort((a, b) {
        if (a.value.isChecked == b.value.isChecked) return 0;
        return a.value.isChecked ? 1 : -1;
      });
    }

    final categories = grouped.keys.toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 100),
      itemCount: categories.length,
      itemBuilder: (context, i) {
        final cat = categories[i];
        final entries = grouped[cat]!;
        return _CategorySection(
          category: cat,
          entries: entries,
          servings: state.servings,
          onToggle: (index) {
            HapticFeedback.selectionClick();
            ref.read(_groceryListProvider.notifier).toggleItem(index);
          },
        );
      },
    );
  }
}

class _CategorySection extends StatefulWidget {
  final GroceryCategory category;
  final List<MapEntry<int, GroceryItem>> entries;
  final int servings;
  final void Function(int) onToggle;

  const _CategorySection({
    required this.category,
    required this.entries,
    required this.servings,
    required this.onToggle,
  });

  @override
  State<_CategorySection> createState() => _CategorySectionState();
}

class _CategorySectionState extends State<_CategorySection> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category header
        GestureDetector(
          onTap: () => setState(() => _expanded = !_expanded),
          behavior: HitTestBehavior.opaque,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            color: AppColors.neutral50,
            child: Row(
              children: [
                Text(
                  widget.category.displayName,
                  style: AppTypography.labelLg.copyWith(color: AppColors.neutral800),
                ),
                const Spacer(),
                Text(
                  '${widget.entries.length} items',
                  style: AppTypography.bodySm,
                ),
                const SizedBox(width: 8),
                Icon(
                  _expanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                  size: 20,
                  color: AppColors.neutral400,
                ),
              ],
            ),
          ),
        ),
        if (_expanded)
          ...widget.entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final qty = item.qtyPerPersonPerWeek; // Already scaled by servings count
            return _GroceryRow(
              item: item,
              qty: qty,
              onToggle: () => widget.onToggle(index),
            );
          }),
        const Divider(height: 1, color: AppColors.neutral100),
      ],
    );
  }
}

class _GroceryRow extends StatelessWidget {
  final GroceryItem item;
  final double qty;
  final VoidCallback onToggle;

  const _GroceryRow({
    required this.item,
    required this.qty,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      color: item.isChecked ? AppColors.leaf50.withValues(alpha: 0.4) : Colors.white,
      child: ListTile(
        onTap: onToggle,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
        leading: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: item.isChecked ? AppColors.leaf500 : Colors.white,
            border: Border.all(
              color: item.isChecked ? AppColors.leaf500 : AppColors.neutral300,
              width: 1.5,
            ),
          ),
          child: item.isChecked
              ? const Icon(Icons.check_rounded, color: Colors.white, size: 14)
              : null,
        ),
        title: Text(
          item.name,
          style: AppTypography.bodyMd.copyWith(
            color: item.isChecked ? AppColors.neutral400 : AppColors.neutral800,
            decoration: item.isChecked ? TextDecoration.lineThrough : null,
            decorationColor: AppColors.neutral400,
          ),
        ),
        trailing: Text(
          item.formattedQty(qty),
          style: AppTypography.labelMd.copyWith(
            color: item.isChecked ? AppColors.neutral300 : AppColors.saffron600,
          ),
        ),
      ),
    );
  }
}

// ── Share FAB ─────────────────────────────────────────────────────────────────

class _ShareFab extends StatelessWidget {
  final List<GroceryItem> items;
  final int servings;
  const _ShareFab({required this.items, required this.servings});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () => _share(context),
      backgroundColor: AppColors.saffron500,
      foregroundColor: Colors.white,
      elevation: 4,
      icon: const Icon(Icons.share_rounded),
      label: Text('Share list', style: AppTypography.labelMd.copyWith(color: Colors.white)),
    );
  }

  void _share(BuildContext context) {
    final buffer = StringBuffer();
    buffer.writeln('\u{1F6D2} Thali Grocery List — 7 days, $servings ${servings == 1 ? 'person' : 'people'}');
    buffer.writeln('');

    final grouped = <GroceryCategory, List<GroceryItem>>{};
    for (final item in items) {
      grouped.putIfAbsent(item.category, () => []).add(item);
    }

    final categories = grouped.keys.toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    for (final cat in categories) {
      buffer.writeln(cat.displayName);
      for (final item in grouped[cat]!) {
        final check = item.isChecked ? '\u2705' : '\u2610';
        buffer.writeln('  $check ${item.name} — ${item.formattedQty(item.qtyPerPersonPerWeek)}');
      }
      buffer.writeln('');
    }

    buffer.writeln('Generated by Thali app');
    Share.share(buffer.toString(), subject: 'My 7-day Grocery List from Thali');
  }
}

// ── Helper widgets ────────────────────────────────────────────────────────────

class _ToggleChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  const _ToggleChip({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.saffron500 : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isSelected ? AppColors.saffron500 : AppColors.neutral200,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.labelMd.copyWith(
            color: isSelected ? Colors.white : AppColors.neutral700,
          ),
        ),
      ),
    );
  }
}

class _StepperBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _StepperBtn({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap?.call();
      },
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: onTap == null ? AppColors.neutral100 : AppColors.saffron50,
          border: Border.all(
            color: onTap == null ? AppColors.neutral200 : AppColors.saffron300,
          ),
        ),
        child: Icon(
          icon,
          size: 18,
          color: onTap == null ? AppColors.neutral300 : AppColors.saffron500,
        ),
      ),
    );
  }
}
