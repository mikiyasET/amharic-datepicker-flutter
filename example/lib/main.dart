import 'package:amharic_datepicker/amharic_datepicker.dart';
import 'package:flutter/material.dart';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  bool dark = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'amharic_datepicker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: kDefaultPrimaryColor,
        brightness: dark ? Brightness.dark : Brightness.light,
      ),
      home: FeaturePage(
        dark: dark,
        onToggleDark: () => setState(() => dark = !dark),
      ),
    );
  }
}

class FeaturePage extends StatelessWidget {
  const FeaturePage(
      {super.key, required this.dark, required this.onToggleDark});

  final bool dark;
  final VoidCallback onToggleDark;

  @override
  Widget build(BuildContext context) {
    final theme = dark ? PickerTheme.dark : PickerTheme.light;
    return Scaffold(
      appBar: AppBar(
        title: const Text('amharic_datepicker'),
        actions: [
          IconButton(
            tooltip: 'Light / dark',
            icon: Icon(dark ? Icons.light_mode : Icons.dark_mode),
            onPressed: onToggleDark,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 400),
        children: [
          Demo(
            title: 'Basic',
            description:
                'Without `value` the picker keeps its own state, starting on today.',
            code: 'AmharicDatePicker(onChange: print)',
            builder: (onChange) =>
                AmharicDatePicker(theme: theme, onChange: onChange),
          ),
          Demo(
            title: 'Controlled value',
            description:
                'Pass `value` and update it from `onChange`. `null` is an empty picker.',
            code:
                'AmharicDatePicker(\n  value: date,\n  onChange: (v) => setState(() => date = v),\n)',
            builder: (onChange) => _Controlled(
              initial: const EthDateValue(2017, 2, 27),
              builder: (value, set) => AmharicDatePicker(
                theme: theme,
                value: value,
                clearable: true,
                onChange: (v) {
                  set(v);
                  onChange(v);
                },
              ),
            ),
          ),
          Demo(
            title: 'Gregorian calendar',
            description: 'calendarType: gregorian. Text defaults to English.',
            code: 'AmharicDatePicker(calendarType: CalendarType.gregorian)',
            builder: (onChange) => AmharicDatePicker(
                theme: theme,
                calendarType: CalendarType.gregorian,
                onChange: onChange),
          ),
          Demo(
            title: 'Switching calendars, outputFormat',
            description:
                'Changing calendarType converts the selection, so the same day stays selected. '
                'outputFormat fixes the calendar onChange emits (here always Gregorian).',
            code:
                'AmharicDatePicker(\n  calendarType: type,\n  outputFormat: CalendarType.gregorian,\n)',
            builder: (onChange) =>
                _CalendarSwitch(theme: theme, onChange: onChange),
          ),
          Demo(
            title: 'valueType: date / iso',
            description:
                'onChange can emit a DateTime or a Gregorian ISO string, in either calendar.',
            code:
                'AmharicDatePicker(valueType: PickerValueType.iso, showTime: true)',
            builder: (onChange) => Wrap(spacing: 16, runSpacing: 12, children: [
              AmharicDatePicker(
                  theme: theme,
                  valueType: PickerValueType.date,
                  onChange: onChange),
              AmharicDatePicker(
                  theme: theme,
                  valueType: PickerValueType.iso,
                  showTime: true,
                  onChange: onChange),
            ]),
          ),
          Demo(
            title: 'Time',
            description:
                'showTime adds hour : minute : ቀን/ማታ on the Ethiopian clock. The input names the '
                'time of day (ጠዋት, ከሰዓት …). Gregorian mode can use a 24-hour selector.',
            code: 'AmharicDatePicker(showTime: true)\n'
                'AmharicDatePicker(calendarType: CalendarType.gregorian, showTime: true, hourCycle: HourCycle.h24)',
            builder: (onChange) => Wrap(spacing: 16, runSpacing: 12, children: [
              AmharicDatePicker(
                  theme: theme, showTime: true, onChange: onChange),
              AmharicDatePicker(
                  theme: theme,
                  calendarType: CalendarType.gregorian,
                  showTime: true,
                  hourCycle: HourCycle.h24,
                  onChange: onChange),
            ]),
          ),
          Demo(
            title: 'Date range',
            description:
                'selectsRange picks a start and an end; onChange emits [start, end].',
            code:
                'AmharicDatePicker(selectsRange: true, startDate: null, endDate: null)',
            builder: (onChange) => AmharicDatePicker(
                theme: theme,
                selectsRange: true,
                startDate: null,
                endDate: null,
                onChange: onChange),
          ),
          Demo(
            title: 'Range with time',
            description: 'Each end of the range gets its own time selectors.',
            code:
                'AmharicDatePicker(selectsRange: true, showTime: true, startDate: null, endDate: null)',
            builder: (onChange) => AmharicDatePicker(
                theme: theme,
                selectsRange: true,
                showTime: true,
                startDate: null,
                endDate: null,
                onChange: onChange),
          ),
          Demo(
            title: 'Without Save / Cancel',
            description:
                'showActions: false commits a day as soon as it is tapped.',
            code: 'AmharicDatePicker(showActions: false)',
            builder: (onChange) => AmharicDatePicker(
                theme: theme, showActions: false, onChange: onChange),
          ),
          Demo(
            title: 'minDate / maxDate',
            description:
                'Days outside the window are disabled, typed dates too.',
            code:
                'AmharicDatePicker(\n  minDate: EthDateValue(2017, 2, 10),\n  maxDate: EthDateValue(2017, 3, 10),\n)',
            builder: (onChange) => AmharicDatePicker(
              theme: theme,
              value: const EthDateValue(2017, 2, 27),
              minDate: const EthDateValue(2017, 2, 10),
              maxDate: const EthDateValue(2017, 3, 10),
              onChange: onChange,
            ),
          ),
          Demo(
            title: 'Typing, buttons',
            description:
                'Type a date (2017-02-27, 27/02/2017, ጥቅምት 27 2017, Tikimt 27 2017) and press Enter. '
                'Typing is off by default; allowManualInput: true turns it on. '
                'clearable adds ×; the Today button and the calendar icon can be hidden.',
            code:
                'AmharicDatePicker(allowManualInput: true, clearable: true, showTodayButton: false, showCalendarIcon: false)\n'
                'AmharicDatePicker() // typing off',
            builder: (onChange) => Wrap(spacing: 16, runSpacing: 12, children: [
              AmharicDatePicker(
                  theme: theme,
                  allowManualInput: true,
                  clearable: true,
                  showTodayButton: false,
                  showCalendarIcon: false,
                  onChange: onChange),
              AmharicDatePicker(theme: theme, onChange: onChange),
            ]),
          ),
          Demo(
            title: "Ge'ez numerals",
            description: 'useGeez shows Ethiopian day numbers as ፩ ፪ ፫ ….',
            code: 'AmharicDatePicker(useGeez: true)',
            builder: (onChange) => AmharicDatePicker(
                theme: theme, useGeez: true, onChange: onChange),
          ),
          Demo(
            title: 'Dual calendar',
            description:
                'Each day also shows its date in the other calendar, with a preview of the hovered or selected day.',
            code: 'AmharicDatePicker(dualCalendar: true)',
            builder: (onChange) => Wrap(spacing: 16, runSpacing: 12, children: [
              AmharicDatePicker(
                  theme: theme, dualCalendar: true, onChange: onChange),
              AmharicDatePicker(
                  theme: theme,
                  dualCalendar: true,
                  calendarType: CalendarType.gregorian,
                  useGeez: true,
                  onChange: onChange),
            ]),
          ),
          Demo(
            title: 'Language and week start',
            description:
                "locale: en transliterates Ethiopian months (Meskerem …). weekdayNames picks Sun/Mon or Ehu/Seg. "
                'weekStartsOn: 1 starts on Monday. Gregorian month names stay in English with locale: am.',
            code:
                'AmharicDatePicker(\n  locale: EthLocale.en,\n  weekdayNames: WeekdayNames.transliterated,\n  weekStartsOn: 1,\n)',
            builder: (onChange) => Wrap(spacing: 16, runSpacing: 12, children: [
              AmharicDatePicker(
                  theme: theme,
                  locale: EthLocale.en,
                  weekdayNames: WeekdayNames.transliterated,
                  weekStartsOn: 1,
                  showTime: true,
                  onChange: onChange),
              AmharicDatePicker(
                  theme: theme,
                  calendarType: CalendarType.gregorian,
                  locale: EthLocale.am,
                  onChange: onChange),
            ]),
          ),
          Demo(
            title: 'Custom labels',
            description: 'labels overrides any single text.',
            code:
                "AmharicDatePicker(labels: PickerLabels(today: 'Now', save: 'Done', dayHalf: '☀', nightHalf: '☾'))",
            builder: (onChange) => AmharicDatePicker(
              theme: theme,
              showTime: true,
              labels: const PickerLabels(
                today: 'Now',
                save: 'Done',
                cancel: 'Back',
                dayHalf: '☀ ቀን',
                nightHalf: '☾ ማታ',
                periods: {EthTimePeriod.morning: 'ጠዋት ☀'},
              ),
              onChange: onChange,
            ),
          ),
          Demo(
            title: 'Disabled and read-only',
            description:
                'disabled blocks everything; readOnly blocks typing but still opens.',
            code:
                'AmharicDatePicker(disabled: true)\nAmharicDatePicker(readOnly: true)',
            builder: (onChange) => Wrap(spacing: 16, runSpacing: 12, children: [
              AmharicDatePicker(
                  theme: theme, disabled: true, onChange: onChange),
              AmharicDatePicker(
                  theme: theme, readOnly: true, onChange: onChange),
            ]),
          ),
          Demo(
            title: 'Colors',
            description:
                'primaryColor and customColors restyle the picker; the app-bar toggle switches theme.',
            code:
                'AmharicDatePicker(\n  primaryColor: Colors.deepPurple,\n  customColors: CustomColors(todayIndicator: Colors.orange, inRangeBg: ...),\n)',
            builder: (onChange) => Wrap(spacing: 16, runSpacing: 12, children: [
              AmharicDatePicker(
                theme: theme,
                primaryColor: Colors.deepPurple,
                selectsRange: true,
                startDate: null,
                endDate: null,
                customColors: const CustomColors(
                  todayIndicator: Colors.orange,
                  inRangeBg: Color(0x33FF9800),
                  saveBtnBg: Colors.orange,
                ),
                onChange: onChange,
              ),
              AmharicDatePicker(
                  theme: PickerTheme.dark,
                  primaryColor: Colors.amber,
                  onChange: onChange),
            ]),
          ),
          Demo(
            title: 'Sizes',
            description: 'size: small, medium (default) or large.',
            code: 'AmharicDatePicker(size: PickerSize.small)',
            builder: (onChange) => Wrap(spacing: 16, runSpacing: 12, children: [
              for (final s in PickerSize.values)
                AmharicDatePicker(theme: theme, size: s, onChange: onChange),
            ]),
          ),
          Demo(
            title: 'In a Form',
            description:
                'AmharicDatePickerFormField works with validator, onSaved and Form.reset().',
            code:
                'AmharicDatePickerFormField(\n  validator: (v) => v == null ? "Required" : null,\n  onSaved: (v) => ...,\n)',
            builder: (onChange) => _FormDemo(theme: theme, onSaved: onChange),
          ),
          const _UtilsDemo(),
        ],
      ),
    );
  }
}

/// A card with a title, a description, the widget, its last value and code.
class Demo extends StatefulWidget {
  const Demo({
    super.key,
    required this.title,
    required this.description,
    required this.code,
    required this.builder,
  });

  final String title;
  final String description;
  final String code;
  final Widget Function(ValueChanged<Object?> onChange) builder;

  @override
  State<Demo> createState() => _DemoState();
}

class _DemoState extends State<Demo> {
  Object? last;
  bool changed = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(widget.description,
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            widget.builder((v) => setState(() {
                  last = v;
                  changed = true;
                })),
            const SizedBox(height: 12),
            Text(changed ? 'onChange → $last' : 'onChange → (nothing yet)',
                style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    color: scheme.primary)),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(6),
              ),
              child: SelectableText(widget.code,
                  style:
                      const TextStyle(fontFamily: 'monospace', fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Controlled extends StatefulWidget {
  const _Controlled({required this.initial, required this.builder});

  final Object? initial;
  final Widget Function(Object? value, ValueChanged<Object?> set) builder;

  @override
  State<_Controlled> createState() => _ControlledState();
}

class _ControlledState extends State<_Controlled> {
  late Object? value = widget.initial;

  @override
  Widget build(BuildContext context) => Row(children: [
        Flexible(
            child: widget.builder(value, (v) => setState(() => value = v))),
        const SizedBox(width: 12),
        OutlinedButton(
          onPressed: () =>
              setState(() => value = const EthDateValue(2017, 1, 1)),
          child: const Text('Set to መስከረም 1, 2017'),
        ),
      ]);
}

class _CalendarSwitch extends StatefulWidget {
  const _CalendarSwitch({required this.theme, required this.onChange});

  final PickerTheme theme;
  final ValueChanged<Object?> onChange;

  @override
  State<_CalendarSwitch> createState() => _CalendarSwitchState();
}

class _CalendarSwitchState extends State<_CalendarSwitch> {
  CalendarType type = CalendarType.ethiopian;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SegmentedButton<CalendarType>(
            segments: const [
              ButtonSegment(
                  value: CalendarType.ethiopian, label: Text('Ethiopian')),
              ButtonSegment(
                  value: CalendarType.gregorian, label: Text('Gregorian')),
            ],
            selected: {type},
            onSelectionChanged: (s) => setState(() => type = s.first),
          ),
          const SizedBox(height: 12),
          AmharicDatePicker(
            theme: widget.theme,
            calendarType: type,
            outputFormat: CalendarType.gregorian,
            showTime: true,
            onChange: widget.onChange,
          ),
        ],
      );
}

class _FormDemo extends StatefulWidget {
  const _FormDemo({required this.theme, required this.onSaved});

  final PickerTheme theme;
  final ValueChanged<Object?> onSaved;

  @override
  State<_FormDemo> createState() => _FormDemoState();
}

class _FormDemoState extends State<_FormDemo> {
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) => Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AmharicDatePickerFormField(
              theme: widget.theme,
              semanticLabel: 'Birth date',
              validator: (v) => v == null ? 'Required / ያስፈልጋል' : null,
              onSaved: widget.onSaved,
            ),
            const SizedBox(height: 12),
            Row(children: [
              FilledButton(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    formKey.currentState!.save();
                  }
                },
                child: const Text('Submit'),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: () => formKey.currentState!.reset(),
                child: const Text('Reset'),
              ),
            ]),
          ],
        ),
      );
}

class _UtilsDemo extends StatelessWidget {
  const _UtilsDemo();

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = toEthiopian(now);
    const d = EthDateTime(2017, 2, 27, hour: 3, minute: 30, ampm: EthAMPM.day);
    final rows = <String, String>{
      'toEthiopian(DateTime.now())': '$today',
      'toGregorian(2016, 1, 1)': '${toGregorian(2016, 1, 1)}',
      "formatEthiopian(now, 'full')": formatEthiopian(now, 'full'),
      "formatEthiopian(now, 'datetime')": formatEthiopian(now, 'datetime'),
      "formatEthiopian(d, 'geez')": formatEthiopian(d, 'geez'),
      "formatEthiopian(d, 'full', FormatOptions(locale: EthLocale.en))":
          formatEthiopian(d, 'full', const FormatOptions(locale: EthLocale.en)),
      'getEthTimePeriod(now.hour).label': getEthTimePeriod(now.hour).label,
      'toGeez(${today.year})': toGeez(today.year),
      'isEthiopianLeapYear(${today.year})':
          '${isEthiopianLeapYear(today.year)}',
      'addMonths(today, 1)': '${addMonths(today, 1)}',
      "parseEthiopianDate('ጥቅምት ፳፯ ፳፻፲፯')":
          '${parseEthiopianDate('ጥቅምት ፳፯ ፳፻፲፯')}',
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Utilities (re-exported from amharic_datepicker_utils)',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final e in rows.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Text.rich(TextSpan(children: [
                  TextSpan(
                      text: '${e.key}\n  → ',
                      style: const TextStyle(
                          fontFamily: 'monospace', fontSize: 12)),
                  TextSpan(
                      text: e.value,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ])),
              ),
          ],
        ),
      ),
    );
  }
}
