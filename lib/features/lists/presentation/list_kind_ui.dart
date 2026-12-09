import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../domain/list_kind.dart';

IconData iconForListKind(GameListKind kind) {
  return switch (kind) {
    GameListKind.backlog => Icons.inbox_outlined,
    GameListKind.playing => Icons.sports_esports_outlined,
    GameListKind.finished => Icons.check_circle_outline,
    GameListKind.favorites => Icons.favorite_outline,
    GameListKind.custom => Icons.collections_bookmark_outlined,
  };
}

String displayListName({
  required GameListKind kind,
  required String rawName,
  required AppLocalizations l10n,
}) {
  return switch (kind) {
    GameListKind.backlog => l10n.listsFixedKindBacklog,
    GameListKind.playing => l10n.listsFixedKindPlaying,
    GameListKind.finished => l10n.listsFixedKindFinished,
    GameListKind.favorites => l10n.listsFixedKindFavorites,
    GameListKind.custom => rawName,
  };
}
