enum StudyOption { commerciale, science, litteraire, technique }

extension StudyOptionX on StudyOption {
  String get label {
    switch (this) {
      case StudyOption.commerciale:
        return 'Commerciale';
      case StudyOption.science:
        return 'Science';
      case StudyOption.litteraire:
        return 'Litteraire';
      case StudyOption.technique:
        return 'Technique';
    }
  }
}
