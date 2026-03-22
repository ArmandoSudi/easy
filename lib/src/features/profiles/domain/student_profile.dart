import 'package:easy/src/features/profiles/domain/profile_level.dart';
import 'package:easy/src/features/profiles/domain/study_option.dart';

class StudentProfile {
  const StudentProfile({
    required this.id,
    required this.name,
    required this.avatar,
    required this.studyOption,
    required this.xp,
    required this.duelWins,
    required this.duelLosses,
    required this.badges,
    required this.longestMarathon,
  });

  final String id;
  final String name;
  final String avatar;
  final StudyOption studyOption;
  final int xp;
  final int duelWins;
  final int duelLosses;
  final List<String> badges;
  final int longestMarathon;

  String get levelTitle => titleForXp(xp);

  double get duelWinRatio {
    final total = duelWins + duelLosses;
    if (total == 0) {
      return 0;
    }
    return duelWins / total;
  }

  StudentProfile copyWith({
    String? id,
    String? name,
    String? avatar,
    StudyOption? studyOption,
    int? xp,
    int? duelWins,
    int? duelLosses,
    List<String>? badges,
    int? longestMarathon,
  }) {
    return StudentProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      studyOption: studyOption ?? this.studyOption,
      xp: xp ?? this.xp,
      duelWins: duelWins ?? this.duelWins,
      duelLosses: duelLosses ?? this.duelLosses,
      badges: badges ?? this.badges,
      longestMarathon: longestMarathon ?? this.longestMarathon,
    );
  }
}
