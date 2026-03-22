import 'package:easy/src/features/quiz/domain/question.dart';
import 'package:easy/src/features/quiz/domain/subject.dart';

abstract class QuestionRepository {
  Future<List<Question>> fetchAllQuestions();
  Future<List<Question>> fetchBySubject(Subject subject);
}
