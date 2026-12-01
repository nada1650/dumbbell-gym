import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dumbel_gym/core/models/firestore_helpers.dart';

class ExerciseSet {
  const ExerciseSet({
    required this.reps,
    required this.weightKg,
  });

  final int reps;
  final double weightKg;

  factory ExerciseSet.fromMap(Map<String, dynamic> map) {
    return ExerciseSet(
      reps: FirestoreHelpers.parseInt(map['reps']) ?? 0,
      weightKg: FirestoreHelpers.parseDouble(map['weightKg']) ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'reps': reps,
      'weightKg': weightKg,
    };
  }
}

class WorkoutExercise {
  const WorkoutExercise({
    required this.name,
    required this.sets,
  });

  final String name;
  final List<ExerciseSet> sets;

  factory WorkoutExercise.fromMap(Map<String, dynamic> map) {
    final rawSets = map['sets'];
    final sets = rawSets is List
        ? rawSets
            .whereType<Map<String, dynamic>>()
            .map(ExerciseSet.fromMap)
            .toList()
        : <ExerciseSet>[];

    return WorkoutExercise(
      name: (map['name'] as String?) ?? '',
      sets: sets,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'sets': sets.map((s) => s.toMap()).toList(),
    };
  }
}

/// Represents a workout session logged in `users/{uid}/workouts/{workoutId}`.
class WorkoutModel {
  const WorkoutModel({
    required this.id,
    required this.title,
    required this.date,
    this.durationMinutes,
    this.notes,
    this.exercises = const [],
  });

  final String id;
  final String title;
  final DateTime date;
  final int? durationMinutes;
  final String? notes;
  final List<WorkoutExercise> exercises;

  factory WorkoutModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    final rawExercises = data['exercises'];
    final exercises = rawExercises is List
        ? rawExercises
            .whereType<Map<String, dynamic>>()
            .map(WorkoutExercise.fromMap)
            .toList()
        : <WorkoutExercise>[];

    return WorkoutModel(
      id: doc.id,
      title: (data['title'] as String?) ?? '',
      date: FirestoreHelpers.parseDateTimeOrNow(data['date']),
      durationMinutes: FirestoreHelpers.parseInt(data['durationMinutes']),
      notes: data['notes'] as String?,
      exercises: exercises,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'date': Timestamp.fromDate(date),
      if (durationMinutes != null) 'durationMinutes': durationMinutes,
      if (notes != null) 'notes': notes,
      'exercises': exercises.map((e) => e.toMap()).toList(),
    };
  }
}
