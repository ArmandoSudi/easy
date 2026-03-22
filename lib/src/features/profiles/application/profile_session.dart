import 'package:easy/src/features/profiles/domain/student_profile.dart';

class ProfileSession {
  const ProfileSession(
      {required this.profiles, required this.selectedProfileId});

  const ProfileSession.empty()
      : profiles = const <StudentProfile>[],
        selectedProfileId = null;

  final List<StudentProfile> profiles;
  final String? selectedProfileId;

  StudentProfile? get selectedProfile {
    final selectedId = selectedProfileId;
    if (selectedId == null) {
      return null;
    }
    for (final profile in profiles) {
      if (profile.id == selectedId) {
        return profile;
      }
    }
    return null;
  }

  ProfileSession copyWith({
    List<StudentProfile>? profiles,
    String? selectedProfileId,
    bool clearSelection = false,
  }) {
    return ProfileSession(
      profiles: profiles ?? this.profiles,
      selectedProfileId:
          clearSelection ? null : selectedProfileId ?? this.selectedProfileId,
    );
  }
}
