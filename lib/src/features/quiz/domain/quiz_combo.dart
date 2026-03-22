enum QuizComboTier { normal, chaud, feu }

QuizComboTier comboTierFromStreak(int streak) {
  if (streak >= 5) {
    return QuizComboTier.feu;
  }
  if (streak >= 3) {
    return QuizComboTier.chaud;
  }
  return QuizComboTier.normal;
}
