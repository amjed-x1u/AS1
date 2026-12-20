import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/primary_button.dart';
import '../../settings/application/locale_controller.dart';

/// Three short pages that explain the idea of Student System.
///
/// The first page also lets the user choose English or Arabic, so the rest
/// of onboarding is in their language.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  final _pages = PageController();
  int _index = 0;
  static const _count = 3;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _next() {
    if (_index < _count - 1) {
      _pages.nextPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    } else {
      context.push(AppRoutes.onboardingProfile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pages = [
      _WelcomePage(
        icon: Icons.auto_awesome_outlined,
        color: context.colors.study,
        title: l10n.motto,
        body: l10n.welcomeBody1,
        footer: const _LanguagePicker(),
      ),
      _WelcomePage(
        icon: Icons.bolt_outlined,
        color: context.colors.fitness,
        title: l10n.welcomeTitle2,
        body: l10n.welcomeBody2,
      ),
      _WelcomePage(
        icon: Icons.trending_up,
        color: context.colors.discipline,
        title: l10n.welcomeTitle3,
        body: l10n.welcomeBody3,
        footer: Text(
          l10n.notMedicalAdvice,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (i) => setState(() => _index = i),
                children: pages,
              ),
            ),
            _Dots(count: _count, index: _index),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: PrimaryButton(
                label: _index == _count - 1 ? l10n.getStarted : l10n.next,
                onPressed: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
    this.footer,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String body;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.xl),
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 48, color: color),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(title, textAlign: TextAlign.center, style: text.headlineMedium),
          const SizedBox(height: AppSpacing.md),
          Text(body, textAlign: TextAlign.center, style: text.bodyLarge),
          if (footer != null) ...[
            const SizedBox(height: AppSpacing.xl),
            footer!,
          ],
        ],
      ),
    );
  }
}

class _LanguagePicker extends ConsumerWidget {
  const _LanguagePicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = Localizations.localeOf(context).languageCode;
    final controller = ref.read(localeControllerProvider.notifier);
    return Column(
      children: [
        Text(
          l10n.chooseLanguage,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          alignment: WrapAlignment.center,
          children: [
            ChoiceChip(
              label: const Text('English'),
              selected: current == 'en',
              onSelected: (_) => controller.setLocale(const Locale('en')),
            ),
            ChoiceChip(
              label: const Text('العربية'),
              selected: current == 'ar',
              onSelected: (_) => controller.setLocale(const Locale('ar')),
            ),
          ],
        ),
      ],
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (var i = 0; i < count; i++)
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          width: i == index ? 20 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: i == index ? context.colors.study : context.colors.outline,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
    ],
  );
}
