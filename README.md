# amharic_datepicker

![Amharic Date Picker](https://raw.githubusercontent.com/mikiyasET/amharic-datepicker-flutter/main/assets/cover-1.jpg)

An Ethiopian (Amharic) date picker for Flutter. It is the Flutter version of the React component
[`amharic-datepicker`](https://www.npmjs.com/package/amharic-datepicker), with the same options.

- Ethiopian calendar with ጳጉሜ (Pagume), or Gregorian. Switching converts the selected day.
- Time on the Ethiopian clock (ቀን / ማታ, shown as ጠዋት, ከሰዓት …) or the Gregorian clock (12 or 24 hours)
- Date ranges, a Save / Cancel bar, min and max dates, typed input
- Ge'ez day numbers (፩ ፪ ፫), a dual-calendar view, Amharic or English text
- 12 themes: light, dark and ten complete styles named in Amharic (ዓባይ, መስቀል, ሌሊት, ቡና …), plus a primary color, per-color overrides and three sizes
- A `FormField` version for `Form`s
- Re-exports [`amharic_datepicker_utils`](https://pub.dev/packages/amharic_datepicker_utils)
  (conversion, formatting, Ge'ez numerals, date math)

## Install

```bash
flutter pub add amharic_datepicker
```


## Themes

![Default + 10 named themes](https://raw.githubusercontent.com/mikiyasET/amharic-datepicker-flutter/main/assets/cover-2.jpg)

Pass `theme:` one of twelve `PickerTheme` values: the default (`light`), its `dark` version, or one of ten
complete styles named in Amharic. The named themes change more than color: corner and day-cell shapes, the
header, borders, shadows, typeface, and how today and the selection are marked.

```dart
AmharicDatePicker(theme: PickerTheme.abay, onChange: (v) {})
```

| Theme | Name | Meaning | Look |
|---|---|---|---|
| `PickerTheme.light` | ነባሪ | Default | The original clean teal look (default). |
| `PickerTheme.dark` | ጨለማ | Dark | The original look on a slate dark background. |
| `PickerTheme.abay` | ዓባይ | The Blue Nile | Deep-blue gradient header, round days, pill buttons, soft depth. |
| `PickerTheme.meskel` | መስቀል | Meskel (the golden Adey Abeba daisy) | Warm gold on cream, rounded-square days, glowing selection. |
| `PickerTheme.lelit` | ሌሊት | Night | Deep indigo dark mode with a violet glow. |
| `PickerTheme.buna` | ቡና | Coffee | Espresso and cream, rounded squares, a cosy card. |
| `PickerTheme.kebero` | ከበሮ | Drum | Loud neo-brutalist: thick ink borders, hard shadows, square cells. |
| `PickerTheme.tibeb` | ጥበብ | Tibeb (the woven border of a habesha kemis) | Green, gold and red woven stripe, serif type, crisp corners. |
| `PickerTheme.kelal` | ቀላል | Simple | Monochrome and quiet: hairlines, no glow, small-caps weekdays. |
| `PickerTheme.abeba` | አበባ | Flower | Playful pink bubbles, extra-round everything. |
| `PickerTheme.fidel` | ፊደል | Fidel (the Ge'ez script) | A parchment manuscript: serif type, black and red ink, ringed selection. |
| `PickerTheme.semay` | ሰማይ | Sky | Soft blue sky gradient with airy, glass-like surfaces. |

`primaryColor` and `customColors` still apply on top of any theme. Each value also carries `amharicName`,
`meaning`, `description` and `isDark`, e.g. for a theme switcher:

```dart
DropdownButton<PickerTheme>(
  value: theme,
  items: [
    for (final t in PickerTheme.values)
      DropdownMenuItem(value: t, child: Text('${t.amharicName} (${t.meaning})')),
  ],
  onChanged: (t) => setState(() => theme = t!),
)
```

## Usage

```dart
import 'package:amharic_datepicker/amharic_datepicker.dart';

class BirthDate extends StatefulWidget {
  const BirthDate({super.key});
  @override
  State<BirthDate> createState() => _BirthDateState();
}

class _BirthDateState extends State<BirthDate> {
  EthDateValue? date = const EthDateValue(2017, 2, 27); // ጥቅምት 27, 2017

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      AmharicDatePicker(
        value: date,
        onChange: (v) => setState(() => date = v as EthDateValue?),
        showTime: true,
      ),
      if (date != null) Text(formatEthiopian(date!, 'full')),
    ]);
  }
}
```

The popup opens below the field (above it when there is not enough room) in the nearest
`Overlay`, so the picker needs a `MaterialApp` / `WidgetsApp` above it. Ethiopic text needs
a font with Ethiopic glyphs; Android, iOS, macOS and Windows have one. On the web or Linux,
add one (for example Noto Sans Ethiopic) to your app's fonts.

### Values

`value`, `startDate`, `endDate`, `minDate` and `maxDate` accept:

- an `EthDateValue(year, month, day, {hour, minute, ampm})`: in `calendarType` (or `outputFormat`).
  `hour` is on a 12-hour clock and `ampm` is `'ቀን'` / `'ማታ'` or `'AM'` / `'PM'`. It extends `EthDate`.
- an `EthDate` / `EthDateTime` (Ethiopian) or `GregDate` / `GregDateTime` (Gregorian)
- a `DateTime` (its local date and time)
- a string: `2017-02-27`, `27/02/2017`, `ጥቅምት 27, 2017`, `Tikimt 27 2017`, `ጥቅምት ፳፯ ፳፻፲፯` in Ethiopian
  mode; ISO, `November 6, 2024`, `11/06/2024` in Gregorian mode. With `valueType: iso` a string prop is
  always read as a Gregorian ISO string.
- `null`: empty.

Leave `value` out (its default is `AmharicDatePicker.unset`) to let the picker keep its own state,
starting on today.

`onChange` receives an `EthDateValue`, a `DateTime` or a `String` depending on `valueType`;
in range mode, a two-element list `[start, end]`. Clearing emits `null` (or `[null, null]`).
It is called on Save, on a tap outside the popup, on Clear, and when a typed date is committed
(Enter or leaving the field). Without the Save bar (`showActions: false`) and without `showTime`,
tapping a day commits at once.

## Widget options

Options left out come from the app's [`AmharicDatePickerTheme`](#app-wide-defaults) when it sets them, else the default shown.

| Option | Type | Default | Description |
|---|---|---|---|
| `value` | `Object?` | `unset` | Selected date (see *Values*). `null` = empty; leave out to let the picker manage its own state. |
| `onChange` | `ValueChanged<Object?>?` | | Called with the new value (see *Values*). |
| `selectsRange` | `bool` | `false` | Pick a start and an end date. |
| `startDate` / `endDate` | `Object?` | `unset` | The range, in range mode. |
| `showTime` | `bool` | `false` | Hour : minute : period selectors. Ethiopian clock with ቀን / ማታ, or Gregorian. |
| `hourCycle` | `HourCycle` | `h12` | Gregorian time selector: `h12` with AM/PM, or `h24`. The Ethiopian clock is always 12-hour. |
| `showActions` | `bool` | `true` | The Cancel / Save bar. Changes stay temporary until Save (or a tap outside). |
| `calendarType` | `CalendarType` | `ethiopian` | Calendar shown. Changing it converts the selection. |
| `outputFormat` | `CalendarType?` | | Calendar `onChange` emits and `value` is read in, whatever is shown. |
| `showCalendarSwitch` | `bool` | `false` | Ethiopian / Gregorian switch at the top of the popup, for the user. The selected day and time stay the same, and `onChange` keeps emitting in `calendarType` (or `outputFormat`). |
| `onCalendarTypeChange` | `ValueChanged<CalendarType>?` | | Called when the user switches the calendar. |
| `valueType` | `PickerValueType` | `object` | `object` (`EthDateValue`), `date` (`DateTime`) or `iso` (`YYYY-MM-DD` / `YYYY-MM-DDTHH:mm`). |
| `minDate` / `maxDate` | `Object?` | | Days outside this window are disabled, typed dates too. |
| `allowManualInput` | `bool` | `false` | Allow typing a date. Off: the field only opens the calendar and never shows a keyboard. |
| `clearable` | `bool` | `false` | × button while a date is selected. |
| `showTodayButton` | `bool` | `true` | The ዛሬ / Today button. |
| `showCalendarIcon` | `bool` | `true` | The calendar button in the field. |
| `useGeez` | `bool` | `false` | Ethiopian day numbers in Ge'ez numerals. |
| `dualCalendar` | `bool` | `false` | Each day also shows its date in the other calendar, plus a line naming the other calendar's months and a preview of the hovered or selected day. |
| `locale` | `EthLocale?` | | `am` or `en`: month and weekday names, buttons, period names, tooltips. Default Amharic for Ethiopian, English for Gregorian. Gregorian month names always stay in English. |
| `weekdayNames` | `WeekdayNames` | `english` | With English: `Sun, Mon …` or `Ehu, Seg …` (`transliterated`). |
| `labels` | `PickerLabels?` | | Override any text: `today`, `cancel`, `save`, `rangeStart`, `rangeEnd`, `clear`, `openCalendar`, `previous`, `next`, `dayHalf`, `nightHalf`, `ethiopianCalendar`, `gregorianCalendar`, `otherCalendar`, `months`, `weekdays`, `periods` (keyed by `EthTimePeriod`). |
| `weekStartsOn` | `int` | `0` | First column: 0 = Sunday … 6 = Saturday. |
| `placeholder` | `String?` | | Placeholder of the empty field. |
| `disabled` | `bool` | `false` | No interaction. |
| `readOnly` | `bool` | `false` | No typing; the popup still opens. |
| `theme` | `PickerTheme` | `light` | `light`, `dark` or a named theme (see [Themes](#themes)). |
| `primaryColor` | `Color?` | teal `#0B7077` | Selections and accents. |
| `customColors` | `CustomColors?` | | `text`, `selectedText`, `hoverBg`, `hoverText`, `selectedHoverText`, `disabledText`, `monthHeader`, `saveBtnBg`, `saveBtnText`, `cancelBtnBg`, `cancelBtnText`, `todayBtnBg`, `todayBtnText`, `todayIndicator`, `inRangeBg`, `inputBg`, `inputBorder`, `inputFocusBorder`. |
| `size` | `PickerSize` | `medium` | `small` (270 px), `medium` (320 px) or `large` (360 px). |
| `expand` | `bool` | `false` | The field fills the available width instead of stopping at the `size` width. The popup keeps the `size` width. |
| `inputDecoration` | `InputDecoration?` | | Draw the field as a Material `TextField` with this decoration, merged with your app's `InputDecorationTheme` (see [Matching your app's fields](#matching-your-apps-fields)). |
| `inputStyle` | `TextStyle?` | | Style of the field text, merged over the picker's own (or your theme's, with `inputDecoration`). |
| `iconColor` | `Color?` | slate `#64748B` | Color of the clear and calendar buttons in the field. |
| `matchAppTheme` | `bool` | `false` | Popup colors and Save / Cancel / Today buttons from your app's `Theme` (see [Match the app's colors and buttons](#match-the-apps-colors-and-buttons)). |
| `popupDecoration` | `BoxDecoration?` | | Popup background, radius, border and shadow; unset parts keep the theme's. |
| `saveButtonStyle` / `cancelButtonStyle` / `todayButtonStyle` | `ButtonStyle?` | | Make that button a `FilledButton` / `OutlinedButton` / `TextButton` with this style. |
| `width` / `height` | `double?` | | Fix the field's size (see [Size](#size)). |
| `prefixIcon` / `suffixIcon` | `Widget?` | | Before the text / before the clear and calendar buttons. |
| `closeOnScrollAway` | `bool` | `true` | Close (keeping the pick) when the page scrolls the field mostly out of view. |
| `focusNode`, `autofocus` | | | Focus of the text field. |
| `onFocus` / `onBlur` | `VoidCallback?` | | The text field gained / lost focus. |
| `semanticLabel` | `String?` | | Accessibility label of the field. |
| `errorText` | `String?` | | Error shown under the field. |

With `allowManualInput: true`, on Android and iOS the first tap on the field opens the calendar
without the on-screen keyboard, which would cover it. Tap the field again while the calendar is
open to type a date. A tap outside the popup saves and closes it.

While the page scrolls the popup stays open and follows the field like a native dropdown: on
every scroll, and when the keyboard opens or the window resizes, it goes below or above the field,
whichever has room, and stays inside the safe area and above the keyboard. It also moves left
when the field is too close to the right edge of the screen. When the field scrolls mostly out of
view (less than half of it showing), the popup closes the same way a tap outside does: the day
(and time) picked so far is saved and `onChange` is called; nothing is lost. To keep it open
instead, pass `closeOnScrollAway: false`.

In the popup, tap the month name for a month grid and the year for a 12-year grid; ‹ and ›
move by a month, a year or 12 years.

### Matching your app's fields

By default the field has the picker's own look: its theme's border, radius and focus glow, at the
`size` width. To make it look like the other inputs in your app, give it an `inputDecoration`.
The field is then a normal Material `TextField`: your `InputDecorationTheme` (fill, borders,
radius, `contentPadding`, hint style) applies, and so does anything you set in the decoration.

```dart
AmharicDatePicker(
  value: date,
  onChange: (v) => setState(() => date = v as EthDateValue?),
  expand: true, // fill the form row like the fields around it
  inputDecoration: const InputDecoration(
    labelText: 'Delivery date',
    prefixIcon: Icon(Icons.event_outlined, size: 18),
  ),
  inputStyle: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500),
  iconColor: Colors.grey,
)
```

- The clear and calendar buttons become the decoration's `suffixIcon`. Hide them with
  `clearable: false` and `showCalendarIcon: false`. Your own `suffixIcon` (in the decoration or
  the `suffixIcon` option) sits before them; `prefixIcon` works in both places too.
- `hintText` defaults to `placeholder`, and `errorText` to the picker's `errorText` (or the form
  field's validator message).
- Tapping the field (prefix icon included) opens the calendar just like the built-in field; the
  popup, the tap-outside save and the phone keyboard behave the same.

### Size

The field takes whatever size the layout gives it. By default it is as wide as the `size`
(270, 320 or 360 px), but a tight width from its parent (a `SizedBox`, an `Expanded` in a `Row`)
always wins, `expand: true` fills the available width, and `width` / `height` fix it. With
`inputDecoration` the height comes from the decoration (`contentPadding`, `isDense`,
`constraints`), and `height` becomes its `constraints`. The popup keeps the `size` width.

`prefixIcon` and `suffixIcon` work with and without `inputDecoration`. A suffix sits before the
clear and calendar buttons; tapping the prefix opens the calendar.

### Match the app's colors and buttons

`matchAppTheme: true` takes the popup's colors from your `Theme`: `colorScheme.primary` /
`onPrimary` for the selection and Save, `colorScheme.surface` for the background, `onSurface`
for text, `outline` / `outlineVariant` and `dividerColor` for borders. Save, Cancel and Today
become your app's `FilledButton`, `OutlinedButton` and `TextButton`, styled by your button
themes. `theme` still sets the shapes, and `primaryColor` / `customColors` still apply on top.

To style single parts instead:

- `popupDecoration`: a `BoxDecoration` for the popup. Its `color`, `gradient`, `borderRadius`,
  `border` and `boxShadow` replace the theme's; anything left `null` keeps the theme's.
- `saveButtonStyle`, `cancelButtonStyle`, `todayButtonStyle`: a `ButtonStyle` makes that button a
  `FilledButton` / `OutlinedButton` / `TextButton` with this style over your app's button theme.

Buttons are always as wide as their labels. When a label cannot fit (long custom `labels` on a
small picker), the buttons scale down instead of cutting the text.

### App-wide defaults

Set options once for every picker in the app instead of wrapping the widget. Options a picker
leaves `null` are looked up in this order: the picker's own value → the nearest
`AmharicDatePickerTheme` → the `AmharicDatePickerThemeData` in `ThemeData.extensions` → the
built-in default.

```dart
MaterialApp(
  theme: ThemeData(
    extensions: const [
      AmharicDatePickerThemeData(
        valueType: PickerValueType.date, // onChange gives DateTime
        matchAppTheme: true,
        expand: true,
        inputDecoration: InputDecoration(),
        prefixIcon: Icon(Icons.event_outlined),
      ),
    ],
  ),
  // Values that come from app state, such as the user's language:
  builder: (context, child) => AmharicDatePickerTheme(
    data: AmharicDatePickerThemeData(
      calendarType: isAmharic ? CalendarType.ethiopian : CalendarType.gregorian,
      locale: isAmharic ? EthLocale.am : EthLocale.en,
    ),
    child: child!,
  ),
)
```

`AmharicDatePickerThemeData` covers `calendarType`, `outputFormat`, `showCalendarSwitch`, `locale`, `valueType`,
`weekdayNames`, `weekStartsOn`, `hourCycle`, `useGeez`, `dualCalendar`, `allowManualInput`,
`theme`, `matchAppTheme`, `primaryColor`, `customColors`, `size`, `expand`, `width`, `height`,
`inputDecoration`, `inputStyle`, `iconColor`, `prefixIcon`, `showActions`, `showTodayButton`,
`clearable`, `showCalendarIcon`, `popupDecoration`, the three button styles and
`closeOnScrollAway`. `inputStyle` and the button styles are merged (the picker's own on top);
the other options replace. Nested `AmharicDatePickerTheme`s merge the same way, the nearest on
top. `AmharicDatePickerFormField` reads the same theme.

### In a form

```dart
AmharicDatePickerFormField(
  validator: (v) => v == null ? 'Required' : null,
  onSaved: (v) => birthDate = v as EthDateValue?,
)
```

It takes the same options as `AmharicDatePicker` plus `initialValue`, `validator`, `onSaved`,
`autovalidateMode`, `restorationId` and `enabled`. The field value is what `onChange` emits
(`[start, end]` in range mode).

### Differences from the React component

| React | Flutter |
|---|---|
| `value` `undefined` vs `null` | `AmharicDatePicker.unset` (the default) vs `null` |
| `onChange={(v) => …}` | `onChange: (Object? v) => …` |
| `theme="dark"`, `size="large"`, `calendarType="gregorian"` … | enums: `PickerTheme.dark`, `PickerSize.large`, `CalendarType.gregorian`, `PickerValueType.iso`, `HourCycle.h24`, `WeekdayNames.transliterated`, `EthLocale.en` |
| `primaryColor="#0b7077"`, `customColors` strings | `Color`s |
| `name`, `id` | `AmharicDatePickerFormField`, `semanticLabel` |
| `onFocus(e)` / `onBlur(e)` | `onFocus()` / `onBlur()`, or your own `focusNode` |
| `className`, `inputClassName`, `popupClassName` | `inputDecoration`, `inputStyle`, `iconColor`, `expand`; `customColors` for the popup |

## Utilities

Everything from `amharic_datepicker_utils` is exported, for example:

```dart
toEthiopian(DateTime.now());            // EthDate in the Ethiopian calendar
toGregorian(2016, 1, 1);                // GregDate(2023, 9, 12)
formatEthiopian(const EthDate(2017, 2, 27), 'full'); // ረቡዕ፣ ጥቅምት 27 ቀን 2017 ዓ.ም
toGeez(2017);                           // ፳፻፲፯
getEthTimePeriod(14).label;             // ከሰዓት
```

See that package's README for the full API.

## Example

`example/` is an app with one card per feature: the picker, the code for it and the value
`onChange` emitted. Run it with `cd example && flutter run`.

## License

MIT
