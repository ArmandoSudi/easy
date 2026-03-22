import 'package:easy/src/features/quiz/domain/subject.dart';

class QuestionLearningStat {
  const QuestionLearningStat({
    required this.questionId,
    required this.subject,
    required this.attempts,
    required this.correctAnswers,
    required this.masteryValidations,
  });

  final String questionId;
  final Subject subject;
  final int attempts;
  final int correctAnswers;
  final int masteryValidations;

  double get assimilation {
    if (attempts == 0) {
      return 0;
    }
    return correctAnswers / attempts;
  }

  QuestionLearningStat copyWith({
    String? questionId,
    Subject? subject,
    int? attempts,
    int? correctAnswers,
    int? masteryValidations,
  }) {
    return QuestionLearningStat(
      questionId: questionId ?? this.questionId,
      subject: subject ?? this.subject,
      attempts: attempts ?? this.attempts,
      correctAnswers: correctAnswers ?? this.correctAnswers,
      masteryValidations: masteryValidations ?? this.masteryValidations,
    );
  }
}
