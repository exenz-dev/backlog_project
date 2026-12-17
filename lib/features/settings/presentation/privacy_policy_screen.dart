import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/theme.dart';

/// Política de privacidad, derechos RGPD y normas comunitarias (RNF-07, RNF-08).
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;

    final sections = <({String title, String body})>[
      (
        title: l10n.privacyPolicyDataTitle,
        body: l10n.privacyPolicyDataBody,
      ),
      (
        title: l10n.privacyPolicySecurityTitle,
        body: l10n.privacyPolicySecurityBody,
      ),
      (
        title: l10n.privacyPolicyRightsTitle,
        body: l10n.privacyPolicyRightsBody,
      ),
      (
        title: l10n.privacyPolicyCommunityTitle,
        body: l10n.privacyPolicyCommunityBody,
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.privacyPolicyTitle)),
      body: SafeArea(
        child: ListView.separated(
          padding: EdgeInsets.all(spacing.md),
          itemCount: sections.length,
          separatorBuilder: (BuildContext _, int _) =>
              SizedBox(height: spacing.md),
          itemBuilder: (BuildContext context, int index) {
            final section = sections[index];
            return Card(
              child: Padding(
                padding: EdgeInsets.all(spacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Semantics(
                      header: true,
                      child: Text(
                        section.title,
                        style: context.textTheme.titleMedium?.copyWith(
                          color: context.colorScheme.primary,
                        ),
                      ),
                    ),
                    SizedBox(height: spacing.sm),
                    Text(
                      section.body,
                      style: context.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
