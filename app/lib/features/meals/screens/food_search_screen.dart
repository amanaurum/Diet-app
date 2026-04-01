import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/env.dart';
import '../../auth/providers/auth_provider.dart';
import '../../home/providers/home_provider.dart';
import '../models/food_item.dart';
import '../data/dish_compositions.dart';
import '../data/local_foods_db.dart';
import '../../../shared/widgets/celebration_overlay.dart';
import '../../../shared/widgets/success_sheet.dart';

// ── SharedPreferences keys ────────────────────────────────────────────────────

const _kRecentFoods    = 'recent_foods';
const _kFavoriteFoods  = 'favorite_foods';
const _kMaxRecent      = 10;

// ── Simple DTO stored in prefs (id, name, calories, unit, protein, carbs, fat)

class _SavedFood {
  final String id;
  final String name;
  final int calories;
  final String unit;
  final double protein;
  final double carbs;
  final double fat;

  const _SavedFood({
    required this.id,
    required this.name,
    required this.calories,
    required this.unit,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  factory _SavedFood.fromFoodItem(FoodItem f) => _SavedFood(
        id: f.id,
        name: f.name,
        calories: f.caloriesPerServing('home_cooked').round(),
        unit: f.standardServingUnit,
        protein: f.proteinPer100g,
        carbs: f.carbsPer100g,
        fat: f.fatPer100g,
      );

  factory _SavedFood.fromJson(Map<String, dynamic> j) => _SavedFood(
        id: j['id'] as String,
        name: j['name'] as String,
        calories: (j['calories'] as num).toInt(),
        unit: j['unit'] as String,
        protein: (j['protein'] as num).toDouble(),
        carbs: (j['carbs'] as num).toDouble(),
        fat: (j['fat'] as num).toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'calories': calories,
        'unit': unit,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
      };
}

// ── Prefs helpers ─────────────────────────────────────────────────────────────

Future<List<_SavedFood>> _loadSavedFoods(String key) async {
  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getStringList(key) ?? [];
  return raw.map((s) => _SavedFood.fromJson(jsonDecode(s) as Map<String, dynamic>)).toList();
}

Future<void> _saveFoodsList(String key, List<_SavedFood> list) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setStringList(key, list.map((f) => jsonEncode(f.toJson())).toList());
}

Future<void> _addToRecent(FoodItem food) async {
  final list = await _loadSavedFoods(_kRecentFoods);
  final entry = _SavedFood.fromFoodItem(food);
  // Remove duplicate by id, then prepend
  final deduped = [entry, ...list.where((f) => f.id != food.id)];
  await _saveFoodsList(_kRecentFoods, deduped.take(_kMaxRecent).toList());
}

Future<void> _toggleFavorite(FoodItem food) async {
  final list = await _loadSavedFoods(_kFavoriteFoods);
  final already = list.any((f) => f.id == food.id);
  final updated = already
      ? list.where((f) => f.id != food.id).toList()
      : [_SavedFood.fromFoodItem(food), ...list];
  await _saveFoodsList(_kFavoriteFoods, updated);
}

// ── Category helpers ──────────────────────────────────────────────────────────

const _kAllCategory = 'all';

const _categoryChips = <(String, String)>[
  (_kAllCategory,  'All'),
  ('grain',        '🍚 Grains'),
  ('vegetable',    '🥗 Vegetables'),
  ('dal',          '🫘 Dal'),
  ('dairy',        '🥛 Dairy'),
  ('meat',         '🍗 Protein'),
  ('fruit',        '🍎 Fruits'),
  ('spice',        '🌶️ Spices'),
];

/// Maps a food name to one of the category keys used in [_categoryChips].
/// Falls back to the food's own [FoodItem.category] field.
String _categorize(FoodItem food) {
  final key = food.category.toLowerCase();
  // dal / lentil
  if (key == 'dal' || key == 'lentil') return 'dal';
  // vegetable / sabzi
  if (key == 'sabzi' || key == 'vegetable') return 'vegetable';
  // fruit
  if (key == 'fruit') return 'fruit';
  // dairy
  if (key == 'dairy') return 'dairy';
  // grain / bread / rice / cereal
  if (key == 'grain' || key == 'bread' || key == 'cereal' || key == 'rice') return 'grain';
  // protein / meat / poultry / egg
  if (key == 'meat' || key == 'poultry' || key == 'egg' || key == 'protein' ||
      key == 'seafood' || key == 'fish') {
    return 'meat';
  }
  // spice / condiment
  if (key == 'spice' || key == 'condiment' || key == 'herb') return 'spice';

  // Keyword scan on the food name for anything the category field misses
  final name = food.name.toLowerCase();
  if (RegExp(r'\b(dal|lentil|chana|rajma|moong|masoor|toor|urad)\b').hasMatch(name)) return 'dal';
  if (RegExp(r'\b(vegetable|sabzi|aloo|gobi|palak|bhindi|brinjal|spinach|carrot|peas|beans)\b').hasMatch(name)) return 'vegetable';
  if (RegExp(r'\b(milk|curd|paneer|dahi|lassi|cream|cheese|yogurt|ghee|butter)\b').hasMatch(name)) return 'dairy';
  if (RegExp(r'\b(chicken|fish|egg|mutton|prawn|shrimp|tuna|salmon|meat|turkey)\b').hasMatch(name)) return 'meat';
  if (RegExp(r'\b(apple|banana|mango|orange|grapes|strawberry|watermelon|papaya|pear|guava|fruit)\b').hasMatch(name)) return 'fruit';
  if (RegExp(r'\b(rice|roti|bread|chapati|paratha|naan|poha|oats|wheat|barley|millet|grain|dosa|idli)\b').hasMatch(name)) return 'grain';
  if (RegExp(r'\b(turmeric|cumin|coriander|pepper|chilli|spice|masala|garam|cardamom|clove|cinnamon)\b').hasMatch(name)) return 'spice';
  return key; // fall through to native category
}

// ── Providers ─────────────────────────────────────────────────────────────────

/// Search query (debounced externally via onChanged).
final _searchQueryProvider = StateProvider<String>((ref) => '');

/// Active category filter chip.
final _categoryProvider = StateProvider<String>((ref) => _kAllCategory);

/// Favorites state — a Set of food IDs that are currently favorited.
/// Loads once from prefs; toggled in UI and persisted immediately.
final _favoritesProvider = StateNotifierProvider<_FavoritesNotifier, Set<String>>(
  (ref) => _FavoritesNotifier(),
);

class _FavoritesNotifier extends StateNotifier<Set<String>> {
  _FavoritesNotifier() : super({}) {
    _loadFromPrefs();
  }

  Future<void> _loadFromPrefs() async {
    final list = await _loadSavedFoods(_kFavoriteFoods);
    state = list.map((f) => f.id).toSet();
  }

  Future<void> toggle(FoodItem food) async {
    await _toggleFavorite(food);
    final already = state.contains(food.id);
    if (already) {
      final next = Set<String>.from(state);
      next.remove(food.id);
      state = next;
    } else {
      state = Set<String>.from(state)..add(food.id);
    }
  }
}

/// Saved recent foods — loaded from prefs.
final _recentFoodsProvider = FutureProvider.autoDispose<List<_SavedFood>>((ref) async {
  return _loadSavedFoods(_kRecentFoods);
});

/// Saved favorite foods — loaded from prefs (full DTO for display when query is empty).
final _favoriteFoodsProvider = FutureProvider.autoDispose<List<_SavedFood>>((ref) async {
  return _loadSavedFoods(_kFavoriteFoods);
});

/// Combined search: local DB first, then Supabase cloud DB.
/// Local DB always works offline; cloud DB may have additional entries.
final _searchResultsProvider = FutureProvider.autoDispose<List<FoodItem>>((ref) async {
  final query = ref.watch(_searchQueryProvider);
  if (query.isEmpty) return [];

  // 1. Local built-in foods (instant, offline)
  final localResults = LocalFoodsDb.search(query);

  // 2. Supabase cloud foods (additional entries from IFCT seed)
  List<FoodItem> cloudResults = [];
  try {
    final supabase = ref.watch(supabaseProvider);
    final results = await supabase
        .from('food_items')
        .select()
        .ilike('name', '%$query%')
        .limit(20);
    cloudResults = (results as List)
        .map((r) => FoodItem.fromJson(r as Map<String, dynamic>))
        .toList();
  } catch (_) {
    // Cloud unavailable — local results are sufficient
  }

  // Merge: cloud results first (more authoritative), then local if not duplicate
  final seen = <String>{};
  final merged = <FoodItem>[];
  for (final f in [...cloudResults, ...localResults]) {
    final key = f.name.toLowerCase();
    if (seen.add(key)) merged.add(f);
  }
  return merged;
});

/// Synchronous composite dish lookup — no async needed, all data is local.
final _compositeResultsProvider = Provider.autoDispose<List<CompositeDish>>((ref) {
  final query = ref.watch(_searchQueryProvider);
  return DishCompositions.search(query);
});

class FoodSearchScreen extends ConsumerStatefulWidget {
  final String mealType;
  const FoodSearchScreen({super.key, required this.mealType});

  @override
  ConsumerState<FoodSearchScreen> createState() => _FoodSearchScreenState();
}

class _FoodSearchScreenState extends ConsumerState<FoodSearchScreen> {
  final _searchCtrl = TextEditingController();
  bool _isPhotoScanning = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  /// Pick a photo from the camera or gallery, send to /scan/base64,
  /// then match the result name against LocalFoodsDb.findByAiName().
  Future<void> _scanFoodFromPhoto(ImageSource source) async {
    HapticFeedback.mediumImpact();
    final picker = ImagePicker();
    final XFile? picked = await picker.pickImage(
      source: source,
      maxWidth: 1200,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;

    setState(() => _isPhotoScanning = true);

    try {
      final bytes = await File(picked.path).readAsBytes();
      final b64 = base64Encode(bytes);

      final supabase = ref.read(supabaseProvider);
      final token = supabase.auth.currentSession?.accessToken ?? '';

      final dio = Dio(BaseOptions(
        baseUrl: Env.backendUrl,
        headers: {'Authorization': 'Bearer $token'},
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 20),
      ));

      final response = await dio.post('/scan/base64', data: {'image_base64': b64});
      final data = response.data as Map<String, dynamic>?;
      final aiName = (data?['food_name'] as String?) ?? '';

      if (aiName.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not identify food from photo. Try a clearer image.')),
          );
        }
        return;
      }

      // Try to match against local DB first
      final matched = LocalFoodsDb.findByAiName(aiName);

      if (!mounted) return;

      if (matched != null) {
        // Found in local DB — show it directly in search results
        _searchCtrl.text = matched.name;
        ref.read(_searchQueryProvider.notifier).state = matched.name;
        ref.read(_categoryProvider.notifier).state = _kAllCategory;
      } else {
        // Not in local DB — populate search field with AI name so cloud search can find it
        _searchCtrl.text = aiName;
        ref.read(_searchQueryProvider.notifier).state = aiName;
        ref.read(_categoryProvider.notifier).state = _kAllCategory;
      }
    } on DioException catch (e) {
      if (mounted) {
        final msg = e.response?.data?['detail'] ?? 'Photo scan failed. Check connection.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg.toString())),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Photo scan failed. Try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isPhotoScanning = false);
    }
  }

  void _showPhotoSourceSheet() {
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface100,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 36, height: 4,
              decoration: BoxDecoration(
                color: AppColors.surface300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text('Search by Photo', style: AppTypography.headingMd.copyWith(color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded, color: AppColors.neon500),
              title: Text('Take Photo', style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
              onTap: () {
                Navigator.pop(context);
                _scanFoodFromPhoto(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded, color: AppColors.neon500),
              title: Text('Choose from Gallery', style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
              onTap: () {
                Navigator.pop(context);
                _scanFoodFromPhoto(ImageSource.gallery);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resultsAsync    = ref.watch(_searchResultsProvider);
    final compositeDishes = ref.watch(_compositeResultsProvider);
    final activeCategory  = ref.watch(_categoryProvider);

    return Scaffold(
      backgroundColor: AppColors.surface0,
      appBar: AppBar(
        backgroundColor: AppColors.surface0,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: TextField(
          controller: _searchCtrl,
          autofocus: true,
          style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Search food (e.g. pav bhaji, idli, dal...)',
            hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.textTertiary),
            border: InputBorder.none,
          ),
          onChanged: (v) {
            ref.read(_searchQueryProvider.notifier).state = v.trim();
            // Reset category when user starts a new search
            ref.read(_categoryProvider.notifier).state = _kAllCategory;
          },
        ),
        actions: [
          if (_isPhotoScanning)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: 20, height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.neon500),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.camera_alt_rounded, color: AppColors.neon500),
              tooltip: 'Search by photo',
              onPressed: _showPhotoSourceSheet,
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(49),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Divider(height: 1, color: AppColors.surface300),
              // ── Category chips ─────────────────────────────────────────
              SizedBox(
                height: 48,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: _categoryChips.length,
                  itemBuilder: (_, i) {
                    final (value, label) = _categoryChips[i];
                    final isActive = activeCategory == value;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          ref.read(_categoryProvider.notifier).state = value;
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: isActive
                                ? AppColors.neon500.withValues(alpha: 0.12)
                                : AppColors.surface100,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: isActive ? AppColors.neon500 : AppColors.surface300,
                              width: isActive ? 1.5 : 0.5,
                            ),
                          ),
                          child: Text(
                            label,
                            style: AppTypography.labelSm.copyWith(
                              color: isActive ? AppColors.neon500 : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      body: resultsAsync.when(
        data: (foods) {
          final hasQuery   = _searchCtrl.text.isNotEmpty;

          // Apply category filter to regular foods
          final filteredFoods = activeCategory == _kAllCategory
              ? foods
              : foods.where((f) => _categorize(f) == activeCategory).toList();

          final hasResults = filteredFoods.isNotEmpty || compositeDishes.isNotEmpty;

          if (!hasQuery) {
            return _SearchHintsWithHistory(
              onSearch: (q) {
                _searchCtrl.text = q;
                ref.read(_searchQueryProvider.notifier).state = q;
              },
            );
          }
          if (!hasResults) {
            return _EmptyState(query: _searchCtrl.text);
          }

          return CustomScrollView(
            slivers: [
              // ── Composite dishes (local, instant) ─────────────────────────
              if (compositeDishes.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: Row(
                      children: [
                        const Text('🍽️', style: TextStyle(fontSize: 14)),
                        const SizedBox(width: 6),
                        Text('Composite Dishes',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.neon500,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.neon500.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text('BREAKS DOWN',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.neon500, fontSize: 9,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => _CompositeDishCard(
                      dish: compositeDishes[i],
                      onTap: () => _showCompositePicker(context, ref, compositeDishes[i]),
                    ),
                    childCount: compositeDishes.length,
                  ),
                ),
                const SliverToBoxAdapter(
                  child: Divider(height: 24, indent: 20, endIndent: 20,
                    color: AppColors.surface300),
                ),
              ],

              // ── Regular food items ────────────────────────────────────────
              if (filteredFoods.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: Text('Individual foods',
                      style: AppTypography.labelSm.copyWith(color: AppColors.textTertiary),
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => _FoodRow(
                      food: filteredFoods[i],
                      onTap: () {
                        _addToRecent(filteredFoods[i]);
                        _showPortionPicker(context, ref, filteredFoods[i]);
                      },
                    ),
                    childCount: filteredFoods.length,
                  ),
                ),
              ],
            ],
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.neon500),
        ),
        error: (_, __) => Center(
          child: Text('Search failed. Try again.',
            style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
        ),
      ),
    );
  }

  void _showPortionPicker(BuildContext context, WidgetRef ref, FoodItem food) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _PortionPicker(
        food: food,
        mealType: widget.mealType,
        onLog: (quantity, style) => _logFood(context, ref, food, quantity, style),
      ),
    );
  }

  Future<void> _logFood(
    BuildContext context,
    WidgetRef ref,
    FoodItem food,
    double quantity,
    String style,
  ) async {
    HapticFeedback.lightImpact();
    final authUser = ref.read(authProvider).value;
    if (authUser == null) return;

    // Persist to recent foods list
    await _addToRecent(food);

    final nutrition = food.nutritionFor(quantity, style);
    final supabase = ref.read(supabaseProvider);
    await supabase.from('meal_logs').insert({
      'user_id':      authUser.id,
      'meal_type':    widget.mealType,
      'food_name':    food.name,
      'food_item_id': food.id,
      'quantity':     quantity,
      'unit':         food.standardServingUnit,
      'calories':     nutrition.calories.round(),
      'protein_g':    nutrition.proteinG,
      'carbs_g':      nutrition.carbsG,
      'fat_g':        nutrition.fatG,
      'fiber_g':      nutrition.fiberG,
      'cooking_style': style,
      'logged_at':    DateTime.now().toUtc().toIso8601String(),
    });
    ref.invalidate(dailySummaryProvider);
    if (context.mounted) {
      Navigator.pop(context); // close bottom sheet
      // Level 7: celebration overlay + success sheet on meal log
      CelebrationOverlay.show(context);
      await SuccessSheet.show(
        context,
        title: 'Logged! 🎯',
        subtitle: '${nutrition.calories.round()} kcal added to ${widget.mealType}',
        stats: [
          SuccessStat(label: 'Protein', value: '${nutrition.proteinG.round()}g', color: AppColors.electric500),
          SuccessStat(label: 'Carbs', value: '${nutrition.carbsG.round()}g', color: AppColors.saffron500),
          SuccessStat(label: 'Fat', value: '${nutrition.fatG.round()}g', color: AppColors.leaf500),
        ],
        showConfetti: false,
      );
      if (context.mounted) context.go(AppRoutes.home);
    }
  }

  void _showCompositePicker(BuildContext context, WidgetRef ref, CompositeDish dish) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface100,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _CompositePicker(
        dish: dish,
        mealType: widget.mealType,
        onLogAll: (quantities) => _logComposite(context, ref, dish, quantities),
      ),
    );
  }

  Future<void> _logComposite(
    BuildContext context,
    WidgetRef ref,
    CompositeDish dish,
    List<double> quantities,
  ) async {
    HapticFeedback.lightImpact();
    final authUser = ref.read(authProvider).value;
    if (authUser == null) return;

    final supabase = ref.read(supabaseProvider);
    final now = DateTime.now().toUtc().toIso8601String();

    // Batch insert — all components in one network call
    final rows = <Map<String, dynamic>>[];
    for (int i = 0; i < dish.components.length; i++) {
      final c   = dish.components[i];
      final qty = quantities[i];
      if (qty <= 0) continue;
      rows.add({
        'user_id':       authUser.id,
        'meal_type':     widget.mealType,
        'food_name':     c.name,
        'quantity':      qty,
        'unit':          c.unit,
        'calories':      (c.kcalPerUnit * qty).round(),
        'protein_g':     c.proteinG * qty,
        'carbs_g':       c.carbsG   * qty,
        'fat_g':         c.fatG     * qty,
        'fiber_g':       0.0,
        'cooking_style': 'home_cooked',
        'logged_at':     now,
        'parent_dish':   dish.name,
      });
    }
    if (rows.isNotEmpty) {
      await supabase.from('meal_logs').insert(rows);
    }
    ref.invalidate(dailySummaryProvider);
    if (context.mounted) {
      Navigator.pop(context);
      // Level 7: celebration for composite dish
      CelebrationOverlay.show(context);
      final totalKcal = rows.fold<int>(0, (sum, r) => sum + (r['calories'] as int));
      await SuccessSheet.show(
        context,
        title: '${dish.name} logged! 🍛',
        subtitle: '$totalKcal kcal · ${rows.length} components',
        showConfetti: false,
      );
      if (context.mounted) context.go(AppRoutes.home);
    }
  }
}

// ── Food Row ──────────────────────────────────────────────────────────────────

class _FoodRow extends ConsumerWidget {
  final FoodItem food;
  final VoidCallback onTap;

  const _FoodRow({required this.food, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cal = food.caloriesPerServing('home_cooked').round();
    final favorites = ref.watch(_favoritesProvider);
    final isFav = favorites.contains(food.id);

    return ListTile(
      onTap: () { HapticFeedback.selectionClick(); onTap(); },
      contentPadding: const EdgeInsets.only(left: 20, right: 8, top: 4, bottom: 4),
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: food.isVegetarian
              ? AppColors.leaf500.withValues(alpha: 0.1)
              : AppColors.neon500.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            food.isVegetarian ? '🥦' : '🍗',
            style: const TextStyle(fontSize: 22),
          ),
        ),
      ),
      title: Text(food.name, style: AppTypography.labelMd.copyWith(color: AppColors.textPrimary)),
      subtitle: Text(
        '${food.standardServingSizeG.toStringAsFixed(0)}${food.standardServingUnit} · ${food.region}',
        style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('$cal kcal', style: AppTypography.labelSm.copyWith(color: AppColors.neon500)),
              Text(
                '${food.proteinPer100g.toStringAsFixed(1)}g protein',
                style: AppTypography.bodySm.copyWith(color: AppColors.leaf500),
              ),
            ],
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              ref.read(_favoritesProvider.notifier).toggle(food);
            },
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Icon(
                isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                size: 20,
                color: isFav ? const Color(0xFFFF4D6D) : AppColors.textTertiary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Portion Picker Bottom Sheet ───────────────────────────────────────────────

class _PortionPicker extends StatefulWidget {
  final FoodItem food;
  final String mealType;
  final Function(double quantity, String style) onLog;

  const _PortionPicker({
    required this.food,
    required this.mealType,
    required this.onLog,
  });

  @override
  State<_PortionPicker> createState() => _PortionPickerState();
}

class _PortionPickerState extends State<_PortionPicker> {
  double _quantity = 1.0;
  String _style = 'home_cooked';
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    final nutrition = widget.food.nutritionFor(_quantity, _style);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 24,
        right: 24,
        top: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.surface400,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(widget.food.name, style: AppTypography.headingMd),
          const SizedBox(height: 4),
          Text(
            'per ${widget.food.standardServingSizeG.toStringAsFixed(0)}${widget.food.standardServingUnit}',
            style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary),
          ),
          const SizedBox(height: 24),
          // Quantity
          Row(
            children: [
              const Text('Quantity', style: AppTypography.labelMd),
              const Spacer(),
              _CountBtn(
                icon: Icons.remove,
                onTap: _quantity > 0.5 ? () => setState(() => _quantity -= 0.5) : null,
              ),
              const SizedBox(width: 16),
              Text(
                _quantity.toStringAsFixed(_quantity % 1 == 0 ? 0 : 1),
                style: AppTypography.numericMd.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 16),
              _CountBtn(
                icon: Icons.add,
                onTap: _quantity < 10 ? () => setState(() => _quantity += 0.5) : null,
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Style toggle
          Row(
            children: [
              _StyleChip(
                label: '🏠 Home cooked',
                isSelected: _style == 'home_cooked',
                onTap: () => setState(() => _style = 'home_cooked'),
              ),
              const SizedBox(width: 10),
              _StyleChip(
                label: '🍽️ Restaurant',
                isSelected: _style == 'restaurant',
                onTap: () => setState(() => _style = 'restaurant'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Nutrition preview
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _MiniNutrition(label: 'kcal', value: nutrition.calories.toStringAsFixed(0)),
                _MiniNutrition(label: 'protein', value: '${nutrition.proteinG.toStringAsFixed(1)}g'),
                _MiniNutrition(label: 'carbs', value: '${nutrition.carbsG.toStringAsFixed(1)}g'),
                _MiniNutrition(label: 'fat', value: '${nutrition.fatG.toStringAsFixed(1)}g'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _isSaving
                  ? null
                  : () async {
                      setState(() => _isSaving = true);
                      await widget.onLog(_quantity, _style);
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.neon500,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                elevation: 0,
              ),
              child: _isSaving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                    )
                  : Text('Add to ${widget.mealType.replaceAll("_", " ")}', style: AppTypography.labelLg),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _CountBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _CountBtn({required this.icon, this.onTap});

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
          color: onTap == null ? AppColors.surface300 : AppColors.surface100,
          shape: BoxShape.circle,
          border: Border.all(color: onTap == null ? AppColors.surface400 : AppColors.surface500),
        ),
        child: Icon(
          icon,
          color: onTap == null ? AppColors.textDisabled : AppColors.neon500,
          size: 18,
        ),
      ),
    );
  }
}

class _StyleChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _StyleChip({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.neon500.withValues(alpha: 0.1) : AppColors.surface200,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isSelected ? AppColors.neon500 : AppColors.surface400,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.labelMd.copyWith(
            color: isSelected ? AppColors.neon600 : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _MiniNutrition extends StatelessWidget {
  final String label;
  final String value;
  const _MiniNutrition({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(value, style: AppTypography.numericMd.copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
          Text(label, style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary)),
        ],
      );
}

// ── Composite Dish Card ───────────────────────────────────────────────────────

class _CompositeDishCard extends StatelessWidget {
  final CompositeDish dish;
  final VoidCallback onTap;
  const _CompositeDishCard({required this.dish, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface100,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.neon500.withValues(alpha: 0.2), width: 1),
        ),
        child: Row(
          children: [
            // Emoji icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.neon500.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(child: Text(dish.emoji, style: const TextStyle(fontSize: 22))),
            ),
            const SizedBox(width: 12),

            // Name + breakdown
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(dish.name, style: AppTypography.labelMd.copyWith(
                        color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.neon500.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(dish.isVegetarian ? '🌱 Veg' : '🍗 Non-veg',
                          style: AppTypography.labelSm.copyWith(fontSize: 9,
                            color: dish.isVegetarian ? AppColors.leaf500 : AppColors.neon500)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  // Component breakdown line
                  Text(
                    dish.compositionSummary,
                    style: AppTypography.bodySm.copyWith(color: AppColors.neon500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(dish.region,
                    style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary)),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Total kcal
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${dish.totalKcal}',
                  style: AppTypography.numericMd.copyWith(
                    color: AppColors.neon500, fontWeight: FontWeight.w700, fontSize: 16)),
                Text('kcal', style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Composite Picker Bottom Sheet ─────────────────────────────────────────────

class _CompositePicker extends StatefulWidget {
  final CompositeDish dish;
  final String mealType;
  final Function(List<double> quantities) onLogAll;

  const _CompositePicker({
    required this.dish,
    required this.mealType,
    required this.onLogAll,
  });

  @override
  State<_CompositePicker> createState() => _CompositePickerState();
}

class _CompositePickerState extends State<_CompositePicker> {
  late List<double> _quantities;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _quantities = widget.dish.components.map((c) => c.defaultQty).toList();
  }

  int get _totalKcal {
    double total = 0;
    for (int i = 0; i < widget.dish.components.length; i++) {
      total += widget.dish.components[i].kcalPerUnit * _quantities[i];
    }
    return total.round();
  }

  double get _totalProtein {
    double total = 0;
    for (int i = 0; i < widget.dish.components.length; i++) {
      total += widget.dish.components[i].proteinG * _quantities[i];
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        left: 20, right: 20, top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: AppColors.surface300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Header
          Row(
            children: [
              Text(widget.dish.emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.dish.name,
                      style: AppTypography.headingMd.copyWith(color: AppColors.textPrimary)),
                    Text('Adjust quantities for each component',
                      style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Component rows
          ...List.generate(widget.dish.components.length, (i) {
            final c = widget.dish.components[i];
            final qty = _quantities[i];
            final itemKcal = (c.kcalPerUnit * qty).round();
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.surface200,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.surface300, width: 0.5),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.name,
                            style: AppTypography.labelMd.copyWith(color: AppColors.textPrimary)),
                          Text('$itemKcal kcal · ${c.proteinG * qty > 0 ? (c.proteinG * qty).toStringAsFixed(1) : '0'}g protein',
                            style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary)),
                        ],
                      ),
                    ),
                    // Quantity stepper
                    _SmallCountBtn(
                      icon: Icons.remove,
                      enabled: qty > 0,
                      onTap: () => setState(() => _quantities[i] = (qty - (qty > 1 ? 1 : 0.5)).clamp(0, 99)),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        qty % 1 == 0 ? qty.toInt().toString() : qty.toStringAsFixed(1),
                        style: AppTypography.numericMd.copyWith(
                          color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                      ),
                    ),
                    _SmallCountBtn(
                      icon: Icons.add,
                      enabled: qty < 20,
                      onTap: () => setState(() => _quantities[i] = qty + (qty >= 1 ? 1 : 0.5)),
                    ),
                    const SizedBox(width: 6),
                    Text(c.unit,
                      style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary)),
                  ],
                ),
              ),
            );
          }),

          // Total summary bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.neon500.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.neon500.withValues(alpha: 0.2)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _TotalCell(label: 'Total kcal', value: '$_totalKcal'),
                _TotalCell(label: 'Protein', value: '${_totalProtein.toStringAsFixed(1)}g'),
                _TotalCell(label: 'Components', value: '${widget.dish.components.length}'),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Log button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _isSaving ? null : () async {
                setState(() => _isSaving = true);
                await widget.onLogAll(_quantities);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.neon500,
                foregroundColor: AppColors.surface0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                elevation: 0,
              ),
              child: _isSaving
                  ? const SizedBox(width: 22, height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                  : Text(
                      'Log all to ${widget.mealType.replaceAll("_", " ")}',
                      style: AppTypography.labelLg.copyWith(color: AppColors.surface0),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallCountBtn extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;
  const _SmallCountBtn({required this.icon, required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? () { HapticFeedback.selectionClick(); onTap(); } : null,
      child: Container(
        width: 28, height: 28,
        decoration: BoxDecoration(
          color: enabled ? AppColors.surface300 : AppColors.surface200,
          shape: BoxShape.circle,
        ),
        child: Icon(icon,
          size: 14,
          color: enabled ? AppColors.textPrimary : AppColors.textTertiary),
      ),
    );
  }
}

class _TotalCell extends StatelessWidget {
  final String label;
  final String value;
  const _TotalCell({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(value, style: AppTypography.numericMd.copyWith(
        color: AppColors.neon500, fontWeight: FontWeight.w700, fontSize: 16)),
      Text(label, style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary)),
    ],
  );
}

class _EmptyState extends StatelessWidget {
  final String query;
  const _EmptyState({required this.query});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🔍', style: TextStyle(fontSize: 48)),
              const SizedBox(height: 16),
              Text(
                'No results for "$query"',
                style: AppTypography.headingMd,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Try "bread", "chocolate", "dal", "roti" etc.',
                style: AppTypography.bodyMd.copyWith(color: AppColors.textTertiary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              GestureDetector(
                onTap: () => _showCustomFoodDialog(context, query),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: AppColors.neonGradient,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.neon500.withValues(alpha: 0.25),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.add, color: Colors.white, size: 18),
                      const SizedBox(width: 8),
                      Text('Add "$query" manually',
                        style: AppTypography.labelMd.copyWith(color: Colors.white)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  void _showCustomFoodDialog(BuildContext context, String prefill) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface100,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _CustomFoodEntry(prefillName: prefill),
    );
  }
}

// ── Search hints with favorites + recent sections ─────────────────────────────

class _SearchHintsWithHistory extends ConsumerWidget {
  final ValueChanged<String> onSearch;
  const _SearchHintsWithHistory({required this.onSearch});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recentAsync   = ref.watch(_recentFoodsProvider);
    final favoritesAsync = ref.watch(_favoriteFoodsProvider);

    const sections = [
      ('🍛 Indian Meals', ['Pav Bhaji', 'Dal Tadka', 'Aloo Paratha', 'Biryani', 'Chole Bhature', 'Poha', 'Dosa', 'Rajma']),
      ('🥐 Everyday Foods', ['Bread', 'Butter', 'Egg', 'Omelette', 'Oats', 'Roti', 'Rice', 'Paneer']),
      ('🍫 Snacks & Sweets', ['Chocolate', 'Brownie', 'Biscuit', 'Chips', 'Samosa', 'Cookie', 'Ice Cream']),
      ('🥤 Drinks', ['Chai', 'Milk', 'Lassi', 'Orange Juice', 'Cold Drink']),
      ('💪 Proteins', ['Chicken', 'Whey Protein', 'Peanut Butter', 'Cheese']),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Favorites section ──────────────────────────────────────────
          favoritesAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
            data: (favs) {
              if (favs.isEmpty) return const SizedBox.shrink();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.favorite_rounded,
                          size: 14, color: Color(0xFFFF4D6D)),
                      const SizedBox(width: 6),
                      Text('Favorites',
                          style: AppTypography.labelMd
                              .copyWith(color: AppColors.textPrimary)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _SavedFoodList(items: favs, onSearch: onSearch),
                  const SizedBox(height: 20),
                  const Divider(height: 1, color: AppColors.surface300),
                  const SizedBox(height: 20),
                ],
              );
            },
          ),

          // ── Recent section ─────────────────────────────────────────────
          recentAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
            data: (recents) {
              if (recents.isEmpty) return const SizedBox.shrink();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.history_rounded,
                          size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 6),
                      Text('Recent',
                          style: AppTypography.labelMd
                              .copyWith(color: AppColors.textPrimary)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _SavedFoodList(items: recents, onSearch: onSearch),
                  const SizedBox(height: 20),
                  const Divider(height: 1, color: AppColors.surface300),
                  const SizedBox(height: 20),
                ],
              );
            },
          ),

          // ── Custom food CTA ────────────────────────────────────────────
          GestureDetector(
            onTap: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: AppColors.surface100,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              builder: (_) => const _CustomFoodEntry(prefillName: ''),
            ),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface100,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.neon500.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.neon500.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.add, color: AppColors.neon500),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Add custom food',
                        style: AppTypography.labelMd.copyWith(color: AppColors.textPrimary)),
                      Text('Enter nutrition manually',
                        style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary)),
                    ],
                  ),
                  const Spacer(),
                  const Icon(Icons.chevron_right, color: AppColors.textTertiary),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // ── Suggestion chips ───────────────────────────────────────────
          for (final (label, foods) in sections) ...[
            Text(label, style: AppTypography.labelMd.copyWith(color: AppColors.textPrimary)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: foods.map((food) {
                final isComposite = DishCompositions.search(food).isNotEmpty;
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onSearch(food);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: isComposite
                          ? AppColors.neon500.withValues(alpha: 0.08)
                          : AppColors.surface100,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: isComposite
                            ? AppColors.neon500.withValues(alpha: 0.3)
                            : AppColors.surface300,
                      ),
                    ),
                    child: Text(food, style: AppTypography.labelMd.copyWith(
                      color: isComposite ? AppColors.neon500 : AppColors.textSecondary,
                    )),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }
}

// ── Saved food pill list (used for Recent + Favorites) ────────────────────────

class _SavedFoodList extends StatelessWidget {
  final List<_SavedFood> items;
  final ValueChanged<String> onSearch;

  const _SavedFoodList({required this.items, required this.onSearch});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items.map((f) {
        return GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            onSearch(f.name);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: AppColors.surface100,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.surface300, width: 0.5),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  f.name,
                  style: AppTypography.labelMd
                      .copyWith(color: AppColors.textPrimary),
                ),
                const SizedBox(width: 6),
                Text(
                  '${f.calories} kcal',
                  style: AppTypography.bodySm
                      .copyWith(color: AppColors.textTertiary),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ── Custom Food Entry Bottom Sheet ────────────────────────────────────────────

class _CustomFoodEntry extends ConsumerStatefulWidget {
  final String prefillName;
  const _CustomFoodEntry({required this.prefillName});

  @override
  ConsumerState<_CustomFoodEntry> createState() => _CustomFoodEntryState();
}

class _CustomFoodEntryState extends ConsumerState<_CustomFoodEntry> {
  late final TextEditingController _nameCtrl;
  final _calCtrl  = TextEditingController(text: '0');
  final _protCtrl = TextEditingController(text: '0');
  final _carbCtrl = TextEditingController(text: '0');
  final _fatCtrl  = TextEditingController(text: '0');
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.prefillName);
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _calCtrl.dispose();
    _protCtrl.dispose(); _carbCtrl.dispose(); _fatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 24, right: 24, top: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: AppColors.surface400,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Add Custom Food', style: AppTypography.headingMd),
          const SizedBox(height: 4),
          Text('Enter nutrition info per serving',
            style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary)),
          const SizedBox(height: 20),

          // Food name
          _NutritionField(controller: _nameCtrl, label: 'Food name', hint: 'e.g. Homemade Cookie', isText: true),
          const SizedBox(height: 12),

          // Macros in a 2x2 grid
          Row(
            children: [
              Expanded(child: _NutritionField(controller: _calCtrl, label: 'Calories (kcal)', hint: '0')),
              const SizedBox(width: 12),
              Expanded(child: _NutritionField(controller: _protCtrl, label: 'Protein (g)', hint: '0')),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _NutritionField(controller: _carbCtrl, label: 'Carbs (g)', hint: '0')),
              const SizedBox(width: 12),
              Expanded(child: _NutritionField(controller: _fatCtrl, label: 'Fat (g)', hint: '0')),
            ],
          ),

          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _logCustom,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.neon500,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                elevation: 0,
              ),
              child: _isSaving
                  ? const SizedBox(width: 22, height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                  : const Text('Log this food', style: AppTypography.labelLg),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Future<void> _logCustom() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    setState(() => _isSaving = true);

    final authUser = ref.read(authProvider).value;
    if (authUser == null) return;

    final cal  = double.tryParse(_calCtrl.text)  ?? 0;
    final prot = double.tryParse(_protCtrl.text) ?? 0;
    final carb = double.tryParse(_carbCtrl.text) ?? 0;
    final fat  = double.tryParse(_fatCtrl.text)  ?? 0;

    final supabase = ref.read(supabaseProvider);

    await supabase.from('meal_logs').insert({
      'user_id':   authUser.id,
      'meal_type': 'lunch',
      'food_name': name,
      'quantity':  1.0,
      'unit':      'serving',
      'calories':  cal.round(),
      'protein_g': prot,
      'carbs_g':   carb,
      'fat_g':     fat,
      'fiber_g':   0.0,
      'logged_at': DateTime.now().toUtc().toIso8601String(),
    });
    ref.invalidate(dailySummaryProvider);
    if (context.mounted) {
      Navigator.pop(context);
      CelebrationOverlay.show(context);
      context.go(AppRoutes.home);
    }
  }
}

class _NutritionField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final bool isText;

  const _NutritionField({
    required this.controller,
    required this.label,
    required this.hint,
    this.isText = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.labelSm.copyWith(color: AppColors.textTertiary)),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          keyboardType: isText ? TextInputType.text : const TextInputType.numberWithOptions(decimal: true),
          style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.textTertiary),
            filled: true,
            fillColor: AppColors.surface200,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}
