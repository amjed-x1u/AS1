import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/coming_soon_view.dart';
import '../../../core/widgets/tab_page.dart';

/// The Study tab. Milestone 4 adds subjects, the focus timer and self-tests.
class StudyScreen extends StatelessWidget {
  const StudyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TabPage(
      title: l10n.tabStudy,
      body: ComingSoonView(
        icon: Icons.timer_outlined,
        accent: AppColors.study,
        description: l10n.studyDescription,
        milestone: 4,
      ),
    );
  }
}
