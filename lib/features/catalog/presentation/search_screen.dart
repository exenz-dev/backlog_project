import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/app_state_views.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.searchTitle)),
      body: EmptyStateView(
        icon: Icons.sports_esports_outlined,
        title: l10n.searchPlaceholderTitle,
        subtitle: l10n.searchPlaceholderSubtitle,
      ),
    );
  }
}
