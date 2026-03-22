import 'dart:math';

import 'package:easy/src/features/quiz/domain/question.dart';
import 'package:easy/src/features/quiz/domain/quiz_combo.dart';
import 'package:easy/src/features/quiz/domain/subject.dart';

class QuizSession {
  const QuizSession({
    required this.profileId,
    required this.subject,
    required this.questions,
    required this.queueQuestionIds,
    required this.failureByQuestionId,
    required this.score,
    required this.masteredCount,
    required this.streak,
    required this.longestStreak,
    required this.isCompleted,
  });

  factory QuizSession.start({
    required String profileId,
    required Subject subject,
    required List<Question> questions,
  }) {
    return QuizSession(
      profileId: profileId,
      subject: subject,
      questions: questions,
      queueQuestionIds: questions.map((question) => question.id).toList(),
      failureByQuestionId: const <String, int>{},
      score: 0,
      masteredCount: 0,
      streak: 0,
      longestStreak: 0,
      isCompleted: false,
    );
  }

  final String profileId;
  final Subject subject;
  final List<Question> questions;
  final List<String> queueQuestionIds;
  final Map<String, int> failureByQuestionId;
  final int score;
  final int masteredCount;
  final int streak;
  final int longestStreak;
  final bool isCompleted;

  int get totalQuestions => questions.length;

  double get progress {
    if (totalQuestions == 0) {
      return 0;
    }
    return masteredCount / totalQuestions;
  }

  QuizComboTier get comboTier => comboTierFromStreak(streak);

  Question get currentQuestion {
    if (queueQuestionIds.isEmpty) {
      throw StateError('Session terminee.');
    }
    final id = queueQuestionIds.first;
    for (final question in questions) {
      if (question.id == id) {
        return question;
      }
    }
    throw StateError('Question introuvable.');
  }

  int failuresForQuestion(String questionId) {
    return failureByQuestionId[questionId] ?? 0;
  }

  QuizSession answer(bool isCorrect) {
    if (isCompleted || queueQuestionIds.isEmpty) {
      return this;
    }

    final currentId = queueQuestionIds.first;
    final currentFailures = failuresForQuestion(currentId);
    final nextQueue = List<String>.from(queueQuestionIds)..removeAt(0);
    final nextFailures = Map<String, int>.from(failureByQuestionId);

    var nextScore = score;
    var nextMastered = masteredCount;
    var nextStreak = streak;

    if (isCorrect) {
      nextScore += currentFailures + 1;
      nextMastered += 1;
      nextStreak += 1;
    } else {
      nextScore -= 1;
      nextStreak = 0;
      nextFailures[currentId] = currentFailures + 1;
      nextQueue.add(currentId);
    }

    final nextLongestStreak = max(longestStreak, nextStreak);
    final completed = nextMastered >= totalQuestions;

    return QuizSession(
      profileId: profileId,
      subject: subject,
      questions: questions,
      queueQuestionIds: nextQueue,
      failureByQuestionId: nextFailures,
      score: nextScore,
      masteredCount: nextMastered,
      streak: nextStreak,
      longestStreak: nextLongestStreak,
      isCompleted: completed,
    );
  }
}
