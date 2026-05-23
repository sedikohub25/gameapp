import 'package:hive/hive.dart';

part 'user_profile.g.dart';

@HiveType(typeId: 0)
class UserProfile extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  int avatarId;

  @HiveField(2)
  int totalStars;

  @HiveField(3)
  List<int> unlockedLevels;

  @HiveField(4)
  int currentStreak;

  @HiveField(5)
  DateTime lastLoginDate;

  @HiveField(6)
  Map<String, int> levelAttempts; // Tracks attempts per level for hint system

  UserProfile({
    required this.name,
    required this.avatarId,
    this.totalStars = 0,
    List<int>? unlockedLevels,
    this.currentStreak = 0,
    DateTime? lastLoginDate,
    Map<String, int>? levelAttempts,
  })  : unlockedLevels = unlockedLevels ?? [1],
        lastLoginDate = lastLoginDate ?? DateTime.now(),
        levelAttempts = levelAttempts ?? {};

  void incrementAttempt(String levelId) {
    levelAttempts[levelId] = (levelAttempts[levelId] ?? 0) + 1;
  }

  int getAttempts(String levelId) {
    return levelAttempts[levelId] ?? 0;
  }

  void resetAttempts(String levelId) {
    levelAttempts[levelId] = 0;
  }

  void addStars(int amount) {
    totalStars += amount;
  }

  void unlockLevel(int levelId) {
    if (!unlockedLevels.contains(levelId)) {
      unlockedLevels.add(levelId);
    }
  }
}
