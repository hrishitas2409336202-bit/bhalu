import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// ─── Health Rating Enum ───────────────────────────────────────────────────────
enum HealthRating { healthy, moderate, unhealthy }

// ─── Scanned Product Data Model ──────────────────────────────────────────────
class BarcodeProduct {
  final String barcode;
  final String name;
  final String brand;
  final String category;
  final double calories;
  final double fat;
  final double saturatedFat;
  final double sugars;
  final double sodium;
  final double protein;
  final double carbs;
  final String? nutriScore;
  final String? imageUrl;

  const BarcodeProduct({
    required this.barcode,
    required this.name,
    required this.brand,
    required this.category,
    this.calories = 0,
    this.fat = 0,
    this.saturatedFat = 0,
    this.sugars = 0,
    this.sodium = 0,
    this.protein = 0,
    this.carbs = 0,
    this.nutriScore,
    this.imageUrl,
  });

  HealthRating get healthRating {
    if (nutriScore != null && nutriScore!.isNotEmpty) {
      switch (nutriScore!.toLowerCase()) {
        case 'a':
          return HealthRating.healthy;
        case 'b':
          return HealthRating.healthy;
        case 'c':
          return HealthRating.moderate;
        case 'd':
          return HealthRating.unhealthy;
        case 'e':
          return HealthRating.unhealthy;
      }
    }
    int flags = 0;
    if (fat > 17.5) flags++;
    if (saturatedFat > 5.0) flags++;
    if (sugars > 22.5) flags++;
    if (sodium > 1.5) flags++;
    if (calories > 500) flags++;
    if (flags >= 3) return HealthRating.unhealthy;
    if (flags >= 1) return HealthRating.moderate;
    return HealthRating.healthy;
  }

  String get healthLabel {
    switch (healthRating) {
      case HealthRating.healthy:
        return 'Healthy ✅';
      case HealthRating.moderate:
        return 'Moderate ⚠️';
      case HealthRating.unhealthy:
        return 'Unhealthy ❌';
    }
  }

  Color get healthColor {
    switch (healthRating) {
      case HealthRating.healthy:
        return const Color(0xFF22C55E);
      case HealthRating.moderate:
        return const Color(0xFFF59E0B);
      case HealthRating.unhealthy:
        return const Color(0xFFEF4444);
    }
  }

  String get nutriScoreDisplay => nutriScore?.toUpperCase() ?? '-';
}

// ─── Healthy Alternative Model ───────────────────────────────────────────────
class HealthyAlternative {
  final String name;
  final String why;
  final String tier;
  final String priceLabel;
  final String emoji;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final Color color;

  const HealthyAlternative({
    required this.name,
    required this.why,
    required this.tier,
    required this.priceLabel,
    required this.emoji,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.color,
  });
}

// ─── Barcode Scanner Service ─────────────────────────────────────────────────
class BarcodeScannerService {
  static const String _apiKey =
      'AQ.Ab8RN6K3Olp04HLGuePC9UYeav2q1T7XQa2iPwcS6Va9UfMTNg';
  static const String _baseUrl = 'https://world.openfoodfacts.org/api/v3';

  /// Fetch product information from Open Food Facts using a barcode.
  static Future<BarcodeProduct?> fetchProduct(String barcode) async {
    try {
      final uri = Uri.parse(
        '$_baseUrl/product/$barcode?fields=product_name,brands,categories,'
        'nutriments,nutriscore_grade,image_url',
      );
      final response = await http.get(
        uri,
        headers: {
          'User-Agent':
              'SleepEcosystemApp/1.0 (contact@sleepecosystem.app)',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 12));

      if (response.statusCode != 200) {
        debugPrint('[BarcodeScan] Open Food Facts returned status ${response.statusCode}');
        return null;
      }

      final data = json.decode(response.body) as Map<String, dynamic>;
      
      // v3 API uses 'result' object, v2 uses 'status' number
      final result = data['result'] as Map<String, dynamic>?;
      if (result != null && result['id'] == 'product_not_found') {
        debugPrint('[BarcodeScan] Product not found for barcode: $barcode');
        return null;
      }
      // v3 returns status as String ("success"), v2 returns it as num (1/0)
      final status = data['status'];
      if (status is num && status == 0) return null;
      if (status is String && status == 'failure') return null;

      final product = data['product'] as Map<String, dynamic>? ?? {};
      final nutriments = product['nutriments'] as Map<String, dynamic>? ?? {};

      double safe(String key) {
        final val = nutriments[key];
        if (val == null) return 0.0;
        if (val is num) return val.toDouble();
        return double.tryParse(val.toString()) ?? 0.0;
      }

      final fetchedProduct = BarcodeProduct(
        barcode: barcode,
        name: (product['product_name'] as String? ?? 'Unknown Product').trim(),
        brand: ((product['brands'] as String?) ?? '').split(',').first.trim(),
        category:
            ((product['categories'] as String?) ?? '').split(',').first.trim(),
        calories: safe('energy-kcal_100g'),
        fat: safe('fat_100g'),
        saturatedFat: safe('saturated-fat_100g'),
        sugars: safe('sugars_100g'),
        sodium: safe('sodium_100g'),
        protein: safe('proteins_100g'),
        carbs: safe('carbohydrates_100g'),
        nutriScore: product['nutriscore_grade'] as String?,
        imageUrl: product['image_url'] as String?,
      );
      
      debugPrint('[BarcodeScan] Found: ${fetchedProduct.name} | ${fetchedProduct.brand} | ${fetchedProduct.calories} kcal | Nutri-Score: ${fetchedProduct.nutriScoreDisplay}');
      return fetchedProduct;
    } catch (e) {
      debugPrint('[BarcodeScan] Error fetching product: $e');
      return null;
    }
  }

  /// Generate 3 budget-tiered healthy alternatives for an unhealthy product.
  static Future<List<HealthyAlternative>> getAlternatives(BarcodeProduct product) async {
    try {
      final prompt = "You are a clinical nutritionist assistant. Given a food product with the following details:\n"
          "- Name: ${product.name}\n"
          "- Brand: ${product.brand}\n"
          "- Category: ${product.category}\n"
          "- Calories: ${product.calories} kcal/100g\n"
          "- Protein: ${product.protein}g/100g\n"
          "- Carbs: ${product.carbs}g/100g\n"
          "- Fat: ${product.fat}g/100g\n\n"
          "Generate exactly 3 healthier alternatives sorted strictly from high budget to low budget:\n"
          "1. Premium (high budget) - organic, premium health food brand\n"
          "2. Mid-range (mid budget) - balanced value-for-health option\n"
          "3. Budget (low budget) - affordable healthy alternative\n\n"
          "Format your response as a valid JSON array of objects. Do not include markdown code block formatting (like ```json), just return raw JSON text. Each object must have these exact keys:\n"
          "- name (string)\n"
          "- why (string explaining why this is healthy and why it promotes good sleep/recovery, 2 sentences max)\n"
          "- tier (string: 'premium', 'mid', or 'budget')\n"
          "- priceLabel (string: '₹₹₹  High Budget', '₹₹  Mid Budget', or '₹  Low Budget')\n"
          "- emoji (string, a single food emoji)\n"
          "- calories (number)\n"
          "- protein (number)\n"
          "- carbs (number)\n"
          "- fat (number)";

      final uri = Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=$_apiKey');
      debugPrint('[BarcodeScan] Calling Gemini for alternatives for: ${product.name}');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'contents': [
            {
              'parts': [
                {'text': prompt}
              ]
            }
          ],
          'generationConfig': {
            'responseMimeType': 'application/json',
          }
        }),
      ).timeout(const Duration(seconds: 20));

      debugPrint('[BarcodeScan] Gemini response status: ${response.statusCode}');
      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        final candidates = jsonResponse['candidates'] as List;
        if (candidates.isNotEmpty) {
          final content = candidates.first['content'];
          final parts = content['parts'] as List;
          if (parts.isNotEmpty) {
            final text = parts.first['text'] as String;
            debugPrint('[BarcodeScan] Gemini raw text: $text');
            final List decodedList = json.decode(text);
            final List<HealthyAlternative> result = [];
            for (final item in decodedList) {
              result.add(HealthyAlternative(
                name: item['name'] ?? 'Alternative',
                why: item['why'] ?? 'Healthy option.',
                tier: item['tier'] ?? 'mid',
                priceLabel: item['priceLabel'] ?? '₹₹  Mid Budget',
                emoji: item['emoji'] ?? '🥗',
                calories: (item['calories'] as num?)?.toDouble() ?? 0.0,
                protein: (item['protein'] as num?)?.toDouble() ?? 0.0,
                carbs: (item['carbs'] as num?)?.toDouble() ?? 0.0,
                fat: (item['fat'] as num?)?.toDouble() ?? 0.0,
                color: item['tier'] == 'premium'
                    ? const Color(0xFF7C3AED)
                    : (item['tier'] == 'mid' ? const Color(0xFF2563EB) : const Color(0xFF16A34A)),
              ));
            }
            if (result.isNotEmpty) {
              debugPrint('[BarcodeScan] Got ${result.length} Gemini alternatives');
              return result;
            }
          }
        }
      } else {
        debugPrint('[BarcodeScan] Gemini error body: ${response.body}');
      }
    } catch (e) {
      debugPrint('[BarcodeScan] Gemini alternatives error: $e');
      // Fallback below
    }

    return _getStaticAlternatives(product);
  }

  static List<HealthyAlternative> _getStaticAlternatives(BarcodeProduct product) {
    final cat = product.category.toLowerCase() + product.name.toLowerCase();

    if (cat.contains('choco') ||
        cat.contains('candy') ||
        cat.contains('sweet') ||
        cat.contains('biscuit') ||
        cat.contains('cookie')) {
      return const [
        HealthyAlternative(
          name: 'Lindt 85% Dark Chocolate',
          why: 'Rich in antioxidants & flavonoids. Low sugar promotes serotonin production — ideal pre-sleep snack.',
          tier: 'premium',
          priceLabel: '₹₹₹  High Budget',
          emoji: '🍫',
          calories: 598,
          protein: 11.9,
          carbs: 21.0,
          fat: 50.0,
          color: Color(0xFF7C3AED),
        ),
        HealthyAlternative(
          name: 'Amul Dark 55% Chocolate',
          why: 'Good cocoa content, less sugar than milk chocolate. Widely available & affordable.',
          tier: 'mid',
          priceLabel: '₹₹  Mid Budget',
          emoji: '🍫',
          calories: 550,
          protein: 8.0,
          carbs: 40.0,
          fat: 38.0,
          color: Color(0xFF2563EB),
        ),
        HealthyAlternative(
          name: 'Roasted Chana (Chickpeas)',
          why: 'High protein & fiber. Satisfies sweet/crunchy cravings without causing blood sugar spikes.',
          tier: 'budget',
          priceLabel: '₹  Low Budget',
          emoji: '🫘',
          calories: 364,
          protein: 19.0,
          carbs: 61.0,
          fat: 6.0,
          color: Color(0xFF16A34A),
        ),
      ];
    } else if (cat.contains('chip') ||
        cat.contains('crisp') ||
        cat.contains('fried') ||
        cat.contains('snack')) {
      return const [
        HealthyAlternative(
          name: 'Kale Chips (Organic)',
          why: 'High in vitamins K, A & C. Zero refined carbs & supports melatonin synthesis pathway.',
          tier: 'premium',
          priceLabel: '₹₹₹  High Budget',
          emoji: '🥬',
          calories: 449,
          protein: 5.5,
          carbs: 46.0,
          fat: 27.0,
          color: Color(0xFF7C3AED),
        ),
        HealthyAlternative(
          name: 'Baked Multigrain Thins',
          why: 'Whole grain baked — 60% less fat than regular chips. Good source of complex carbs.',
          tier: 'mid',
          priceLabel: '₹₹  Mid Budget',
          emoji: '🌾',
          calories: 380,
          protein: 8.0,
          carbs: 78.0,
          fat: 4.0,
          color: Color(0xFF2563EB),
        ),
        HealthyAlternative(
          name: 'Roasted Makhana (Fox Nuts)',
          why: 'Low glycemic index, high magnesium. Supports deep sleep & muscle recovery. Very affordable.',
          tier: 'budget',
          priceLabel: '₹  Low Budget',
          emoji: '🌰',
          calories: 347,
          protein: 9.7,
          carbs: 76.9,
          fat: 0.1,
          color: Color(0xFF16A34A),
        ),
      ];
    } else if (cat.contains('drink') ||
        cat.contains('soda') ||
        cat.contains('cola') ||
        cat.contains('juice') ||
        cat.contains('beverage')) {
      return const [
        HealthyAlternative(
          name: "GT's Kombucha Original",
          why: 'Probiotics support gut-brain axis, reducing cortisol & promoting restful sleep cycles.',
          tier: 'premium',
          priceLabel: '₹₹₹  High Budget',
          emoji: '🍵',
          calories: 30,
          protein: 0.0,
          carbs: 6.0,
          fat: 0.0,
          color: Color(0xFF7C3AED),
        ),
        HealthyAlternative(
          name: 'Fresh Tender Coconut Water',
          why: 'Natural electrolytes & potassium directly aid sleep quality. Zero added sugar.',
          tier: 'mid',
          priceLabel: '₹₹  Mid Budget',
          emoji: '🥥',
          calories: 46,
          protein: 1.7,
          carbs: 8.9,
          fat: 0.5,
          color: Color(0xFF2563EB),
        ),
        HealthyAlternative(
          name: 'Nimbu Pani (Lemon Water)',
          why: 'Vitamin C boosts immunity, alkaline-forming, zero sugar & maximally hydrating.',
          tier: 'budget',
          priceLabel: '₹  Low Budget',
          emoji: '🍋',
          calories: 11,
          protein: 0.3,
          carbs: 2.6,
          fat: 0.1,
          color: Color(0xFF16A34A),
        ),
      ];
    } else if (cat.contains('bread') ||
        cat.contains('cereal') ||
        cat.contains('pasta') ||
        cat.contains('noodle')) {
      return const [
        HealthyAlternative(
          name: 'Ancient Grain Sourdough',
          why: 'Low glycemic, fermented — slow-release carbs prevent blood sugar spikes during sleep.',
          tier: 'premium',
          priceLabel: '₹₹₹  High Budget',
          emoji: '🍞',
          calories: 250,
          protein: 9.0,
          carbs: 46.0,
          fat: 3.0,
          color: Color(0xFF7C3AED),
        ),
        HealthyAlternative(
          name: 'Whole Wheat Bread',
          why: 'High fiber, B-vitamins & complex carbs provide steady energy without sleep disruption.',
          tier: 'mid',
          priceLabel: '₹₹  Mid Budget',
          emoji: '🍞',
          calories: 265,
          protein: 10.7,
          carbs: 49.4,
          fat: 3.1,
          color: Color(0xFF2563EB),
        ),
        HealthyAlternative(
          name: 'Bajra Roti (Pearl Millet)',
          why: 'Gluten-free, magnesium-rich. Supports muscle relaxation & sleep hormone regulation.',
          tier: 'budget',
          priceLabel: '₹  Low Budget',
          emoji: '🫓',
          calories: 361,
          protein: 11.6,
          carbs: 67.5,
          fat: 5.0,
          color: Color(0xFF16A34A),
        ),
      ];
    } else if (cat.contains('dairy') ||
        cat.contains('cheese') ||
        cat.contains('cream') ||
        cat.contains('milk')) {
      return const [
        HealthyAlternative(
          name: 'Kite Hill Almond Yogurt',
          why: 'Dairy-free, probiotic-rich, lower saturated fat. Gut health directly impacts sleep quality.',
          tier: 'premium',
          priceLabel: '₹₹₹  High Budget',
          emoji: '🥛',
          calories: 150,
          protein: 3.0,
          carbs: 15.0,
          fat: 8.0,
          color: Color(0xFF7C3AED),
        ),
        HealthyAlternative(
          name: 'Epigamia Greek Yogurt',
          why: 'High protein, tryptophan for serotonin synthesis. Low sugar, supports sleep hormone production.',
          tier: 'mid',
          priceLabel: '₹₹  Mid Budget',
          emoji: '🫙',
          calories: 100,
          protein: 10.0,
          carbs: 7.0,
          fat: 3.0,
          color: Color(0xFF2563EB),
        ),
        HealthyAlternative(
          name: 'Homemade Dahi (Curd)',
          why: 'Natural probiotics, calcium & tryptophan for deep sleep. Simplest & most affordable option.',
          tier: 'budget',
          priceLabel: '₹  Low Budget',
          emoji: '🍶',
          calories: 61,
          protein: 3.5,
          carbs: 4.7,
          fat: 3.3,
          color: Color(0xFF16A34A),
        ),
      ];
    } else {
      // Generic healthy alternatives for uncategorized products
      return const [
        HealthyAlternative(
          name: 'Organic Mixed Nuts & Seeds',
          why: 'Omega-3s support melatonin production. Magnesium aids muscle recovery & deep sleep quality.',
          tier: 'premium',
          priceLabel: '₹₹₹  High Budget',
          emoji: '🥜',
          calories: 607,
          protein: 20.0,
          carbs: 21.0,
          fat: 54.0,
          color: Color(0xFF7C3AED),
        ),
        HealthyAlternative(
          name: 'Banana + Peanut Butter',
          why: 'Tryptophan + magnesium combo promotes serotonin → melatonin conversion for better sleep.',
          tier: 'mid',
          priceLabel: '₹₹  Mid Budget',
          emoji: '🍌',
          calories: 290,
          protein: 8.0,
          carbs: 38.0,
          fat: 12.0,
          color: Color(0xFF2563EB),
        ),
        HealthyAlternative(
          name: 'Boiled Egg + Whole Grain Cracker',
          why: 'Complete protein, B12 & D vitamins support sleep quality. Affordable & easy to prepare.',
          tier: 'budget',
          priceLabel: '₹  Low Budget',
          emoji: '🥚',
          calories: 155,
          protein: 12.6,
          carbs: 1.1,
          fat: 11.5,
          color: Color(0xFF16A34A),
        ),
      ];
    }
  }
}
