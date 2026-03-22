import 'package:easy/src/features/profiles/data/in_memory_profile_repository.dart';
import 'package:easy/src/features/progression/data/in_memory_learning_repository.dart';
import 'package:easy/src/features/quiz/application/quiz_session_builder.dart';
import 'package:easy/src/features/quiz/application/quiz_session_state.dart';
import 'package:easy/src/features/quiz/domain/quiz_session.dart';
import 'package:easy/src/features/quiz/domain/subject.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final quizSessionControllerProvider =
    AutoDisposeAsyncNotifierProvider<QuizSessionController, QuizSessionState>(
  QuizSessionController.new,
);

class QuizSessionController extends AutoDisposeAsyncNotifier<QuizSessionState> {
  @override
  Future<QuizSessionState> build() async {
    return const QuizSessionState.idle();
  }

  Future<void> startSession({
    required String profileId,
    required Subject subject,
  }) async {
    state = const AsyncLoading<QuizSessionState>().copyWithPrevious(state);
    state = await AsyncValue.guard(() async {
      final builder = ref.read(quizSessionBuilderProvider);
      final questions = await builder.buildSessionQuestions(
        profileId: profileId,
        subject: subject,
      );
      return QuizSessionState.active(
        QuizSession.start(
          profileId: profileId,
          subject: subject,
          questions: questions,
        ),
      );
    });
  }

  Future<void> submitAnswer(int selectedIndex) async {
    final currentState = state.valueOrNull;
    final session = currentState?.session;
    if (session == null || session.isCompleted) {
      return;
    }

    final currentQuestion = session.currentQuestion;
    final isCorrect = selectedIndex == currentQuestion.correctIndex;

    final learningRepository = ref.read(learningRepositoryProvider);
    await learningRepository.recordAttempt(
      profileId: session.profileId,
      questionId: currentQuestion.id,
      subject: currentQuestion.subject,
      correct: isCorrect,
      countMasteryValidation: isCorrect,
    );

    final updatedSession = session.answer(isCorrect);

    if (updatedSession.isCompleted) {
      await learningRepository.recordSessionPoints(
        profileId: updatedSession.profileId,
        points: updatedSession.score,
        completedAt: DateTime.now(),
      );
      final marathon =
          await learningRepository.getMarathonSummary(updatedSession.profileId);
      final profileRepository = ref.read(profileRepositoryProvider);
      await profileRepository.addXp(
          updatedSession.profileId, updatedSession.score);
      await profileRepository.updateLongestMarathon(
        updatedSession.profileId,
        marathon.longestStreak,
      );
      state = AsyncData(QuizSessionState.completed(updatedSession));
      return;
    }

    state = AsyncData(QuizSessionState.active(updatedSession));
  }

  void reset() {
    state = const AsyncData(QuizSessionState.idle());
  }
}
