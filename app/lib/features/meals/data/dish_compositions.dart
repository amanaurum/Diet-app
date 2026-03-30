/// Dish decomposition registry for Indian composite dishes.
///
/// Each [CompositeDish] breaks down into [DishComponent]s with default
/// quantities so users log each component individually for accurate
/// per-ingredient macro tracking (ICMR-NIN 2020 reference values).
///
/// Covers 75 dishes across: Street Food, South Indian, North Indian,
/// Breakfast, Bengali/East, Gujarati/West, Rajasthani, Kerala/Karnataka,
/// Non-Veg, and Fast-Food/Fusion categories.

class DishComponent {
  final String name;
  final double defaultQty;
  final String unit;        // 'piece', 'g', 'ml', 'katori', 'tbsp', 'tsp', 'cup', 'serving'
  final int kcalPerUnit;
  final double proteinG;
  final double carbsG;
  final double fatG;

  const DishComponent({
    required this.name,
    required this.defaultQty,
    required this.unit,
    required this.kcalPerUnit,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
  });

  double get totalKcal    => kcalPerUnit * defaultQty;
  double get totalProtein => proteinG   * defaultQty;
  double get totalCarbs   => carbsG     * defaultQty;
  double get totalFat     => fatG       * defaultQty;
}

class CompositeDish {
  final String name;
  final String emoji;
  final String region;
  final String category;
  final bool isVegetarian;
  final List<DishComponent> components;

  const CompositeDish({
    required this.name,
    required this.emoji,
    required this.region,
    required this.category,
    required this.isVegetarian,
    required this.components,
  });

  int get totalKcal       => components.fold(0, (s, c) => s + c.totalKcal.round());
  double get totalProtein => components.fold(0.0, (s, c) => s + c.totalProtein);
  double get totalCarbs   => components.fold(0.0, (s, c) => s + c.totalCarbs);
  double get totalFat     => components.fold(0.0, (s, c) => s + c.totalFat);

  String get compositionSummary => components.map((c) {
    final qty = c.defaultQty % 1 == 0
        ? c.defaultQty.toInt().toString()
        : c.defaultQty.toStringAsFixed(1);
    return '$qty× ${c.name}';
  }).join(' + ');
}

// ─────────────────────────────────────────────────────────────────────────────
// REGISTRY
// ─────────────────────────────────────────────────────────────────────────────

class DishCompositions {
  static const List<CompositeDish> _dishes = [

    // ═══════════════════════════════════════════════════════════════
    // STREET FOOD & CHAAT
    // ═══════════════════════════════════════════════════════════════

    CompositeDish(name: 'Pav Bhaji', emoji: '🫓', region: 'Maharashtra',
      category: 'street', isVegetarian: true, components: [
      DishComponent(name: 'Pav (dinner roll)', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 120, proteinG: 3.5, carbsG: 20.5, fatG: 3.8),
      DishComponent(name: 'Pav Bhaji masala', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 135, proteinG: 3.2, carbsG: 18.0, fatG: 5.5),
      DishComponent(name: 'Butter (for toast)', defaultQty: 1, unit: 'tsp',
          kcalPerUnit: 34, proteinG: 0.0, carbsG: 0.0, fatG: 3.8),
    ]),

    CompositeDish(name: 'Vada Pav', emoji: '🍔', region: 'Maharashtra',
      category: 'street', isVegetarian: true, components: [
      DishComponent(name: 'Pav (dinner roll)', defaultQty: 1, unit: 'piece',
          kcalPerUnit: 120, proteinG: 3.5, carbsG: 20.5, fatG: 3.8),
      DishComponent(name: 'Batata Vada', defaultQty: 1, unit: 'piece',
          kcalPerUnit: 145, proteinG: 3.0, carbsG: 18.0, fatG: 6.5),
      DishComponent(name: 'Green chutney', defaultQty: 1, unit: 'tbsp',
          kcalPerUnit: 15, proteinG: 0.5, carbsG: 2.0, fatG: 0.5),
      DishComponent(name: 'Dry garlic chutney', defaultQty: 1, unit: 'tsp',
          kcalPerUnit: 20, proteinG: 0.5, carbsG: 2.5, fatG: 0.8),
    ]),

    CompositeDish(name: 'Misal Pav', emoji: '🌶️', region: 'Maharashtra',
      category: 'street', isVegetarian: true, components: [
      DishComponent(name: 'Pav (dinner roll)', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 120, proteinG: 3.5, carbsG: 20.5, fatG: 3.8),
      DishComponent(name: 'Moth bean usal', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 130, proteinG: 8.5, carbsG: 20.0, fatG: 2.5),
      DishComponent(name: 'Farsan (sev/chivda)', defaultQty: 2, unit: 'tbsp',
          kcalPerUnit: 55, proteinG: 1.5, carbsG: 7.0, fatG: 2.5),
      DishComponent(name: 'Onion & lemon', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 10, proteinG: 0.3, carbsG: 2.0, fatG: 0.1),
    ]),

    CompositeDish(name: 'Pani Puri', emoji: '🫧', region: 'North India / West India',
      category: 'street', isVegetarian: true, components: [
      DishComponent(name: 'Puri (crispy shell)', defaultQty: 6, unit: 'piece',
          kcalPerUnit: 18, proteinG: 0.4, carbsG: 2.8, fatG: 0.6),
      DishComponent(name: 'Potato & chickpea filling', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 80, proteinG: 3.0, carbsG: 15.0, fatG: 0.5),
      DishComponent(name: 'Spiced tamarind water', defaultQty: 1, unit: 'cup',
          kcalPerUnit: 30, proteinG: 0.5, carbsG: 7.0, fatG: 0.1),
    ]),

    CompositeDish(name: 'Dahi Puri', emoji: '🫙', region: 'Mumbai / West India',
      category: 'street', isVegetarian: true, components: [
      DishComponent(name: 'Puri (crispy shell)', defaultQty: 6, unit: 'piece',
          kcalPerUnit: 18, proteinG: 0.4, carbsG: 2.8, fatG: 0.6),
      DishComponent(name: 'Potato & sprouts filling', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 75, proteinG: 3.5, carbsG: 14.0, fatG: 0.5),
      DishComponent(name: 'Dahi (curd/yogurt)', defaultQty: 3, unit: 'tbsp',
          kcalPerUnit: 18, proteinG: 1.0, carbsG: 1.5, fatG: 0.8),
      DishComponent(name: 'Sweet tamarind chutney', defaultQty: 1, unit: 'tbsp',
          kcalPerUnit: 35, proteinG: 0.2, carbsG: 8.5, fatG: 0.1),
      DishComponent(name: 'Sev', defaultQty: 1, unit: 'tbsp',
          kcalPerUnit: 35, proteinG: 1.0, carbsG: 4.5, fatG: 1.5),
    ]),

    CompositeDish(name: 'Sev Puri', emoji: '🥗', region: 'Mumbai / Gujarat',
      category: 'street', isVegetarian: true, components: [
      DishComponent(name: 'Flat puri (papdi)', defaultQty: 8, unit: 'piece',
          kcalPerUnit: 15, proteinG: 0.3, carbsG: 2.2, fatG: 0.5),
      DishComponent(name: 'Boiled potato topping', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 60, proteinG: 1.5, carbsG: 13.0, fatG: 0.1),
      DishComponent(name: 'Onion & tomato', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 15, proteinG: 0.5, carbsG: 3.0, fatG: 0.1),
      DishComponent(name: 'Sev', defaultQty: 2, unit: 'tbsp',
          kcalPerUnit: 35, proteinG: 1.0, carbsG: 4.5, fatG: 1.5),
      DishComponent(name: 'Chutneys (sweet + green)', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 40, proteinG: 0.5, carbsG: 9.0, fatG: 0.2),
    ]),

    CompositeDish(name: 'Bhel Puri', emoji: '🍥', region: 'Mumbai / Pan India',
      category: 'street', isVegetarian: true, components: [
      DishComponent(name: 'Puffed rice (murmura)', defaultQty: 1, unit: 'cup',
          kcalPerUnit: 55, proteinG: 1.0, carbsG: 12.0, fatG: 0.2),
      DishComponent(name: 'Sev', defaultQty: 2, unit: 'tbsp',
          kcalPerUnit: 35, proteinG: 1.0, carbsG: 4.5, fatG: 1.5),
      DishComponent(name: 'Boiled potato', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 60, proteinG: 1.5, carbsG: 13.0, fatG: 0.1),
      DishComponent(name: 'Onion & tomato', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 15, proteinG: 0.5, carbsG: 3.0, fatG: 0.1),
      DishComponent(name: 'Chutneys (sweet + green)', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 40, proteinG: 0.5, carbsG: 9.0, fatG: 0.2),
    ]),

    CompositeDish(name: 'Papdi Chaat', emoji: '🥙', region: 'North India',
      category: 'street', isVegetarian: true, components: [
      DishComponent(name: 'Papdi (fried crackers)', defaultQty: 8, unit: 'piece',
          kcalPerUnit: 18, proteinG: 0.4, carbsG: 2.5, fatG: 0.8),
      DishComponent(name: 'Boiled chickpeas', defaultQty: 3, unit: 'tbsp',
          kcalPerUnit: 45, proteinG: 2.5, carbsG: 7.5, fatG: 0.5),
      DishComponent(name: 'Boiled potato', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 60, proteinG: 1.5, carbsG: 13.0, fatG: 0.1),
      DishComponent(name: 'Dahi (curd/yogurt)', defaultQty: 4, unit: 'tbsp',
          kcalPerUnit: 18, proteinG: 1.0, carbsG: 1.5, fatG: 0.8),
      DishComponent(name: 'Sweet tamarind chutney', defaultQty: 1, unit: 'tbsp',
          kcalPerUnit: 35, proteinG: 0.2, carbsG: 8.5, fatG: 0.1),
      DishComponent(name: 'Sev & spices', defaultQty: 2, unit: 'tbsp',
          kcalPerUnit: 35, proteinG: 1.0, carbsG: 4.5, fatG: 1.5),
    ]),

    CompositeDish(name: 'Dahi Bhalla', emoji: '🫙', region: 'North India',
      category: 'street', isVegetarian: true, components: [
      DishComponent(name: 'Urad dal vada', defaultQty: 3, unit: 'piece',
          kcalPerUnit: 65, proteinG: 3.5, carbsG: 8.5, fatG: 2.5),
      DishComponent(name: 'Dahi (curd/yogurt)', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 60, proteinG: 3.5, carbsG: 4.5, fatG: 3.0),
      DishComponent(name: 'Sweet tamarind chutney', defaultQty: 1, unit: 'tbsp',
          kcalPerUnit: 35, proteinG: 0.2, carbsG: 8.5, fatG: 0.1),
      DishComponent(name: 'Green chutney', defaultQty: 1, unit: 'tbsp',
          kcalPerUnit: 15, proteinG: 0.5, carbsG: 2.0, fatG: 0.5),
      DishComponent(name: 'Roasted cumin & chaat masala', defaultQty: 1, unit: 'tsp',
          kcalPerUnit: 5, proteinG: 0.2, carbsG: 0.8, fatG: 0.1),
    ]),

    CompositeDish(name: 'Aloo Tikki Chaat', emoji: '🥔', region: 'North India',
      category: 'street', isVegetarian: true, components: [
      DishComponent(name: 'Aloo Tikki (potato patty)', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 110, proteinG: 2.0, carbsG: 16.0, fatG: 4.0),
      DishComponent(name: 'Chole (chickpea curry)', defaultQty: 3, unit: 'tbsp',
          kcalPerUnit: 55, proteinG: 3.0, carbsG: 8.5, fatG: 1.5),
      DishComponent(name: 'Dahi (curd/yogurt)', defaultQty: 2, unit: 'tbsp',
          kcalPerUnit: 18, proteinG: 1.0, carbsG: 1.5, fatG: 0.8),
      DishComponent(name: 'Chutneys & sev', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 55, proteinG: 1.2, carbsG: 11.0, fatG: 1.8),
    ]),

    CompositeDish(name: 'Raj Kachori', emoji: '🏺', region: 'Rajasthan / North India',
      category: 'street', isVegetarian: true, components: [
      DishComponent(name: 'Large kachori shell', defaultQty: 1, unit: 'piece',
          kcalPerUnit: 180, proteinG: 3.5, carbsG: 24.0, fatG: 7.5),
      DishComponent(name: 'Sprouts & potato filling', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 80, proteinG: 4.0, carbsG: 14.0, fatG: 0.5),
      DishComponent(name: 'Dahi (curd/yogurt)', defaultQty: 3, unit: 'tbsp',
          kcalPerUnit: 18, proteinG: 1.0, carbsG: 1.5, fatG: 0.8),
      DishComponent(name: 'Sweet tamarind chutney', defaultQty: 1, unit: 'tbsp',
          kcalPerUnit: 35, proteinG: 0.2, carbsG: 8.5, fatG: 0.1),
      DishComponent(name: 'Sev & pomegranate', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 50, proteinG: 1.5, carbsG: 8.0, fatG: 2.0),
    ]),

    CompositeDish(name: 'Chole Bhature', emoji: '🫘', region: 'Punjab',
      category: 'street', isVegetarian: true, components: [
      DishComponent(name: 'Bhatura', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 210, proteinG: 5.0, carbsG: 32.0, fatG: 7.5),
      DishComponent(name: 'Chole (chickpea curry)', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 180, proteinG: 9.5, carbsG: 28.0, fatG: 4.5),
      DishComponent(name: 'Onion & salad', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 15, proteinG: 0.3, carbsG: 3.0, fatG: 0.1),
    ]),

    CompositeDish(name: 'Samosa Chaat', emoji: '🔺', region: 'North India',
      category: 'street', isVegetarian: true, components: [
      DishComponent(name: 'Samosa (potato filled)', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 130, proteinG: 2.5, carbsG: 17.0, fatG: 6.0),
      DishComponent(name: 'Chole / chana', defaultQty: 3, unit: 'tbsp',
          kcalPerUnit: 55, proteinG: 3.0, carbsG: 8.5, fatG: 1.5),
      DishComponent(name: 'Dahi (curd/yogurt)', defaultQty: 2, unit: 'tbsp',
          kcalPerUnit: 18, proteinG: 1.0, carbsG: 1.5, fatG: 0.8),
      DishComponent(name: 'Chutneys & sev', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 55, proteinG: 1.2, carbsG: 11.0, fatG: 1.8),
    ]),

    CompositeDish(name: 'Dabeli', emoji: '🌮', region: 'Gujarat / Kutch',
      category: 'street', isVegetarian: true, components: [
      DishComponent(name: 'Pav (dinner roll)', defaultQty: 1, unit: 'piece',
          kcalPerUnit: 120, proteinG: 3.5, carbsG: 20.5, fatG: 3.8),
      DishComponent(name: 'Dabeli potato filling', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 90, proteinG: 2.0, carbsG: 16.0, fatG: 2.5),
      DishComponent(name: 'Pomegranate & peanuts', defaultQty: 1, unit: 'tbsp',
          kcalPerUnit: 30, proteinG: 1.5, carbsG: 3.0, fatG: 1.5),
      DishComponent(name: 'Sev', defaultQty: 1, unit: 'tbsp',
          kcalPerUnit: 35, proteinG: 1.0, carbsG: 4.5, fatG: 1.5),
      DishComponent(name: 'Tamarind chutney', defaultQty: 1, unit: 'tsp',
          kcalPerUnit: 12, proteinG: 0.1, carbsG: 3.0, fatG: 0.0),
    ]),

    CompositeDish(name: 'Kachori Sabzi', emoji: '🫔', region: 'Rajasthan / UP',
      category: 'street', isVegetarian: true, components: [
      DishComponent(name: 'Kachori (urad/matar)', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 155, proteinG: 3.5, carbsG: 20.0, fatG: 7.0),
      DishComponent(name: 'Aloo sabzi', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 105, proteinG: 2.0, carbsG: 18.0, fatG: 3.5),
      DishComponent(name: 'Green chutney', defaultQty: 1, unit: 'tbsp',
          kcalPerUnit: 15, proteinG: 0.5, carbsG: 2.0, fatG: 0.5),
    ]),

    CompositeDish(name: 'Bread Pakoda', emoji: '🍞', region: 'North India',
      category: 'street', isVegetarian: true, components: [
      DishComponent(name: 'Bread pakoda (stuffed)', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 175, proteinG: 4.5, carbsG: 22.0, fatG: 8.0),
      DishComponent(name: 'Green chutney', defaultQty: 2, unit: 'tbsp',
          kcalPerUnit: 15, proteinG: 0.5, carbsG: 2.0, fatG: 0.5),
      DishComponent(name: 'Ketchup / sauce', defaultQty: 1, unit: 'tbsp',
          kcalPerUnit: 18, proteinG: 0.3, carbsG: 4.0, fatG: 0.1),
    ]),

    // ═══════════════════════════════════════════════════════════════
    // SOUTH INDIAN
    // ═══════════════════════════════════════════════════════════════

    CompositeDish(name: 'Masala Dosa', emoji: '🫔', region: 'South India',
      category: 'south', isVegetarian: true, components: [
      DishComponent(name: 'Dosa (rice crepe)', defaultQty: 1, unit: 'piece',
          kcalPerUnit: 112, proteinG: 2.5, carbsG: 20.0, fatG: 2.8),
      DishComponent(name: 'Potato masala filling', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 95, proteinG: 2.2, carbsG: 16.0, fatG: 3.0),
      DishComponent(name: 'Sambar', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 55, proteinG: 2.8, carbsG: 9.0, fatG: 1.0),
      DishComponent(name: 'Coconut chutney', defaultQty: 2, unit: 'tbsp',
          kcalPerUnit: 40, proteinG: 0.5, carbsG: 2.0, fatG: 3.5),
    ]),

    CompositeDish(name: 'Plain Dosa', emoji: '🫔', region: 'South India',
      category: 'south', isVegetarian: true, components: [
      DishComponent(name: 'Dosa (rice crepe)', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 112, proteinG: 2.5, carbsG: 20.0, fatG: 2.8),
      DishComponent(name: 'Sambar', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 55, proteinG: 2.8, carbsG: 9.0, fatG: 1.0),
      DishComponent(name: 'Coconut chutney', defaultQty: 2, unit: 'tbsp',
          kcalPerUnit: 40, proteinG: 0.5, carbsG: 2.0, fatG: 3.5),
    ]),

    CompositeDish(name: 'Rava Dosa', emoji: '🫔', region: 'South India',
      category: 'south', isVegetarian: true, components: [
      DishComponent(name: 'Rava dosa (semolina crepe)', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 118, proteinG: 2.8, carbsG: 19.0, fatG: 3.5),
      DishComponent(name: 'Sambar', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 55, proteinG: 2.8, carbsG: 9.0, fatG: 1.0),
      DishComponent(name: 'Coconut chutney', defaultQty: 2, unit: 'tbsp',
          kcalPerUnit: 40, proteinG: 0.5, carbsG: 2.0, fatG: 3.5),
    ]),

    CompositeDish(name: 'Uttapam', emoji: '🍕', region: 'South India',
      category: 'south', isVegetarian: true, components: [
      DishComponent(name: 'Uttapam (thick rice pancake)', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 130, proteinG: 3.5, carbsG: 22.0, fatG: 3.0),
      DishComponent(name: 'Sambar', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 55, proteinG: 2.8, carbsG: 9.0, fatG: 1.0),
      DishComponent(name: 'Coconut chutney', defaultQty: 2, unit: 'tbsp',
          kcalPerUnit: 40, proteinG: 0.5, carbsG: 2.0, fatG: 3.5),
    ]),

    CompositeDish(name: 'Idli Sambar', emoji: '🟤', region: 'South India',
      category: 'south', isVegetarian: true, components: [
      DishComponent(name: 'Idli (steamed rice cake)', defaultQty: 3, unit: 'piece',
          kcalPerUnit: 40, proteinG: 1.5, carbsG: 8.0, fatG: 0.2),
      DishComponent(name: 'Sambar', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 55, proteinG: 2.8, carbsG: 9.0, fatG: 1.0),
      DishComponent(name: 'Coconut chutney', defaultQty: 2, unit: 'tbsp',
          kcalPerUnit: 40, proteinG: 0.5, carbsG: 2.0, fatG: 3.5),
    ]),

    CompositeDish(name: 'Medu Vada', emoji: '🍩', region: 'South India',
      category: 'south', isVegetarian: true, components: [
      DishComponent(name: 'Medu Vada', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 97, proteinG: 3.5, carbsG: 12.0, fatG: 4.0),
      DishComponent(name: 'Sambar', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 55, proteinG: 2.8, carbsG: 9.0, fatG: 1.0),
      DishComponent(name: 'Coconut chutney', defaultQty: 1, unit: 'tbsp',
          kcalPerUnit: 40, proteinG: 0.5, carbsG: 2.0, fatG: 3.5),
    ]),

    CompositeDish(name: 'Set Dosa', emoji: '🫔', region: 'Karnataka',
      category: 'south', isVegetarian: true, components: [
      DishComponent(name: 'Set dosa (soft spongy)', defaultQty: 3, unit: 'piece',
          kcalPerUnit: 90, proteinG: 2.2, carbsG: 16.0, fatG: 2.0),
      DishComponent(name: 'Vegetable sagu / kurma', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 95, proteinG: 2.5, carbsG: 12.0, fatG: 4.0),
      DishComponent(name: 'Coconut chutney', defaultQty: 1, unit: 'tbsp',
          kcalPerUnit: 40, proteinG: 0.5, carbsG: 2.0, fatG: 3.5),
    ]),

    CompositeDish(name: 'Bisi Bele Bath', emoji: '🍲', region: 'Karnataka',
      category: 'south', isVegetarian: true, components: [
      DishComponent(name: 'Bisi Bele Bath (rice-lentil-veg)', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 225, proteinG: 7.0, carbsG: 38.0, fatG: 5.0),
      DishComponent(name: 'Ghee', defaultQty: 1, unit: 'tsp',
          kcalPerUnit: 45, proteinG: 0.0, carbsG: 0.0, fatG: 5.0),
      DishComponent(name: 'Boondi raita', defaultQty: 3, unit: 'tbsp',
          kcalPerUnit: 30, proteinG: 1.5, carbsG: 3.0, fatG: 1.5),
    ]),

    CompositeDish(name: 'Ven Pongal', emoji: '🍚', region: 'Tamil Nadu',
      category: 'south', isVegetarian: true, components: [
      DishComponent(name: 'Ven Pongal (rice-moong)', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 200, proteinG: 6.5, carbsG: 32.0, fatG: 5.5),
      DishComponent(name: 'Sambar', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 55, proteinG: 2.8, carbsG: 9.0, fatG: 1.0),
      DishComponent(name: 'Coconut chutney', defaultQty: 1, unit: 'tbsp',
          kcalPerUnit: 40, proteinG: 0.5, carbsG: 2.0, fatG: 3.5),
    ]),

    CompositeDish(name: 'Curd Rice', emoji: '🍚', region: 'South India',
      category: 'south', isVegetarian: true, components: [
      DishComponent(name: 'Cooked white rice', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 200, proteinG: 4.0, carbsG: 44.0, fatG: 0.5),
      DishComponent(name: 'Dahi (curd/yogurt)', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 60, proteinG: 3.5, carbsG: 4.5, fatG: 3.0),
      DishComponent(name: 'Tempering (mustard, curry leaf)', defaultQty: 1, unit: 'tsp',
          kcalPerUnit: 20, proteinG: 0.3, carbsG: 0.5, fatG: 2.0),
      DishComponent(name: 'Papad (roasted)', defaultQty: 1, unit: 'piece',
          kcalPerUnit: 35, proteinG: 2.0, carbsG: 5.0, fatG: 0.8),
    ]),

    CompositeDish(name: 'Sambar Rice', emoji: '🍲', region: 'Tamil Nadu / Kerala',
      category: 'south', isVegetarian: true, components: [
      DishComponent(name: 'Cooked white rice', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 200, proteinG: 4.0, carbsG: 44.0, fatG: 0.5),
      DishComponent(name: 'Sambar', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 55, proteinG: 2.8, carbsG: 9.0, fatG: 1.0),
      DishComponent(name: 'Ghee', defaultQty: 0.5, unit: 'tsp',
          kcalPerUnit: 45, proteinG: 0.0, carbsG: 0.0, fatG: 5.0),
      DishComponent(name: 'Papad (roasted)', defaultQty: 1, unit: 'piece',
          kcalPerUnit: 35, proteinG: 2.0, carbsG: 5.0, fatG: 0.8),
    ]),

    CompositeDish(name: 'Appam with Stew', emoji: '🥞', region: 'Kerala',
      category: 'south', isVegetarian: true, components: [
      DishComponent(name: 'Appam (lace-edged pancake)', defaultQty: 3, unit: 'piece',
          kcalPerUnit: 80, proteinG: 1.8, carbsG: 16.0, fatG: 1.0),
      DishComponent(name: 'Coconut vegetable stew', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 120, proteinG: 2.5, carbsG: 10.0, fatG: 7.5),
    ]),

    CompositeDish(name: 'Puttu with Kadala Curry', emoji: '🥢', region: 'Kerala',
      category: 'south', isVegetarian: true, components: [
      DishComponent(name: 'Puttu (steamed rice cylinder)', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 120, proteinG: 2.5, carbsG: 25.0, fatG: 0.5),
      DishComponent(name: 'Kadala curry (black chickpea)', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 160, proteinG: 8.5, carbsG: 25.0, fatG: 3.5),
      DishComponent(name: 'Coconut (scraped)', defaultQty: 2, unit: 'tbsp',
          kcalPerUnit: 45, proteinG: 0.5, carbsG: 2.0, fatG: 4.0),
    ]),

    // ═══════════════════════════════════════════════════════════════
    // NORTH INDIAN MEALS
    // ═══════════════════════════════════════════════════════════════

    CompositeDish(name: 'Dal Roti', emoji: '🍲', region: 'North India',
      category: 'north', isVegetarian: true, components: [
      DishComponent(name: 'Roti / Chapati', defaultQty: 3, unit: 'piece',
          kcalPerUnit: 71, proteinG: 2.5, carbsG: 13.0, fatG: 1.5),
      DishComponent(name: 'Dal (toor/masoor)', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 105, proteinG: 7.0, carbsG: 18.0, fatG: 1.0),
      DishComponent(name: 'Ghee', defaultQty: 1, unit: 'tsp',
          kcalPerUnit: 45, proteinG: 0.0, carbsG: 0.0, fatG: 5.0),
    ]),

    CompositeDish(name: 'Dal Rice', emoji: '🍚', region: 'Pan India',
      category: 'north', isVegetarian: true, components: [
      DishComponent(name: 'Cooked white rice', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 200, proteinG: 4.0, carbsG: 44.0, fatG: 0.5),
      DishComponent(name: 'Dal (toor/masoor)', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 105, proteinG: 7.0, carbsG: 18.0, fatG: 1.0),
      DishComponent(name: 'Ghee', defaultQty: 1, unit: 'tsp',
          kcalPerUnit: 45, proteinG: 0.0, carbsG: 0.0, fatG: 5.0),
    ]),

    CompositeDish(name: 'Dal Makhani with Naan', emoji: '🫘', region: 'Punjab',
      category: 'north', isVegetarian: true, components: [
      DishComponent(name: 'Dal Makhani (black lentil)', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 180, proteinG: 9.0, carbsG: 22.0, fatG: 6.5),
      DishComponent(name: 'Naan (butter)', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 150, proteinG: 4.0, carbsG: 26.0, fatG: 4.0),
    ]),

    CompositeDish(name: 'Palak Paneer with Roti', emoji: '🥬', region: 'North India',
      category: 'north', isVegetarian: true, components: [
      DishComponent(name: 'Palak Paneer', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 195, proteinG: 10.0, carbsG: 8.0, fatG: 14.0),
      DishComponent(name: 'Roti / Chapati', defaultQty: 3, unit: 'piece',
          kcalPerUnit: 71, proteinG: 2.5, carbsG: 13.0, fatG: 1.5),
    ]),

    CompositeDish(name: 'Rajma Chawal', emoji: '🫘', region: 'North India',
      category: 'north', isVegetarian: true, components: [
      DishComponent(name: 'Cooked white rice', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 200, proteinG: 4.0, carbsG: 44.0, fatG: 0.5),
      DishComponent(name: 'Rajma curry', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 165, proteinG: 9.5, carbsG: 28.0, fatG: 3.0),
    ]),

    CompositeDish(name: 'Kadhi Chawal', emoji: '🍜', region: 'North India / Gujarat',
      category: 'north', isVegetarian: true, components: [
      DishComponent(name: 'Cooked white rice', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 200, proteinG: 4.0, carbsG: 44.0, fatG: 0.5),
      DishComponent(name: 'Kadhi (yogurt curry)', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 120, proteinG: 4.5, carbsG: 12.0, fatG: 6.0),
      DishComponent(name: 'Pakoda (in kadhi)', defaultQty: 4, unit: 'piece',
          kcalPerUnit: 35, proteinG: 1.0, carbsG: 4.5, fatG: 1.5),
    ]),

    CompositeDish(name: 'Matar Paneer with Roti', emoji: '🫛', region: 'North India',
      category: 'north', isVegetarian: true, components: [
      DishComponent(name: 'Matar Paneer', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 200, proteinG: 9.5, carbsG: 12.0, fatG: 13.0),
      DishComponent(name: 'Roti / Chapati', defaultQty: 3, unit: 'piece',
          kcalPerUnit: 71, proteinG: 2.5, carbsG: 13.0, fatG: 1.5),
    ]),

    CompositeDish(name: 'Paneer Tikka Masala', emoji: '🧀', region: 'Punjab / North India',
      category: 'north', isVegetarian: true, components: [
      DishComponent(name: 'Paneer Tikka Masala', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 235, proteinG: 12.0, carbsG: 10.0, fatG: 17.0),
      DishComponent(name: 'Butter Naan', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 150, proteinG: 4.0, carbsG: 26.0, fatG: 4.0),
      DishComponent(name: 'Onion salad & mint chutney', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 20, proteinG: 0.5, carbsG: 4.0, fatG: 0.2),
    ]),

    CompositeDish(name: 'Puri Bhaji', emoji: '🍳', region: 'Pan India',
      category: 'north', isVegetarian: true, components: [
      DishComponent(name: 'Puri (deep fried)', defaultQty: 3, unit: 'piece',
          kcalPerUnit: 95, proteinG: 2.0, carbsG: 12.5, fatG: 4.5),
      DishComponent(name: 'Aloo bhaji (potato sabzi)', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 105, proteinG: 2.0, carbsG: 18.0, fatG: 3.5),
    ]),

    CompositeDish(name: 'Sarson da Saag Makki Roti', emoji: '🌿', region: 'Punjab',
      category: 'north', isVegetarian: true, components: [
      DishComponent(name: 'Sarson da Saag', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 130, proteinG: 5.5, carbsG: 12.0, fatG: 6.5),
      DishComponent(name: 'Makki ki Roti (corn flatbread)', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 95, proteinG: 2.2, carbsG: 18.0, fatG: 2.0),
      DishComponent(name: 'White butter (makhan)', defaultQty: 1, unit: 'tsp',
          kcalPerUnit: 36, proteinG: 0.0, carbsG: 0.0, fatG: 4.0),
      DishComponent(name: 'Jaggery (gur)', defaultQty: 1, unit: 'piece',
          kcalPerUnit: 20, proteinG: 0.0, carbsG: 5.2, fatG: 0.0),
    ]),

    CompositeDish(name: 'Litti Chokha', emoji: '🔵', region: 'Bihar / Jharkhand',
      category: 'north', isVegetarian: true, components: [
      DishComponent(name: 'Litti (baked wheat dumpling)', defaultQty: 3, unit: 'piece',
          kcalPerUnit: 120, proteinG: 4.0, carbsG: 20.0, fatG: 3.5),
      DishComponent(name: 'Chokha (roasted brinjal-tomato)', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 65, proteinG: 1.5, carbsG: 9.0, fatG: 2.5),
      DishComponent(name: 'Ghee', defaultQty: 1, unit: 'tsp',
          kcalPerUnit: 45, proteinG: 0.0, carbsG: 0.0, fatG: 5.0),
    ]),

    CompositeDish(name: 'Dal Baati Churma', emoji: '🟠', region: 'Rajasthan',
      category: 'north', isVegetarian: true, components: [
      DishComponent(name: 'Baati (baked wheat ball)', defaultQty: 3, unit: 'piece',
          kcalPerUnit: 165, proteinG: 4.0, carbsG: 28.0, fatG: 5.5),
      DishComponent(name: 'Panchmel dal', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 130, proteinG: 8.0, carbsG: 20.0, fatG: 2.0),
      DishComponent(name: 'Churma (sweet wheat crumble)', defaultQty: 2, unit: 'tbsp',
          kcalPerUnit: 75, proteinG: 1.5, carbsG: 13.0, fatG: 2.5),
      DishComponent(name: 'Ghee (generous)', defaultQty: 2, unit: 'tsp',
          kcalPerUnit: 45, proteinG: 0.0, carbsG: 0.0, fatG: 5.0),
    ]),

    // ═══════════════════════════════════════════════════════════════
    // BREAKFAST
    // ═══════════════════════════════════════════════════════════════

    CompositeDish(name: 'Aloo Paratha', emoji: '🫓', region: 'Punjab',
      category: 'breakfast', isVegetarian: true, components: [
      DishComponent(name: 'Aloo Paratha', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 168, proteinG: 4.0, carbsG: 26.0, fatG: 5.5),
      DishComponent(name: 'Butter', defaultQty: 1, unit: 'tsp',
          kcalPerUnit: 34, proteinG: 0.0, carbsG: 0.0, fatG: 3.8),
      DishComponent(name: 'Dahi (curd/yogurt)', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 60, proteinG: 3.5, carbsG: 4.5, fatG: 3.0),
      DishComponent(name: 'Achar (Indian condiment)', defaultQty: 1, unit: 'tsp',
          kcalPerUnit: 18, proteinG: 0.2, carbsG: 1.5, fatG: 1.2),
    ]),

    CompositeDish(name: 'Methi Paratha', emoji: '🌿', region: 'Gujarat / Punjab',
      category: 'breakfast', isVegetarian: true, components: [
      DishComponent(name: 'Methi paratha (fenugreek)', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 145, proteinG: 4.0, carbsG: 22.0, fatG: 4.5),
      DishComponent(name: 'Dahi (curd/yogurt)', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 60, proteinG: 3.5, carbsG: 4.5, fatG: 3.0),
      DishComponent(name: 'Butter', defaultQty: 1, unit: 'tsp',
          kcalPerUnit: 34, proteinG: 0.0, carbsG: 0.0, fatG: 3.8),
    ]),

    CompositeDish(name: 'Poha', emoji: '🥣', region: 'Maharashtra / MP',
      category: 'breakfast', isVegetarian: true, components: [
      DishComponent(name: 'Poha (flattened rice)', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 158, proteinG: 3.5, carbsG: 30.0, fatG: 3.5),
      DishComponent(name: 'Chai with milk & sugar', defaultQty: 1, unit: 'cup',
          kcalPerUnit: 55, proteinG: 1.8, carbsG: 8.5, fatG: 1.5),
    ]),

    CompositeDish(name: 'Upma', emoji: '🍚', region: 'South India',
      category: 'breakfast', isVegetarian: true, components: [
      DishComponent(name: 'Upma (semolina)', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 175, proteinG: 5.0, carbsG: 28.0, fatG: 5.0),
      DishComponent(name: 'Coconut chutney', defaultQty: 1, unit: 'tbsp',
          kcalPerUnit: 40, proteinG: 0.5, carbsG: 2.0, fatG: 3.5),
    ]),

    CompositeDish(name: 'Sabudana Khichdi', emoji: '⚪', region: 'Maharashtra / UP',
      category: 'breakfast', isVegetarian: true, components: [
      DishComponent(name: 'Sabudana Khichdi (tapioca)', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 220, proteinG: 3.0, carbsG: 42.0, fatG: 5.0),
      DishComponent(name: 'Dahi (curd/yogurt)', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 60, proteinG: 3.5, carbsG: 4.5, fatG: 3.0),
    ]),

    CompositeDish(name: 'Egg Bhurji with Pav', emoji: '🍳', region: 'Pan India',
      category: 'breakfast', isVegetarian: false, components: [
      DishComponent(name: 'Egg bhurji (scrambled eggs)', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 180, proteinG: 14.0, carbsG: 4.0, fatG: 12.0),
      DishComponent(name: 'Pav (dinner roll)', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 120, proteinG: 3.5, carbsG: 20.5, fatG: 3.8),
    ]),

    CompositeDish(name: 'Bread Omelette', emoji: '🥚', region: 'Pan India',
      category: 'breakfast', isVegetarian: false, components: [
      DishComponent(name: 'Omelette (2 eggs)', defaultQty: 1, unit: 'piece',
          kcalPerUnit: 155, proteinG: 12.0, carbsG: 1.5, fatG: 11.0),
      DishComponent(name: 'Bread slices (toasted)', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 68, proteinG: 2.5, carbsG: 12.5, fatG: 1.0),
      DishComponent(name: 'Butter', defaultQty: 1, unit: 'tsp',
          kcalPerUnit: 34, proteinG: 0.0, carbsG: 0.0, fatG: 3.8),
      DishComponent(name: 'Ketchup / sauce', defaultQty: 1, unit: 'tbsp',
          kcalPerUnit: 18, proteinG: 0.3, carbsG: 4.0, fatG: 0.1),
    ]),

    CompositeDish(name: 'Thepla with Dahi', emoji: '🫓', region: 'Gujarat',
      category: 'breakfast', isVegetarian: true, components: [
      DishComponent(name: 'Thepla (fenugreek flatbread)', defaultQty: 3, unit: 'piece',
          kcalPerUnit: 118, proteinG: 3.5, carbsG: 17.0, fatG: 4.0),
      DishComponent(name: 'Dahi (curd/yogurt)', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 60, proteinG: 3.5, carbsG: 4.5, fatG: 3.0),
      DishComponent(name: 'Mango chunda / pickle', defaultQty: 1, unit: 'tsp',
          kcalPerUnit: 22, proteinG: 0.1, carbsG: 5.5, fatG: 0.0),
    ]),

    CompositeDish(name: 'Pesarattu', emoji: '🫔', region: 'Andhra Pradesh',
      category: 'breakfast', isVegetarian: true, components: [
      DishComponent(name: 'Pesarattu (green moong dosa)', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 105, proteinG: 5.5, carbsG: 16.0, fatG: 2.0),
      DishComponent(name: 'Upma stuffing (optional)', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 90, proteinG: 2.5, carbsG: 14.0, fatG: 2.5),
      DishComponent(name: 'Ginger chutney', defaultQty: 1, unit: 'tbsp',
          kcalPerUnit: 20, proteinG: 0.5, carbsG: 3.5, fatG: 0.5),
    ]),

    // ═══════════════════════════════════════════════════════════════
    // BENGALI / EAST INDIAN
    // ═══════════════════════════════════════════════════════════════

    CompositeDish(name: 'Luchi with Aloo Dum', emoji: '🍳', region: 'West Bengal',
      category: 'bengali', isVegetarian: true, components: [
      DishComponent(name: 'Luchi (deep-fried puffy bread)', defaultQty: 4, unit: 'piece',
          kcalPerUnit: 88, proteinG: 2.0, carbsG: 11.5, fatG: 4.0),
      DishComponent(name: 'Aloo Dum (spiced potato)', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 120, proteinG: 2.5, carbsG: 20.0, fatG: 4.0),
    ]),

    CompositeDish(name: 'Luchi with Chholar Dal', emoji: '🫘', region: 'West Bengal',
      category: 'bengali', isVegetarian: true, components: [
      DishComponent(name: 'Luchi (deep-fried puffy bread)', defaultQty: 4, unit: 'piece',
          kcalPerUnit: 88, proteinG: 2.0, carbsG: 11.5, fatG: 4.0),
      DishComponent(name: 'Chholar Dal (Bengal gram)', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 145, proteinG: 8.5, carbsG: 22.0, fatG: 3.5),
    ]),

    CompositeDish(name: 'Maacher Jhol with Rice', emoji: '🐟', region: 'West Bengal',
      category: 'bengali', isVegetarian: false, components: [
      DishComponent(name: 'Cooked white rice', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 200, proteinG: 4.0, carbsG: 44.0, fatG: 0.5),
      DishComponent(name: 'Maacher Jhol (fish curry)', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 150, proteinG: 15.0, carbsG: 5.0, fatG: 7.5),
    ]),

    CompositeDish(name: 'Kolkata Chicken Biryani', emoji: '🍚', region: 'West Bengal',
      category: 'bengali', isVegetarian: false, components: [
      DishComponent(name: 'Kolkata biryani rice', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 235, proteinG: 6.0, carbsG: 44.0, fatG: 5.0),
      DishComponent(name: 'Chicken piece', defaultQty: 1, unit: 'piece',
          kcalPerUnit: 110, proteinG: 16.0, carbsG: 1.5, fatG: 4.5),
      DishComponent(name: 'Potato (aloo)', defaultQty: 1, unit: 'piece',
          kcalPerUnit: 70, proteinG: 1.5, carbsG: 15.0, fatG: 0.1),
      DishComponent(name: 'Boiled egg', defaultQty: 1, unit: 'piece',
          kcalPerUnit: 77, proteinG: 6.5, carbsG: 0.5, fatG: 5.0),
      DishComponent(name: 'Raita', defaultQty: 3, unit: 'tbsp',
          kcalPerUnit: 18, proteinG: 1.0, carbsG: 2.0, fatG: 0.8),
    ]),

    CompositeDish(name: 'Kolkata Egg Roll', emoji: '🥚', region: 'West Bengal',
      category: 'bengali', isVegetarian: false, components: [
      DishComponent(name: 'Paratha (maida, shallow fried)', defaultQty: 1, unit: 'piece',
          kcalPerUnit: 185, proteinG: 4.5, carbsG: 28.0, fatG: 6.5),
      DishComponent(name: 'Egg (pan-fried)', defaultQty: 1, unit: 'piece',
          kcalPerUnit: 90, proteinG: 6.5, carbsG: 0.5, fatG: 7.0),
      DishComponent(name: 'Onion, chilli, mustard sauce', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 20, proteinG: 0.5, carbsG: 4.0, fatG: 0.3),
    ]),

    CompositeDish(name: 'Jhalmuri', emoji: '🌀', region: 'West Bengal / Odisha',
      category: 'bengali', isVegetarian: true, components: [
      DishComponent(name: 'Puffed rice (murmura)', defaultQty: 1, unit: 'cup',
          kcalPerUnit: 55, proteinG: 1.0, carbsG: 12.0, fatG: 0.2),
      DishComponent(name: 'Mustard oil', defaultQty: 0.5, unit: 'tsp',
          kcalPerUnit: 22, proteinG: 0.0, carbsG: 0.0, fatG: 2.5),
      DishComponent(name: 'Onion, tomato, green chilli', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 20, proteinG: 0.5, carbsG: 4.0, fatG: 0.1),
      DishComponent(name: 'Chanachur / sev', defaultQty: 2, unit: 'tbsp',
          kcalPerUnit: 50, proteinG: 1.5, carbsG: 6.0, fatG: 2.0),
    ]),

    // ═══════════════════════════════════════════════════════════════
    // GUJARATI / WEST INDIA
    // ═══════════════════════════════════════════════════════════════

    CompositeDish(name: 'Dhokla with Chutney', emoji: '🟡', region: 'Gujarat',
      category: 'gujarati', isVegetarian: true, components: [
      DishComponent(name: 'Dhokla (steamed chickpea cake)', defaultQty: 4, unit: 'piece',
          kcalPerUnit: 55, proteinG: 2.5, carbsG: 9.5, fatG: 1.0),
      DishComponent(name: 'Green chutney', defaultQty: 2, unit: 'tbsp',
          kcalPerUnit: 15, proteinG: 0.5, carbsG: 2.0, fatG: 0.5),
    ]),

    CompositeDish(name: 'Fafda Jalebi', emoji: '🟠', region: 'Gujarat',
      category: 'gujarati', isVegetarian: true, components: [
      DishComponent(name: 'Fafda (gram flour strips)', defaultQty: 4, unit: 'piece',
          kcalPerUnit: 65, proteinG: 2.0, carbsG: 8.5, fatG: 3.0),
      DishComponent(name: 'Jalebi', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 80, proteinG: 0.8, carbsG: 18.0, fatG: 2.5),
      DishComponent(name: 'Papaya chutney', defaultQty: 1, unit: 'tbsp',
          kcalPerUnit: 20, proteinG: 0.2, carbsG: 5.0, fatG: 0.0),
    ]),

    CompositeDish(name: 'Undhiyu with Puri', emoji: '🥘', region: 'Gujarat',
      category: 'gujarati', isVegetarian: true, components: [
      DishComponent(name: 'Undhiyu (mixed winter veg)', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 180, proteinG: 5.5, carbsG: 20.0, fatG: 9.0),
      DishComponent(name: 'Puri (deep fried)', defaultQty: 3, unit: 'piece',
          kcalPerUnit: 95, proteinG: 2.0, carbsG: 12.5, fatG: 4.5),
    ]),

    CompositeDish(name: 'Handvo with Chutney', emoji: '🟫', region: 'Gujarat',
      category: 'gujarati', isVegetarian: true, components: [
      DishComponent(name: 'Handvo (lentil-veg cake)', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 145, proteinG: 6.0, carbsG: 22.0, fatG: 4.5),
      DishComponent(name: 'Green chutney', defaultQty: 2, unit: 'tbsp',
          kcalPerUnit: 15, proteinG: 0.5, carbsG: 2.0, fatG: 0.5),
    ]),

    CompositeDish(name: 'Khakhra with Dahi', emoji: '🫓', region: 'Gujarat',
      category: 'gujarati', isVegetarian: true, components: [
      DishComponent(name: 'Khakhra (crisp flatbread)', defaultQty: 3, unit: 'piece',
          kcalPerUnit: 55, proteinG: 1.8, carbsG: 9.0, fatG: 1.5),
      DishComponent(name: 'Dahi (curd/yogurt)', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 60, proteinG: 3.5, carbsG: 4.5, fatG: 3.0),
    ]),

    // ═══════════════════════════════════════════════════════════════
    // KERALA / KARNATAKA
    // ═══════════════════════════════════════════════════════════════

    CompositeDish(name: 'Kerala Parotta Chicken Curry', emoji: '🍗', region: 'Kerala',
      category: 'kerala', isVegetarian: false, components: [
      DishComponent(name: 'Kerala parotta (layered)', defaultQty: 3, unit: 'piece',
          kcalPerUnit: 175, proteinG: 4.5, carbsG: 28.0, fatG: 5.5),
      DishComponent(name: 'Kerala chicken curry', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 210, proteinG: 20.0, carbsG: 6.0, fatG: 12.0),
    ]),

    CompositeDish(name: 'Fish Curry Rice', emoji: '🐟', region: 'Kerala / Goa / Bengal',
      category: 'kerala', isVegetarian: false, components: [
      DishComponent(name: 'Cooked white rice', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 200, proteinG: 4.0, carbsG: 44.0, fatG: 0.5),
      DishComponent(name: 'Fish curry', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 160, proteinG: 18.0, carbsG: 6.0, fatG: 7.0),
    ]),

    CompositeDish(name: 'Prawn Curry Rice', emoji: '🦐', region: 'Goa / Kerala',
      category: 'kerala', isVegetarian: false, components: [
      DishComponent(name: 'Cooked white rice', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 200, proteinG: 4.0, carbsG: 44.0, fatG: 0.5),
      DishComponent(name: 'Prawn / shrimp curry', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 155, proteinG: 18.5, carbsG: 5.0, fatG: 6.5),
    ]),

    CompositeDish(name: 'Neer Dosa with Chicken Curry', emoji: '🫔', region: 'Karnataka (Coastal)',
      category: 'kerala', isVegetarian: false, components: [
      DishComponent(name: 'Neer dosa (thin rice)', defaultQty: 4, unit: 'piece',
          kcalPerUnit: 60, proteinG: 1.2, carbsG: 13.0, fatG: 0.2),
      DishComponent(name: 'Chicken curry', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 200, proteinG: 20.0, carbsG: 6.0, fatG: 10.0),
    ]),

    // ═══════════════════════════════════════════════════════════════
    // NON-VEG DISHES
    // ═══════════════════════════════════════════════════════════════

    CompositeDish(name: 'Butter Chicken', emoji: '🍗', region: 'Punjab / North India',
      category: 'nonveg', isVegetarian: false, components: [
      DishComponent(name: 'Butter chicken (makhani gravy)', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 250, proteinG: 22.0, carbsG: 10.0, fatG: 14.0),
      DishComponent(name: 'Butter Naan', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 150, proteinG: 4.0, carbsG: 26.0, fatG: 4.0),
    ]),

    CompositeDish(name: 'Chicken Biryani', emoji: '🍚', region: 'Hyderabad / Pan India',
      category: 'nonveg', isVegetarian: false, components: [
      DishComponent(name: 'Biryani rice (basmati)', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 220, proteinG: 5.0, carbsG: 42.0, fatG: 4.5),
      DishComponent(name: 'Chicken pieces', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 110, proteinG: 16.0, carbsG: 1.5, fatG: 4.5),
      DishComponent(name: 'Raita', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 55, proteinG: 3.0, carbsG: 5.5, fatG: 2.0),
    ]),

    CompositeDish(name: 'Mutton Biryani', emoji: '🍚', region: 'Hyderabad / Lucknow',
      category: 'nonveg', isVegetarian: false, components: [
      DishComponent(name: 'Biryani rice (basmati)', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 220, proteinG: 5.0, carbsG: 42.0, fatG: 4.5),
      DishComponent(name: 'Mutton pieces (bone-in)', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 130, proteinG: 14.0, carbsG: 0.0, fatG: 8.0),
      DishComponent(name: 'Raita', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 55, proteinG: 3.0, carbsG: 5.5, fatG: 2.0),
      DishComponent(name: 'Salan (mirchi gravy)', defaultQty: 2, unit: 'tbsp',
          kcalPerUnit: 40, proteinG: 0.8, carbsG: 4.0, fatG: 2.5),
    ]),

    CompositeDish(name: 'Mutton Rogan Josh', emoji: '🍲', region: 'Kashmir',
      category: 'nonveg', isVegetarian: false, components: [
      DishComponent(name: 'Mutton Rogan Josh', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 265, proteinG: 22.0, carbsG: 6.0, fatG: 17.0),
      DishComponent(name: 'Steamed white rice', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 200, proteinG: 4.0, carbsG: 44.0, fatG: 0.5),
    ]),

    CompositeDish(name: 'Chicken Tikka', emoji: '🍢', region: 'Punjab / North India',
      category: 'nonveg', isVegetarian: false, components: [
      DishComponent(name: 'Chicken tikka (grilled)', defaultQty: 4, unit: 'piece',
          kcalPerUnit: 65, proteinG: 9.5, carbsG: 1.0, fatG: 2.5),
      DishComponent(name: 'Mint chutney', defaultQty: 2, unit: 'tbsp',
          kcalPerUnit: 15, proteinG: 0.5, carbsG: 2.0, fatG: 0.5),
      DishComponent(name: 'Onion & lemon salad', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 15, proteinG: 0.5, carbsG: 3.0, fatG: 0.1),
      DishComponent(name: 'Roti / Naan', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 71, proteinG: 2.5, carbsG: 13.0, fatG: 1.5),
    ]),

    CompositeDish(name: 'Keema Pav', emoji: '🥩', region: 'Mumbai / Hyderabad',
      category: 'nonveg', isVegetarian: false, components: [
      DishComponent(name: 'Mutton / chicken keema', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 215, proteinG: 18.0, carbsG: 6.0, fatG: 13.0),
      DishComponent(name: 'Pav (dinner roll)', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 120, proteinG: 3.5, carbsG: 20.5, fatG: 3.8),
      DishComponent(name: 'Butter (for toast)', defaultQty: 1, unit: 'tsp',
          kcalPerUnit: 34, proteinG: 0.0, carbsG: 0.0, fatG: 3.8),
    ]),

    CompositeDish(name: 'Egg Curry Rice', emoji: '🥚', region: 'Pan India',
      category: 'nonveg', isVegetarian: false, components: [
      DishComponent(name: 'Cooked white rice', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 200, proteinG: 4.0, carbsG: 44.0, fatG: 0.5),
      DishComponent(name: 'Egg curry (2 eggs)', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 175, proteinG: 14.0, carbsG: 5.0, fatG: 11.0),
    ]),

    CompositeDish(name: 'Chicken 65 with Rice', emoji: '🍗', region: 'South India',
      category: 'nonveg', isVegetarian: false, components: [
      DishComponent(name: 'Cooked white rice', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 200, proteinG: 4.0, carbsG: 44.0, fatG: 0.5),
      DishComponent(name: 'Chicken 65 (fried)', defaultQty: 6, unit: 'piece',
          kcalPerUnit: 55, proteinG: 7.0, carbsG: 2.0, fatG: 2.5),
      DishComponent(name: 'Onion raita', defaultQty: 3, unit: 'tbsp',
          kcalPerUnit: 20, proteinG: 1.0, carbsG: 2.5, fatG: 0.8),
    ]),

    CompositeDish(name: 'Tandoori Chicken', emoji: '🍗', region: 'Punjab / North India',
      category: 'nonveg', isVegetarian: false, components: [
      DishComponent(name: 'Tandoori chicken (half)', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 265, proteinG: 38.0, carbsG: 3.0, fatG: 11.0),
      DishComponent(name: 'Butter Naan', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 150, proteinG: 4.0, carbsG: 26.0, fatG: 4.0),
      DishComponent(name: 'Mint chutney & onion', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 20, proteinG: 0.5, carbsG: 4.0, fatG: 0.3),
    ]),

    // ═══════════════════════════════════════════════════════════════
    // FAST FOOD / FUSION
    // ═══════════════════════════════════════════════════════════════

    CompositeDish(name: 'Chicken Kathi Roll', emoji: '🌯', region: 'Kolkata / Pan India',
      category: 'fusion', isVegetarian: false, components: [
      DishComponent(name: 'Paratha wrap (maida)', defaultQty: 1, unit: 'piece',
          kcalPerUnit: 185, proteinG: 4.5, carbsG: 28.0, fatG: 6.5),
      DishComponent(name: 'Chicken tikka filling', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 120, proteinG: 15.0, carbsG: 3.0, fatG: 5.0),
      DishComponent(name: 'Onion, chilli, chutney', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 25, proteinG: 0.5, carbsG: 5.0, fatG: 0.3),
    ]),

    CompositeDish(name: 'Veg Kathi Roll', emoji: '🌯', region: 'Kolkata / Pan India',
      category: 'fusion', isVegetarian: true, components: [
      DishComponent(name: 'Paratha wrap (maida)', defaultQty: 1, unit: 'piece',
          kcalPerUnit: 185, proteinG: 4.5, carbsG: 28.0, fatG: 6.5),
      DishComponent(name: 'Paneer / potato filling', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 110, proteinG: 6.0, carbsG: 8.0, fatG: 6.5),
      DishComponent(name: 'Onion, chilli, chutney', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 25, proteinG: 0.5, carbsG: 5.0, fatG: 0.3),
    ]),

    CompositeDish(name: 'Bombay Sandwich', emoji: '🥪', region: 'Mumbai',
      category: 'fusion', isVegetarian: true, components: [
      DishComponent(name: 'White bread slices', defaultQty: 3, unit: 'piece',
          kcalPerUnit: 68, proteinG: 2.5, carbsG: 12.5, fatG: 1.0),
      DishComponent(name: 'Potato & veg filling', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 65, proteinG: 1.5, carbsG: 12.0, fatG: 1.5),
      DishComponent(name: 'Butter', defaultQty: 1, unit: 'tsp',
          kcalPerUnit: 34, proteinG: 0.0, carbsG: 0.0, fatG: 3.8),
      DishComponent(name: 'Green chutney', defaultQty: 2, unit: 'tbsp',
          kcalPerUnit: 15, proteinG: 0.5, carbsG: 2.0, fatG: 0.5),
    ]),

    CompositeDish(name: 'Masala Chai with Biscuits', emoji: '☕', region: 'Pan India',
      category: 'fusion', isVegetarian: true, components: [
      DishComponent(name: 'Masala chai (milk + sugar)', defaultQty: 1, unit: 'cup',
          kcalPerUnit: 65, proteinG: 2.0, carbsG: 9.5, fatG: 2.0),
      DishComponent(name: 'Marie / cream biscuits', defaultQty: 4, unit: 'piece',
          kcalPerUnit: 30, proteinG: 0.5, carbsG: 5.0, fatG: 1.0),
    ]),

    CompositeDish(name: 'Roti with Sabzi & Dal', emoji: '🍽️', region: 'Pan India',
      category: 'north', isVegetarian: true, components: [
      DishComponent(name: 'Roti / Chapati', defaultQty: 3, unit: 'piece',
          kcalPerUnit: 71, proteinG: 2.5, carbsG: 13.0, fatG: 1.5),
      DishComponent(name: 'Seasonal vegetable sabzi', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 85, proteinG: 2.5, carbsG: 10.0, fatG: 4.0),
      DishComponent(name: 'Dal (toor/masoor)', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 105, proteinG: 7.0, carbsG: 18.0, fatG: 1.0),
    ]),

    CompositeDish(name: 'Veg Biryani', emoji: '🍚', region: 'Pan India',
      category: 'north', isVegetarian: true, components: [
      DishComponent(name: 'Veg biryani rice', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 195, proteinG: 4.5, carbsG: 38.0, fatG: 4.0),
      DishComponent(name: 'Mixed vegetables (in biryani)', defaultQty: 0.5, unit: 'katori',
          kcalPerUnit: 45, proteinG: 1.5, carbsG: 8.0, fatG: 0.5),
      DishComponent(name: 'Raita', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 55, proteinG: 3.0, carbsG: 5.5, fatG: 2.0),
    ]),

    CompositeDish(name: 'Khichdi with Kadhi', emoji: '🫕', region: 'Gujarat / Pan India',
      category: 'north', isVegetarian: true, components: [
      DishComponent(name: 'Dal Khichdi (rice-lentil)', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 190, proteinG: 7.0, carbsG: 36.0, fatG: 2.5),
      DishComponent(name: 'Ghee', defaultQty: 1, unit: 'tsp',
          kcalPerUnit: 45, proteinG: 0.0, carbsG: 0.0, fatG: 5.0),
      DishComponent(name: 'Kadhi (yogurt curry)', defaultQty: 0.5, unit: 'katori',
          kcalPerUnit: 120, proteinG: 4.5, carbsG: 12.0, fatG: 6.0),
      DishComponent(name: 'Papad (roasted)', defaultQty: 1, unit: 'piece',
          kcalPerUnit: 35, proteinG: 2.0, carbsG: 5.0, fatG: 0.8),
    ]),

    CompositeDish(name: 'Haleem with Roti', emoji: '🍲', region: 'Hyderabad',
      category: 'nonveg', isVegetarian: false, components: [
      DishComponent(name: 'Haleem (slow-cooked meat-wheat)', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 260, proteinG: 20.0, carbsG: 22.0, fatG: 10.0),
      DishComponent(name: 'Roti / Chapati', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 71, proteinG: 2.5, carbsG: 13.0, fatG: 1.5),
      DishComponent(name: 'Fried onion & lemon', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 25, proteinG: 0.5, carbsG: 4.0, fatG: 0.8),
    ]),

    CompositeDish(name: 'Puran Poli with Ghee', emoji: '🟡', region: 'Maharashtra / Karnataka',
      category: 'breakfast', isVegetarian: true, components: [
      DishComponent(name: 'Puran Poli (sweet flatbread)', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 210, proteinG: 5.0, carbsG: 38.0, fatG: 4.5),
      DishComponent(name: 'Ghee', defaultQty: 1, unit: 'tsp',
          kcalPerUnit: 45, proteinG: 0.0, carbsG: 0.0, fatG: 5.0),
      DishComponent(name: 'Dahi (curd/yogurt)', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 60, proteinG: 3.5, carbsG: 4.5, fatG: 3.0),
    ]),

    CompositeDish(name: 'Usal Pav', emoji: '🫘', region: 'Maharashtra',
      category: 'street', isVegetarian: true, components: [
      DishComponent(name: 'Pav (dinner roll)', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 120, proteinG: 3.5, carbsG: 20.5, fatG: 3.8),
      DishComponent(name: 'Usal (sprouted lentil curry)', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 140, proteinG: 9.0, carbsG: 22.0, fatG: 2.5),
      DishComponent(name: 'Farsan (sev/chivda)', defaultQty: 1, unit: 'tbsp',
          kcalPerUnit: 55, proteinG: 1.5, carbsG: 7.0, fatG: 2.5),
    ]),

    CompositeDish(name: 'Ragda Pattice', emoji: '🟡', region: 'Mumbai / Gujarat',
      category: 'street', isVegetarian: true, components: [
      DishComponent(name: 'Aloo Tikki (potato patty)', defaultQty: 2, unit: 'piece',
          kcalPerUnit: 110, proteinG: 2.0, carbsG: 16.0, fatG: 4.0),
      DishComponent(name: 'Ragda (white peas curry)', defaultQty: 1, unit: 'katori',
          kcalPerUnit: 120, proteinG: 7.0, carbsG: 20.0, fatG: 1.5),
      DishComponent(name: 'Chutneys (sweet + green)', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 40, proteinG: 0.5, carbsG: 9.0, fatG: 0.2),
      DishComponent(name: 'Sev & onion', defaultQty: 1, unit: 'serving',
          kcalPerUnit: 45, proteinG: 1.2, carbsG: 6.0, fatG: 2.0),
    ]),

  ];

  // ─────────────────────────────────────────────────────────────────────────
  // PUBLIC API
  // ─────────────────────────────────────────────────────────────────────────

  /// Returns all dishes.
  static List<CompositeDish> get all => _dishes;

  /// Returns all unique categories.
  static List<String> get categories =>
      _dishes.map((d) => d.category).toSet().toList();

  /// Returns dishes filtered by category.
  static List<CompositeDish> byCategory(String category) =>
      _dishes.where((d) => d.category == category).toList();

  /// Fuzzy search: returns matching dishes for a query string.
  static List<CompositeDish> search(String query) {
    if (query.isEmpty) return [];
    final q = query.toLowerCase().trim();
    return _dishes.where((d) {
      final name = d.name.toLowerCase();
      return name == q ||
          name.startsWith(q) ||
          name.contains(q) ||
          _aliases(d).any((a) => a.contains(q));
    }).toList();
  }

  static List<String> _aliases(CompositeDish d) {
    return switch (d.name) {
      'Pav Bhaji'                  => ['pav', 'pavbhaji', 'pao bhaji'],
      'Vada Pav'                   => ['vadapav', 'vada', 'wada pav'],
      'Misal Pav'                  => ['misal', 'misalpav'],
      'Pani Puri'                  => ['golgappa', 'panipuri', 'puchka', 'gup chup', 'gupchup'],
      'Dahi Puri'                  => ['dahipuri', 'dahi golgappa'],
      'Sev Puri'                   => ['sevpuri'],
      'Bhel Puri'                  => ['bhelpuri', 'bhel'],
      'Papdi Chaat'                => ['papdichaat', 'papri chaat'],
      'Dahi Bhalla'                => ['dahibhalla', 'dahi vada', 'dahivada'],
      'Aloo Tikki Chaat'           => ['aloo tikki', 'alootikki'],
      'Raj Kachori'                => ['rajkachori'],
      'Chole Bhature'              => ['cholebhature', 'chhole bhature', 'bhature'],
      'Samosa Chaat'               => ['samosa'],
      'Dabeli'                     => ['kutchi dabeli'],
      'Kachori Sabzi'              => ['kachori', 'pyaaz kachori'],
      'Bread Pakoda'               => ['breadpakoda', 'bread pakora'],
      'Masala Dosa'                => ['masaladosa', 'masala dose'],
      'Plain Dosa'                 => ['dosa', 'dose'],
      'Rava Dosa'                  => ['ravadosa', 'rava dose', 'suji dosa'],
      'Uttapam'                    => ['oothapam', 'uthappam'],
      'Idli Sambar'                => ['idli', 'idly', 'idlisambar'],
      'Medu Vada'                  => ['medu', 'meduvada', 'urad vada'],
      'Set Dosa'                   => ['setdosa'],
      'Bisi Bele Bath'             => ['bisibelebath', 'bisi bele'],
      'Ven Pongal'                 => ['venpongal', 'pongal', 'khichdi pongal'],
      'Curd Rice'                  => ['thayir sadam', 'dahi chawal', 'dahichawal'],
      'Sambar Rice'                => ['sambar chawal'],
      'Appam with Stew'            => ['appam', 'aappam'],
      'Puttu with Kadala Curry'    => ['puttu', 'kadala curry'],
      'Dal Roti'                   => ['dalroti', 'dal chapati'],
      'Dal Rice'                   => ['dalrice', 'dal chawal', 'dal bhat'],
      'Dal Makhani with Naan'      => ['dal makhani', 'dalmakhani', 'maa ki dal'],
      'Palak Paneer with Roti'     => ['palak paneer', 'palakpaneer', 'spinach paneer'],
      'Rajma Chawal'               => ['rajma rice', 'rajmachawal', 'kidney beans rice'],
      'Kadhi Chawal'               => ['kadhi rice', 'kadhichawal', 'kadi chawal'],
      'Matar Paneer with Roti'     => ['matar paneer', 'matarpaneer', 'peas paneer'],
      'Paneer Tikka Masala'        => ['paneer tikka', 'ptm'],
      'Puri Bhaji'                 => ['puri', 'aloo puri', 'poori bhaji'],
      'Sarson da Saag Makki Roti'  => ['sarson saag', 'makki roti', 'sarson'],
      'Litti Chokha'               => ['litti', 'littichokha'],
      'Dal Baati Churma'           => ['dal baati', 'baati', 'dalbaati'],
      'Aloo Paratha'               => ['alooparatha', 'potato paratha'],
      'Methi Paratha'              => ['methiparatha'],
      'Poha'                       => ['chivda', 'beaten rice', 'poha chai', 'kanda poha'],
      'Upma'                       => ['suji upma', 'rava upma'],
      'Sabudana Khichdi'           => ['sabudana', 'sago khichdi', 'tapioca'],
      'Egg Bhurji with Pav'        => ['egg bhurji', 'anda bhurji', 'andabhurji'],
      'Bread Omelette'             => ['bread omelet', 'egg toast'],
      'Thepla with Dahi'           => ['thepla'],
      'Pesarattu'                  => ['green moong dosa', 'pesara attu'],
      'Luchi with Aloo Dum'        => ['luchi', 'aloo dum'],
      'Luchi with Chholar Dal'     => ['chholar dal'],
      'Maacher Jhol with Rice'     => ['maacher jhol', 'macher jhol', 'fish jhol'],
      'Kolkata Chicken Biryani'    => ['kolkata biryani'],
      'Kolkata Egg Roll'           => ['egg roll', 'kathi roll egg'],
      'Jhalmuri'                   => ['jhal muri', 'jhalmuri'],
      'Dhokla with Chutney'        => ['dhokla', 'khaman'],
      'Fafda Jalebi'               => ['fafda', 'jalebi'],
      'Undhiyu with Puri'          => ['undhiyu'],
      'Handvo with Chutney'        => ['handvo'],
      'Khakhra with Dahi'          => ['khakhra'],
      'Kerala Parotta Chicken Curry' => ['parotta', 'kerala parotta'],
      'Fish Curry Rice'            => ['fish curry', 'meen curry'],
      'Prawn Curry Rice'           => ['prawn curry', 'shrimp curry'],
      'Neer Dosa with Chicken Curry' => ['neer dosa', 'neerdosa'],
      'Butter Chicken'             => ['makhani', 'murgh makhani'],
      'Chicken Biryani'            => ['biryani', 'hyderabadi biryani', 'dum biryani'],
      'Mutton Biryani'             => ['mutton biryani', 'gosht biryani'],
      'Mutton Rogan Josh'          => ['rogan josh', 'roganjosh'],
      'Chicken Tikka'              => ['tikka'],
      'Keema Pav'                  => ['keema', 'kheema'],
      'Egg Curry Rice'             => ['egg curry', 'anda curry'],
      'Chicken 65 with Rice'       => ['chicken 65', 'chicken65'],
      'Tandoori Chicken'           => ['tandoori'],
      'Chicken Kathi Roll'         => ['kathi roll', 'chicken roll'],
      'Veg Kathi Roll'             => ['veg roll', 'paneer roll'],
      'Bombay Sandwich'            => ['bombay toast', 'mumbai sandwich'],
      'Masala Chai with Biscuits'  => ['chai biscuit', 'tea biscuit'],
      'Roti with Sabzi & Dal'      => ['roti sabzi', 'roti dal sabzi'],
      'Veg Biryani'                => ['vegetable biryani', 'vegbiryani'],
      'Khichdi with Kadhi'         => ['khichdi', 'dal khichdi'],
      'Haleem with Roti'           => ['haleem'],
      'Puran Poli with Ghee'       => ['puran poli', 'puranpoli', 'obbattu'],
      'Usal Pav'                   => ['usal', 'usalpav'],
      'Ragda Pattice'              => ['ragda pattice', 'ragda patties'],
      _                            => [],
    };
  }
}
