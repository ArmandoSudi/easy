import 'package:easy/src/features/auth/application/auth_controller.dart';
import 'package:easy/src/features/auth/domain/auth_state.dart';
import 'package:easy/src/features/profiles/application/profile_session.dart';
import 'package:easy/src/features/profiles/data/in_memory_profile_repository.dart';
import 'package:easy/src/features/profiles/domain/study_option.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final profileControllerProvider =
    AsyncNotifierProvider<ProfileController, ProfileSession>(
  ProfileController.new,
);

final currentProfileProvider = Provider((ref) {
  final profileSession = ref.watch(profileControllerProvider).valueOrNull;
  return profileSession?.selectedProfile;
});

class ProfileController extends AsyncNotifier<ProfileSession> {
  @override
  Future<ProfileSession> build() async {
    final authState = ref.watch(authControllerProvider).valueOrNull;
    if (authState == null || authState.stage != AuthStage.authenticated) {
      return const ProfileSession.empty();
    }
    return _load(authState.accountId!);
  }

  Future<void> chooseProfile(String profileId) async {
    final accountId = _requireAccountId();
    final repository = ref.read(profileRepositoryProvider);
    await repository.setSelectedProfileId(accountId, profileId);
    final current = state.valueOrNull;
    if (current != null) {
      state = AsyncData(current.copyWith(selectedProfileId: profileId));
      return;
    }
    await refresh();
  }

  Future<void> clearSelection() async {
    final accountId = _requireAccountId();
    final repository = ref.read(profileRepositoryProvider);
    await repository.setSelectedProfileId(accountId, null);
    final current = state.valueOrNull;
    if (current != null) {
      state = AsyncData(current.copyWith(clearSelection: true));
      return;
    }
    await refresh();
  }

  Future<void> createProfile({
    required String name,
    required String avatar,
    required StudyOption studyOption,
  }) async {
    final accountId = _requireAccountId();
    final repository = ref.read(profileRepositoryProvider);
    state = const AsyncLoading<ProfileSession>().copyWithPrevious(state);
    state = await AsyncValue.guard(() async {
      final created = await repository.createProfile(
        accountId: accountId,
        name: name,
        avatar: avatar,
        studyOption: studyOption,
      );
      await repository.setSelectedProfileId(accountId, created.id);
      final profiles = await repository.fetchProfiles(accountId);
      return ProfileSession(
        profiles: profiles,
        selectedProfileId: created.id,
      );
    });
  }

  Future<void> refresh() async {
    final accountId = _requireAccountId();
    state = const AsyncLoading<ProfileSession>().copyWithPrevious(state);
    state = await AsyncValue.guard(() async {
      return _load(accountId);
    });
  }

  Future<ProfileSession> _load(String accountId) async {
    final repository = ref.read(profileRepositoryProvider);
    final profiles = await repository.fetchProfiles(accountId);
    final selected = await repository.fetchSelectedProfileId(accountId);
    return ProfileSession(profiles: profiles, selectedProfileId: selected);
  }

  String _requireAccountId() {
    final authState = ref.read(authControllerProvider).valueOrNull;
    if (authState == null || authState.stage != AuthStage.authenticated) {
      throw StateError('Aucun compte authentifie.');
    }
    return authState.accountId!;
  }
}
