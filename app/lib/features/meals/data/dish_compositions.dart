/// Dish decomposition registry for common Indian composite dishes.
///
/// Each [CompositeDish] breaks down into [DishComponent]s with default
/// quantities, so the user can log each component individually for accurate
/// per-ingredient macro tracking instead of a black-box total.

class DishComponent {
  final String name;
  final double defaultQty;  // in [unit]
  final String unit;        // 'piece', 'g', 'ml', 'katori'
  final int kcalPerUnit;    // calories per 1 unit (home-cooked)
  final double proteinG;    // g per 1 unit
  final double carbsG;      // g per 1 unit
  final double fatG;        // g per 1 unit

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
  final bool isVegetarian;
  final List<DishComponent> components;

  const CompositeDish({
    required this.name,
    required this.emoji,
    required this.region,
    required this.isVegetarian,
    required this.components,
  });

  int get totalKcal       => components.fold(0, (s, c) => s + c.totalKcal.round());
  double get totalProtein => components.fold(0.0, (s, c) => s + c.totalProtein);
  double get totalCarbs   => components.fold(0.0, (s, c) => s + c.totalCarbs);
  double get totalFat     => components.fold(0.0, (s, c) => s + c.totalFat);

  /// Returns components grouped for display: "2× Pav + Pav Bhaji masala"
  String get compositionSummary {
    return components.map((c) {
      final qty = c.defaultQty % 1 == 0
          ? c.defaultQty.toInt().toString()
          : c.defaultQty.toStringAsFixed(1);
      return '$qty× ${c.name}';
    }).join(' + ');
  }
}

class DishCompositions {
  static const List<CompositeDish> _dishes = [
    // ── Street Food ───────────────────────────────────────────────────────────
    CompositeDish(
      name: 'Pav Bhaji',
      emoji: '🫓',
      region: 'Maharashtra',
      isVegetarian: true,
      components: [
        DishComponent(name: 'Pav (dinner roll)', defaultQty: 2, unit: 'piece',
            kcalPerUnit: 120, proteinG: 3.5, carbsG: 20.5, fatG: 3.8),
        DishComponent(name: 'Pav Bhaji masala', defaultQty: 1, unit: 'katori',
            kcalPerUnit: 135, proteinG: 3.2, carbsG: 18.0, fatG: 5.5),
        DishComponent(name: 'Butter (for toast)', defaultQty: 1, unit: 'tsp',
            kcalPerUnit: 34, proteinG: 0.0, carbsG: 0.0, fatG: 3.8),
      ],
    ),
    CompositeDish(
      name: 'Vada Pav',
      emoji: '🍔',
      region: 'Maharashtra',
      isVegetarian: true,
      components: [
        DishComponent(name: 'Pav (dinner roll)', defaultQty: 1, unit: 'piece',
            kcalPerUnit: 120, proteinG: 3.5, carbsG: 20.5, fatG: 3.8),
        DishComponent(name: 'Batata Vada', defaultQty: 1, unit: 'piece',
            kcalPerUnit: 145, proteinG: 3.0, carbsG: 18.0, fatG: 6.5),
        DishComponent(name: 'Green chutney', defaultQty: 1, unit: 'tbsp',
            kcalPerUnit: 15, proteinG: 0.5, carbsG: 2.0, fatG: 0.5),
        DishComponent(name: 'Dry garlic chutney', defaultQty: 1, unit: 'tsp',
            kcalPerUnit: 20, proteinG: 0.5, carbsG: 2.5, fatG: 0.8),
      ],
    ),
    CompositeDish(
      name: 'Pani Puri',
      emoji: '🫧',
      region: 'North India / West India',
      isVegetarian: true,
      components: [
        DishComponent(name: 'Puri (crispy shell)', defaultQty: 6, unit: 'piece',
            kcalPerUnit: 18, proteinG: 0.4, carbsG: 2.8, fatG: 0.6),
        DishComponent(name: 'Potato & chickpea filling', defaultQty: 1, unit: 'katori',
            kcalPerUnit: 80, proteinG: 3.0, carbsG: 15.0, fatG: 0.5),
        DishComponent(name: 'Spiced tamarind water', defaultQty: 1, unit: 'cup',
            kcalPerUnit: 30, proteinG: 0.5, carbsG: 7.0, fatG: 0.1),
      ],
    ),
    CompositeDish(
      name: 'Chole Bhature',
      emoji: '🫘',
      region: 'Punjab',
      isVegetarian: true,
      components: [
        DishComponent(name: 'Bhatura', defaultQty: 2, unit: 'piece',
            kcalPerUnit: 210, proteinG: 5.0, carbsG: 32.0, fatG: 7.5),
        DishComponent(name: 'Chole (chickpea curry)', defaultQty: 1, unit: 'katori',
            kcalPerUnit: 180, proteinG: 9.5, carbsG: 28.0, fatG: 4.5),
        DishComponent(name: 'Onion & salad', defaultQty: 1, unit: 'serving',
            kcalPerUnit: 15, proteinG: 0.3, carbsG: 3.0, fatG: 0.1),
      ],
    ),

    // ── South Indian ──────────────────────────────────────────────────────────
    CompositeDish(
      name: 'Masala Dosa',
      emoji: '🫔',
      region: 'South India',
      isVegetarian: true,
      components: [
        DishComponent(name: 'Dosa (rice crepe)', defaultQty: 1, unit: 'piece',
            kcalPerUnit: 112, proteinG: 2.5, carbsG: 20.0, fatG: 2.8),
        DishComponent(name: 'Potato masala filling', defaultQty: 1, unit: 'katori',
            kcalPerUnit: 95, proteinG: 2.2, carbsG: 16.0, fatG: 3.0),
        DishComponent(name: 'Sambar', defaultQty: 1, unit: 'katori',
            kcalPerUnit: 55, proteinG: 2.8, carbsG: 9.0, fatG: 1.0),
        DishComponent(name: 'Coconut chutney', defaultQty: 2, unit: 'tbsp',
            kcalPerUnit: 40, proteinG: 0.5, carbsG: 2.0, fatG: 3.5),
      ],
    ),
    CompositeDish(
      name: 'Plain Dosa',
      emoji: '🫔',
      region: 'South India',
      isVegetarian: true,
      components: [
        DishComponent(name: 'Dosa (rice crepe)', defaultQty: 2, unit: 'piece',
            kcalPerUnit: 112, proteinG: 2.5, carbsG: 20.0, fatG: 2.8),
        DishComponent(name: 'Sambar', defaultQty: 1, unit: 'katori',
            kcalPerUnit: 55, proteinG: 2.8, carbsG: 9.0, fatG: 1.0),
        DishComponent(name: 'Coconut chutney', defaultQty: 2, unit: 'tbsp',
            kcalPerUnit: 40, proteinG: 0.5, carbsG: 2.0, fatG: 3.5),
      ],
    ),
    CompositeDish(
      name: 'Idli Sambar',
      emoji: '🟤',
      region: 'South India',
      isVegetarian: true,
      components: [
        DishComponent(name: 'Idli (steamed rice cake)', defaultQty: 3, unit: 'piece',
            kcalPerUnit: 40, proteinG: 1.5, carbsG: 8.0, fatG: 0.2),
        DishComponent(name: 'Sambar', defaultQty: 1, unit: 'katori',
            kcalPerUnit: 55, proteinG: 2.8, carbsG: 9.0, fatG: 1.0),
        DishComponent(name: 'Coconut chutney', defaultQty: 2, unit: 'tbsp',
            kcalPerUnit: 40, proteinG: 0.5, carbsG: 2.0, fatG: 3.5),
      ],
    ),
    CompositeDish(
      name: 'Medu Vada',
      emoji: '🍩',
      region: 'South India',
      isVegetarian: true,
      components: [
        DishComponent(name: 'Medu Vada', defaultQty: 2, unit: 'piece',
            kcalPerUnit: 97, proteinG: 3.5, carbsG: 12.0, fatG: 4.0),
        DishComponent(name: 'Sambar', defaultQty: 1, unit: 'katori',
            kcalPerUnit: 55, proteinG: 2.8, carbsG: 9.0, fatG: 1.0),
        DishComponent(name: 'Coconut chutney', defaultQty: 1, unit: 'tbsp',
            kcalPerUnit: 40, proteinG: 0.5, carbsG: 2.0, fatG: 3.5),
      ],
    ),

    // ── Meals ─────────────────────────────────────────────────────────────────
    CompositeDish(
      name: 'Dal Roti',
      emoji: '🍲',
      region: 'North India',
      isVegetarian: true,
      components: [
        DishComponent(name: 'Roti / Chapati', defaultQty: 3, unit: 'piece',
            kcalPerUnit: 71, proteinG: 2.5, carbsG: 13.0, fatG: 1.5),
        DishComponent(name: 'Dal (toor/masoor)', defaultQty: 1, unit: 'katori',
            kcalPerUnit: 105, proteinG: 7.0, carbsG: 18.0, fatG: 1.0),
        DishComponent(name: 'Ghee', defaultQty: 1, unit: 'tsp',
            kcalPerUnit: 45, proteinG: 0.0, carbsG: 0.0, fatG: 5.0),
      ],
    ),
    CompositeDish(
      name: 'Dal Rice',
      emoji: '🍚',
      region: 'Pan India',
      isVegetarian: true,
      components: [
        DishComponent(name: 'Steamed white rice', defaultQty: 1, unit: 'katori',
            kcalPerUnit: 200, proteinG: 4.0, carbsG: 44.0, fatG: 0.5),
        DishComponent(name: 'Dal (toor/masoor)', defaultQty: 1, unit: 'katori',
            kcalPerUnit: 105, proteinG: 7.0, carbsG: 18.0, fatG: 1.0),
        DishComponent(name: 'Ghee', defaultQty: 1, unit: 'tsp',
            kcalPerUnit: 45, proteinG: 0.0, carbsG: 0.0, fatG: 5.0),
      ],
    ),
    CompositeDish(
      name: 'Rajma Chawal',
      emoji: '🫘',
      region: 'North India',
      isVegetarian: true,
      components: [
        DishComponent(name: 'Steamed white rice', defaultQty: 1, unit: 'katori',
            kcalPerUnit: 200, proteinG: 4.0, carbsG: 44.0, fatG: 0.5),
        DishComponent(name: 'Rajma curry', defaultQty: 1, unit: 'katori',
            kcalPerUnit: 165, proteinG: 9.5, carbsG: 28.0, fatG: 3.0),
      ],
    ),
    CompositeDish(
      name: 'Kadhi Chawal',
      emoji: '🍜',
      region: 'North India / Gujarat',
      isVegetarian: true,
      components: [
        DishComponent(name: 'Steamed white rice', defaultQty: 1, unit: 'katori',
            kcalPerUnit: 200, proteinG: 4.0, carbsG: 44.0, fatG: 0.5),
        DishComponent(name: 'Kadhi (yogurt curry)', defaultQty: 1, unit: 'katori',
            kcalPerUnit: 120, proteinG: 4.5, carbsG: 12.0, fatG: 6.0),
        DishComponent(name: 'Pakoda (in kadhi)', defaultQty: 4, unit: 'piece',
            kcalPerUnit: 35, proteinG: 1.0, carbsG: 4.5, fatG: 1.5),
      ],
    ),

    // ── Breakfast ─────────────────────────────────────────────────────────────
    CompositeDish(
      name: 'Aloo Paratha',
      emoji: '🫓',
      region: 'Punjab',
      isVegetarian: true,
      components: [
        DishComponent(name: 'Aloo Paratha', defaultQty: 2, unit: 'piece',
            kcalPerUnit: 168, proteinG: 4.0, carbsG: 26.0, fatG: 5.5),
        DishComponent(name: 'Butter', defaultQty: 1, unit: 'tsp',
            kcalPerUnit: 34, proteinG: 0.0, carbsG: 0.0, fatG: 3.8),
        DishComponent(name: 'Curd (dahi)', defaultQty: 1, unit: 'katori',
            kcalPerUnit: 60, proteinG: 3.5, carbsG: 4.5, fatG: 3.0),
        DishComponent(name: 'Achar (Indian condiment)', defaultQty: 1, unit: 'tsp',
            kcalPerUnit: 18, proteinG: 0.2, carbsG: 1.5, fatG: 1.2),
      ],
    ),
    CompositeDish(
      name: 'Poha',
      emoji: '🥣',
      region: 'Maharashtra / MP',
      isVegetarian: true,
      components: [
        DishComponent(name: 'Poha (flattened rice)', defaultQty: 1, unit: 'serving',
            kcalPerUnit: 158, proteinG: 3.5, carbsG: 30.0, fatG: 3.5),
        DishComponent(name: 'Chai with milk & sugar', defaultQty: 1, unit: 'cup',
            kcalPerUnit: 55, proteinG: 1.8, carbsG: 8.5, fatG: 1.5),
      ],
    ),

    // ── Non-Veg ───────────────────────────────────────────────────────────────
    CompositeDish(
      name: 'Butter Chicken',
      emoji: '🍗',
      region: 'Punjab / North India',
      isVegetarian: false,
      components: [
        DishComponent(name: 'Butter chicken (makhani gravy)', defaultQty: 1, unit: 'katori',
            kcalPerUnit: 250, proteinG: 22.0, carbsG: 10.0, fatG: 14.0),
        DishComponent(name: 'Naan', defaultQty: 2, unit: 'piece',
            kcalPerUnit: 130, proteinG: 3.8, carbsG: 24.0, fatG: 2.5),
      ],
    ),
    CompositeDish(
      name: 'Chicken Biryani',
      emoji: '🍚',
      region: 'Hyderabad / Pan India',
      isVegetarian: false,
      components: [
        DishComponent(name: 'Biryani rice (basmati)', defaultQty: 1, unit: 'katori',
            kcalPerUnit: 220, proteinG: 5.0, carbsG: 42.0, fatG: 4.5),
        DishComponent(name: 'Chicken pieces', defaultQty: 2, unit: 'piece',
            kcalPerUnit: 110, proteinG: 16.0, carbsG: 1.5, fatG: 4.5),
        DishComponent(name: 'Raita', defaultQty: 1, unit: 'katori',
            kcalPerUnit: 55, proteinG: 3.0, carbsG: 5.5, fatG: 2.0),
      ],
    ),
    CompositeDish(
      name: 'Fish Curry Rice',
      emoji: '🐟',
      region: 'Kerala / Goa / Bengal',
      isVegetarian: false,
      components: [
        DishComponent(name: 'Steamed white rice', defaultQty: 1, unit: 'katori',
            kcalPerUnit: 200, proteinG: 4.0, carbsG: 44.0, fatG: 0.5),
        DishComponent(name: 'Fish curry', defaultQty: 1, unit: 'katori',
            kcalPerUnit: 160, proteinG: 18.0, carbsG: 6.0, fatG: 7.0),
      ],
    ),
  ];

  /// Fuzzy search: returns matching [CompositeDish]es for a query.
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
      'Pav Bhaji'      => ['pav', 'pavbhaji', 'pao bhaji'],
      'Vada Pav'       => ['vadapav', 'vada', 'wada pav'],
      'Pani Puri'      => ['golgappa', 'panipuri', 'puchka', 'gup chup'],
      'Chole Bhature'  => ['cholebhature', 'chhole bhature', 'bhature', 'chole'],
      'Masala Dosa'    => ['masaladosa', 'masala dose'],
      'Plain Dosa'     => ['dosa', 'dose'],
      'Idli Sambar'    => ['idli', 'idly', 'idlisambar'],
      'Medu Vada'      => ['medu', 'meduvada', 'urad vada'],
      'Dal Roti'       => ['dalroti', 'dal chapati'],
      'Dal Rice'       => ['dalrice', 'dal chawal', 'dal bhat'],
      'Rajma Chawal'   => ['rajma rice', 'rajmachawal'],
      'Kadhi Chawal'   => ['kadhi rice', 'kadhichawal', 'kadi chawal'],
      'Aloo Paratha'   => ['potato paratha', 'aloparatha'],
      'Poha'           => ['chivda', 'beaten rice', 'poha chai'],
      'Butter Chicken' => ['makhani', 'murgh makhani'],
      'Chicken Biryani'=> ['biryani', 'hyderabadi biryani', 'dum biryani'],
      'Fish Curry Rice'=> ['fish curry', 'meen curry'],
      _                => [],
    };
  }
}
