import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/tab_page.dart';
import '../../progression/application/progression_service.dart';
import '../../progression/domain/progression.dart';
import '../../progression/presentation/progression_widgets.dart';

/// The Progress tab: level, attributes and how XP works.
///
/// Milestone 8 adds charts of XP, sessions and workouts over time.
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final summary =
        ref.watch(progressionSummaryProvider).value ?? ProgressionSummary.empty;

    return TabPage(
      title: l10n.tabProgress,
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          LevelCard(level: summary.level),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.activeDays(summary.activeDays), style: text.bodyMedium),
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.attributesTitle, style: text.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          AttributeList(scores: summary.attributes),
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.xpHowTitle, style: text.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          for (final line in [l10n.xpHow1, l10n.xpHow2, l10n.xpHow3])
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(Icons.check_circle_outline, size: 18),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Text(line, style: text.bodyMedium)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
