// Calendar conversion, value normalization and display text for
// AmharicDatePicker, kept apart from the widget so it can be tested directly.
// Mirrors the helpers inside the React component.
import 'package:amharic_datepicker_utils/amharic_datepicker_utils.dart';

import 'picker_types.dart';

/// Labels of the eight periods in English.
const Map<EthTimePeriod, String> periodsEn = {
  EthTimePeriod.midnight: 'Midnight',
  EthTimePeriod.lateNight: 'Late night',
  EthTimePeriod.dawn: 'Dawn',
  EthTimePeriod.morning: 'Morning',
  EthTimePeriod.afternoon: 'Afternoon',
  EthTimePeriod.dusk: 'Dusk',
  EthTimePeriod.evening: 'Evening',
  EthTimePeriod.night: 'Night',
};

/// All text the picker shows, after applying the locale and [PickerLabels].
class ResolvedText {
  const ResolvedText({
    required this.today,
    required this.cancel,
    required this.save,
    required this.rangeStart,
    required this.rangeEnd,
    required this.clear,
    required this.openCalendar,
    required this.previous,
    required this.next,
    required this.dayHalf,
    required this.nightHalf,
    required this.placeholder,
    required this.todayTitle,
    required this.ethiopianCalendar,
    required this.gregorianCalendar,
    this.otherCalendar = '',
  });

  final String today, cancel, save, rangeStart, rangeEnd, clear, openCalendar;
  final String previous, next, dayHalf, nightHalf, placeholder, todayTitle;
  final String ethiopianCalendar, gregorianCalendar, otherCalendar;

  ResolvedText copyWith({
    String? today,
    String? cancel,
    String? save,
    String? rangeStart,
    String? rangeEnd,
    String? clear,
    String? openCalendar,
    String? previous,
    String? next,
    String? dayHalf,
    String? nightHalf,
    String? placeholder,
    String? todayTitle,
    String? ethiopianCalendar,
    String? gregorianCalendar,
    String? otherCalendar,
  }) =>
      ResolvedText(
        today: today ?? this.today,
        cancel: cancel ?? this.cancel,
        save: save ?? this.save,
        rangeStart: rangeStart ?? this.rangeStart,
        rangeEnd: rangeEnd ?? this.rangeEnd,
        clear: clear ?? this.clear,
        openCalendar: openCalendar ?? this.openCalendar,
        previous: previous ?? this.previous,
        next: next ?? this.next,
        dayHalf: dayHalf ?? this.dayHalf,
        nightHalf: nightHalf ?? this.nightHalf,
        placeholder: placeholder ?? this.placeholder,
        todayTitle: todayTitle ?? this.todayTitle,
        ethiopianCalendar: ethiopianCalendar ?? this.ethiopianCalendar,
        gregorianCalendar: gregorianCalendar ?? this.gregorianCalendar,
        otherCalendar: otherCalendar ?? this.otherCalendar,
      );
}

const _textAm = ResolvedText(
  today: 'ዛሬ', cancel: 'ሰርዝ', save: 'አስቀምጥ', rangeStart: 'መጀመሪያ', //
  rangeEnd: 'መጨረሻ', clear: 'ቀን አጽዳ', openCalendar: 'ቀን ይምረጡ',
  previous: 'ቀዳሚ', next: 'ቀጣይ', dayHalf: 'ቀን', nightHalf: 'ማታ',
  placeholder: 'ቀን ይምረጡ', todayTitle: 'ዛሬ',
  ethiopianCalendar: 'የኢትዮጵያ', gregorianCalendar: 'የግሪጎሪያን',
);

const _textEn = ResolvedText(
  today: 'Today', cancel: 'Cancel', save: 'Apply', rangeStart: 'Start', //
  rangeEnd: 'End', clear: 'Clear date', openCalendar: 'Pick date',
  previous: 'Previous', next: 'Next', dayHalf: 'Day', nightHalf: 'Night',
  placeholder: 'Select date', todayTitle: 'Today',
  ethiopianCalendar: 'Ethiopian', gregorianCalendar: 'Gregorian',
);

/// Text used when no locale is given: the same as the React component's
/// defaults (bilingual tooltips).
ResolvedText _legacyText(bool isGreg) => (isGreg ? _textEn : _textAm).copyWith(
      rangeStart: 'መጀመሪያ / Start',
      rangeEnd: 'መጨረሻ / End',
      clear: 'ቀን አጽዳ / Clear date',
      openCalendar: 'ቀን ይምረጡ / Pick date',
      previous: 'ቀዳሚ / Previous',
      next: 'ቀጣይ / Next',
      dayHalf: 'ቀን',
      nightHalf: 'ማታ',
      placeholder: 'ቀን ይምረጡ / Select Date',
      todayTitle: 'ዛሬ / Today',
      // Each name in its own language, so the switch reads the same on both
      // sides.
      ethiopianCalendar: 'የኢትዮጵያ',
      gregorianCalendar: 'Gregorian',
    );

/// Everything that depends only on the picker's settings, not its state.
class PickerLogic {
  PickerLogic({
    required this.isGreg,
    required this.showTime,
    this.outputFormat,
    this.valueType = PickerValueType.object,
    this.locale,
    this.weekdayNames = WeekdayNames.english,
    this.labels,
    this.hourCycle = HourCycle.h12,
    this.isHome = true,
  });

  final bool isGreg;

  /// Whether this is the app's own calendar, not the one the user switched
  /// to. [PickerLabels.months] only names the app's.
  final bool isHome;
  final bool showTime;
  final CalendarType? outputFormat;
  final PickerValueType valueType;
  final EthLocale? locale;
  final WeekdayNames weekdayNames;
  final PickerLabels? labels;
  final HourCycle hourCycle;

  // ── Language ───────────────────────────────────────────────────────

  EthLocale get lang => locale ?? (isGreg ? EthLocale.en : EthLocale.am);

  late final ResolvedText text = () {
    final base = locale == null
        ? _legacyText(isGreg)
        : (locale == EthLocale.am ? _textAm : _textEn);
    final other = isGreg
        ? (lang == EthLocale.en ? 'Ethiopian' : 'ዓ.ም')
        : (lang == EthLocale.en ? 'Gregorian' : 'እ.ኤ.አ');
    final l = labels;
    return base.copyWith(
      otherCalendar: l?.otherCalendar ?? other,
      today: l?.today,
      cancel: l?.cancel,
      save: l?.save,
      rangeStart: l?.rangeStart,
      rangeEnd: l?.rangeEnd,
      clear: l?.clear,
      openCalendar: l?.openCalendar,
      previous: l?.previous,
      next: l?.next,
      dayHalf: l?.dayHalf,
      nightHalf: l?.nightHalf,
      ethiopianCalendar: l?.ethiopianCalendar,
      gregorianCalendar: l?.gregorianCalendar,
    );
  }();

  /// Month names of the calendar being shown. Gregorian months always keep
  /// their English names, in every locale.
  List<String> get monthNames =>
      (isHome ? labels?.months : null) ??
      (isGreg ? gregMonths : (lang == EthLocale.en ? ethMonthsEn : ethMonths));

  /// Month names of the other calendar (for the dual-calendar preview).
  List<String> get otherMonthNames =>
      isGreg ? (lang == EthLocale.en ? ethMonthsEn : ethMonths) : gregMonths;

  /// Seven weekday headers, Sunday first.
  List<String> get weekdayHeaders {
    final custom = labels?.weekdays;
    if (custom != null) return custom;
    String first3(String s) => s.length > 3 ? s.substring(0, 3) : s;
    if (lang == EthLocale.am) return ethDays.map(first3).toList();
    return (weekdayNames == WeekdayNames.transliterated ? ethDaysEn : gregDays)
        .map(first3)
        .toList();
  }

  String periodName(EthTimePeriod p) =>
      labels?.periods?[p] ?? (lang == EthLocale.en ? periodsEn[p]! : p.label);

  /// `ቀን` / `ማታ` (Ethiopian) or `AM` / `PM` (Gregorian).
  List<String> get activeAMPMs => isGreg
      ? gregAMPMs.map((e) => e.label).toList()
      : ethAMPMs.map((e) => e.label).toList();

  /// How a stored half is shown in the period selector.
  String ampmLabel(String p) =>
      p == 'ቀን' ? text.dayHalf : (p == 'ማታ' ? text.nightHalf : p);

  bool get use24h => isGreg && hourCycle == HourCycle.h24;

  // ── Conversion between calendars ───────────────────────────────────

  EthDateValue toGregorianValue(EthDateValue d) {
    final greg = toGregorian(d.year, d.month, d.day);
    final hour = d.hour;
    if (showTime && hour != null && hour != 0) {
      final gTime = toGregorianTime(hour, d.minute ?? 0, ethClockLabel(d.ampm));
      final g12 = toGregorianTime12h(gTime.hour);
      return EthDateValue(greg.year, greg.month, greg.day,
          hour: g12.hour, minute: gTime.minute, ampm: g12.ampm.label);
    }
    return EthDateValue(greg.year, greg.month, greg.day);
  }

  EthDateValue toEthiopianValue(EthDateValue d) {
    final eth = toEthiopian(d.year, d.month, d.day);
    final hour = d.hour;
    if (showTime && hour != null && hour != 0) {
      final ethTime = toEthiopianTime(hour24(hour, d.ampm), d.minute ?? 0);
      return EthDateValue(eth.year, eth.month, eth.day,
          hour: ethTime.hour, minute: ethTime.minute, ampm: ethTime.ampm.label);
    }
    return EthDateValue(eth.year, eth.month, eth.day);
  }

  /// Converts a value held in the other calendar into this one.
  EthDateValue convertFromOther(EthDateValue d) =>
      isGreg ? toGregorianValue(d) : toEthiopianValue(d);

  // ── Reading values ─────────────────────────────────────────────────

  static const _ethHints = {
    'ቀን', 'ማታ', 'ንጋት', 'ጠዋት', 'ከሰዓት', 'ወደ ማታ', 'ምሽት', 'ሌሊት', 'እኩለ ሌሊት', //
  };

  /// Reads any accepted value (an [EthDateValue], [EthDate], [GregDate],
  /// [DateTime] or string) into the calendar being shown.
  EthDateValue? normalizeDate(Object? val) {
    if (val == null) return null;

    if (val is DateTime) return _fromDateTime(val);

    if (val is String) {
      final trimmed = val.trim();
      if (trimmed.isEmpty) return null;
      if (!isGreg) {
        final parsedEth = parseEthiopianDate(trimmed);
        if (parsedEth != null) return EthDateValue.fromEthDate(parsedEth);
        final m = RegExp(r'^(\d{1,4})[/\-.](\d{1,2})[/\-.](\d{1,4})$')
            .firstMatch(trimmed);
        if (m != null) {
          final int y, mo, d;
          if (m[1]!.length == 4) {
            (y, mo, d) = (int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
          } else {
            (d, mo, y) = (int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
          }
          if (isValidEthDate(y, mo, d)) return EthDateValue(y, mo, d);
        }
        final g = DateTime.tryParse(trimmed)?.toLocal();
        if (g != null) {
          return EthDateValue.fromEthDate(toEthiopian(g.year, g.month, g.day));
        }
      } else {
        final g = parseGregorianText(trimmed);
        if (g != null) return _fromDateTime(g);
      }
      return null;
    }

    EthDateValue raw;
    bool? explicitGreg;
    if (val is EthDateValue) {
      raw = val;
    } else if (val is EthDate) {
      raw = EthDateValue.fromEthDate(val);
      if (val is EthDateTime && val.ampm != null) explicitGreg = false;
    } else if (val is GregDate) {
      raw = EthDateValue.fromGregDate(val);
      explicitGreg = true;
    } else {
      return null;
    }

    if (explicitGreg != null) {
      if (explicitGreg == isGreg) return raw;
      return explicitGreg ? toEthiopianValue(raw) : toGregorianValue(raw);
    }
    if (outputFormat == CalendarType.gregorian && !isGreg) {
      return toEthiopianValue(raw);
    }
    if (outputFormat == CalendarType.ethiopian && isGreg) {
      return toGregorianValue(raw);
    }
    if (isGreg && (raw.month == 13 || _ethHints.contains(raw.ampm))) {
      return toGregorianValue(raw);
    }
    if (!isGreg && (raw.ampm == 'AM' || raw.ampm == 'PM')) {
      return toEthiopianValue(raw);
    }
    return raw;
  }

  /// Like [normalizeDate], but with [PickerValueType.iso] a string prop is
  /// read as the Gregorian ISO string that `onChange` emitted.
  EthDateValue? normalizeProp(Object? val) {
    if (valueType == PickerValueType.iso && val is String) {
      final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})(?:[T ](\d{2}):(\d{2}))?')
          .firstMatch(val.trim());
      if (m != null) {
        return normalizeDate(DateTime(
          int.parse(m[1]!),
          int.parse(m[2]!),
          int.parse(m[3]!),
          int.parse(m[4] ?? '0'),
          int.parse(m[5] ?? '0'),
        ));
      }
    }
    return normalizeDate(val);
  }

  EthDateValue _fromDateTime(DateTime val) {
    if (isGreg) {
      final t = toGregorianTime12h(val.hour);
      return showTime
          ? EthDateValue(val.year, val.month, val.day,
              hour: t.hour, minute: val.minute, ampm: t.ampm.label)
          : EthDateValue(val.year, val.month, val.day);
    }
    final eth = toEthiopian(val.year, val.month, val.day);
    if (showTime) {
      final t = toEthiopianTime(val.hour, val.minute);
      return EthDateValue(eth.year, eth.month, eth.day,
          hour: t.hour, minute: t.minute, ampm: t.ampm.label);
    }
    return EthDateValue(eth.year, eth.month, eth.day);
  }

  // ── Output ─────────────────────────────────────────────────────────

  /// A selection as a local [DateTime]. Uses the time only with [showTime].
  DateTime toDateTime(EthDateValue d) {
    final hour = d.hour;
    final hasTime = showTime && hour != null && hour != 0;
    if (isGreg) {
      final h24 = hasTime ? hour24(hour, d.ampm) : 0;
      return DateTime(d.year, d.month, d.day, h24, hasTime ? d.minute ?? 0 : 0);
    }
    final g = toGregorian(d.year, d.month, d.day);
    if (!hasTime) return DateTime(g.year, g.month, g.day);
    final t = toGregorianTime(hour, d.minute ?? 0, ethClockLabel(d.ampm));
    return DateTime(g.year, g.month, g.day, t.hour, t.minute);
  }

  String toIsoString(EthDateValue d) {
    final j = toDateTime(d);
    String p(int n) => n.toString().padLeft(2, '0');
    final date =
        '${j.year.toString().padLeft(4, '0')}-${p(j.month)}-${p(j.day)}';
    final hour = d.hour;
    return showTime && hour != null && hour != 0
        ? '${date}T${p(j.hour)}:${p(j.minute)}'
        : date;
  }

  /// What `onChange` emits for a held value.
  Object? formatOutput(EthDateValue? d) {
    if (d == null) return null;
    switch (valueType) {
      case PickerValueType.date:
        return toDateTime(d);
      case PickerValueType.iso:
        return toIsoString(d);
      case PickerValueType.object:
        if (outputFormat == CalendarType.gregorian) {
          return isGreg ? d : toGregorianValue(d);
        }
        if (outputFormat == CalendarType.ethiopian) {
          return isGreg ? toEthiopianValue(d) : d;
        }
        return d;
    }
  }

  /// Today in the calendar being shown.
  EthDateValue todayValue([DateTime? now]) =>
      _fromDateTime(now ?? DateTime.now());

  // ── Display ────────────────────────────────────────────────────────

  String formatSingle(EthDateValue? d) {
    if (d == null || d.year == 0 || d.month == 0 || d.day == 0) return '';
    final names = monthNames;
    final monthName = d.month >= 1 && d.month <= names.length
        ? names[d.month - 1]
        : '${d.month}';
    var timeStr = '';
    final hour = d.hour;
    if (showTime && hour != null && hour != 0) {
      final mm = (d.minute ?? 0).toString().padLeft(2, '0');
      if (isGreg) {
        timeStr = use24h
            ? ' - ${hour24(hour, d.ampm).toString().padLeft(2, '0')}:$mm'
            : ' - $hour:$mm ${d.ampm ?? 'AM'}';
      } else {
        final greg =
            toGregorianTime(hour, d.minute ?? 0, ethClockLabel(d.ampm));
        timeStr = ' - ${periodName(getEthTimePeriod(greg.hour))} $hour:$mm';
      }
    }
    return '$monthName ${d.day}, ${d.year}$timeStr';
  }

  String formatRange(EthDateValue? start, EthDateValue? end) {
    final s = formatSingle(start);
    final e = formatSingle(end);
    if (s.isNotEmpty && e.isNotEmpty) return '$s  →  $e';
    if (s.isNotEmpty) return '$s  →  ...';
    return '';
  }

  /// The same day in the calendar that is not shown.
  ({int year, int month, int day}) toOther(EthDate d) {
    if (isGreg) {
      final e = toEthiopian(d.year, d.month, d.day);
      return (year: e.year, month: e.month, day: e.day);
    }
    final g = toGregorian(d.year, d.month, d.day);
    return (year: g.year, month: g.month, day: g.day);
  }

  String formatOtherDate(EthDate d) {
    final o = toOther(d);
    return '${otherMonthNames[o.month - 1]} ${o.day}, ${o.year}';
  }

  int daysInMonth(int year, int month) =>
      isGreg ? getGregDaysInMonth(year, month) : getDaysInMonth(year, month);

  int firstDayOfMonth(int year, int month) => isGreg
      ? getGregFirstDayOfMonth(year, month)
      : getFirstDayOfMonth(year, month);

  int get monthsInYear => isGreg ? 12 : 13;

  /// e.g. "October – November 2024" for the Ethiopian month being viewed.
  String otherMonthSpan(int year, int month) {
    final last = daysInMonth(year, month);
    final a = toOther(EthDate(year, month, 1));
    final b = toOther(EthDate(year, month, last));
    final names = otherMonthNames;
    if (a.year == b.year && a.month == b.month) {
      return '${names[a.month - 1]} ${a.year}';
    }
    if (a.year == b.year) {
      return '${names[a.month - 1]} – ${names[b.month - 1]} ${a.year}';
    }
    return '${names[a.month - 1]} ${a.year} – ${names[b.month - 1]} ${b.year}';
  }
}

/// A stored Ethiopian half or period label as an [EthClockLabel]
/// (default ቀን).
EthClockLabel ethClockLabel(String? ampm) =>
    EthAMPM.tryParse(ampm) ?? EthTimePeriod.tryParse(ampm) ?? EthAMPM.day;

/// 12-hour Gregorian hour with a stored `AM` / `PM` → 24-hour (default AM).
int hour24(int hour12, String? ampm) {
  final a = ampm ?? 'AM';
  if (a == 'PM' && hour12 < 12) return hour12 + 12;
  if (a == 'AM' && hour12 == 12) return 0;
  return hour12;
}

const _gregMonthPrefixes = [
  'jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov',
  'dec', //
];

/// Reads a Gregorian date typed or passed as text, as local time.
///
/// Accepts ISO strings (a date-only one is read as that calendar day),
/// `YYYY/MM/DD`, US-style `MM/DD/YYYY`, and the picker's own display text
/// such as `November 6, 2024 - 2:30 PM` or `6 Nov 2024 14:30`.
DateTime? parseGregorianText(String input) {
  final s = input.trim();
  final dateOnly = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})$').firstMatch(s);
  if (dateOnly != null) {
    return _validDate(int.parse(dateOnly[1]!), int.parse(dateOnly[2]!),
        int.parse(dateOnly[3]!));
  }
  final iso = DateTime.tryParse(s);
  if (iso != null) return iso.toLocal();

  // Time suffix: "- 2:30 PM", "14:30", "2:30pm".
  var hour = 0, minute = 0;
  var rest = s;
  final time =
      RegExp(r'[\s,\-]*(\d{1,2}):(\d{2})(?::\d{2})?\s*([AaPp][Mm])?\s*$')
          .firstMatch(s);
  if (time != null) {
    hour = int.parse(time[1]!);
    minute = int.parse(time[2]!);
    final ap = time[3]?.toUpperCase();
    if (ap != null) hour = hour24(hour, ap);
    rest = s.substring(0, time.start).trim();
  }

  final ymd = RegExp(r'^(\d{4})[/.](\d{1,2})[/.](\d{1,2})$').firstMatch(rest);
  if (ymd != null) {
    return _validDate(int.parse(ymd[1]!), int.parse(ymd[2]!),
        int.parse(ymd[3]!), hour, minute);
  }
  final mdy =
      RegExp(r'^(\d{1,2})[/.\-](\d{1,2})[/.\-](\d{4})$').firstMatch(rest);
  if (mdy != null) {
    return _validDate(int.parse(mdy[3]!), int.parse(mdy[1]!),
        int.parse(mdy[2]!), hour, minute);
  }

  final words = rest.toLowerCase().replaceAll(',', ' ').split(RegExp(r'\s+'));
  int? month;
  final numbers = <int>[];
  for (final w in words) {
    final n = int.tryParse(w);
    if (n != null) {
      numbers.add(n);
    } else if (w.length >= 3) {
      final i = _gregMonthPrefixes.indexWhere((p) => w.startsWith(p));
      if (i >= 0) month = i + 1;
    }
  }
  if (month != null && numbers.length == 2) {
    final (a, b) = (numbers[0], numbers[1]);
    final (day, year) = a > 31 ? (b, a) : (a, b);
    return _validDate(year, month, day, hour, minute);
  }
  return null;
}

DateTime? _validDate(int y, int m, int d, [int hour = 0, int minute = 0]) {
  if (m < 1 || m > 12 || d < 1 || d > getGregDaysInMonth(y, m)) return null;
  if (hour > 23 || minute > 59) return null;
  return DateTime(y, m, d, hour, minute);
}
