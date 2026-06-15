import 'package:flutter/material.dart';
import '../models/nutrition_data.dart';

/// Manages nutrition tracking state: meals, macros, daily targets.
class NutritionProvider with ChangeNotifier {
  NutritionTargets _targets = const NutritionTargets();
  NutritionTargets get targets => _targets;

  final List<MealEntry> _meals = [
    MealEntry(
      id: '1',
      name: 'Oatmeal with Berries',
      type: MealType.breakfast,
      macros: const MacroNutrients(protein: 12, carbs: 45, fat: 8),
      loggedAt: DateTime.now().subtract(const Duration(hours: 5)),
    ),
    MealEntry(
      id: '2',
      name: 'Grilled Chicken Salad',
      type: MealType.lunch,
      macros: const MacroNutrients(protein: 38, carbs: 18, fat: 12),
      loggedAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    MealEntry(
      id: '3',
      name: 'Greek Yogurt',
      type: MealType.snack,
      macros: const MacroNutrients(protein: 15, carbs: 12, fat: 4),
      loggedAt: DateTime.now().subtract(const Duration(hours: 1)),
    ),
  ];

  List<MealEntry> get meals => List.unmodifiable(_meals);

  // ─── COMPUTED TOTALS ──────────────────────────────────────────────
  MacroNutrients get totalMacros {
    if (_meals.isEmpty) return MacroNutrients.zero;
    return _meals.map((m) => m.macros).reduce((a, b) => a + b);
  }

  double get proteinProgress =>
      (totalMacros.protein / _targets.proteinTarget).clamp(0.0, 1.0);
  double get carbsProgress =>
      (totalMacros.carbs / _targets.carbsTarget).clamp(0.0, 1.0);
  double get fatProgress =>
      (totalMacros.fat / _targets.fatTarget).clamp(0.0, 1.0);
  double get calorieProgress =>
      (totalMacros.calories / _targets.calorieTarget).clamp(0.0, 1.0);

  // ─── ACTIONS ──────────────────────────────────────────────────────
  void addMeal(MealEntry meal) {
    _meals.add(meal);
    notifyListeners();
  }

  void removeMeal(String id) {
    _meals.removeWhere((m) => m.id == id);
    notifyListeners();
  }

  void updateTargets(NutritionTargets targets) {
    _targets = targets;
    notifyListeners();
  }

  void addQuickMeal(String name, MealType type, double protein, double carbs, double fat) {
    _meals.add(MealEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      type: type,
      macros: MacroNutrients(protein: protein, carbs: carbs, fat: fat),
      loggedAt: DateTime.now(),
    ));
    notifyListeners();
  }

  // ─── WATER TRACKING ───────────────────────────────────────────────
  int _waterIntakeMl = 750;
  int get waterIntakeMl => _waterIntakeMl;
  static const int dailyWaterTargetMl = 2400;

  void logWater(int ml) {
    _waterIntakeMl = (_waterIntakeMl + ml).clamp(0, dailyWaterTargetMl * 2);
    notifyListeners();
  }
}
