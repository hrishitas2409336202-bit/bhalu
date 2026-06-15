/// Nutrition tracking data models.

enum MealType { breakfast, lunch, dinner, snack }

class MacroNutrients {
  final double protein; // grams
  final double carbs; // grams
  final double fat; // grams

  const MacroNutrients({
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  double get calories => (protein * 4) + (carbs * 4) + (fat * 9);

  MacroNutrients operator +(MacroNutrients other) => MacroNutrients(
        protein: protein + other.protein,
        carbs: carbs + other.carbs,
        fat: fat + other.fat,
      );

  static const MacroNutrients zero = MacroNutrients(protein: 0, carbs: 0, fat: 0);
}

class MealEntry {
  final String id;
  final String name;
  final MealType type;
  final MacroNutrients macros;
  final DateTime loggedAt;
  final String? notes;

  const MealEntry({
    required this.id,
    required this.name,
    required this.type,
    required this.macros,
    required this.loggedAt,
    this.notes,
  });

  String get typeLabel {
    switch (type) {
      case MealType.breakfast:
        return 'Breakfast';
      case MealType.lunch:
        return 'Lunch';
      case MealType.dinner:
        return 'Dinner';
      case MealType.snack:
        return 'Snack';
    }
  }

  String get typeEmoji {
    switch (type) {
      case MealType.breakfast:
        return '🌅';
      case MealType.lunch:
        return '☀️';
      case MealType.dinner:
        return '🌙';
      case MealType.snack:
        return '🍎';
    }
  }
}

class NutritionTargets {
  final double proteinTarget; // grams
  final double carbsTarget;
  final double fatTarget;
  final double calorieTarget;

  const NutritionTargets({
    this.proteinTarget = 150,
    this.carbsTarget = 250,
    this.fatTarget = 65,
    this.calorieTarget = 2200,
  });
}
