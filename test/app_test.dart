import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_system/app/app.dart';

/// Starts the real app inside a fresh Riverpod scope.
Future<void> pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(const ProviderScope(child: StudentSystemApp()));
  await tester.pumpAndSettle();
}

/// Finds a screen's title in the top bar (not the same word in the tab bar).
Finder appBarTitle(String text) =>
    find.descendant(of: find.byType(AppBar), matching: find.text(text));

void main() {
  testWidgets('opens on the Today tab in English', (tester) async {
    await pumpApp(tester);

    expect(appBarTitle('Today'), findsOneWidget);
    expect(find.text('Learn. Understand. Apply. Evolve.'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('each tab opens its own screen', (tester) async {
    await pumpApp(tester);

    const tabs = {
      'Study': 'Being built in milestone 4',
      'Learn': 'Being built in milestone 5',
      'Train': 'Being built in milestone 6',
      'Progress': 'Being built in milestone 8',
      'Today': 'Being built in milestone 7',
    };
    for (final MapEntry(key: tab, value: note) in tabs.entries) {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(tab),
        ),
      );
      await tester.pumpAndSettle();
      expect(appBarTitle(tab), findsOneWidget, reason: '$tab title');
      expect(find.text(note), findsOneWidget, reason: '$tab note');
    }
  });

  testWidgets('switching to Arabic translates the app and flips it to RTL', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(
      Directionality.of(tester.element(find.byType(NavigationBar))),
      TextDirection.ltr,
    );

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(appBarTitle('Settings'), findsOneWidget);

    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(appBarTitle('الإعدادات'), findsOneWidget);

    // Back to the tabs: everything is Arabic and right-to-left.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(appBarTitle('اليوم'), findsOneWidget);
    expect(find.text('تعلّم. افهم. طبّق. تطوّر.'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(NavigationBar))),
      TextDirection.rtl,
    );
  });

  testWidgets('choosing "Same as device" returns to the phone language', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('لغة الجهاز'));
    await tester.pumpAndSettle();

    // The test machine's language is English.
    expect(appBarTitle('Settings'), findsOneWidget);
  });
}
