import 'package:easy/src/features/progression/domain/marathon.dart';
import 'package:easy/src/features/progression/domain/question_learning_stat.dart';
import 'package:easy/src/features/quiz/domain/subject.dart';

abstract class LearningRepository {
  Future<Map<String, QuestionLearningStat>> fetchQuestionStats(
      String profileId);
  Future<void> recordAttempt({
    required String profileId,
    required String questionId,
    required Subject subject,
    required bool correct,
    bool countMasteryValidation,
  });
  Future<void> recordSessionPoints({
    required String profileId,
    required int points,
    required DateTime completedAt,
  });
  Future<void> setDailyTarget(String profileId, DailyTarget target);
  Future<DailyTarget> getDailyTarget(String profileId);
  Future<MarathonSummary> getMarathonSummary(String profileId, {DateTime? now});
}
