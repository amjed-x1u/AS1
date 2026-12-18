import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/coming_soon_view.dart';
import '../../../core/widgets/tab_page.dart';

/// The Progress tab. Milestone 8 adds charts of XP, sessions and workouts.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TabPage(
      title: l10n.tabProgress,
      body: ComingSoonView(
        icon: Icons.insights_outlined,
        accent: AppColors.discipline,
        description: l10n.progressDescription,
        milestone: 8,
      ),
    );
  }
}
