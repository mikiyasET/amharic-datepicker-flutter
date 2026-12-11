import 'package:amharic_datepicker/amharic_datepicker.dart';
import 'package:amharic_datepicker/src/picker_logic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  PickerLogic eth({
    bool showTime = false,
    CalendarType? outputFormat,
    PickerValueType valueType = PickerValueType.object,
    EthLocale? locale,
    PickerLabels? labels,
  }) =>
      PickerLogic(
          isGreg: false,
          showTime: showTime,
          outputFormat: outputFormat,
          valueType: valueType,
          locale: locale,
          labels: labels);

  PickerLogic greg({
    bool showTime = false,
    CalendarType? outputFormat,
    PickerValueType valueType = PickerValueType.object,
    EthLocale? locale,
    HourCycle hourCycle = HourCycle.h12,
  }) =>
      PickerLogic(
          isGreg: true,
          showTime: showTime,
          outputFormat: outputFormat,
          valueType: valueType,
          locale: locale,
          hourCycle: hourCycle);

  group('normalizeDate', () {
    test('DateTime in both calendars', () {
      final d = DateTime(2024, 11, 6, 14, 30);
      expect(eth().normalizeDate(d), const EthDateValue(2017, 2, 27));
      expect(eth(showTime: true).normalizeDate(d),
          const EthDateValue(2017, 2, 27, hour: 8, minute: 30, ampm: 'ቀን'));
      expect(greg().normalizeDate(d), const EthDateValue(2024, 11, 6));
      expect(greg(showTime: true).normalizeDate(d),
          const EthDateValue(2024, 11, 6, hour: 2, minute: 30, ampm: 'PM'));
    });

    test('strings', () {
      expect(
          eth().normalizeDate('2017-02-27'), const EthDateValue(2017, 2, 27));
      expect(
          eth().normalizeDate('27/02/2017'), const EthDateValue(2017, 2, 27));
      expect(eth().normalizeDate('ጥቅምት 27, 2017'),
          const EthDateValue(2017, 2, 27));
      expect(eth().normalizeDate('Tikimt 27, 2017'),
          const EthDateValue(2017, 2, 27));
      // Not a valid Ethiopian date, but a valid ISO date → converted.
      expect(eth().normalizeDate('2024-11-06T10:00:00'),
          const EthDateValue(2017, 2, 27));
      expect(
          greg().normalizeDate('2024-11-06'), const EthDateValue(2024, 11, 6));
      expect(greg().normalizeDate('November 6, 2024'),
          const EthDateValue(2024, 11, 6));
      expect(
          greg().normalizeDate('11/06/2024'), const EthDateValue(2024, 11, 6));
      expect(greg(showTime: true).normalizeDate('November 6, 2024 - 2:30 PM'),
          const EthDateValue(2024, 11, 6, hour: 2, minute: 30, ampm: 'PM'));
      expect(greg().normalizeDate('nonsense'), isNull);
      expect(eth().normalizeDate('   '), isNull);
    });

    test('objects with calendar hints', () {
      // Plain object: read in the calendar shown.
      expect(eth().normalizeDate(const EthDateValue(2017, 2, 27)),
          const EthDateValue(2017, 2, 27));
      expect(greg().normalizeDate(const EthDateValue(2024, 11, 6)),
          const EthDateValue(2024, 11, 6));
      // Month 13 or an Ethiopian period → Ethiopian, even in Gregorian mode.
      expect(greg().normalizeDate(const EthDateValue(2016, 13, 5)),
          const EthDateValue(2024, 9, 10));
      expect(
          greg(showTime: true).normalizeDate(
              const EthDateValue(2017, 2, 27, hour: 2, minute: 30, ampm: 'ቀን')),
          const EthDateValue(2024, 11, 6, hour: 8, minute: 30, ampm: 'AM'));
      // AM/PM → Gregorian, even in Ethiopian mode.
      expect(
          eth(showTime: true).normalizeDate(
              const EthDateValue(2024, 11, 6, hour: 8, minute: 30, ampm: 'AM')),
          const EthDateValue(2017, 2, 27, hour: 2, minute: 30, ampm: 'ቀን'));
      // outputFormat says which calendar a plain object is in.
      expect(
          eth(outputFormat: CalendarType.gregorian)
              .normalizeDate(const EthDateValue(2024, 11, 6)),
          const EthDateValue(2017, 2, 27));
      expect(
          greg(outputFormat: CalendarType.ethiopian)
              .normalizeDate(const EthDateValue(2017, 2, 27)),
          const EthDateValue(2024, 11, 6));
      // Typed utils values carry their calendar.
      expect(eth().normalizeDate(const GregDate(2024, 11, 6)),
          const EthDateValue(2017, 2, 27));
      expect(greg().normalizeDate(const EthDate(2017, 2, 27)),
          const EthDateValue(2017, 2, 27));
    });

    test('normalizeProp reads ISO strings as Gregorian with valueType iso', () {
      final l = eth(valueType: PickerValueType.iso);
      expect(l.normalizeProp('2026-12-11'), const EthDateValue(2019, 4, 2));
      // Without valueType iso, an Ethiopian-mode string is an Ethiopian date.
      expect(
          eth().normalizeProp('2016-12-11'), const EthDateValue(2016, 12, 11));
    });
  });

  group('formatOutput', () {
    const e = EthDateValue(2017, 2, 27, hour: 2, minute: 30, ampm: 'ቀን');
    test('object, with and without outputFormat', () {
      expect(eth().formatOutput(e), e);
      expect(
          eth(showTime: true, outputFormat: CalendarType.gregorian)
              .formatOutput(e),
          const EthDateValue(2024, 11, 6, hour: 8, minute: 30, ampm: 'AM'));
      expect(eth(outputFormat: CalendarType.gregorian).formatOutput(e),
          const EthDateValue(2024, 11, 6));
      expect(
          greg(outputFormat: CalendarType.ethiopian)
              .formatOutput(const EthDateValue(2024, 11, 6)),
          const EthDateValue(2017, 2, 27));
      expect(eth().formatOutput(null), isNull);
    });

    test('date and iso', () {
      expect(eth(valueType: PickerValueType.date).formatOutput(e),
          DateTime(2024, 11, 6));
      expect(
          eth(showTime: true, valueType: PickerValueType.date).formatOutput(e),
          DateTime(2024, 11, 6, 8, 30));
      expect(eth(valueType: PickerValueType.iso).formatOutput(e), '2024-11-06');
      expect(
          eth(showTime: true, valueType: PickerValueType.iso).formatOutput(e),
          '2024-11-06T08:30');
      expect(
          greg(showTime: true, valueType: PickerValueType.iso).formatOutput(
              const EthDateValue(2024, 11, 6, hour: 12, minute: 5, ampm: 'AM')),
          '2024-11-06T00:05');
    });
  });

  group('display text', () {
    test('single dates', () {
      expect(
          eth().formatSingle(const EthDateValue(2017, 2, 27)), 'ጥቅምት 27, 2017');
      expect(
          eth(locale: EthLocale.en)
              .formatSingle(const EthDateValue(2017, 2, 27)),
          'Tikimt 27, 2017');
      expect(greg().formatSingle(const EthDateValue(2024, 11, 6)),
          'November 6, 2024');
      // Gregorian month names stay English with locale am.
      expect(
          greg(locale: EthLocale.am)
              .formatSingle(const EthDateValue(2024, 11, 6)),
          'November 6, 2024');
      expect(eth().formatSingle(null), '');
    });

    test('times and periods', () {
      const e = EthDateValue(2017, 2, 27, hour: 8, minute: 30, ampm: 'ቀን');
      expect(eth(showTime: true).formatSingle(e), 'ጥቅምት 27, 2017 - ከሰዓት 8:30');
      expect(eth(showTime: true, locale: EthLocale.en).formatSingle(e),
          'Tikimt 27, 2017 - Afternoon 8:30');
      expect(
          eth(
                  showTime: true,
                  labels: const PickerLabels(
                      periods: {EthTimePeriod.afternoon: 'PM-ish'}))
              .formatSingle(e),
          'ጥቅምት 27, 2017 - PM-ish 8:30');
      // Without showTime the time is not shown.
      expect(eth().formatSingle(e), 'ጥቅምት 27, 2017');
      const g = EthDateValue(2024, 11, 6, hour: 2, minute: 5, ampm: 'PM');
      expect(
          greg(showTime: true).formatSingle(g), 'November 6, 2024 - 2:05 PM');
      expect(greg(showTime: true, hourCycle: HourCycle.h24).formatSingle(g),
          'November 6, 2024 - 14:05');
    });

    test('range', () {
      final l = eth();
      const a = EthDateValue(2017, 1, 1), b = EthDateValue(2017, 1, 5);
      expect(l.formatRange(a, b), 'መስከረም 1, 2017  →  መስከረም 5, 2017');
      expect(l.formatRange(a, null), 'መስከረም 1, 2017  →  ...');
      expect(l.formatRange(null, null), '');
    });

    test('labels, locale defaults and dual-calendar helpers', () {
      expect(eth().text.today, 'ዛሬ');
      expect(eth().text.placeholder, 'ቀን ይምረጡ / Select Date');
      expect(greg().text.today, 'Today');
      expect(greg().text.save, 'Apply');
      expect(eth(locale: EthLocale.en).text.save, 'Apply');
      expect(eth(locale: EthLocale.am).text.placeholder, 'ቀን ይምረጡ');
      expect(eth(labels: const PickerLabels(today: 'Now')).text.today, 'Now');
      expect(eth().text.otherCalendar, 'እ.ኤ.አ');
      expect(eth(locale: EthLocale.en).text.otherCalendar, 'Gregorian');
      expect(greg().text.otherCalendar, 'Ethiopian');
      expect(eth().weekdayHeaders.first, 'እሑድ');
      expect(eth(locale: EthLocale.en).weekdayHeaders.first, 'Sun');
      expect(
          PickerLogic(
                  isGreg: false,
                  showTime: false,
                  locale: EthLocale.en,
                  weekdayNames: WeekdayNames.transliterated)
              .weekdayHeaders
              .take(2),
          ['Ehu', 'Seg']);
      expect(eth().otherMonthSpan(2017, 2), 'October – November 2024');
      expect(greg().otherMonthSpan(2024, 9), 'Nehase 2016 – Meskerem 2017');
      expect(greg(locale: EthLocale.am).otherMonthSpan(2024, 9),
          'ነሐሴ 2016 – መስከረም 2017');
      expect(eth().formatOtherDate(const EthDate(2017, 2, 27)),
          'November 6, 2024');
    });
  });

  test('conversion keeps the time', () {
    final l = eth(showTime: true);
    const e = EthDateValue(2017, 2, 27, hour: 1, minute: 15, ampm: 'ማታ');
    final g = l.toGregorianValue(e);
    expect(g, const EthDateValue(2024, 11, 6, hour: 7, minute: 15, ampm: 'PM'));
    expect(l.toEthiopianValue(g), e);
  });

  test('parseGregorianText', () {
    expect(parseGregorianText('2024-11-06'), DateTime(2024, 11, 6));
    expect(
        parseGregorianText('6 Nov 2024 14:30'), DateTime(2024, 11, 6, 14, 30));
    expect(parseGregorianText('2024/11/06'), DateTime(2024, 11, 6));
    expect(parseGregorianText('February 30, 2024'), isNull);
  });
}
