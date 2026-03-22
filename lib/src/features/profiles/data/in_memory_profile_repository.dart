import 'package:easy/src/features/profiles/domain/profile_repository.dart';
import 'package:easy/src/features/profiles/domain/student_profile.dart';
import 'package:easy/src/features/profiles/domain/study_option.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return InMemoryProfileRepository();
});

class InMemoryProfileRepository implements ProfileRepository {
  final Map<String, List<StudentProfile>> _profilesByAccount =
      <String, List<StudentProfile>>{};
  final Map<String, String?> _selectedByAccount = <String, String?>{};
  final Map<String, String> _accountByProfileId = <String, String>{};

  @override
  Future<List<StudentProfile>> fetchProfiles(String accountId) async {
    final profiles = _profilesByAccount.putIfAbsent(
      accountId,
      () => _seedProfiles(accountId),
    );
    for (final profile in profiles) {
      _accountByProfileId[profile.id] = accountId;
    }
    return List<StudentProfile>.unmodifiable(profiles);
  }

  @override
  Future<String?> fetchSelectedProfileId(String accountId) async {
    return _selectedByAccount[accountId];
  }

  @override
  Future<void> setSelectedProfileId(String accountId, String? profileId) async {
    if (profileId != null) {
      final profiles = await fetchProfiles(accountId);
      final isOwned = profiles.any((profile) => profile.id == profileId);
      if (!isOwned) {
        throw StateError('Profil introuvable pour ce compte.');
      }
    }
    _selectedByAccount[accountId] = profileId;
  }

  @override
  Future<StudentProfile> createProfile({
    required String accountId,
    required String name,
    required String avatar,
    required StudyOption studyOption,
  }) async {
    final profile = StudentProfile(
      id: '${accountId}_${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      avatar: avatar,
      studyOption: studyOption,
      xp: 0,
      duelWins: 0,
      duelLosses: 0,
      badges: const <String>['Nouveau'],
      longestMarathon: 0,
    );
    final list =
        _profilesByAccount.putIfAbsent(accountId, () => <StudentProfile>[]);
    list.add(profile);
    _accountByProfileId[profile.id] = accountId;
    return profile;
  }

  @override
  Future<void> addXp(String profileId, int points) async {
    await _updateProfile(profileId, (profile) {
      return profile.copyWith(xp: profile.xp + points);
    });
  }

  @override
  Future<void> updateLongestMarathon(
      String profileId, int longestStreak) async {
    await _updateProfile(profileId, (profile) {
      final nextLongest = longestStreak > profile.longestMarathon
          ? longestStreak
          : profile.longestMarathon;
      return profile.copyWith(longestMarathon: nextLongest);
    });
  }

  Future<void> _updateProfile(
    String profileId,
    StudentProfile Function(StudentProfile current) update,
  ) async {
    final accountId = _accountByProfileId[profileId];
    if (accountId == null) {
      throw StateError('Profil inconnu.');
    }
    final profiles = _profilesByAccount[accountId];
    if (profiles == null) {
      throw StateError('Aucun profil trouve pour ce compte.');
    }
    final index = profiles.indexWhere((profile) => profile.id == profileId);
    if (index == -1) {
      throw StateError('Profil introuvable.');
    }
    profiles[index] = update(profiles[index]);
  }

  List<StudentProfile> _seedProfiles(String accountId) {
    final profile = StudentProfile(
      id: '${accountId}_default',
      name: 'Champion',
      avatar: '🦁',
      studyOption: StudyOption.science,
      xp: 8,
      duelWins: 2,
      duelLosses: 1,
      badges: const <String>['Debutant'],
      longestMarathon: 3,
    );
    return <StudentProfile>[profile];
  }
}
