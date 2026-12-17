import 'package:amharic_datepicker/amharic_datepicker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Ethiopian ጥቅምት 27, 2017 = Gregorian November 6, 2024 (a Wednesday).
const tikimt27 = EthDateValue(2017, 2, 27);

Future<void> pump(WidgetTester tester, Widget picker) async {
  tester.view.physicalSize = const Size(1000, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Align(alignment: Alignment.topLeft, child: picker),
      ),
    ),
  ));
}

Finder day(int y, int m, int d) => find.byKey(ValueKey('eth-dp-day-$y-$m-$d'));
final input = find.byKey(const ValueKey('eth-dp-input'));
final popup = find.byKey(const ValueKey('eth-dp-popup'));
final saveBtn = find.byKey(const ValueKey('eth-dp-save'));
final cancelBtn = find.byKey(const ValueKey('eth-dp-cancel'));

String inputText(WidgetTester tester) =>
    tester.widget<TextField>(input).controller!.text;

Future<void> open(WidgetTester tester) async {
  await tester.tap(input);
  await tester.pumpAndSettle();
}

/// Types into the field as a phone user does (flutter_test runs as Android):
/// the first tap opens the calendar, the second allows the keyboard.
Future<void> typeInto(WidgetTester tester, String text) async {
  await tester.tap(input);
  await tester.pumpAndSettle();
  await tester.tap(input);
  await tester.pumpAndSettle();
  await tester.enterText(input, text);
}

/// Taps the screen far away from the picker.
Future<void> tapOutside(WidgetTester tester) async {
  await tester.tapAt(const Offset(900, 850));
  await tester.pumpAndSettle();
}

/// Taps one side of a two-way toggle.
Future<void> toggle(WidgetTester tester, String key, String item) async {
  await tester.tap(find.descendant(
      of: find.byKey(ValueKey(key)), matching: find.text(item)));
  await tester.pumpAndSettle();
}

Future<void> choose(WidgetTester tester, String selectKey, String item) async {
  await tester.tap(find.byKey(ValueKey(selectKey)));
  await tester.pumpAndSettle();
  // The open menu is the last Scrollable; scroll it until the item shows.
  final menu = find.byType(Scrollable).last;
  final target = find.descendant(of: menu, matching: find.text(item));
  await tester.scrollUntilVisible(target, 40, scrollable: menu);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the value and the placeholder', (tester) async {
    await pump(tester, const AmharicDatePicker(value: tikimt27));
    expect(inputText(tester), 'ጥቅምት 27, 2017');

    await pump(tester, const AmharicDatePicker(value: null, key: ValueKey(2)));
    expect(inputText(tester), '');
    expect(find.text('ቀን ይምረጡ / Select Date'), findsOneWidget);
  });

  testWidgets('uncontrolled picker starts on today', (tester) async {
    await pump(tester, const AmharicDatePicker());
    final now = DateTime.now();
    final today = toEthiopian(now);
    expect(inputText(tester),
        '${ethMonths[today.month - 1]} ${today.day}, ${today.year}');
  });

  testWidgets('select a day and Save emits it; Cancel discards',
      (tester) async {
    Object? emitted = 'none';
    await pump(tester,
        AmharicDatePicker(value: tikimt27, onChange: (v) => emitted = v));
    await open(tester);
    expect(popup, findsOneWidget);
    expect(find.byKey(const ValueKey('eth-dp-month-pill')), findsOneWidget);
    expect(find.text('ጥቅምት'), findsOneWidget);
    expect(find.text('2017'), findsOneWidget);

    await tester.tap(day(2017, 2, 10));
    await tester.pump();
    expect(emitted, 'none'); // not committed yet
    await tester.tap(cancelBtn);
    await tester.pumpAndSettle();
    expect(popup, findsNothing);
    expect(emitted, 'none');

    await open(tester);
    await tester.tap(day(2017, 2, 10));
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();
    expect(emitted, const EthDateValue(2017, 2, 10));
    expect(popup, findsNothing);
  });

  testWidgets('tap outside commits', (tester) async {
    Object? emitted;
    await pump(tester,
        AmharicDatePicker(value: tikimt27, onChange: (v) => emitted = v));
    await open(tester);
    await tester.tap(day(2017, 2, 3));
    await tapOutside(tester);
    expect(emitted, const EthDateValue(2017, 2, 3));
    expect(popup, findsNothing);
    expect(inputText(tester), 'ጥቅምት 3, 2017');
  });

  testWidgets('showActions false commits on tap and closes', (tester) async {
    Object? emitted;
    await pump(
        tester,
        AmharicDatePicker(
            value: tikimt27, showActions: false, onChange: (v) => emitted = v));
    await open(tester);
    expect(saveBtn, findsNothing);
    await tester.tap(day(2017, 2, 5));
    await tester.pumpAndSettle();
    expect(emitted, const EthDateValue(2017, 2, 5));
    expect(popup, findsNothing);
  });

  testWidgets('range selection emits [start, end]', (tester) async {
    Object? emitted;
    await pump(
        tester,
        AmharicDatePicker(
            selectsRange: true,
            startDate: null,
            endDate: null,
            onChange: (v) => emitted = v));
    await tester.tap(find.byKey(const ValueKey('eth-dp-calendar')));
    await tester.pumpAndSettle();
    // The view opens on today; move to a known month with the year/month grids.
    await tester.tap(find.byKey(const ValueKey('eth-dp-year-pill')));
    await tester.pumpAndSettle();
    while (find.byKey(const ValueKey('eth-dp-year-2017')).evaluate().isEmpty) {
      await tester.tap(find.byKey(const ValueKey('eth-dp-prev')));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(const ValueKey('eth-dp-year-2017')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('eth-dp-month-2')));
    await tester.pumpAndSettle();

    await tester.tap(day(2017, 2, 20));
    await tester
        .tap(day(2017, 2, 10)); // earlier than start → becomes the start
    await tester.pump();
    await tester.tap(day(2017, 2, 15));
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();
    expect(emitted,
        [const EthDateValue(2017, 2, 10), const EthDateValue(2017, 2, 15)]);
    expect(inputText(tester), 'ጥቅምት 10, 2017  →  ጥቅምት 15, 2017');
  });

  testWidgets('range without actions closes after the end date',
      (tester) async {
    final calls = <Object?>[];
    await pump(
        tester,
        AmharicDatePicker(
            selectsRange: true,
            showActions: false,
            startDate: tikimt27,
            endDate: const EthDateValue(2017, 2, 28),
            onChange: calls.add));
    await open(tester);
    // A complete range is shown; the next tap starts a new one.
    await tester.tap(day(2017, 2, 20));
    await tester.pump();
    expect(popup, findsOneWidget);
    await tester.tap(day(2017, 2, 25));
    await tester.pumpAndSettle();
    expect(calls, [
      [const EthDateValue(2017, 2, 20), null],
      [const EthDateValue(2017, 2, 20), const EthDateValue(2017, 2, 25)],
    ]);
    expect(popup, findsNothing);
  });

  testWidgets('minDate and maxDate disable days', (tester) async {
    Object? emitted = 'none';
    await pump(
        tester,
        AmharicDatePicker(
          value: tikimt27,
          minDate: const EthDateValue(2017, 2, 10),
          maxDate: const EthDateValue(2017, 2, 28),
          showActions: false,
          onChange: (v) => emitted = v,
        ));
    await open(tester);
    await tester.tap(day(2017, 2, 5));
    await tester.tap(day(2017, 2, 29));
    await tester.pump();
    expect(emitted, 'none');
    await tester.tap(day(2017, 2, 12));
    await tester.pumpAndSettle();
    expect(emitted, const EthDateValue(2017, 2, 12));
  });

  testWidgets('clearable clears to null', (tester) async {
    Object? emitted = 'none';
    await pump(
        tester,
        AmharicDatePicker(
            value: tikimt27, clearable: true, onChange: (v) => emitted = v));
    await tester.tap(find.byKey(const ValueKey('eth-dp-clear')));
    await tester.pumpAndSettle();
    expect(emitted, isNull);
    expect(inputText(tester), '');
    expect(find.byKey(const ValueKey('eth-dp-clear')), findsNothing);
  });

  testWidgets('Today button selects today', (tester) async {
    Object? emitted;
    await pump(tester,
        AmharicDatePicker(value: tikimt27, onChange: (v) => emitted = v));
    await open(tester);
    await tester.tap(find.text('ዛሬ'));
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();
    expect(emitted, EthDateValue.fromEthDate(toEthiopian(DateTime.now())));
  });

  testWidgets('previous / next and the month and year grids', (tester) async {
    await pump(
        tester, const AmharicDatePicker(value: EthDateValue(2017, 13, 3)));
    await open(tester);
    expect(find.text('ጳጉሜ'), findsOneWidget);
    expect(day(2017, 13, 5), findsOneWidget);
    expect(day(2017, 13, 6), findsNothing); // 2017 is not a leap year
    await tester.tap(find.byKey(const ValueKey('eth-dp-next')));
    await tester.pumpAndSettle();
    expect(find.text('መስከረም'), findsOneWidget);
    expect(find.text('2018'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('eth-dp-prev')));
    await tester.tap(find.byKey(const ValueKey('eth-dp-prev')));
    await tester.pumpAndSettle();
    expect(find.text('ነሐሴ'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('eth-dp-month-pill')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('eth-dp-month-13')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('eth-dp-year-pill')));
    await tester.pumpAndSettle();
    expect(find.text('2016 - 2027'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('eth-dp-next')));
    await tester.pumpAndSettle();
    expect(find.text('2028 - 2039'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('eth-dp-year-2030')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('eth-dp-month-1')));
    await tester.pumpAndSettle();
    expect(day(2030, 1, 1), findsOneWidget);
  });

  testWidgets('changing calendarType keeps the same day', (tester) async {
    Object? emitted;
    Widget build(CalendarType t) => AmharicDatePicker(
        key: const ValueKey('p'),
        value: AmharicDatePicker.unset,
        calendarType: t,
        allowManualInput: true,
        onChange: (v) => emitted = v);
    await pump(tester, build(CalendarType.ethiopian));
    await open(tester);
    await tester.tap(find.byKey(const ValueKey('eth-dp-month-pill')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('eth-dp-cancel')));
    await tester.pumpAndSettle();

    // Type a known date, then switch calendars.
    await typeInto(tester, '2017-02-27');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(emitted, tikimt27);
    await pump(tester, build(CalendarType.gregorian));
    expect(inputText(tester), 'November 6, 2024');
    await pump(tester, build(CalendarType.ethiopian));
    expect(inputText(tester), 'ጥቅምት 27, 2017');
  });

  testWidgets('Gregorian mode, valueType date / iso, outputFormat',
      (tester) async {
    Object? emitted;
    await pump(
        tester,
        AmharicDatePicker(
            calendarType: CalendarType.gregorian,
            value: DateTime(2024, 11, 6),
            valueType: PickerValueType.date,
            showActions: false,
            onChange: (v) => emitted = v));
    expect(inputText(tester), 'November 6, 2024');
    await open(tester);
    expect(find.text('Sun'), findsOneWidget);
    await tester.tap(day(2024, 11, 20));
    await tester.pumpAndSettle();
    expect(emitted, DateTime(2024, 11, 20));

    await pump(
        tester,
        AmharicDatePicker(
            key: const ValueKey('iso'),
            value: '2024-11-06',
            valueType: PickerValueType.iso,
            showActions: false,
            onChange: (v) => emitted = v));
    expect(inputText(tester), 'ጥቅምት 27, 2017');
    await open(tester);
    await tester.tap(day(2017, 2, 28));
    await tester.pumpAndSettle();
    expect(emitted, '2024-11-07');

    await pump(
        tester,
        AmharicDatePicker(
            key: const ValueKey('of'),
            value: const EthDateValue(2024, 11, 6),
            outputFormat: CalendarType.gregorian,
            showActions: false,
            onChange: (v) => emitted = v));
    expect(inputText(tester), 'ጥቅምት 27, 2017');
    await open(tester);
    await tester.tap(day(2017, 2, 28));
    await tester.pumpAndSettle();
    expect(emitted, const EthDateValue(2024, 11, 7));
  });

  testWidgets('showTime: Ethiopian clock selectors', (tester) async {
    Object? emitted;
    await pump(
        tester,
        AmharicDatePicker(
            value: tikimt27, showTime: true, onChange: (v) => emitted = v));
    await open(tester);
    expect(find.text('ቀን'), findsWidgets);
    await choose(tester, 'eth-dp-hour-single', '10');
    await choose(tester, 'eth-dp-minute-single', '05');
    await toggle(tester, 'eth-dp-ampm-single', 'ማታ');
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();
    expect(emitted,
        const EthDateValue(2017, 2, 27, hour: 10, minute: 5, ampm: 'ማታ'));
    expect(inputText(tester), 'ጥቅምት 27, 2017 - ሌሊት 10:05');
  });

  testWidgets('showTime saves the shown 12:00 when untouched', (tester) async {
    Object? emitted;
    await pump(
        tester,
        AmharicDatePicker(
            value: tikimt27, showTime: true, onChange: (v) => emitted = v));
    await open(tester);
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();
    expect(emitted,
        const EthDateValue(2017, 2, 27, hour: 12, minute: 0, ampm: 'ቀን'));
  });

  testWidgets('hourCycle 24 in Gregorian mode', (tester) async {
    Object? emitted;
    await pump(
        tester,
        AmharicDatePicker(
            calendarType: CalendarType.gregorian,
            value: const EthDateValue(2024, 11, 6),
            showTime: true,
            hourCycle: HourCycle.h24,
            onChange: (v) => emitted = v));
    await open(tester);
    expect(find.byKey(const ValueKey('eth-dp-ampm-single')), findsNothing);
    await choose(tester, 'eth-dp-hour-single', '15');
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();
    expect(emitted,
        const EthDateValue(2024, 11, 6, hour: 3, minute: 0, ampm: 'PM'));
    expect(inputText(tester), 'November 6, 2024 - 15:00');
  });

  testWidgets('useGeez, dualCalendar, locale, weekStartsOn, labels',
      (tester) async {
    await pump(
        tester,
        const AmharicDatePicker(
            value: tikimt27,
            useGeez: true,
            dualCalendar: true,
            locale: EthLocale.en,
            weekStartsOn: 1,
            labels: PickerLabels(today: 'Now', save: 'OK')));
    expect(inputText(tester), 'Tikimt 27, 2017');
    await open(tester);
    expect(find.text('፳፯'), findsOneWidget);
    expect(
        find.byKey(const ValueKey('eth-dp-day-alt-2017-2-27')), findsOneWidget);
    expect(find.text('October – November 2024'), findsOneWidget);
    expect(find.text('GREGORIAN'), findsOneWidget);
    expect(find.text('November 6, 2024'), findsOneWidget);
    expect(find.text('Now'), findsOneWidget);
    expect(find.text('OK'), findsOneWidget);
    final mon = tester.getTopLeft(find.text('Mon'));
    final sun = tester.getTopLeft(find.text('Sun'));
    expect(mon.dx, lessThan(sun.dx));
  });

  testWidgets('Gregorian with locale am keeps English month names',
      (tester) async {
    await pump(
        tester,
        const AmharicDatePicker(
            calendarType: CalendarType.gregorian,
            value: EthDateValue(2024, 12, 1),
            locale: EthLocale.am));
    expect(inputText(tester), 'December 1, 2024');
    await open(tester);
    expect(find.text('December'), findsOneWidget);
    expect(find.text('ዛሬ'), findsOneWidget);
  });

  testWidgets('disabled does not open; readOnly opens but cannot type',
      (tester) async {
    await pump(
        tester, const AmharicDatePicker(value: tikimt27, disabled: true));
    await tester.tap(input, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(popup, findsNothing);

    await pump(
        tester,
        const AmharicDatePicker(
            key: ValueKey('ro'), value: tikimt27, readOnly: true));
    expect(tester.widget<TextField>(input).readOnly, isTrue);
    await open(tester);
    expect(popup, findsOneWidget);
  });

  testWidgets('typed dates commit on Enter and on blur; invalid text reverts',
      (tester) async {
    Object? emitted;
    final focus = FocusNode();
    addTearDown(focus.dispose);
    var focused = 0, blurred = 0;
    await pump(
        tester,
        AmharicDatePicker(
            value: tikimt27,
            allowManualInput: true,
            focusNode: focus,
            onFocus: () => focused++,
            onBlur: () => blurred++,
            onChange: (v) => emitted = v));
    await typeInto(tester, 'ሚያዝያ 3, 2016');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(emitted, const EthDateValue(2016, 8, 3));
    expect(inputText(tester), 'ሚያዝያ 3, 2016');
    expect(focused, greaterThan(0));

    await typeInto(tester, 'not a date');
    focus.unfocus();
    await tester.pumpAndSettle();
    expect(inputText(tester), 'ሚያዝያ 3, 2016');
    expect(blurred, greaterThan(0));
  });

  testWidgets('typed range', (tester) async {
    Object? emitted;
    await pump(
        tester,
        AmharicDatePicker(
            selectsRange: true,
            startDate: null,
            endDate: null,
            allowManualInput: true,
            onChange: (v) => emitted = v));
    await typeInto(tester, '2017-01-05 - 2017-01-01');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(emitted,
        [const EthDateValue(2017, 1, 1), const EthDateValue(2017, 1, 5)]);
  });

  testWidgets('Escape cancels', (tester) async {
    Object? emitted = 'none';
    await pump(tester,
        AmharicDatePicker(value: tikimt27, onChange: (v) => emitted = v));
    await open(tester);
    await tester.tap(day(2017, 2, 1));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(popup, findsNothing);
    expect(emitted, 'none');
  });

  testWidgets('value prop changes sync the input', (tester) async {
    await pump(
        tester, const AmharicDatePicker(key: ValueKey('s'), value: tikimt27));
    await pump(
        tester,
        const AmharicDatePicker(
            key: ValueKey('s'), value: EthDateValue(2017, 3, 1)));
    expect(inputText(tester), 'ኅዳር 1, 2017');
    await pump(
        tester, const AmharicDatePicker(key: ValueKey('s'), value: null));
    expect(inputText(tester), '');
  });

  testWidgets('themes, colors and sizes', (tester) async {
    for (final size in PickerSize.values) {
      await pump(
          tester,
          AmharicDatePicker(
            key: ValueKey(size),
            value: tikimt27,
            size: size,
            theme: PickerTheme.dark,
            primaryColor: Colors.purple,
            customColors: const CustomColors(todayIndicator: Colors.orange),
          ));
      await open(tester);
      final width = tester.getSize(popup).width;
      expect(
          width,
          {
            PickerSize.small: 270.0,
            PickerSize.medium: 320.0,
            PickerSize.large: 360.0
          }[size]);
      final box = tester.widget<Container>(popup).decoration as BoxDecoration;
      expect(box.color, const Color(0xFF0F172A));
      await tester.tap(cancelBtn);
      await tester.pumpAndSettle();
    }
  });

  testWidgets('every named theme opens, selects and keeps working',
      (tester) async {
    expect(PickerTheme.values.length, 12);
    for (final theme in PickerTheme.values) {
      expect(theme.amharicName, isNotEmpty);
      Object? changed;
      await pump(
          tester,
          AmharicDatePicker(
            key: ValueKey(theme),
            theme: theme,
            selectsRange: true,
            showTime: true,
            startDate: tikimt27,
            endDate: const EthDateValue(2017, 3, 3),
            onChange: (v) => changed = v,
          ));
      await open(tester);
      final box = tester.widget<Container>(popup).decoration as BoxDecoration;
      expect(box.borderRadius, isNotNull, reason: theme.name);
      // Month and year grids render too.
      await tester.tap(find.byKey(const ValueKey('eth-dp-month-pill')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('eth-dp-month-3')));
      await tester.pumpAndSettle();
      await tester.tap(cancelBtn);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: theme.name);
      expect(changed, isNull);
    }
    // A theme's own primary color gives way to primaryColor.
    await pump(
        tester,
        const AmharicDatePicker(
            key: ValueKey('pc'),
            theme: PickerTheme.abay,
            primaryColor: Color(0xFF16A34A),
            value: tikimt27));
    await open(tester);
    expect(
        find.byWidgetPredicate((w) =>
            w is Container &&
            w.decoration is BoxDecoration &&
            (w.decoration as BoxDecoration).color == const Color(0xFF16A34A)),
        findsWidgets);
  });

  testWidgets('AmharicDatePickerFormField validates and saves', (tester) async {
    final formKey = GlobalKey<FormState>();
    Object? saved = 'none';
    await pump(
        tester,
        Form(
          key: formKey,
          child: AmharicDatePickerFormField(
            showActions: false,
            allowManualInput: true,
            validator: (v) => v == null ? 'Required' : null,
            onSaved: (v) => saved = v,
          ),
        ));
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Required'), findsOneWidget);

    await typeInto(tester, '2017-02-27');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(formKey.currentState!.validate(), isTrue);
    formKey.currentState!.save();
    expect(saved, tikimt27);
    await tester.pump();
    expect(find.text('Required'), findsNothing);
  });

  testWidgets('touch platforms: no keyboard until the field is tapped again',
      (tester) async {
    // flutter_test runs as Android by default.
    await pump(tester,
        const AmharicDatePicker(value: tikimt27, allowManualInput: true));
    // Read-only before the first tap too, so that tap cannot flash the
    // keyboard up for a moment before the calendar opens.
    expect(tester.widget<TextField>(input).readOnly, isTrue);
    await open(tester);
    expect(popup, findsOneWidget);
    expect(tester.testTextInput.isVisible, isFalse);
    expect(tester.widget<TextField>(input).readOnly, isTrue);
    await tester.tap(input);
    await tester.pumpAndSettle();
    expect(popup, findsOneWidget);
    expect(tester.widget<TextField>(input).readOnly, isFalse);
  });

  testWidgets('desktop: the field stays editable while open', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    try {
      await pump(tester,
          const AmharicDatePicker(value: tikimt27, allowManualInput: true));
      expect(tester.widget<TextField>(input).readOnly, isFalse);
      await open(tester);
      expect(tester.widget<TextField>(input).readOnly, isFalse);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('typing is off by default, on phones and desktops',
      (tester) async {
    for (final platform in [TargetPlatform.android, TargetPlatform.macOS]) {
      debugDefaultTargetPlatformOverride = platform;
      try {
        await pump(tester,
            AmharicDatePicker(key: ValueKey(platform), value: tikimt27));
        await open(tester);
        await tester.tap(input);
        await tester.pumpAndSettle();
        expect(popup, findsOneWidget);
        expect(tester.widget<TextField>(input).readOnly, isTrue);
        // (macOS opens an input connection even for read-only fields, for the
        // copy shortcuts; it has no on-screen keyboard.)
        if (platform == TargetPlatform.android) {
          expect(tester.testTextInput.isVisible, isFalse);
        }
        await tester.tap(cancelBtn);
        await tester.pumpAndSettle();
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    }
  });

  testWidgets(
      'closeOnScrollAway off: the popup stays open while the field scrolls '
      'off screen; a tap closes it', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ListView(
          children: [
            const SizedBox(height: 40),
            const Align(
              alignment: Alignment.topLeft,
              child:
                  AmharicDatePicker(value: tikimt27, closeOnScrollAway: false),
            ),
            for (var i = 0; i < 30; i++)
              SizedBox(height: 60, child: Text('row $i')),
          ],
        ),
      ),
    ));
    await open(tester);
    // Drag on the page, outside the popup.
    final before = tester.getRect(popup).top;
    await tester.timedDragFrom(const Offset(200, 760), const Offset(0, -80),
        const Duration(milliseconds: 800));
    await tester.pumpAndSettle();
    expect(popup, findsOneWidget);
    // It follows the field as the page scrolls.
    expect(tester.getRect(popup).top, lessThan(before));
    // A plain tap outside still commits and closes.
    await tester.tapAt(const Offset(200, 760));
    await tester.pumpAndSettle();
    expect(popup, findsNothing);
  });

  testWidgets('Cancel and Save sit at the right edge of the popup',
      (tester) async {
    for (final today in [true, false]) {
      await pump(
          tester,
          AmharicDatePicker(
              key: ValueKey(today), value: tikimt27, showTodayButton: today));
      await open(tester);
      final right = tester.getRect(popup).right;
      // 14 px padding + 1 px border.
      expect(tester.getRect(saveBtn).right, closeTo(right - 15, 1));
      expect(tester.getRect(cancelBtn).right,
          lessThan(tester.getRect(saveBtn).left));
      await tester.tap(cancelBtn);
      await tester.pumpAndSettle();
    }
  });

  testWidgets('popup stays inside a narrow screen', (tester) async {
    tester.view.physicalSize = const Size(375, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: Padding(
          padding: EdgeInsets.only(left: 40, top: 16),
          child: Align(
            alignment: Alignment.topLeft,
            child: AmharicDatePicker(value: tikimt27, size: PickerSize.large),
          ),
        ),
      ),
    ));
    await open(tester);
    final rect = tester.getRect(popup);
    expect(rect.width, 360);
    // 360 px does not fit with 8 px margins on both sides: keep the left one.
    expect(rect.left, 8);
    expect(rect.right, lessThanOrEqualTo(375));
  });

  testWidgets(
      'popup stays inside a short screen when it fits neither above nor below',
      (tester) async {
    tester.view.physicalSize = const Size(400, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: Padding(
          padding: EdgeInsets.only(left: 16, top: 280),
          child: Align(
            alignment: Alignment.topLeft,
            child: AmharicDatePicker(value: tikimt27, showTime: true),
          ),
        ),
      ),
    ));
    await open(tester);
    final rect = tester.getRect(popup);
    expect(rect.height, greaterThan(300));
    expect(rect.top, greaterThanOrEqualTo(8));
    expect(rect.bottom, lessThanOrEqualTo(640 - 8));
    // The Save button can be tapped.
    expect(tester.getRect(find.text('አስቀምጥ')).bottom, lessThanOrEqualTo(640));
  });
}
