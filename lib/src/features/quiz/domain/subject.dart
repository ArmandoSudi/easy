enum Subject { mathematiques, biologie, geographie, francais }

extension SubjectX on Subject {
  String get label {
    switch (this) {
      case Subject.mathematiques:
        return 'Mathematiques';
      case Subject.biologie:
        return 'Biologie';
      case Subject.geographie:
        return 'Geographie';
      case Subject.francais:
        return 'Francais';
    }
  }
}
