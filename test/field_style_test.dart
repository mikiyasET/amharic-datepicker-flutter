import 'package:amharic_datepicker/amharic_datepicker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Ethiopian ጥቅምት 27, 2017.
const tikimt27 = EthDateValue(2017, 2, 27);

Future<void> pump(WidgetTester tester, Widget picker,
    {InputDecorationTheme? decorationTheme}) async {
  tester.view.physicalSize = const Size(1000, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: ThemeData(inputDecorationTheme: decorationTheme),
    home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [picker],
        ),
      ),
    ),
  ));
}

Finder day(int y, int m, int d) => find.byKey(ValueKey('eth-dp-day-$y-$m-$d'));
final input = find.byKey(const ValueKey('eth-dp-input'));
final popup = find.byKey(const ValueKey('eth-dp-popup'));
final calendarBtn = find.byKey(const ValueKey('eth-dp-calendar'));
final clearBtn = find.byKey(const ValueKey('eth-dp-clear'));

/// The decoration the TextField really draws: the given one merged with the
/// app's InputDecorationTheme.
InputDecoration drawn(WidgetTester tester) => tester
    .widget<InputDecorator>(
        find.descendant(of: input, matching: find.byType(InputDecorator)))
    .decoration;

Future<void> tapOutside(WidgetTester tester) async {
  await tester.tapAt(const Offset(900, 850));
  await tester.pumpAndSettle();
}

/// The picker's own field: the outer box under the CompositedTransformTarget.
Size fieldSize(WidgetTester tester) =>
    tester.getSize(find.byType(CompositedTransformTarget).first);

void main() {
  group('expand', () {
    testWidgets('off: the field stops at the size width', (tester) async {
      await pump(tester, const AmharicDatePicker(value: tikimt27));
      expect(fieldSize(tester).width, 320);
    });

    testWidgets('on: the field fills the row, the popup keeps its width',
        (tester) async {
      await pump(
          tester, const AmharicDatePicker(value: tikimt27, expand: true));
      expect(fieldSize(tester).width, 1000 - 32);
      await tester.tap(input);
      await tester.pumpAndSettle();
      expect(tester.getSize(popup).width, 320);
      // Still anchored under the field's left edge.
      expect(tester.getTopLeft(popup).dx,
          tester.getTopLeft(find.byType(CompositedTransformTarget).first).dx);
    });

    testWidgets('on, with a small size: popup width stays small',
        (tester) async {
      await pump(
          tester,
          const AmharicDatePicker(
              value: tikimt27, expand: true, size: PickerSize.small));
      await tester.tap(input);
      await tester.pumpAndSettle();
      expect(tester.getSize(popup).width, 270);
    });
  });

  group('inputDecoration', () {
    const appTheme = InputDecorationTheme(
      filled: true,
      fillColor: Color(0xFFF1F5F9),
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12))),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: Color(0xFF0B7077), width: 1.5),
      ),
    );

    testWidgets('merges with the app InputDecorationTheme', (tester) async {
      await pump(
        tester,
        const AmharicDatePicker(
          value: tikimt27,
          expand: true,
          placeholder: 'Pick a date',
          inputDecoration: InputDecoration(
              prefixIcon: Icon(Icons.event, size: 18, key: ValueKey('pre'))),
        ),
        decorationTheme: appTheme,
      );
      final d = drawn(tester);
      expect(d.filled, isTrue);
      expect(d.fillColor, const Color(0xFFF1F5F9));
      expect(d.contentPadding,
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14));
      expect((d.border as OutlineInputBorder).borderRadius,
          const BorderRadius.all(Radius.circular(12)));
      expect(d.hintText, 'Pick a date');
      expect(find.byKey(const ValueKey('pre')), findsOneWidget);
      // The calendar button is the suffix.
      expect(find.descendant(of: input, matching: calendarBtn), findsOneWidget);
      // The built-in border box and its focus glow are gone: the field is as
      // tall as the app's other inputs.
      expect(fieldSize(tester).height, greaterThanOrEqualTo(48));
      expect(fieldSize(tester).width, 1000 - 32);
    });

    testWidgets('tap opens without the keyboard; tap outside saves',
        (tester) async {
      Object? emitted;
      await pump(
        tester,
        AmharicDatePicker(
          value: tikimt27,
          onChange: (v) => emitted = v,
          inputDecoration: const InputDecoration(
              prefixIcon: Icon(Icons.event, key: ValueKey('pre'))),
        ),
        decorationTheme: appTheme,
      );
      await tester.tap(input);
      await tester.pumpAndSettle();
      expect(popup, findsOneWidget);
      expect(tester.widget<TextField>(input).readOnly, isTrue);
      expect(tester.testTextInput.isVisible, isFalse);
      // The popup opens below the field.
      expect(tester.getTopLeft(popup).dy,
          greaterThan(tester.getBottomLeft(input).dy));
      await tester.tap(day(2017, 2, 3));
      await tapOutside(tester);
      expect(popup, findsNothing);
      expect(emitted, const EthDateValue(2017, 2, 3));
    });

    testWidgets('tapping the prefix icon opens the calendar', (tester) async {
      await pump(
        tester,
        const AmharicDatePicker(
          value: tikimt27,
          inputDecoration: InputDecoration(
              prefixIcon: Icon(Icons.event, key: ValueKey('pre'))),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('pre')));
      await tester.pumpAndSettle();
      expect(popup, findsOneWidget);
    });

    testWidgets('clear button works and can be hidden', (tester) async {
      Object? emitted = tikimt27;
      await pump(
        tester,
        AmharicDatePicker(
          value: tikimt27,
          clearable: true,
          onChange: (v) => emitted = v,
          inputDecoration: const InputDecoration(),
        ),
      );
      expect(clearBtn, findsOneWidget);
      await tester.tap(clearBtn);
      await tester.pumpAndSettle();
      expect(emitted, isNull);

      await pump(
        tester,
        const AmharicDatePicker(
          key: ValueKey('hidden'),
          value: tikimt27,
          showCalendarIcon: false,
          inputDecoration: InputDecoration(),
        ),
      );
      expect(calendarBtn, findsNothing);
      expect(clearBtn, findsNothing);
      expect(drawn(tester).suffixIcon, isNull);
    });

    testWidgets('its own suffixIcon sits next to the buttons', (tester) async {
      await pump(
        tester,
        const AmharicDatePicker(
          value: tikimt27,
          inputDecoration: InputDecoration(
              suffixIcon: Icon(Icons.expand_more, key: ValueKey('suf'))),
        ),
      );
      expect(find.byKey(const ValueKey('suf')), findsOneWidget);
      expect(calendarBtn, findsOneWidget);
      expect(tester.getCenter(find.byKey(const ValueKey('suf'))).dx,
          lessThan(tester.getCenter(calendarBtn).dx));
    });

    testWidgets('errorText is shown by the decoration', (tester) async {
      await pump(
        tester,
        const AmharicDatePicker(
            value: tikimt27,
            errorText: 'Required',
            inputDecoration: InputDecoration()),
      );
      expect(drawn(tester).errorText, 'Required');
      expect(find.text('Required'), findsOneWidget);
    });

    testWidgets('form field passes the options on', (tester) async {
      await pump(
        tester,
        AmharicDatePickerFormField(
          initialValue: tikimt27,
          expand: true,
          inputDecoration: const InputDecoration(labelText: 'Date'),
          validator: (v) => 'Bad date',
          autovalidateMode: AutovalidateMode.always,
        ),
      );
      expect(drawn(tester).labelText, 'Date');
      expect(drawn(tester).errorText, 'Bad date');
      expect(fieldSize(tester).width, 1000 - 32);
    });
  });

  group('inputStyle and iconColor', () {
    testWidgets('built-in field: merged over the picker style', (tester) async {
      await pump(
        tester,
        const AmharicDatePicker(
          value: tikimt27,
          clearable: true,
          inputStyle: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500),
          iconColor: Color(0xFF123456),
        ),
      );
      final style = tester.widget<TextField>(input).style!;
      expect(style.fontSize, 14.5);
      expect(style.fontWeight, FontWeight.w500);
      expect(style.height, 1.5); // the picker's own, kept
      for (final b in [calendarBtn, clearBtn]) {
        final icon = tester
            .widget<Icon>(find.descendant(of: b, matching: find.byType(Icon)));
        expect(icon.color, const Color(0xFF123456));
      }
    });

    testWidgets('built-in field: icons stay slate by default', (tester) async {
      await pump(tester, const AmharicDatePicker(value: tikimt27));
      final icon = tester.widget<Icon>(
          find.descendant(of: calendarBtn, matching: find.byType(Icon)));
      expect(icon.color, const Color(0xFF64748B));
    });

    testWidgets('decorated field: style and icon color', (tester) async {
      await pump(
        tester,
        const AmharicDatePicker(
          value: tikimt27,
          inputStyle: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500),
          iconColor: Color(0xFF123456),
          inputDecoration: InputDecoration(),
        ),
      );
      final style = tester.widget<TextField>(input).style!;
      expect(style.fontSize, 14.5);
      expect(style.fontWeight, FontWeight.w500);
      final icon = tester.widget<Icon>(
          find.descendant(of: calendarBtn, matching: find.byType(Icon)));
      expect(icon.color, const Color(0xFF123456));
    });
  });
}
