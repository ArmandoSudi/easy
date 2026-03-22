import 'package:easy/src/features/quiz/domain/question.dart';
import 'package:easy/src/features/quiz/domain/quiz_session.dart';
import 'package:easy/src/features/quiz/domain/subject.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('mastery loop keeps a minimum net +1 per question', () {
    final questions = List<Question>.generate(
      10,
      (index) => Question(
        id: 'q$index',
        subject: Subject.mathematiques,
        prompt: 'Q$index',
        options: const <String>['A', 'B', 'C', 'D'],
        correctIndex: 0,
      ),
    );

    var session = QuizSession.start(
      profileId: 'p1',
      subject: Subject.mathematiques,
      questions: questions,
    );

    for (var i = 0; i < 10; i++) {
      session = session.answer(false);
      session = session.answer(false);
      session = session.answer(true);
    }

    expect(session.isCompleted, isTrue);
    expect(session.masteredCount, 10);
    expect(session.score, greaterThanOrEqualTo(10));
  });
}
