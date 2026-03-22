import 'package:easy/src/features/quiz/domain/subject.dart';

class Question {
  const Question({
    required this.id,
    required this.subject,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    this.formula,
    this.imageUrl,
  });

  final String id;
  final Subject subject;
  final String prompt;
  final String? formula;
  final String? imageUrl;
  final List<String> options;
  final int correctIndex;
}
