import 'package:easy/src/features/progression/data/learning_repository.dart';
import 'package:easy/src/features/progression/domain/marathon.dart';
import 'package:easy/src/features/progression/domain/question_learning_stat.dart';
import 'package:easy/src/features/quiz/domain/subject.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final learningRepositoryProvider = Provider<LearningRepository>((ref) {
  return InMemoryLearningRepository();
});

class InMemoryLearningRepository implements LearningRepository {
  final Map<String, _LearningProfileData> _dataByProfileId =
      <String, _LearningProfileData>{};

  @override
  Future<Map<String, QuestionLearningStat>> fetchQuestionStats(
    String profileId,
  ) async {
    final data = _stateFor(profileId);
    return Map<String, QuestionLearningStat>.from(data.questionStats);
  }

  @override
  Future<void> recordAttempt({
    required String profileId,
    required String questionId,
    required Subject subject,
    required bool correct,
    bool countMasteryValidation = false,
  }) async {
    final data = _stateFor(profileId);
    final current = data.questionStats[questionId] ??
        QuestionLearningStat(
          questionId: questionId,
          subject: subject,
          attempts: 0,
          correctAnswers: 0,
          masteryValidations: 0,
        );

    data.questionStats[questionId] = current.copyWith(
      attempts: current.attempts + 1,
      correctAnswers: current.correctAnswers + (correct ? 1 : 0),
      masteryValidations:
          current.masteryValidations + (countMasteryValidation ? 1 : 0),
    );
  }

  @override
  Future<void> recordSessionPoints({
    required String profileId,
    required int points,
    required DateTime completedAt,
  }) async {
    final data = _stateFor(profileId);
    final day = _dateOnly(completedAt);
    final currentPoints = data.dailyPoints[day] ?? 0;
    data.dailyPoints[day] = currentPoints + points;
  }

  @override
  Future<void> setDailyTarget(String profileId, DailyTarget target) async {
    final data = _stateFor(profileId);
    data.target = target;
  }

  @override
  Future<DailyTarget> getDailyTarget(String profileId) async {
    return _stateFor(profileId).target;
  }

  @override
  Future<MarathonSummary> getMarathonSummary(
    String profileId, {
    DateTime? now,
  }) async {
    final effectiveNow = now ?? DateTime.now();
    final data = _stateFor(profileId);
    final today = _dateOnly(effectiveNow);
    final todayPoints = data.dailyPoints[today] ?? 0;
    final currentStreak = _computeCurrentStreak(
      dailyPoints: data.dailyPoints,
      target: data.target,
      today: today,
    );
    final longestStreak = _computeLongestStreak(
      dailyPoints: data.dailyPoints,
      target: data.target,
    );

    return MarathonSummary(
      target: data.target,
      todayPoints: todayPoints,
      currentStreak: currentStreak,
      longestStreak: longestStreak,
    );
  }

  _LearningProfileData _stateFor(String profileId) {
    return _dataByProfileId.putIfAbsent(profileId, _LearningProfileData.new);
  }

  DateTime _dateOnly(DateTime dateTime) {
    return DateTime(dateTime.year, dateTime.month, dateTime.day);
  }

  int _computeCurrentStreak({
    required Map<DateTime, int> dailyPoints,
    required DailyTarget target,
    required DateTime today,
  }) {
    final todayReached = (dailyPoints[today] ?? 0) >= target.points;
    var cursor = todayReached ? today : today.subtract(const Duration(days: 1));

    if ((dailyPoints[cursor] ?? 0) < target.points) {
      return 0;
    }

    var streak = 0;
    while ((dailyPoints[cursor] ?? 0) >= target.points) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    return streak;
  }

  int _computeLongestStreak({
    required Map<DateTime, int> dailyPoints,
    required DailyTarget target,
  }) {
    final completedDays = dailyPoints.entries
        .where((entry) => entry.value >= target.points)
        .map((entry) => entry.key)
        .toList()
      ..sort();

    if (completedDays.isEmpty) {
      return 0;
    }

    var longest = 1;
    var current = 1;

    for (var i = 1; i < completedDays.length; i++) {
      final previous = completedDays[i - 1];
      final day = completedDays[i];
      final isConsecutive = day.difference(previous).inDays == 1;
      if (isConsecutive) {
        current += 1;
      } else {
        current = 1;
      }
      if (current > longest) {
        longest = current;
      }
    }

    return longest;
  }
}

class _LearningProfileData {
  final Map<String, QuestionLearningStat> questionStats =
      <String, QuestionLearningStat>{};
  final Map<DateTime, int> dailyPoints = <DateTime, int>{};
  DailyTarget target = DailyTarget.karateKid;
}
