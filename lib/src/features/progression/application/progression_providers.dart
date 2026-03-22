import 'package:easy/src/features/progression/data/in_memory_learning_repository.dart';
import 'package:easy/src/features/progression/domain/subject_insight.dart';
import 'package:easy/src/features/quiz/data/in_memory_question_repository.dart';
import 'package:easy/src/features/quiz/domain/subject.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final subjectInsightsProvider =
    FutureProvider.family<List<SubjectInsight>, String>((ref, profileId) async {
  final questionRepository = ref.read(questionRepositoryProvider);
  final learningRepository = ref.read(learningRepositoryProvider);
  final allQuestions = await questionRepository.fetchAllQuestions();
  final stats = await learningRepository.fetchQuestionStats(profileId);

  final insights = <SubjectInsight>[];
  for (final subject in Subject.values) {
    final questions =
        allQuestions.where((question) => question.subject == subject).toList();
    if (questions.isEmpty) {
      continue;
    }

    var assimilationSum = 0.0;
    var answeredCount = 0;

    for (final question in questions) {
      final stat = stats[question.id];
      assimilationSum += stat?.assimilation ?? 0;
      if ((stat?.attempts ?? 0) > 0) {
        answeredCount += 1;
      }
    }

    final assimilation = assimilationSum / questions.length;
    final completionRatio = answeredCount / questions.length;
    final stars = (completionRatio * 5).floor().clamp(0, 5);

    insights.add(
      SubjectInsight(
        subject: subject,
        assimilation: assimilation,
        answeredCount: answeredCount,
        totalCount: questions.length,
        stars: stars,
      ),
    );
  }

  insights.sort((a, b) => a.assimilation.compareTo(b.assimilation));
  return insights;
});

final marathonSummaryProvider = FutureProvider.family((ref, String profileId) {
  return ref.read(learningRepositoryProvider).getMarathonSummary(profileId);
});

final dailyTargetProvider = FutureProvider.family((ref, String profileId) {
  return ref.read(learningRepositoryProvider).getDailyTarget(profileId);
});
