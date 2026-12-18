import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/coming_soon_view.dart';
import '../../../core/widgets/tab_page.dart';

/// The Learn tab. Milestone 5 adds Knowledge Cards and the Knowledge-to-Action flow.
class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TabPage(
      title: l10n.tabLearn,
      body: ComingSoonView(
        icon: Icons.menu_book_outlined,
        accent: AppColors.mind,
        description: l10n.learnDescription,
        milestone: 5,
      ),
    );
  }
}
