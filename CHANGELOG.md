# Changelog

All notable changes to the `amharic_datepicker` Flutter package are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and versions follow [Semantic Versioning](https://semver.org/).
Version numbers are kept in step with the React package `amharic-datepicker`.

Add new entries under **[Unreleased]** as you make changes.

## [Unreleased]

### Changed
- The package has its own repository, [mikiyasET/amharic-datepicker-flutter](https://github.com/mikiyasET/amharic-datepicker-flutter), and is published by the verified publisher codeabay.com. The Dart utilities moved to [mikiyasET/amharic-datepicker-utils-dart](https://github.com/mikiyasET/amharic-datepicker-utils-dart).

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
