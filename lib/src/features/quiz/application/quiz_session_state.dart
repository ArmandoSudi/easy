import 'package:easy/src/features/quiz/domain/quiz_session.dart';

enum QuizSessionStatus { idle, loading, active, completed }

class QuizSessionState {
  const QuizSessionState({
    required this.status,
    this.session,
    this.message,
  });

  const QuizSessionState.idle()
      : status = QuizSessionStatus.idle,
        session = null,
        message = null;

  const QuizSessionState.loading({this.message})
      : status = QuizSessionStatus.loading,
        session = null;

  const QuizSessionState.active(this.session)
      : status = QuizSessionStatus.active,
        message = null;

  const QuizSessionState.completed(this.session)
      : status = QuizSessionStatus.completed,
        message = null;

  final QuizSessionStatus status;
  final QuizSession? session;
  final String? message;
}
