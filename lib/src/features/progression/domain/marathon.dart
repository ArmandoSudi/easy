enum DailyTarget {
  karateKid(points: 10, label: 'Karaté Kid'),
  bruceLee(points: 20, label: 'Bruce Lee'),
  rambo(points: 30, label: 'Rambo'),
  chuckNorris(points: 50, label: 'Chuck Norris');

  const DailyTarget({required this.points, required this.label});

  final int points;
  final String label;
}

class MarathonSummary {
  const MarathonSummary({
    required this.target,
    required this.todayPoints,
    required this.currentStreak,
    required this.longestStreak,
  });

  final DailyTarget target;
  final int todayPoints;
  final int currentStreak;
  final int longestStreak;
}
