import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../../app/router.dart';

/// The frame shared by every main tab: a title bar with a settings button,
/// and the tab's own content below it.
class TabPage extends StatelessWidget {
  const TabPage({
    super.key,
    required this.title,
    required this.body,
    this.floatingActionButton,
    this.actions = const [],
  });

  final String title;
  final Widget body;
  final Widget? floatingActionButton;

  /// Extra buttons for this tab, shown before the settings button.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          ...actions,
          IconButton(
            tooltip: l10n.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: SafeArea(child: body),
      floatingActionButton: floatingActionButton,
    );
  }
}
