import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../application/active_focus.dart';

/// Leads back to a focus session that is still open, for example after the
/// app was closed or the page reloaded. Shows nothing when there is none.
class ResumeFocusCard extends ConsumerWidget {
  const ResumeFocusCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subject = ref.watch(activeFocusSubjectProvider);
    if (subject == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.timer_outlined, color: context.colors.study),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      l10n.focusStillOpen(subject.name),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FilledButton(
                  onPressed: () {
                    // A message at the bottom would cover the timer's buttons.
                    ScaffoldMessenger.of(context).clearSnackBars();
                    context.push(AppRoutes.focus(subject.id));
                  },
                  child: Text(l10n.keepGoing),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
