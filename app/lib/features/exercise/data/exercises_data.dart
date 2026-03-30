import '../models/exercise_models.dart';

/// Complete Indian exercise database with accurate MET values.
/// MET source: Compendium of Physical Activities (Ainsworth et al.)
const List<Exercise> kAllExercises = [
  // ── Yoga & Mindfulness ────────────────────────────────────────────────────
  Exercise(
    name: 'Yoga',
    met: 2.5,
    category: ExerciseCategories.yoga,
    emoji: '🧘',
    description: 'General yoga practice',
  ),
  Exercise(
    name: 'Surya Namaskar',
    met: 3.3,
    category: ExerciseCategories.yoga,
    emoji: '🌞',
    description: '12 rounds of sun salutation',
  ),
  Exercise(
    name: 'Meditation',
    met: 1.3,
    category: ExerciseCategories.yoga,
    emoji: '🕉️',
    description: 'Seated mindfulness or dhyana',
  ),
  Exercise(
    name: 'Pranayama',
    met: 1.8,
    category: ExerciseCategories.yoga,
    emoji: '🌬️',
    description: 'Breathing exercises — kapalbhati, anulom vilom',
  ),
  Exercise(
    name: 'Power Yoga',
    met: 4.0,
    category: ExerciseCategories.yoga,
    emoji: '🧘',
    description: 'Vigorous vinyasa-style yoga',
  ),
  Exercise(
    name: 'Stretching',
    met: 2.3,
    category: ExerciseCategories.yoga,
    emoji: '🤸',
    description: 'Full-body stretching routine',
  ),

  // ── Cardio ────────────────────────────────────────────────────────────────
  Exercise(
    name: 'Walking',
    met: 3.5,
    category: ExerciseCategories.cardio,
    emoji: '🚶',
    description: 'Casual walking pace',
  ),
  Exercise(
    name: 'Brisk Walking',
    met: 4.5,
    category: ExerciseCategories.cardio,
    emoji: '🚶',
    description: 'Fast-paced walking',
  ),
  Exercise(
    name: 'Jogging',
    met: 7.0,
    category: ExerciseCategories.cardio,
    emoji: '🏃',
    description: 'Light jog (~8 km/h)',
  ),
  Exercise(
    name: 'Running',
    met: 8.5,
    category: ExerciseCategories.cardio,
    emoji: '🏃',
    description: 'Running (~10 km/h)',
  ),
  Exercise(
    name: 'Cycling (Outdoor)',
    met: 6.8,
    category: ExerciseCategories.cardio,
    emoji: '🚴',
    description: 'Outdoor cycling at moderate pace',
  ),
  Exercise(
    name: 'Cycling (Stationary)',
    met: 5.5,
    category: ExerciseCategories.cardio,
    emoji: '🚲',
    description: 'Indoor stationary bike',
  ),
  Exercise(
    name: 'Swimming',
    met: 6.0,
    category: ExerciseCategories.cardio,
    emoji: '🏊',
    description: 'General swimming',
  ),
  Exercise(
    name: 'Zumba',
    met: 5.5,
    category: ExerciseCategories.cardio,
    emoji: '💃',
    description: 'Dance fitness workout',
  ),
  Exercise(
    name: 'Aerobics',
    met: 6.5,
    category: ExerciseCategories.cardio,
    emoji: '🏋️',
    description: 'Aerobic exercise class',
  ),
  Exercise(
    name: 'Dance',
    met: 4.8,
    category: ExerciseCategories.cardio,
    emoji: '💃',
    description: 'General dancing — Bollywood, classical',
  ),
  Exercise(
    name: 'Jump Rope',
    met: 10.0,
    category: ExerciseCategories.cardio,
    emoji: '🪃',
    description: 'Skipping rope — high intensity',
  ),
  Exercise(
    name: 'Stair Climbing',
    met: 4.0,
    category: ExerciseCategories.cardio,
    emoji: '🪜',
    description: 'Climbing stairs continuously',
  ),

  // ── Strength & HIIT ───────────────────────────────────────────────────────
  Exercise(
    name: 'Weight Training',
    met: 5.0,
    category: ExerciseCategories.strength,
    emoji: '🏋️',
    description: 'Free weights or machines',
  ),
  Exercise(
    name: 'HIIT',
    met: 8.0,
    category: ExerciseCategories.strength,
    emoji: '⚡',
    description: 'High-intensity interval training',
  ),
  Exercise(
    name: 'Circuit Training',
    met: 8.0,
    category: ExerciseCategories.strength,
    emoji: '🔄',
    description: 'Multiple exercises in a circuit',
  ),
  Exercise(
    name: 'Pilates',
    met: 3.0,
    category: ExerciseCategories.strength,
    emoji: '🧘',
    description: 'Core and flexibility training',
  ),
  Exercise(
    name: 'Bodyweight Training',
    met: 4.5,
    category: ExerciseCategories.strength,
    emoji: '💪',
    description: 'Push-ups, pull-ups, squats',
  ),
  Exercise(
    name: 'CrossFit',
    met: 9.0,
    category: ExerciseCategories.strength,
    emoji: '🏋️',
    description: 'High-intensity functional movements',
  ),

  // ── Sports ────────────────────────────────────────────────────────────────
  Exercise(
    name: 'Cricket',
    met: 4.8,
    category: ExerciseCategories.sports,
    emoji: '🏏',
    description: 'Batting, bowling, fielding',
  ),
  Exercise(
    name: 'Badminton',
    met: 5.5,
    category: ExerciseCategories.sports,
    emoji: '🏸',
    description: 'Singles or doubles badminton',
  ),
  Exercise(
    name: 'Kabaddi',
    met: 7.0,
    category: ExerciseCategories.sports,
    emoji: '🤼',
    description: 'Traditional Indian contact sport',
  ),
  Exercise(
    name: 'Football',
    met: 8.0,
    category: ExerciseCategories.sports,
    emoji: '⚽',
    description: 'Soccer / football match play',
  ),
  Exercise(
    name: 'Basketball',
    met: 6.5,
    category: ExerciseCategories.sports,
    emoji: '🏀',
    description: 'Basketball game or practice',
  ),
  Exercise(
    name: 'Tennis',
    met: 7.3,
    category: ExerciseCategories.sports,
    emoji: '🎾',
    description: 'Tennis singles',
  ),
  Exercise(
    name: 'Volleyball',
    met: 4.0,
    category: ExerciseCategories.sports,
    emoji: '🏐',
    description: 'Casual to competitive volleyball',
  ),
  Exercise(
    name: 'Table Tennis',
    met: 4.0,
    category: ExerciseCategories.sports,
    emoji: '🏓',
    description: 'Ping-pong / table tennis',
  ),

  // ── Active Daily ──────────────────────────────────────────────────────────
  Exercise(
    name: 'Household Chores',
    met: 3.0,
    category: ExerciseCategories.daily,
    emoji: '🧹',
    description: 'Cleaning, mopping, sweeping',
  ),
  Exercise(
    name: 'Gardening',
    met: 3.5,
    category: ExerciseCategories.daily,
    emoji: '🌱',
    description: 'Digging, planting, watering',
  ),
  Exercise(
    name: 'Cooking',
    met: 2.5,
    category: ExerciseCategories.daily,
    emoji: '👨‍🍳',
    description: 'Standing and cooking',
  ),
  Exercise(
    name: 'Shopping Walk',
    met: 2.3,
    category: ExerciseCategories.daily,
    emoji: '🛒',
    description: 'Walking while shopping',
  ),
  Exercise(
    name: 'Playing with Kids',
    met: 3.5,
    category: ExerciseCategories.daily,
    emoji: '👶',
    description: 'Active play with children',
  ),
];

/// Get all exercises for a given category
List<Exercise> exercisesForCategory(String category) =>
    kAllExercises.where((e) => e.category == category).toList();

/// Find an exercise by name (case-insensitive)
Exercise? exerciseByName(String name) {
  try {
    return kAllExercises.firstWhere(
      (e) => e.name.toLowerCase() == name.toLowerCase(),
    );
  } catch (_) {
    return null;
  }
}
