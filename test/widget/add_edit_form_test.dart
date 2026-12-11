import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:subtrack/l10n/generated/app_localizations.dart';
import 'package:subtrack/src/presentation/subscriptions/add_edit_screen.dart';
import 'package:subtrack/src/providers.dart';

Future<Widget> _harness() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  return ProviderScope(
    overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
    child: const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: Locale('en'),
      home: AddEditScreen(),
    ),
  );
}

/// The form is a non-lazy scroll view, so every field exists — but taps only
/// land on widgets inside the viewport. A focused text field keeps pulling
/// the scroll position back to itself, so drop focus before scrolling.
Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Future<void> _scrollToTop(WidgetTester tester) async {
  await tester.drag(find.byType(SingleChildScrollView), const Offset(0, 2000));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('empty form shows all validation errors on save', (tester) async {
    await tester.pumpWidget(await _harness());
    await tester.pumpAndSettle();

    await _scrollTo(tester, find.text('Save Subscription'));
    await tester.tap(find.text('Save Subscription'));
    await tester.pumpAndSettle();

    // Validation errors anchor to their fields; scroll back up to see them.
    await _scrollToTop(tester);
    expect(find.text('Enter a service name'), findsOneWidget);
    expect(find.text('Enter a valid amount'), findsOneWidget);
    await _scrollTo(tester, find.text('Pick the first billing date'));
    expect(find.text('Pick the first billing date'), findsOneWidget);
  });

  testWidgets('invalid amount is rejected, valid amount accepted', (
    tester,
  ) async {
    await tester.pumpWidget(await _harness());
    await tester.pumpAndSettle();

    // "0" passes the input formatter but is not a valid price.
    await tester.enterText(find.widgetWithText(TextFormField, 'Amount'), '0');
    await _scrollTo(tester, find.text('Save Subscription'));
    await tester.tap(find.text('Save Subscription'));
    await tester.pumpAndSettle();

    await _scrollToTop(tester);
    expect(find.text('Enter a valid amount'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Amount'),
      '15.99',
    );
    await _scrollTo(tester, find.text('Save Subscription'));
    await tester.tap(find.text('Save Subscription'));
    await tester.pumpAndSettle();

    await _scrollToTop(tester);
    expect(find.text('Enter a valid amount'), findsNothing);
  });

  testWidgets('custom cycle requires a day count in 1..999', (tester) async {
    await tester.pumpWidget(await _harness());
    await tester.pumpAndSettle();

    await _scrollTo(tester, find.text('Custom'));
    await tester.tap(find.text('Custom'));
    await tester.pumpAndSettle();

    await _scrollTo(tester, find.text('Save Subscription'));
    await tester.tap(find.text('Save Subscription'));
    await tester.pumpAndSettle();

    await _scrollTo(tester, find.text('Enter days between 1 and 999'));
    expect(find.text('Enter days between 1 and 999'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Repeat every (days)'),
      '45',
    );
    await _scrollTo(tester, find.text('Save Subscription'));
    await tester.tap(find.text('Save Subscription'));
    await tester.pumpAndSettle();

    expect(find.text('Enter days between 1 and 999'), findsNothing);
  });
}
