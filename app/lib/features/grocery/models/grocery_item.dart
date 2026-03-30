/// Grocery item model for the Thali 7-day meal plan grocery generator.
library;

enum GroceryCategory {
  grains,
  dal,
  vegetables,
  dairy,
  protein,
  spices,
  fruits,
  oils,
}

extension GroceryCategoryX on GroceryCategory {
  String get displayName {
    switch (this) {
      case GroceryCategory.grains:
        return '\u{1F33E} Grains & Flours';
      case GroceryCategory.dal:
        return '\u{1FAD8} Dal & Legumes';
      case GroceryCategory.vegetables:
        return '\u{1F96C} Vegetables';
      case GroceryCategory.dairy:
        return '\u{1F95B} Dairy';
      case GroceryCategory.protein:
        return '\u{1F357} Protein';
      case GroceryCategory.spices:
        return '\u{1F336}\uFE0F Spices & Condiments';
      case GroceryCategory.fruits:
        return '\u{1F34E} Fruits';
      case GroceryCategory.oils:
        return '\u{1FAD9} Oils & Fats';
    }
  }

  int get sortOrder {
    switch (this) {
      case GroceryCategory.grains:
        return 0;
      case GroceryCategory.dal:
        return 1;
      case GroceryCategory.vegetables:
        return 2;
      case GroceryCategory.dairy:
        return 3;
      case GroceryCategory.protein:
        return 4;
      case GroceryCategory.fruits:
        return 5;
      case GroceryCategory.spices:
        return 6;
      case GroceryCategory.oils:
        return 7;
    }
  }
}

class GroceryItem {
  final String name;
  final GroceryCategory category;

  /// Unit for display: "kg", "g", "L", "ml", "pieces", "bunch", "head"
  final String unit;

  /// Base quantity for 7 days, 1 person (in the given unit).
  final double qtyPerPersonPerWeek;

  /// Whether the item is only in the non-veg plan.
  final bool nonVegOnly;

  bool isChecked;

  GroceryItem({
    required this.name,
    required this.category,
    required this.unit,
    required this.qtyPerPersonPerWeek,
    this.nonVegOnly = false,
    this.isChecked = false,
  });

  GroceryItem copyWith({bool? isChecked}) => GroceryItem(
        name: name,
        category: category,
        unit: unit,
        qtyPerPersonPerWeek: qtyPerPersonPerWeek,
        nonVegOnly: nonVegOnly,
        isChecked: isChecked ?? this.isChecked,
      );

  /// Formats the computed quantity nicely.
  String formattedQty(double qty) {
    if (unit == 'kg' || unit == 'L') {
      // Show one decimal only when needed
      if (qty >= 10) return '${qty.round()} $unit';
      final rounded = (qty * 10).round() / 10;
      return '${rounded % 1 == 0 ? rounded.toInt() : rounded} $unit';
    }
    if (unit == 'g' || unit == 'ml') {
      final rounded = _roundToNice(qty);
      return '$rounded $unit';
    }
    if (qty == qty.roundToDouble()) return '${qty.toInt()} $unit';
    return '${(qty * 2).round() / 2} $unit';
  }

  int _roundToNice(double qty) {
    if (qty <= 100) return (qty / 50).ceil() * 50;
    if (qty <= 500) return (qty / 100).ceil() * 100;
    return (qty / 250).ceil() * 250;
  }
}
