import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/app_state_views.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.libraryTitle)),
      body: EmptyStateView(
        icon: Icons.collections_bookmark_outlined,
        title: l10n.libraryPlaceholderTitle,
        subtitle: l10n.libraryPlaceholderSubtitle,
      ),
    );
  }
}
