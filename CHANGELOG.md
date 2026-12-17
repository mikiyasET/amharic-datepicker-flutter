# Changelog

All notable changes to the `amharic_datepicker` Flutter package are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and versions follow [Semantic Versioning](https://semver.org/).
Version numbers are kept in step with the React package `amharic-datepicker`.

Add new entries under **[Unreleased]** as you make changes.

## [Unreleased]

## [1.5.0] - 2026-12-17

### Added
- `showCalendarSwitch`: an Ethiopian / Gregorian switch at the top of the popup, so users can move between the two calendars themselves. Off by default. The selected day and time stay the same, and `onChange` keeps emitting in `calendarType` (or `outputFormat`), whichever calendar the user is looking at.
- `onCalendarTypeChange`: called when the user switches the calendar.
- `labels.ethiopianCalendar` and `labels.gregorianCalendar` rename the two sides of the switch.
- `AmharicDatePickerThemeData` takes `showCalendarSwitch` as an app-wide default, and `AmharicDatePickerFormField` takes both new options.

### Changed
- The time row fills the popup's width as an even grid, with larger hour and minute selectors. The period (ቀን / ማታ, AM / PM) is now a two-way toggle instead of a dropdown. In range mode each time row sits under its label.

## [1.4.0] - 2026-12-13

### Added
- `expand`: the field fills the available width, like the fields around it. The popup keeps the `size` width and its placement.
- `inputDecoration`: draws the field as a Material `TextField` with this decoration, merged with the app's `InputDecorationTheme` (fill, borders, radius, padding, hint, label, prefix icon), instead of the picker's own border, radius, padding and focus glow. The clear and calendar buttons become the suffix; `hintText` and `errorText` default to `placeholder` and `errorText`.
- `inputStyle` for the field text and `iconColor` for the clear and calendar buttons.
- App-wide defaults: `AmharicDatePickerThemeData` (a `ThemeExtension` for `ThemeData.extensions`) and the `AmharicDatePickerTheme` widget that overrides it. Options a picker leaves `null` come from the nearest `AmharicDatePickerTheme`, then the extension, then the built-in default. It covers the calendar, language, value type, colors, size and every field and popup style option. `AmharicDatePickerFormField` reads it too.
- `matchAppTheme`: popup colors from the app's `Theme` (`colorScheme.primary` / `onPrimary`, `surface`, `onSurface`, `outline`, `dividerColor`), with the app's own `FilledButton`, `OutlinedButton` and `TextButton` for Save, Cancel and Today.
- `popupDecoration` for the popup's background, radius, border and shadow, and `saveButtonStyle`, `cancelButtonStyle` and `todayButtonStyle`.
- `width` and `height` for the field, and `prefixIcon` and `suffixIcon` (with or without `inputDecoration`; a suffix sits before the clear and calendar buttons).
- `closeOnScrollAway` (on by default): the popup closes, keeping what was picked, when the page scrolls the field mostly out of view.
- `AmharicDatePickerFormField` takes all the new options.

### Changed
- While the page scrolls, the open popup goes below or above the field, whichever has room, on every scroll and when the keyboard opens, and stays inside the safe area and above the keyboard.
- The field honours a tight width from its parent (`SizedBox`, `Expanded`) as well as the `size` width.
- Options that the app theme can set are now nullable on `AmharicDatePicker` and `AmharicDatePickerFormField` (`calendarType`, `theme`, `size`, `showActions`, `clearable` and so on). Leaving one out still gives the same default as before.
- The package has its own repository, [mikiyasET/amharic-datepicker-flutter](https://github.com/mikiyasET/amharic-datepicker-flutter), and is published by the verified publisher codeabay.com. The Dart utilities moved to [mikiyasET/amharic-datepicker-utils-dart](https://github.com/mikiyasET/amharic-datepicker-utils-dart).

### Fixed
- The Save, Cancel and Today labels (for example "አስቀምጥ") no longer end in "…" when there is room. Buttons are sized to their labels and only scale down when they really do not fit.

## [1.3.0] - 2026-12-11

### Added
- Ten named themes in `PickerTheme`, each a complete style (shapes, borders, shadows, header, typeface, today and selection markers as well as colors) with an Amharic name: `abay` (ዓባይ), `meskel` (መስቀል), `lelit` (ሌሊት), `buna` (ቡና), `kebero` (ከበሮ), `tibeb` (ጥበብ), `kelal` (ቀላል), `abeba` (አበባ), `fidel` (ፊደል) and `semay` (ሰማይ). `light` stays the default. `primaryColor` and `customColors` apply on top of any theme.
- Each `PickerTheme` value has `amharicName`, `meaning`, `description` and `isDark`.

### Changed
- `allowManualInput` is now `false` by default: the field only opens the calendar and never shows a keyboard. Pass `allowManualInput: true` to allow typing.
- Scrolling the page no longer closes the popup; only a tap outside it does. The popup moves with the field.

### Fixed
- The Cancel and Save buttons sit at the right edge of the popup instead of near the middle.
- On phones, the tap that opens the calendar no longer shows the keyboard for a moment.
- The popup no longer shows for one frame at the wrong position before moving into the screen.

## [1.2.1] - 2026-12-11

### Added
- First Flutter release: the `AmharicDatePicker` widget, with the same options as the `amharic-datepicker` 1.2.1 React component.
- Ethiopian and Gregorian calendars (`calendarType`); changing it converts the selection so the same day stays selected. `outputFormat` fixes the calendar `onChange` emits and `value` is read in.
- `valueType`: `onChange` emits an `EthDateValue`, a local `DateTime` or a Gregorian ISO string (`YYYY-MM-DD` / `YYYY-MM-DDTHH:mm`). `value`, `startDate`, `endDate`, `minDate` and `maxDate` accept the same types, plus `EthDate`, `GregDate` and date strings.
- Time selection (`showTime`) on the Ethiopian clock (ቀን / ማታ, with the time-of-day period in the input) or the Gregorian clock, 12- or 24-hour (`hourCycle`).
- Date ranges (`selectsRange`, `startDate`, `endDate`), with a time for each end.
- Save / Cancel bar with temporary and committed state (`showActions`); a tap outside the popup saves, Escape cancels.
- `minDate` / `maxDate`, typed input (`allowManualInput`), `clearable`, `showTodayButton`, `showCalendarIcon`.
- Ge'ez day numbers (`useGeez`), a dual-calendar view (`dualCalendar`), `locale`, `weekdayNames`, `labels`, `weekStartsOn`, and month and year grids.
- `disabled`, `readOnly`, `focusNode`, `onFocus`, `onBlur`.
- Light and dark themes, `primaryColor`, every `customColors` key, and three sizes.
- `AmharicDatePickerFormField` for use in a `Form`.
- Re-exports all of `amharic_datepicker_utils`.
- On phones and tablets, tapping the field opens the calendar without the on-screen keyboard; tapping the field again while the calendar is open allows typing. The popup is moved left when it would run past the right edge of the screen, and up or down when it fits neither below nor above the field.
