import 'package:amharic_datepicker/amharic_datepicker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'amharic_date_picker_test.dart'
    show choose, day, input, inputText, open, popup, pump, saveBtn, toggle;

const switchKey = 'eth-dp-calendar-switch';
final calendarSwitch = find.byKey(const ValueKey(switchKey));

void main() {
  testWidgets('the calendar switch is off by default', (tester) async {
    await pump(tester, const AmharicDatePicker());
    await open(tester);
    expect(popup, findsOneWidget);
    expect(calendarSwitch, findsNothing);
  });

  testWidgets('switching keeps the day and time, and what is emitted',
      (tester) async {
    Object? emitted;
    final shown = <CalendarType>[];
    const value = EthDateValue(2017, 2, 27, hour: 10, minute: 5, ampm: 'ማታ');
    await pump(
        tester,
        AmharicDatePicker(
          value: value,
          showTime: true,
          showCalendarSwitch: true,
          onCalendarTypeChange: shown.add,
          onChange: (v) => emitted = v,
        ));
    await open(tester);
    await toggle(tester, switchKey, 'Gregorian');
    expect(shown, [CalendarType.gregorian]);
    expect(emitted, isNull);
    expect(inputText(tester), 'November 6, 2024 - 4:05 AM');
    expect(day(2024, 11, 6), findsOneWidget);

    await tester.tap(saveBtn);
    await tester.pumpAndSettle();
    expect(emitted, value);

    // Picking in the Gregorian view still emits an Ethiopian date.
    await open(tester);
    await tester.tap(day(2024, 11, 15));
    await tester.pumpAndSettle();
    await toggle(tester, 'eth-dp-ampm-single', 'PM');
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();
    expect(emitted,
        const EthDateValue(2017, 3, 6, hour: 10, minute: 5, ampm: 'ቀን'));

    // And back.
    await open(tester);
    await toggle(tester, switchKey, 'የኢትዮጵያ');
    expect(shown.last, CalendarType.ethiopian);
    expect(day(2017, 3, 6), findsOneWidget);
  });

  testWidgets('a date with no time yet keeps the time shown', (tester) async {
    final emitted = <Object?>[];
    for (final switchFirst in [false, true]) {
      await pump(
          tester,
          AmharicDatePicker(
            key: ValueKey(switchFirst),
            value: const EthDateValue(2017, 2, 27),
            showTime: true,
            showCalendarSwitch: true,
            valueType: PickerValueType.iso,
            onChange: emitted.add,
          ));
      await open(tester);
      if (switchFirst) await toggle(tester, switchKey, 'Gregorian');
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();
    }
    expect(emitted, hasLength(2));
    expect(emitted[1], emitted[0]);
  });

  testWidgets('props are read in calendarType while the other one is shown',
      (tester) async {
    Widget picker(Object value) => AmharicDatePicker(
          value: value,
          showCalendarSwitch: true,
          locale: EthLocale.en,
          minDate: const EthDateValue(2017, 2, 20),
        );
    await pump(tester, picker(const EthDateValue(2017, 2, 27)));
    await open(tester);
    await toggle(tester, switchKey, 'Gregorian');
    await pump(tester, picker(const EthDateValue(2017, 2, 28)));
    await tester.pumpAndSettle();
    expect(inputText(tester), 'November 7, 2024');
    await pump(tester, picker('2017-02-29'));
    await tester.pumpAndSettle();
    expect(inputText(tester), 'November 8, 2024');
  });

  testWidgets('a changed calendarType wins over the switch', (tester) async {
    Widget picker(CalendarType type) => AmharicDatePicker(
          value: DateTime(2024, 11, 6),
          calendarType: type,
          showCalendarSwitch: true,
          locale: EthLocale.en,
        );
    await pump(tester, picker(CalendarType.ethiopian));
    await open(tester);
    await toggle(tester, switchKey, 'Gregorian');
    expect(inputText(tester), 'November 6, 2024');
    await pump(tester, picker(CalendarType.gregorian));
    await tester.pumpAndSettle();
    await pump(tester, picker(CalendarType.ethiopian));
    await tester.pumpAndSettle();
    expect(inputText(tester), 'Tikimt 27, 2017');
  });

  testWidgets('range mode converts both ends and emits in calendarType',
      (tester) async {
    Object? emitted;
    await pump(
        tester,
        AmharicDatePicker(
          selectsRange: true,
          startDate: const EthDateValue(2017, 2, 3),
          endDate: const EthDateValue(2017, 2, 5),
          showCalendarSwitch: true,
          onChange: (v) => emitted = v,
        ));
    await open(tester);
    await toggle(tester, switchKey, 'Gregorian');
    expect(inputText(tester), 'October 13, 2024  →  October 15, 2024');
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();
    expect(emitted,
        [const EthDateValue(2017, 2, 3), const EthDateValue(2017, 2, 5)]);
  });

  testWidgets('labels: own names on the switch, months only for calendarType',
      (tester) async {
    await pump(
        tester,
        AmharicDatePicker(
          value: const EthDateValue(2017, 2, 27),
          showCalendarSwitch: true,
          labels: PickerLabels(
            ethiopianCalendar: 'EC',
            gregorianCalendar: 'GC',
            months: [for (var i = 1; i <= 13; i++) 'M$i'],
          ),
        ));
    expect(inputText(tester), 'M2 27, 2017');
    await open(tester);
    await toggle(tester, switchKey, 'GC');
    expect(inputText(tester), 'November 6, 2024');
  });

  testWidgets('app-wide default and the form field', (tester) async {
    CalendarType? shown;
    await pump(
        tester,
        AmharicDatePickerTheme(
          data: const AmharicDatePickerThemeData(showCalendarSwitch: true),
          child: AmharicDatePickerFormField(
            locale: EthLocale.en,
            onCalendarTypeChange: (t) => shown = t,
          ),
        ));
    await tester.tap(input);
    await tester.pumpAndSettle();
    await toggle(tester, switchKey, 'Gregorian');
    expect(shown, CalendarType.gregorian);
  });

  for (final size in PickerSize.values) {
    for (final h24 in [false, true]) {
      testWidgets('the time row fills the popup (${size.name}, 24h: $h24)',
          (tester) async {
        await pump(
            tester,
            AmharicDatePicker(
              size: size,
              showTime: true,
              selectsRange: true,
              startDate: DateTime(2024, 5, 6, 15,
                  30), // a short month name for the wide test font
              calendarType: CalendarType.gregorian,
              hourCycle: h24 ? HourCycle.h24 : HourCycle.h12,
            ));
        await open(tester);
        final box = tester.getRect(popup);
        Rect r(String f) =>
            tester.getRect(find.byKey(ValueKey('eth-dp-$f-start')));
        expect(r('hour').left - box.left, closeTo(14, 2));
        expect(box.right - r(h24 ? 'minute' : 'ampm').right, closeTo(14, 2));
        expect(r('hour').width, closeTo(r('minute').width, 0.5));
        await choose(tester, 'eth-dp-minute-start', '45');
        expect(tester.takeException(), isNull);
      });
    }
  }
}
