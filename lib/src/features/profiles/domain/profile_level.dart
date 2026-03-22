String titleForXp(int xp) {
  if (xp < 20) {
    return 'Petit Poussin';
  }
  if (xp < 60) {
    return 'Apprenti';
  }
  if (xp < 120) {
    return 'Explorateur';
  }
  if (xp < 220) {
    return 'Terminator';
  }
  return 'Dieu des Examens';
}
