import 'package:flutter/foundation.dart';

/// Filtros de tipo de contenido para el buscador de videojuegos.
@immutable
class CatalogContentFilters {
  const CatalogContentFilters({
    this.includeDlcs = true,
    this.includeMods = false,
    this.includeFangames = false,
  });

  static const CatalogContentFilters defaults = CatalogContentFilters();

  final bool includeDlcs;
  final bool includeMods;
  final bool includeFangames;

  bool get isDefault =>
      includeDlcs == defaults.includeDlcs &&
      includeMods == defaults.includeMods &&
      includeFangames == defaults.includeFangames;

  /// Número de filtros que difieren del valor por defecto, útil para el
  /// indicador visual del botón «Filtros».
  int get nonDefaultCount {
    var count = 0;
    if (includeDlcs != defaults.includeDlcs) {
      count++;
    }
    if (includeMods != defaults.includeMods) {
      count++;
    }
    if (includeFangames != defaults.includeFangames) {
      count++;
    }
    return count;
  }

  CatalogContentFilters copyWith({
    bool? includeDlcs,
    bool? includeMods,
    bool? includeFangames,
  }) {
    return CatalogContentFilters(
      includeDlcs: includeDlcs ?? this.includeDlcs,
      includeMods: includeMods ?? this.includeMods,
      includeFangames: includeFangames ?? this.includeFangames,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is CatalogContentFilters &&
            other.includeDlcs == includeDlcs &&
            other.includeMods == includeMods &&
            other.includeFangames == includeFangames);
  }

  @override
  int get hashCode => Object.hash(includeDlcs, includeMods, includeFangames);

  @override
  String toString() =>
      'CatalogContentFilters(dlcs: $includeDlcs, mods: $includeMods, fangames: $includeFangames)';
}
