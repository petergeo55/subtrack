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

// setSurfaceSize would leave MediaQuery at 800 x 600.
void _screen(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('emoji service names respect the backup and DB limit', (
    tester,
  ) async {
    await tester.pumpWidget(await _harness());
    await tester.pumpAndSettle();
    final field = find.widgetWithText(TextFormField, 'Service Name');
    for (final value in [
      '   ',
      '\u{1f600}' * 61,
      '  \u0645\u0635\u0631 ABC! \u{1f600}  ',
    ]) {
      await tester.enterText(field, value);
      expect(
        tester.state<FormFieldState<String>>(field).validate(),
        value.contains('ABC'),
      );
    }
  });

  testWidgets('color buttons have accessible labels and selected state', (
    tester,
  ) async {
    await tester.pumpWidget(await _harness());
    await tester.pumpAndSettle();
    final red = find.bySemanticsLabel('Red');
    await _scrollTo(tester, find.text('Color Indicator'));
    expect(red, findsOneWidget);
    await tester.ensureVisible(red);
    await tester.pumpAndSettle();
    await tester.tap(red);
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(red),
      isSemantics(
        label: 'Red',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
        hasTapAction: true,
      ),
    );
  });

  testWidgets('large type fits a narrow service form', (tester) async {
    _screen(tester, const Size(320, 700));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(await _harness());
    await tester.pumpAndSettle();
  });

  testWidgets('back confirms dirty fields and cancel keeps them', (
    tester,
  ) async {
    await tester.pumpWidget(await _harness());
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Amount'), '7');
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('7'), findsOneWidget);
  });
  testWidgets('palette fits a narrow phone', (tester) async {
    _screen(tester, const Size(320, 800));
    await tester.pumpWidget(await _harness());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
  testWidgets('text that would break restore is flagged before saving', (
    tester,
  ) async {
    await tester.pumpWidget(await _harness());
    await tester.pumpAndSettle();
    for (final label in ['Payment Method', 'Notes (Optional)']) {
      final field = find.widgetWithText(TextFormField, label);
      await tester.enterText(field, 'x' * 2001);
      final state = tester.state<FormFieldState<String>>(field);
      expect(state.validate(), isFalse);
      await tester.enterText(field, 'x' * 2000);
      expect(state.validate(), isTrue);
    }
  });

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
