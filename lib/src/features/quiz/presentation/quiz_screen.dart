import 'package:easy/src/features/quiz/application/quiz_session_controller.dart';
import 'package:easy/src/features/quiz/application/quiz_session_state.dart';
import 'package:easy/src/features/quiz/domain/quiz_combo.dart';
import 'package:easy/src/features/quiz/domain/subject.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({
    super.key,
    required this.profileId,
    required this.subject,
  });

  final String profileId;
  final Subject subject;

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      ref.read(quizSessionControllerProvider.notifier).startSession(
            profileId: widget.profileId,
            subject: widget.subject,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<QuizSessionState>>(quizSessionControllerProvider,
        (previous, next) {
      final error = next.error;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    });

    final sessionAsync = ref.watch(quizSessionControllerProvider);
    final state = sessionAsync.valueOrNull;

    return Scaffold(
      appBar: AppBar(title: Text('Session ${widget.subject.label}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: sessionAsync.isLoading && state == null
            ? const Center(child: CircularProgressIndicator())
            : state == null || state.status == QuizSessionStatus.idle
                ? const Center(child: Text('Initialisation de la session...'))
                : _SessionView(state: state),
      ),
    );
  }
}

class _SessionView extends ConsumerWidget {
  const _SessionView({required this.state});

  final QuizSessionState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = state.session;
    if (session == null) {
      return const SizedBox.shrink();
    }

    final isCompleted = state.status == QuizSessionStatus.completed;

    if (isCompleted) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Session terminee',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text('Score final: ${session.score}'),
                  Text('Questions maitrisees: ${session.masteredCount}/10'),
                  Text('Meilleure serie: ${session.longestStreak}'),
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: const Text('Retour au menu'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final question = session.currentQuestion;

    return ListView(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Progression: ${session.masteredCount}/10',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: session.progress,
                  color: _comboColor(session.comboTier),
                  backgroundColor: Colors.grey.shade300,
                ),
                const SizedBox(height: 8),
                Text('Score: ${session.score}'),
                Text('Serie en cours: ${session.streak}'),
                Text('Jauge combo: ${_comboLabel(session.comboTier)}'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  question.prompt,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (question.formula != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    question.formula!,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 16,
                      color: Colors.blueGrey,
                    ),
                  ),
                ],
                if (question.imageUrl != null) ...[
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      question.imageUrl!,
                      height: 150,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) {
                        return Container(
                          height: 120,
                          color: Colors.grey.shade200,
                          alignment: Alignment.center,
                          child: const Text('Image indisponible'),
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                ...List<Widget>.generate(question.options.length, (index) {
                  final optionLetter = String.fromCharCode(65 + index);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: FilledButton.tonal(
                      onPressed: () {
                        ref
                            .read(quizSessionControllerProvider.notifier)
                            .submitAnswer(index);
                      },
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '$optionLetter. ${question.options[index]}',
                        ),
                      ),
                    ),
                  );
                }),
                Text(
                  'Echecs sur cette question: ${session.failuresForQuestion(question.id)}',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _comboLabel(QuizComboTier tier) {
    switch (tier) {
      case QuizComboTier.normal:
        return 'Vert';
      case QuizComboTier.chaud:
        return 'Orange';
      case QuizComboTier.feu:
        return 'Dore (Feu)';
    }
  }

  Color _comboColor(QuizComboTier tier) {
    switch (tier) {
      case QuizComboTier.normal:
        return Colors.green;
      case QuizComboTier.chaud:
        return Colors.orange;
      case QuizComboTier.feu:
        return Colors.amber.shade700;
    }
  }
}
