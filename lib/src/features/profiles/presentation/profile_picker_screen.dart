import 'package:easy/src/features/profiles/application/profile_controller.dart';
import 'package:easy/src/features/profiles/domain/study_option.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfilePickerScreen extends ConsumerStatefulWidget {
  const ProfilePickerScreen({super.key});

  @override
  ConsumerState<ProfilePickerScreen> createState() =>
      _ProfilePickerScreenState();
}

class _ProfilePickerScreenState extends ConsumerState<ProfilePickerScreen> {
  final _nameController = TextEditingController();
  StudyOption _selectedOption = StudyOption.science;
  String _selectedAvatar = '🦊';

  static const _avatars = <String>['🦊', '🦁', '🐼', '🐯', '🦉', '🐬'];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(profileControllerProvider, (previous, next) {
      final error = next.error;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    });

    final profileAsync = ref.watch(profileControllerProvider);
    final session = profileAsync.valueOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('Choisir un profil')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const Text(
              'Profils existants',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (session == null || session.profiles.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('Aucun profil. Creez-en un nouveau.'),
                ),
              )
            else
              ...session.profiles.map(
                (profile) => Card(
                  child: ListTile(
                    leading: Text(profile.avatar,
                        style: const TextStyle(fontSize: 24)),
                    title: Text(profile.name),
                    subtitle: Text(
                      '${profile.studyOption.label} • ${profile.levelTitle} • XP ${profile.xp}',
                    ),
                    trailing: FilledButton(
                      onPressed: profileAsync.isLoading
                          ? null
                          : () {
                              ref
                                  .read(profileControllerProvider.notifier)
                                  .chooseProfile(profile.id);
                            },
                      child: const Text('Utiliser'),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 10),
            const Text(
              'Creer un nouveau profil',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nom du profil',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<StudyOption>(
              value: _selectedOption,
              decoration: const InputDecoration(
                labelText: 'Option d\'etude',
                border: OutlineInputBorder(),
              ),
              items: StudyOption.values
                  .map(
                    (option) => DropdownMenuItem(
                      value: option,
                      child: Text(option.label),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value == null) {
                  return;
                }
                setState(() => _selectedOption = value);
              },
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _avatars
                  .map(
                    (avatar) => ChoiceChip(
                      label: Text(avatar, style: const TextStyle(fontSize: 24)),
                      selected: _selectedAvatar == avatar,
                      onSelected: (_) {
                        setState(() => _selectedAvatar = avatar);
                      },
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: profileAsync.isLoading
                  ? null
                  : () {
                      final name = _nameController.text.trim();
                      if (name.isEmpty) {
                        return;
                      }
                      ref
                          .read(profileControllerProvider.notifier)
                          .createProfile(
                            name: name,
                            avatar: _selectedAvatar,
                            studyOption: _selectedOption,
                          );
                    },
              child: profileAsync.isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Creer et utiliser ce profil'),
            ),
          ],
        ),
      ),
    );
  }
}
