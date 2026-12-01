import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dumbel_gym/core/models/firestore_helpers.dart';

class DietMeal {
  const DietMeal({
    required this.mealName,
    this.timeHint,
    this.items = const [],
  });

  final String mealName;
  final String? timeHint;
  final List<String> items;

  factory DietMeal.fromMap(Map<String, dynamic> map) {
    final rawItems = map['items'];
    return DietMeal(
      mealName: (map['mealName'] as String?) ?? '',
      timeHint: map['timeHint'] as String?,
      items: rawItems is List
          ? rawItems.map((item) => item.toString()).toList()
          : const [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'mealName': mealName,
      if (timeHint != null) 'timeHint': timeHint,
      'items': items,
    };
  }
}

/// Represents a nutrition plan in `users/{uid}/diet_plans/{dietId}`.
class DietPlanModel {
  const DietPlanModel({
    required this.id,
    required this.title,
    this.coachId,
    this.isActive = true,
    required this.targetCalories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatsGrams,
    this.meals = const [],
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String? coachId;
  final bool isActive;
  final int targetCalories;
  final int proteinGrams;
  final int carbsGrams;
  final int fatsGrams;
  final List<DietMeal> meals;
  final DateTime updatedAt;

  factory DietPlanModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    final rawMeals = data['meals'];
    final meals = rawMeals is List
        ? rawMeals
            .whereType<Map<String, dynamic>>()
            .map(DietMeal.fromMap)
            .toList()
        : <DietMeal>[];

    return DietPlanModel(
      id: doc.id,
      title: (data['title'] as String?) ?? '',
      coachId: data['coachId'] as String?,
      isActive: (data['isActive'] as bool?) ?? true,
      targetCalories: FirestoreHelpers.parseInt(data['targetCalories']) ?? 0,
      proteinGrams: FirestoreHelpers.parseInt(data['proteinGrams']) ?? 0,
      carbsGrams: FirestoreHelpers.parseInt(data['carbsGrams']) ?? 0,
      fatsGrams: FirestoreHelpers.parseInt(data['fatsGrams']) ?? 0,
      meals: meals,
      updatedAt: FirestoreHelpers.parseDateTimeOrNow(data['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      if (coachId != null) 'coachId': coachId,
      'isActive': isActive,
      'targetCalories': targetCalories,
      'proteinGrams': proteinGrams,
      'carbsGrams': carbsGrams,
      'fatsGrams': fatsGrams,
      'meals': meals.map((m) => m.toMap()).toList(),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
