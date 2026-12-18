import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/coming_soon_view.dart';
import '../../../core/widgets/tab_page.dart';

/// The Train tab. Milestone 6 adds workouts and the workout player.
class TrainScreen extends StatelessWidget {
  const TrainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TabPage(
      title: l10n.tabTrain,
      body: ComingSoonView(
        icon: Icons.fitness_center_outlined,
        accent: AppColors.fitness,
        description: l10n.trainDescription,
        milestone: 6,
      ),
    );
  }
}
