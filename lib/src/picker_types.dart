import 'package:amharic_datepicker_utils/amharic_datepicker_utils.dart';
import 'package:flutter/widgets.dart';

/// A date (and optional time) as the picker holds and emits it.
///
/// The fields are in whichever calendar the picker shows (or [AmharicDatePicker.outputFormat]
/// says). [hour] is on a 12-hour clock: the Ethiopian clock with [ampm]
/// `ቀን` / `ማታ`, or the Gregorian clock with `AM` / `PM`.
///
/// It extends [EthDate], so the utils functions such as [compareEthDates]
/// accept it directly.
@immutable
class EthDateValue extends EthDate {
  /// Creates a picker value.
  const EthDateValue(
    super.year,
    super.month,
    super.day, {
    this.hour,
    this.minute,
    this.ampm,
  });

  /// A value from an [EthDate]. An [EthDateTime]'s time is kept.
  factory EthDateValue.fromEthDate(EthDate d) {
    if (d is EthDateValue) return d;
    if (d is EthDateTime) {
      return EthDateValue(d.year, d.month, d.day,
          hour: d.hour, minute: d.minute, ampm: d.ampm?.label);
    }
    return EthDateValue(d.year, d.month, d.day);
  }

  /// A value from a [GregDate]. A [GregDateTime]'s time is kept.
  factory EthDateValue.fromGregDate(GregDate d) {
    if (d is GregDateTime) {
      return EthDateValue(d.year, d.month, d.day,
          hour: d.hour, minute: d.minute, ampm: d.ampm?.label);
    }
    return EthDateValue(d.year, d.month, d.day);
  }

  /// Hour on the 12-hour clock (1–12), or `null` for no time.
  final int? hour;

  /// Minute, 0–59.
  final int? minute;

  /// `ቀን` / `ማታ` (Ethiopian) or `AM` / `PM` (Gregorian).
  final String? ampm;

  /// [ampm] as an Ethiopian clock half, if it is one.
  EthAMPM? get ethAmpm => EthAMPM.tryParse(ampm);

  /// [ampm] as Gregorian AM / PM, if it is one.
  GregAMPM? get gregAmpm => ampm == 'AM'
      ? GregAMPM.am
      : ampm == 'PM'
          ? GregAMPM.pm
          : null;

  /// The date only, as an [EthDate].
  EthDate get date => EthDate(year, month, day);

  /// A copy with the given fields replaced.
  @override
  EthDateValue copyWith({
    int? year,
    int? month,
    int? day,
    int? hour,
    int? minute,
    String? ampm,
  }) =>
      EthDateValue(
        year ?? this.year,
        month ?? this.month,
        day ?? this.day,
        hour: hour ?? this.hour,
        minute: minute ?? this.minute,
        ampm: ampm ?? this.ampm,
      );

  /// The same day without a time.
  EthDateValue withoutTime() => EthDateValue(year, month, day);

  @override
  Map<String, int> toMap() => {
        ...super.toMap(),
        if (hour != null) 'hour': hour!,
        if (minute != null) 'minute': minute!,
      };

  @override
  bool operator ==(Object other) =>
      other is EthDateValue &&
      other.year == year &&
      other.month == month &&
      other.day == day &&
      other.hour == hour &&
      other.minute == minute &&
      other.ampm == ampm;

  @override
  int get hashCode => Object.hash(year, month, day, hour, minute, ampm);

  @override
  String toString() {
    final time =
        hour == null ? '' : ', hour: $hour, minute: $minute, ampm: $ampm';
    return 'EthDateValue($year, $month, $day$time)';
  }
}

/// Which calendar the picker shows, or emits.
enum CalendarType {
  /// The Ethiopian calendar (13 months).
  ethiopian,

  /// The Gregorian calendar.
  gregorian,
}

/// What [AmharicDatePicker.onChange] emits.
enum PickerValueType {
  /// An [EthDateValue] (the default).
  object,

  /// A local [DateTime].
  date,

  /// A Gregorian ISO string: `YYYY-MM-DD`, or `YYYY-MM-DDTHH:mm` with a time.
  iso,
}

/// The picker's look. [light] is the default and [dark] its dark version;
/// the other ten are complete styles of their own (shapes, borders, shadows,
/// header, typeface and how today and the selection are marked, as well as
/// colors), each named in Amharic. [primaryColor](AmharicDatePicker.primaryColor)
/// and [CustomColors] still apply on top of any theme.
enum PickerTheme {
  /// ነባሪ: the original clean teal look (default).
  light('ነባሪ', 'Default', 'The original clean teal look.', false),

  /// ጨለማ: the original look on a slate dark background.
  dark('ጨለማ', 'Dark', 'The original look on a slate dark background.', true),

  /// ዓባይ: the Blue Nile. Deep-blue gradient header, round days, pill
  /// buttons, soft depth.
  abay(
      'ዓባይ',
      'The Blue Nile',
      'Deep-blue gradient header, round days, pill buttons, soft depth.',
      false),

  /// መስቀል: the golden Meskel daisy (Adey Abeba). Warm gold on cream,
  /// rounded-square days, glowing selection.
  meskel('መስቀል', 'Meskel (the golden Adey Abeba daisy)',
      'Warm gold on cream, rounded-square days, glowing selection.', false),

  /// ሌሊት: night. Deep indigo dark mode with a violet glow.
  lelit('ሌሊት', 'Night', 'Deep indigo dark mode with a violet glow.', true),

  /// ቡና: coffee. Espresso and cream, rounded squares, a cosy card.
  buna('ቡና', 'Coffee', 'Espresso and cream, rounded squares, a cosy card.',
      false),

  /// ከበሮ: the drum. Loud neo-brutalist: thick ink borders, hard shadows,
  /// square cells.
  kebero(
      'ከበሮ',
      'Drum',
      'Loud neo-brutalist: thick ink borders, hard shadows, square cells.',
      false),

  /// ጥበብ: the woven border of a habesha kemis. Green, gold and red stripe,
  /// serif type, crisp corners.
  tibeb('ጥበብ', 'Tibeb (the woven border of a habesha kemis)',
      'Green, gold and red woven stripe, serif type, crisp corners.', false),

  /// ቀላል: simple. Monochrome and quiet: hairlines, no glow, small-caps
  /// weekdays.
  kelal('ቀላል', 'Simple',
      'Monochrome and quiet: hairlines, no glow, small-caps weekdays.', false),

  /// አበባ: flower. Playful pink bubbles, extra-round everything.
  abeba(
      'አበባ', 'Flower', 'Playful pink bubbles, extra-round everything.', false),

  /// ፊደል: the Ge'ez script. A parchment manuscript: serif type, black and
  /// red ink, ringed selection.
  fidel(
      'ፊደል',
      "Fidel (the Ge'ez script)",
      'A parchment manuscript: serif type, black and red ink, ringed selection.',
      false),

  /// ሰማይ: sky. Soft blue sky gradient with airy, glass-like surfaces.
  semay('ሰማይ', 'Sky', 'Soft blue sky gradient with airy, glass-like surfaces.',
      false);

  const PickerTheme(
      this.amharicName, this.meaning, this.description, this.isDark);

  /// The theme's name in Amharic (Ge'ez script), e.g. `ዓባይ`.
  final String amharicName;

  /// What [amharicName] means in English.
  final String meaning;

  /// One line on how the theme looks.
  final String description;

  /// Whether the theme has a dark background.
  final bool isDark;
}

/// Size scale of the input and popup.
enum PickerSize {
  /// 270 px wide, 30 px days.
  small,

  /// 320 px wide, 36 px days (default).
  medium,

  /// 360 px wide, 40 px days.
  large,
}

/// Weekday headers when the locale is English.
enum WeekdayNames {
  /// Sun, Mon, Tue …
  english,

  /// Ehu, Seg, Mak … (transliterated Amharic).
  transliterated,
}

/// The Gregorian time selector.
enum HourCycle {
  /// 1–12 with AM / PM (default).
  h12,

  /// 00–23.
  h24,
}

/// Per-color overrides. Unset colors come from [AmharicDatePicker.theme] and
/// [AmharicDatePicker.primaryColor].
@immutable
class CustomColors {
  /// Creates color overrides.
  const CustomColors({
    this.text,
    this.selectedText,
    this.hoverBg,
    this.hoverText,
    this.selectedHoverText,
    this.disabledText,
    this.monthHeader,
    this.saveBtnBg,
    this.saveBtnText,
    this.cancelBtnBg,
    this.cancelBtnText,
    this.todayBtnBg,
    this.todayBtnText,
    this.inRangeBg,
    this.inputBg,
    this.inputBorder,
    this.inputFocusBorder,
    this.todayIndicator,
  });

  /// Day, grid and input text.
  final Color? text;

  /// Text of the selected day.
  final Color? selectedText;

  /// Background of a hovered day.
  final Color? hoverBg;

  /// Text of a hovered day.
  final Color? hoverText;

  /// Text of the selected day while hovered.
  final Color? selectedHoverText;

  /// Disabled and other-month days.
  final Color? disabledText;

  /// Month / year header.
  final Color? monthHeader;

  /// Save button background.
  final Color? saveBtnBg;

  /// Save button text.
  final Color? saveBtnText;

  /// Cancel button background.
  final Color? cancelBtnBg;

  /// Cancel button text.
  final Color? cancelBtnText;

  /// Today button background.
  final Color? todayBtnBg;

  /// Today button text.
  final Color? todayBtnText;

  /// Background of days inside a range.
  final Color? inRangeBg;

  /// Input background.
  final Color? inputBg;

  /// Input border.
  final Color? inputBorder;

  /// Input border while focused.
  final Color? inputFocusBorder;

  /// The dot under today's date.
  final Color? todayIndicator;

  @override
  bool operator ==(Object other) =>
      other is CustomColors &&
      other.text == text &&
      other.selectedText == selectedText &&
      other.hoverBg == hoverBg &&
      other.hoverText == hoverText &&
      other.selectedHoverText == selectedHoverText &&
      other.disabledText == disabledText &&
      other.monthHeader == monthHeader &&
      other.saveBtnBg == saveBtnBg &&
      other.saveBtnText == saveBtnText &&
      other.cancelBtnBg == cancelBtnBg &&
      other.cancelBtnText == cancelBtnText &&
      other.todayBtnBg == todayBtnBg &&
      other.todayBtnText == todayBtnText &&
      other.inRangeBg == inRangeBg &&
      other.inputBg == inputBg &&
      other.inputBorder == inputBorder &&
      other.inputFocusBorder == inputFocusBorder &&
      other.todayIndicator == todayIndicator;

  @override
  int get hashCode => Object.hashAll([
        text, selectedText, hoverBg, hoverText, selectedHoverText, //
        disabledText, monthHeader, saveBtnBg, saveBtnText, cancelBtnBg,
        cancelBtnText, todayBtnBg, todayBtnText, inRangeBg, inputBg,
        inputBorder, inputFocusBorder, todayIndicator,
      ]);
}

/// Overrides for any text the picker shows. Unset fields use the
/// [AmharicDatePicker.locale] default.
@immutable
class PickerLabels {
  /// Creates text overrides.
  const PickerLabels({
    this.today,
    this.cancel,
    this.save,
    this.rangeStart,
    this.rangeEnd,
    this.clear,
    this.openCalendar,
    this.previous,
    this.next,
    this.dayHalf,
    this.nightHalf,
    this.ethiopianCalendar,
    this.gregorianCalendar,
    this.otherCalendar,
    this.months,
    this.weekdays,
    this.periods,
  });

  /// Today button.
  final String? today;

  /// Cancel button.
  final String? cancel;

  /// Save button.
  final String? save;

  /// Label of the range start time row.
  final String? rangeStart;

  /// Label of the range end time row.
  final String? rangeEnd;

  /// Tooltip of the clear (×) button.
  final String? clear;

  /// Tooltip of the calendar button.
  final String? openCalendar;

  /// Tooltip of ‹.
  final String? previous;

  /// Tooltip of ›.
  final String? next;

  /// How the ቀን (day) option is shown in the time selector.
  final String? dayHalf;

  /// How the ማታ (night) option is shown in the time selector.
  final String? nightHalf;

  /// The Ethiopian side of the calendar switch.
  final String? ethiopianCalendar;

  /// The Gregorian side of the calendar switch.
  final String? gregorianCalendar;

  /// Tag in front of the dual-calendar preview, e.g. "Gregorian".
  final String? otherCalendar;

  /// Names for the calendar of `calendarType` (13 Ethiopian or 12 Gregorian).
  final List<String>? months;

  /// Seven weekday headers, Sunday first.
  final List<String>? weekdays;

  /// Names for the eight Ethiopian time periods in the input.
  final Map<EthTimePeriod, String>? periods;

  @override
  bool operator ==(Object other) =>
      other is PickerLabels &&
      other.today == today &&
      other.cancel == cancel &&
      other.save == save &&
      other.rangeStart == rangeStart &&
      other.rangeEnd == rangeEnd &&
      other.clear == clear &&
      other.openCalendar == openCalendar &&
      other.previous == previous &&
      other.next == next &&
      other.dayHalf == dayHalf &&
      other.nightHalf == nightHalf &&
      other.ethiopianCalendar == ethiopianCalendar &&
      other.gregorianCalendar == gregorianCalendar &&
      other.otherCalendar == otherCalendar &&
      _listEq(other.months, months) &&
      _listEq(other.weekdays, weekdays) &&
      _mapEq(other.periods, periods);

  @override
  int get hashCode => Object.hash(
        today, cancel, save, rangeStart, rangeEnd, clear, openCalendar, //
        previous, next, dayHalf, nightHalf, otherCalendar,
        ethiopianCalendar, gregorianCalendar,
        months == null ? null : Object.hashAll(months!),
        weekdays == null ? null : Object.hashAll(weekdays!),
        periods == null
            ? null
            : Object.hashAllUnordered(
                periods!.entries.map((e) => Object.hash(e.key, e.value))),
      );
}

bool _listEq(List<String>? a, List<String>? b) {
  if (identical(a, b)) return true;
  if (a == null || b == null || a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

bool _mapEq(Map<EthTimePeriod, String>? a, Map<EthTimePeriod, String>? b) {
  if (identical(a, b)) return true;
  if (a == null || b == null || a.length != b.length) return false;
  for (final e in a.entries) {
    if (b[e.key] != e.value) return false;
  }
  return true;
}
