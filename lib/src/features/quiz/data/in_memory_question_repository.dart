import 'package:easy/src/features/quiz/data/question_repository.dart';
import 'package:easy/src/features/quiz/domain/question.dart';
import 'package:easy/src/features/quiz/domain/subject.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final questionRepositoryProvider = Provider<QuestionRepository>((ref) {
  return InMemoryQuestionRepository();
});

class InMemoryQuestionRepository implements QuestionRepository {
  @override
  Future<List<Question>> fetchAllQuestions() async {
    return _questions;
  }

  @override
  Future<List<Question>> fetchBySubject(Subject subject) async {
    return _questions.where((question) => question.subject == subject).toList();
  }
}

const _questions = <Question>[
  Question(
    id: 'm1',
    subject: Subject.mathematiques,
    prompt: 'Combien vaut 7 x 8 ?',
    options: <String>['54', '56', '63', '58'],
    correctIndex: 1,
  ),
  Question(
    id: 'm2',
    subject: Subject.mathematiques,
    prompt: 'Si f(x) = 2x + 3, alors f(4) = ?',
    formula: 'f(x)=2x+3',
    options: <String>['8', '9', '11', '13'],
    correctIndex: 2,
  ),
  Question(
    id: 'm3',
    subject: Subject.mathematiques,
    prompt: 'Quelle est la racine carree de 81 ?',
    options: <String>['7', '8', '9', '10'],
    correctIndex: 2,
  ),
  Question(
    id: 'm4',
    subject: Subject.mathematiques,
    prompt: 'Resoudre: 3x = 12',
    formula: '3x=12',
    options: <String>['3', '4', '6', '12'],
    correctIndex: 1,
  ),
  Question(
    id: 'm5',
    subject: Subject.mathematiques,
    prompt: '1/2 + 1/4 = ?',
    options: <String>['1/4', '2/4', '3/4', '1'],
    correctIndex: 2,
  ),
  Question(
    id: 'm6',
    subject: Subject.mathematiques,
    prompt: 'Derivee de x^2 ?',
    formula: 'd/dx(x^2)',
    options: <String>['x', '2x', 'x^3', '2'],
    correctIndex: 1,
  ),
  Question(
    id: 'm7',
    subject: Subject.mathematiques,
    prompt: 'Aire d\'un rectangle 5 cm x 3 cm ?',
    options: <String>['8 cm2', '10 cm2', '15 cm2', '30 cm2'],
    correctIndex: 2,
  ),
  Question(
    id: 'm8',
    subject: Subject.mathematiques,
    prompt: '20% de 50 = ?',
    options: <String>['5', '10', '15', '20'],
    correctIndex: 1,
  ),
  Question(
    id: 'm9',
    subject: Subject.mathematiques,
    prompt: 'Resoudre: 2x - 6 = 0',
    formula: '2x-6=0',
    options: <String>['2', '3', '6', '8'],
    correctIndex: 1,
  ),
  Question(
    id: 'm10',
    subject: Subject.mathematiques,
    prompt: 'Moyenne de 2, 4 et 6 ?',
    options: <String>['3', '4', '5', '6'],
    correctIndex: 1,
  ),
  Question(
    id: 'b1',
    subject: Subject.biologie,
    prompt: 'Quelle est l\'unite de base du vivant ?',
    options: <String>['Cellule', 'Atome', 'Tissu', 'Organe'],
    correctIndex: 0,
  ),
  Question(
    id: 'b2',
    subject: Subject.biologie,
    prompt: 'La photosynthese a lieu principalement dans ?',
    options: <String>['La racine', 'La feuille', 'La tige', 'La fleur'],
    correctIndex: 1,
  ),
  Question(
    id: 'b3',
    subject: Subject.biologie,
    prompt: 'Quel element transporte l\'oxygene dans le sang ?',
    options: <String>['Hemoglobine', 'Plasma', 'Plaquettes', 'Lymphe'],
    correctIndex: 0,
  ),
  Question(
    id: 'b4',
    subject: Subject.biologie,
    prompt: 'L\'ADN est le support de ?',
    options: <String>[
      'La digestion',
      'L\'heredite',
      'La respiration',
      'La vision'
    ],
    correctIndex: 1,
  ),
  Question(
    id: 'b5',
    subject: Subject.biologie,
    prompt: 'Organe principal de la respiration humaine ?',
    options: <String>['Foie', 'Coeur', 'Poumons', 'Reins'],
    correctIndex: 2,
  ),
  Question(
    id: 'b6',
    subject: Subject.biologie,
    prompt: 'Les agrumes sont riches en ?',
    options: <String>['Vitamine A', 'Vitamine C', 'Calcium', 'Fer'],
    correctIndex: 1,
  ),
  Question(
    id: 'b7',
    subject: Subject.biologie,
    prompt: 'Le paludisme est transmis par ?',
    options: <String>[
      'Mouche tse-tse',
      'Moustique anopheles',
      'Puce',
      'Abeille'
    ],
    correctIndex: 1,
  ),
  Question(
    id: 'b8',
    subject: Subject.biologie,
    prompt: 'La digestion commence dans ?',
    options: <String>['L\'estomac', 'La bouche', 'L\'intestin', 'Le foie'],
    correctIndex: 1,
  ),
  Question(
    id: 'b9',
    subject: Subject.biologie,
    prompt: 'Les neurones appartiennent au systeme ?',
    options: <String>['Digestif', 'Circulatoire', 'Nerveux', 'Respiratoire'],
    correctIndex: 2,
  ),
  Question(
    id: 'b10',
    subject: Subject.biologie,
    prompt: 'Le vaccin sert principalement a ?',
    options: <String>[
      'Soigner une fracture',
      'Prevenir certaines maladies',
      'Mesurer la tension',
      'Remplacer le sang',
    ],
    correctIndex: 1,
  ),
  Question(
    id: 'g1',
    subject: Subject.geographie,
    prompt: 'Quelle est la capitale de la RDC ?',
    options: <String>['Lubumbashi', 'Goma', 'Kinshasa', 'Kisangani'],
    correctIndex: 2,
  ),
  Question(
    id: 'g2',
    subject: Subject.geographie,
    prompt: 'Le fleuve Congo se jette dans ?',
    options: <String>[
      'Ocean Indien',
      'Ocean Atlantique',
      'Lac Victoria',
      'Mer Rouge'
    ],
    correctIndex: 1,
  ),
  Question(
    id: 'g3',
    subject: Subject.geographie,
    prompt: 'Le climat equatorial se caracterise par ?',
    options: <String>[
      'Des neiges permanentes',
      'Des pluies abondantes',
      'Une secheresse extreme',
      'Un hiver long',
    ],
    correctIndex: 1,
  ),
  Question(
    id: 'g4',
    subject: Subject.geographie,
    prompt: 'Le plus grand continent est ?',
    options: <String>['Afrique', 'Europe', 'Amerique', 'Asie'],
    correctIndex: 3,
  ),
  Question(
    id: 'g5',
    subject: Subject.geographie,
    prompt: 'Les lignes imaginaires est-ouest sont les ?',
    options: <String>['Longitudes', 'Latitudes', 'Meridiens', 'Isobares'],
    correctIndex: 1,
  ),
  Question(
    id: 'g6',
    subject: Subject.geographie,
    prompt: 'Le Kilimandjaro se situe en ?',
    options: <String>['Kenya', 'RDC', 'Tanzanie', 'Ethiopie'],
    correctIndex: 2,
  ),
  Question(
    id: 'g7',
    subject: Subject.geographie,
    prompt: 'Le meridien de Greenwich correspond a ?',
    options: <String>['UTC+1', 'UTC+2', 'UTC+3', 'UTC+0'],
    correctIndex: 3,
  ),
  Question(
    id: 'g8',
    subject: Subject.geographie,
    prompt: 'L\'erosion est causee principalement par ?',
    options: <String>[
      'Le vent et l\'eau',
      'Les nuages',
      'Les etoiles',
      'La lune'
    ],
    correctIndex: 0,
  ),
  Question(
    id: 'g9',
    subject: Subject.geographie,
    prompt: 'Ressource miniere majeure en RDC ?',
    options: <String>['Petrole', 'Cobalt', 'Bauxite', 'Charbon'],
    correctIndex: 1,
  ),
  Question(
    id: 'g10',
    subject: Subject.geographie,
    prompt: 'La savane est caracterisee par ?',
    imageUrl:
        'https://upload.wikimedia.org/wikipedia/commons/6/64/Savanna_landscape.jpg',
    options: <String>[
      'Herbes et arbres disperses',
      'Glace permanente',
      'Foret tres dense partout',
      'Aucune vegetation',
    ],
    correctIndex: 0,
  ),
  Question(
    id: 'f1',
    subject: Subject.francais,
    prompt: 'Dans "Il court rapidement", "rapidement" est un ?',
    options: <String>['Nom', 'Adjectif', 'Adverbe', 'Verbe'],
    correctIndex: 2,
  ),
  Question(
    id: 'f2',
    subject: Subject.francais,
    prompt: 'Synonyme de "joie" ?',
    options: <String>['Bonheur', 'Colere', 'Peur', 'Faim'],
    correctIndex: 0,
  ),
  Question(
    id: 'f3',
    subject: Subject.francais,
    prompt: 'Antonyme de "clair" ?',
    options: <String>['Lumineux', 'Sombre', 'Brillant', 'Net'],
    correctIndex: 1,
  ),
  Question(
    id: 'f4',
    subject: Subject.francais,
    prompt: 'Participe passe du verbe "finir" ?',
    options: <String>['finit', 'fini', 'finissant', 'finira'],
    correctIndex: 1,
  ),
  Question(
    id: 'f5',
    subject: Subject.francais,
    prompt: 'Sujet de "Les eleves revisent" ?',
    options: <String>['revisent', 'Les', 'eleves', 'Les eleves'],
    correctIndex: 3,
  ),
  Question(
    id: 'f6',
    subject: Subject.francais,
    prompt: 'Repetition d\'un mot en debut de phrase: c\'est une ?',
    options: <String>['Metaphore', 'Anaphore', 'Hyperbole', 'Litote'],
    correctIndex: 1,
  ),
  Question(
    id: 'f7',
    subject: Subject.francais,
    prompt: 'Pluriel de "cheval" ?',
    options: <String>['chevals', 'chevaux', 'chevales', 'chevaus'],
    correctIndex: 1,
  ),
  Question(
    id: 'f8',
    subject: Subject.francais,
    prompt: 'Accord: "des filles ..." (heureux)',
    options: <String>['heureux', 'heureuse', 'heureuses', 'heureusees'],
    correctIndex: 2,
  ),
  Question(
    id: 'f9',
    subject: Subject.francais,
    prompt: 'Temps de "je mangerai" ?',
    options: <String>['Present', 'Passe compose', 'Futur simple', 'Imparfait'],
    correctIndex: 2,
  ),
  Question(
    id: 'f10',
    subject: Subject.francais,
    prompt: 'COD dans "Il lit le livre" ?',
    options: <String>['Il', 'lit', 'le livre', 'aucun'],
    correctIndex: 2,
  ),
];
