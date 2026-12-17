/// Tipos de lista soportados (RF-07, RF-08, RF-10, RNF-02).
///
/// Las reglas de comportamiento (fija, exclusiva) viven encapsuladas aquí para
/// poder añadir nuevos tipos de lista en el futuro sin romper otros módulos.
enum GameListKind {
  backlog('backlog', isFixed: true, isExclusive: true),
  playing('playing', isFixed: true, isExclusive: true),
  finished('finished', isFixed: true, isExclusive: true),
  favorites('favorites', isFixed: true, isExclusive: false),
  custom('custom', isFixed: false, isExclusive: false);

  const GameListKind(
    this.apiKey, {
    required this.isFixed,
    required this.isExclusive,
  });

  final String apiKey;
  final bool isFixed;
  final bool isExclusive;

  static GameListKind fromApiKey(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    for (final kind in values) {
      if (kind.apiKey == normalized) {
        return kind;
      }
    }
    return GameListKind.custom;
  }
}
