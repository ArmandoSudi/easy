import 'package:easy/src/features/quiz/domain/subject.dart';

class SubjectInsight {
  const SubjectInsight({
    required this.subject,
    required this.assimilation,
    required this.answeredCount,
    required this.totalCount,
    required this.stars,
  });

  final Subject subject;
  final double assimilation;
  final int answeredCount;
  final int totalCount;
  final int stars;

  bool get isPriority => assimilation < 0.4;
}
