import 'package:easy/src/features/profiles/domain/student_profile.dart';
import 'package:easy/src/features/profiles/domain/study_option.dart';

abstract class ProfileRepository {
  Future<List<StudentProfile>> fetchProfiles(String accountId);
  Future<String?> fetchSelectedProfileId(String accountId);
  Future<void> setSelectedProfileId(String accountId, String? profileId);
  Future<StudentProfile> createProfile({
    required String accountId,
    required String name,
    required String avatar,
    required StudyOption studyOption,
  });
  Future<void> addXp(String profileId, int points);
  Future<void> updateLongestMarathon(String profileId, int longestStreak);
}
