import 'dart:math';

import 'package:easy/src/features/progression/data/in_memory_learning_repository.dart';
import 'package:easy/src/features/progression/data/learning_repository.dart';
import 'package:easy/src/features/progression/domain/question_learning_stat.dart';
import 'package:easy/src/features/quiz/data/in_memory_question_repository.dart';
import 'package:easy/src/features/quiz/data/question_repository.dart';
import 'package:easy/src/features/quiz/domain/question.dart';
import 'package:easy/src/features/quiz/domain/subject.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final quizSessionBuilderProvider = Provider((ref) {
  return QuizSessionBuilder(
    questionRepository: ref.read(questionRepositoryProvider),
    learningRepository: ref.read(learningRepositoryProvider),
  );
});

class QuizSessionBuilder {
  QuizSessionBuilder({
    required QuestionRepository questionRepository,
    required LearningRepository learningRepository,
    Random? random,
  })  : _questionRepository = questionRepository,
        _learningRepository = learningRepository,
        _random = random ?? Random();

  final QuestionRepository _questionRepository;
  final LearningRepository _learningRepository;
  final Random _random;

  static const _masteryThreshold = 3;

  Future<List<Question>> buildSessionQuestions({
    required String profileId,
    required Subject subject,
  }) async {
    final subjectQuestions = await _questionRepository.fetchBySubject(subject);
    if (subjectQuestions.length < 10) {
      throw StateError(
        'Cette matiere ne contient pas assez de questions pour une session de 10.',
      );
    }

    final stats = await _learningRepository.fetchQuestionStats(profileId);

    final unseenOrLowSeen = <Question>[];
    final seenNotMastered = <Question>[];

    for (final question in subjectQuestions) {
      final stat = stats[question.id];
      if (stat == null || stat.attempts <= 1) {
        unseenOrLowSeen.add(question);
        continue;
      }
      if (stat.masteryValidations < _masteryThreshold) {
        seenNotMastered.add(question);
      }
    }

    final selected = <Question>[];
    selected.addAll(_pickRandomUnique(unseenOrLowSeen, 5));

    final neededAfterFresh = 10 - selected.length;
    selected.addAll(
      _pickWeightedUnique(
        pool: seenNotMastered,
        stats: stats,
        count: neededAfterFresh < 5 ? neededAfterFresh : 5,
      ),
    );

    final selectedIds = selected.map((question) => question.id).toSet();
    final fallbackPool = subjectQuestions
        .where((question) => !selectedIds.contains(question.id))
        .toList();

    if (selected.length < 10) {
      selected.addAll(
        _pickWeightedUnique(
          pool: fallbackPool,
          stats: stats,
          count: 10 - selected.length,
        ),
      );
    }

    if (selected.length < 10) {
      throw StateError('Impossible de constituer une session de 10 questions.');
    }

    selected.shuffle(_random);
    return selected.take(10).toList();
  }

  List<Question> _pickRandomUnique(List<Question> pool, int count) {
    if (pool.isEmpty || count <= 0) {
      return <Question>[];
    }
    final copy = List<Question>.from(pool)..shuffle(_random);
    if (copy.length <= count) {
      return copy;
    }
    return copy.sublist(0, count);
  }

  List<Question> _pickWeightedUnique({
    required List<Question> pool,
    required Map<String, QuestionLearningStat> stats,
    required int count,
  }) {
    if (pool.isEmpty || count <= 0) {
      return <Question>[];
    }

    final mutable = List<Question>.from(pool);
    final picked = <Question>[];

    while (mutable.isNotEmpty && picked.length < count) {
      var totalWeight = 0;
      for (final question in mutable) {
        totalWeight += _weightFor(stats[question.id]);
      }

      var ticket = _random.nextInt(totalWeight);
      var selectedIndex = 0;

      for (var i = 0; i < mutable.length; i++) {
        ticket -= _weightFor(stats[mutable[i].id]);
        if (ticket < 0) {
          selectedIndex = i;
          break;
        }
      }

      picked.add(mutable.removeAt(selectedIndex));
    }

    return picked;
  }

  int _weightFor(QuestionLearningStat? stat) {
    if (stat == null) {
      return 1;
    }
    if (stat.assimilation < 0.4) {
      return 3;
    }
    return 1;
  }
}
