import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/coming_soon_view.dart';
import '../../../core/widgets/tab_page.dart';

/// The Today tab, the first screen users see.
///
/// Milestone 7 replaces the placeholder with daily quests, level and reviews.
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TabPage(
      title: l10n.tabToday,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              0,
            ),
            child: SizedBox(
              width: double.infinity,
              child: Text(
                l10n.motto,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: AppColors.textSecondary),
              ),
            ),
          ),
          Expanded(
            child: ComingSoonView(
              icon: Icons.wb_sunny_outlined,
              accent: AppColors.study,
              description: l10n.todayDescription,
              milestone: 7,
            ),
          ),
        ],
      ),
    );
  }
}
