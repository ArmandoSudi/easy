import 'package:easy/src/features/auth/application/auth_controller.dart';
import 'package:easy/src/features/profiles/application/profile_controller.dart';
import 'package:easy/src/features/progression/application/progression_providers.dart';
import 'package:easy/src/features/progression/data/in_memory_learning_repository.dart';
import 'package:easy/src/features/progression/domain/marathon.dart';
import 'package:easy/src/features/quiz/domain/subject.dart';
import 'package:easy/src/features/quiz/presentation/quiz_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider);

    if (profile == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final insightsAsync = ref.watch(subjectInsightsProvider(profile.id));
    final marathonAsync = ref.watch(marathonSummaryProvider(profile.id));
    final targetAsync = ref.watch(dailyTargetProvider(profile.id));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Easy Exetat'),
        actions: [
          IconButton(
            tooltip: 'Changer de profil',
            onPressed: () {
              ref.read(profileControllerProvider.notifier).clearSelection();
            },
            icon: const Icon(Icons.switch_account),
          ),
          IconButton(
            tooltip: 'Deconnexion',
            onPressed: () {
              ref.read(authControllerProvider.notifier).signOut();
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(subjectInsightsProvider(profile.id));
          ref.invalidate(marathonSummaryProvider(profile.id));
          ref.invalidate(dailyTargetProvider(profile.id));
          await ref.read(profileControllerProvider.notifier).refresh();
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading:
                    Text(profile.avatar, style: const TextStyle(fontSize: 30)),
                title: Text('${profile.name} • ${profile.levelTitle}'),
                subtitle: Text(
                  'XP: ${profile.xp} • Duels: ${profile.duelWins}/${profile.duelWins + profile.duelLosses}',
                ),
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Carte de reputation',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Titre actuel: ${profile.levelTitle}'),
                    Text(
                      'Ratio de victoire duel: '
                      '${(profile.duelWinRatio * 100).toStringAsFixed(0)}%',
                    ),
                    Text('Record Marathon: ${profile.longestMarathon} jours'),
                    Text(
                      'Badges prestigieux: ${profile.badges.isEmpty ? 'Aucun' : profile.badges.join(', ')}',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Marathon',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    marathonAsync.when(
                      data: (marathon) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Serie active: ${marathon.currentStreak} jour(s)',
                            ),
                            Text(
                              'Record: ${marathon.longestStreak} jour(s)',
                            ),
                            Text('Points du jour: ${marathon.todayPoints}'),
                            const SizedBox(height: 10),
                            targetAsync.when(
                              data: (target) {
                                return DropdownButtonFormField<DailyTarget>(
                                  value: target,
                                  decoration: const InputDecoration(
                                    labelText: 'Rythme du Marathon',
                                    border: OutlineInputBorder(),
                                  ),
                                  items: DailyTarget.values
                                      .map(
                                        (item) => DropdownMenuItem(
                                          value: item,
                                          child: Text(
                                            '${item.label} (${item.points} points/jour)',
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (value) async {
                                    if (value == null) {
                                      return;
                                    }
                                    await ref
                                        .read(learningRepositoryProvider)
                                        .setDailyTarget(profile.id, value);
                                    ref.invalidate(
                                        dailyTargetProvider(profile.id));
                                    ref.invalidate(
                                        marathonSummaryProvider(profile.id));
                                  },
                                );
                              },
                              loading: () => const LinearProgressIndicator(),
                              error: (error, _) => Text(error.toString()),
                            ),
                          ],
                        );
                      },
                      loading: () => const LinearProgressIndicator(),
                      error: (error, _) => Text(error.toString()),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Priorites de revision (IAssim)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            insightsAsync.when(
              data: (insights) {
                return Column(
                  children: insights.map((insight) {
                    final assimilationPercent = (insight.assimilation * 100)
                        .clamp(0, 100)
                        .toStringAsFixed(0);
                    return Card(
                      child: ListTile(
                        title: Text(insight.subject.label),
                        subtitle: Text(
                          'IAssim: $assimilationPercent% • '
                          'Etoiles: ${insight.stars}/5 • '
                          'Questions vues: ${insight.answeredCount}/${insight.totalCount}',
                          style: TextStyle(
                            color: insight.isPriority ? Colors.red : null,
                          ),
                        ),
                        trailing: FilledButton(
                          onPressed: () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => QuizScreen(
                                  profileId: profile.id,
                                  subject: insight.subject,
                                ),
                              ),
                            );
                            ref.invalidate(subjectInsightsProvider(profile.id));
                            ref.invalidate(marathonSummaryProvider(profile.id));
                            await ref
                                .read(profileControllerProvider.notifier)
                                .refresh();
                          },
                          child: const Text('Lancer quiz'),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Text(error.toString()),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Flux social (prototype)',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 6),
                    Text('Jean vient d\'obtenir le badge Gladiateur !'),
                    Text('Amina a lance un duel en Mathematiques.'),
                    Text(
                        'Votre prochain duel sera ajoute dans une iteration suivante.'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
