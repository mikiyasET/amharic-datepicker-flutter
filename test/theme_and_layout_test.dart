import 'package:amharic_datepicker/amharic_datepicker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Ethiopian ጥቅምት 27, 2017 = Gregorian November 6, 2024.
const tikimt27 = EthDateValue(2017, 2, 27);

Finder day(int y, int m, int d) => find.byKey(ValueKey('eth-dp-day-$y-$m-$d'));
final input = find.byKey(const ValueKey('eth-dp-input'));
final popup = find.byKey(const ValueKey('eth-dp-popup'));
final saveBtn = find.byKey(const ValueKey('eth-dp-save'));
final cancelBtn = find.byKey(const ValueKey('eth-dp-cancel'));
final todayBtn = find.byKey(const ValueKey('eth-dp-today'));
final calendarBtn = find.byKey(const ValueKey('eth-dp-calendar'));

/// The picker's own box.
Finder get pickerBox => find.byType(CompositedTransformTarget).first;

Future<void> pump(
  WidgetTester tester,
  Widget picker, {
  ThemeData? theme,
  Size screen = const Size(1000, 900),
}) async {
  tester.view.physicalSize = screen;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: theme,
    home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Align(alignment: Alignment.topLeft, child: picker),
      ),
    ),
  ));
}

Future<void> open(WidgetTester tester) async {
  await tester.tap(input);
  await tester.pumpAndSettle();
}

String inputText(WidgetTester tester) =>
    tester.widget<TextField>(input).controller!.text;

/// Every label paragraph in [button] is laid out at its full width (not cut
/// short or ellipsized).
void expectFullLabel(WidgetTester tester, Finder button) {
  final paragraphs = tester.renderObjectList<RenderParagraph>(
      find.descendant(of: button, matching: find.byType(RichText)));
  expect(paragraphs, isNotEmpty);
  for (final p in paragraphs) {
    expect(p.size.width,
        greaterThanOrEqualTo(p.getMaxIntrinsicWidth(double.infinity) - 0.5),
        reason: '"${p.text.toPlainText()}" is cut short');
    expect(p.overflow, isNot(TextOverflow.ellipsis));
  }
}

void main() {
  group('action buttons never truncate', () {
    for (final size in PickerSize.values) {
      for (final appButtons in [false, true]) {
        testWidgets(
            'Amharic labels, ${size.name}, '
            '${appButtons ? 'app buttons' : 'built-in buttons'}',
            (tester) async {
          await pump(
            tester,
            AmharicDatePicker(
              value: tikimt27,
              size: size,
              locale: EthLocale.am,
              showTime: true,
              matchAppTheme: appButtons,
            ),
          );
          await open(tester);
          expect(tester.takeException(), isNull);
          for (final b in [todayBtn, cancelBtn, saveBtn]) {
            expectFullLabel(tester, b);
            // Inside the popup.
            final r = tester.getRect(b);
            final p = tester.getRect(popup);
            expect(r.left, greaterThanOrEqualTo(p.left));
            expect(r.right, lessThanOrEqualTo(p.right + 0.5));
          }
          expect(find.text('አስቀምጥ'), findsOneWidget);
          // Cancel / Save stay at the right edge, Save last.
          expect(tester.getRect(saveBtn).right,
              greaterThan(tester.getRect(cancelBtn).right));
        });
      }
    }

    testWidgets('long custom labels scale down instead of cutting',
        (tester) async {
      await pump(
        tester,
        const AmharicDatePicker(
          value: tikimt27,
          size: PickerSize.small,
          labels: PickerLabels(save: 'አስቀምጥ እና ዝጋ አሁኑኑ', cancel: 'ሰርዝ እና ተመለስ'),
        ),
      );
      await open(tester);
      expect(tester.takeException(), isNull);
      expectFullLabel(tester, saveBtn);
      expectFullLabel(tester, cancelBtn);
      expect(tester.getRect(saveBtn).right,
          lessThanOrEqualTo(tester.getRect(popup).right + 0.5));
    });
  });

  group('AmharicDatePickerTheme', () {
    testWidgets('ThemeData extension supplies the defaults', (tester) async {
      Object? emitted;
      await pump(
        tester,
        AmharicDatePicker(value: tikimt27, onChange: (v) => emitted = v),
        theme: ThemeData(extensions: const [
          AmharicDatePickerThemeData(
            valueType: PickerValueType.date,
            size: PickerSize.large,
            showActions: false,
          ),
        ]),
      );
      expect(tester.getSize(pickerBox).width, 360);
      await open(tester);
      expect(saveBtn, findsNothing);
      await tester.tap(day(2017, 2, 28));
      await tester.pumpAndSettle();
      expect(emitted, isA<DateTime>());
      expect(emitted, DateTime(2024, 11, 7));
    });

    testWidgets('widget > inherited theme > ThemeData extension > default',
        (tester) async {
      await pump(
        tester,
        const AmharicDatePickerTheme(
          data: AmharicDatePickerThemeData(
              calendarType: CalendarType.gregorian, size: PickerSize.small),
          child:
              AmharicDatePicker(value: '2024-11-06', size: PickerSize.medium),
        ),
        theme: ThemeData(extensions: const [
          AmharicDatePickerThemeData(
              calendarType: CalendarType.ethiopian,
              size: PickerSize.large,
              locale: EthLocale.en),
        ]),
      );
      // size: the widget's (medium) wins.
      expect(tester.getSize(pickerBox).width, 320);
      // calendarType: the inherited theme's (gregorian) beats the extension.
      // locale: only the extension sets it (English).
      expect(inputText(tester), contains('November'));
      expect(inputText(tester), contains('2024'));
    });

    testWidgets('nested themes: the nearer wins, unset options fall through',
        (tester) async {
      await pump(
        tester,
        const AmharicDatePickerTheme(
          data: AmharicDatePickerThemeData(
              size: PickerSize.small, locale: EthLocale.en),
          child: AmharicDatePickerTheme(
            data: AmharicDatePickerThemeData(size: PickerSize.large),
            child: AmharicDatePicker(value: tikimt27),
          ),
        ),
      );
      expect(tester.getSize(pickerBox).width, 360);
      expect(inputText(tester), contains('Tikimt'));
    });

    testWidgets('changing the theme at runtime converts the selection',
        (tester) async {
      final calendar = ValueNotifier(CalendarType.ethiopian);
      addTearDown(calendar.dispose);
      await pump(
        tester,
        ValueListenableBuilder<CalendarType>(
          valueListenable: calendar,
          builder: (context, c, _) => AmharicDatePickerTheme(
            data: AmharicDatePickerThemeData(calendarType: c),
            child: const AmharicDatePicker(value: tikimt27),
          ),
        ),
      );
      expect(inputText(tester), contains('2017'));
      calendar.value = CalendarType.gregorian;
      await tester.pumpAndSettle();
      expect(inputText(tester), contains('November'));
      expect(inputText(tester), contains('6'));
      expect(inputText(tester), contains('2024'));
    });

    testWidgets('the form field reads the theme too', (tester) async {
      Object? saved;
      final formKey = GlobalKey<FormState>();
      await pump(
        tester,
        Form(
          key: formKey,
          child: AmharicDatePickerFormField(
            initialValue: tikimt27,
            onSaved: (v) => saved = v,
          ),
        ),
        theme: ThemeData(extensions: const [
          AmharicDatePickerThemeData(
              valueType: PickerValueType.date,
              expand: true,
              showActions: false),
        ]),
      );
      expect(tester.getSize(pickerBox).width, 1000 - 32);
      await open(tester);
      await tester.tap(day(2017, 2, 28));
      await tester.pumpAndSettle();
      formKey.currentState!.save();
      expect(saved, DateTime(2024, 11, 7));
    });
  });

  group('matchAppTheme and styling hooks', () {
    final app = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6A1B9A)),
    );

    testWidgets('popup colors and buttons come from the app', (tester) async {
      await pump(
          tester, const AmharicDatePicker(value: tikimt27, matchAppTheme: true),
          theme: app);
      await open(tester);
      final box = tester.widget<Container>(popup).decoration! as BoxDecoration;
      expect(box.color, app.colorScheme.surface);
      expect(tester.widget(saveBtn), isA<FilledButton>());
      expect(tester.widget(cancelBtn), isA<OutlinedButton>());
      expect(tester.widget(todayBtn), isA<TextButton>());
      // The selected day is filled with colorScheme.primary.
      final selected = find.descendant(
          of: day(2017, 2, 27),
          matching: find.byWidgetPredicate((w) =>
              w is DecoratedBox &&
                  (w.decoration as BoxDecoration).color ==
                      app.colorScheme.primary ||
              w is Container &&
                  w.decoration is BoxDecoration &&
                  (w.decoration! as BoxDecoration).color ==
                      app.colorScheme.primary));
      expect(selected, findsWidgets);
      // Save still works.
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();
      expect(popup, findsNothing);
    });

    testWidgets('explicit button styles and popup decoration', (tester) async {
      final save = FilledButton.styleFrom(backgroundColor: Colors.red);
      final cancel = OutlinedButton.styleFrom(foregroundColor: Colors.green);
      final today = TextButton.styleFrom(foregroundColor: Colors.orange);
      await pump(
        tester,
        AmharicDatePicker(
          value: tikimt27,
          saveButtonStyle: save,
          cancelButtonStyle: cancel,
          todayButtonStyle: today,
          popupDecoration: BoxDecoration(
            color: Colors.yellow,
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      );
      await open(tester);
      expect(tester.widget<FilledButton>(saveBtn).style, save);
      expect(tester.widget<OutlinedButton>(cancelBtn).style, cancel);
      expect(tester.widget<TextButton>(todayBtn).style, today);
      final box = tester.widget<Container>(popup).decoration! as BoxDecoration;
      expect(box.color, Colors.yellow);
      expect(box.borderRadius, BorderRadius.circular(20));
      // Not set: kept from the theme.
      expect(box.border, isNotNull);
      expect(box.boxShadow, isNotEmpty);
    });

    testWidgets('default look is unchanged: built-in buttons', (tester) async {
      await pump(tester, const AmharicDatePicker(value: tikimt27));
      await open(tester);
      expect(find.descendant(of: popup, matching: find.byType(FilledButton)),
          findsNothing);
      final box = tester.widget<Container>(popup).decoration! as BoxDecoration;
      expect(box.color, const Color(0xFFFFFFFF));
    });
  });

  group('sizing', () {
    testWidgets('honours a tight parent width without expand', (tester) async {
      await pump(
          tester,
          const SizedBox(
              width: 450, child: AmharicDatePicker(value: tikimt27)));
      expect(tester.getSize(pickerBox).width, 450);
      await open(tester);
      expect(tester.getSize(popup).width, 320);
    });

    testWidgets('width and height params, built-in field', (tester) async {
      await pump(tester,
          const AmharicDatePicker(value: tikimt27, width: 240, height: 56));
      expect(tester.getSize(pickerBox), const Size(240, 56));
      // The text stays vertically centered.
      expect(tester.getCenter(input).dy,
          closeTo(tester.getCenter(pickerBox).dy, 1));
    });

    testWidgets('height with inputDecoration goes into its constraints',
        (tester) async {
      await pump(
          tester,
          const AmharicDatePicker(
              value: tikimt27,
              height: 60,
              inputDecoration: InputDecoration(border: OutlineInputBorder())));
      expect(tester.getSize(pickerBox).height, 60);
    });

    testWidgets('inputDecoration constraints and isDense are honoured',
        (tester) async {
      await pump(
          tester,
          const AmharicDatePicker(
              value: tikimt27,
              inputDecoration: InputDecoration(
                  border: OutlineInputBorder(),
                  constraints: BoxConstraints(maxWidth: 200))));
      expect(tester.getSize(pickerBox).width, 200);

      await pump(
          tester,
          const AmharicDatePicker(
              key: ValueKey('loose'),
              value: tikimt27,
              inputDecoration: InputDecoration(border: OutlineInputBorder())));
      final loose = tester.getSize(pickerBox).height;
      await pump(
          tester,
          const AmharicDatePicker(
              key: ValueKey('dense'),
              value: tikimt27,
              inputDecoration: InputDecoration(
                  border: OutlineInputBorder(), isDense: true)));
      expect(tester.getSize(pickerBox).height, lessThan(loose));
    });
  });

  group('prefixIcon and suffixIcon', () {
    for (final decorated in [false, true]) {
      testWidgets(decorated ? 'with inputDecoration' : 'built-in field',
          (tester) async {
        await pump(
          tester,
          AmharicDatePicker(
            value: tikimt27,
            clearable: true,
            prefixIcon: const Icon(Icons.event, key: ValueKey('pre')),
            suffixIcon: const Icon(Icons.info, key: ValueKey('suf')),
            inputDecoration: decorated ? const InputDecoration() : null,
          ),
        );
        final pre = tester.getRect(find.byKey(const ValueKey('pre')));
        final suf = tester.getRect(find.byKey(const ValueKey('suf')));
        final clear =
            tester.getRect(find.byKey(const ValueKey('eth-dp-clear')));
        final cal = tester.getRect(calendarBtn);
        final text = tester.getRect(find.byType(EditableText));
        expect(pre.right, lessThanOrEqualTo(text.left));
        expect(suf.left, greaterThanOrEqualTo(text.right - 1));
        expect(suf.right, lessThanOrEqualTo(clear.left + 0.5));
        expect(clear.right, lessThanOrEqualTo(cal.left + 0.5));
        // Tapping the prefix opens the calendar.
        await tester.tap(find.byKey(const ValueKey('pre')));
        await tester.pumpAndSettle();
        expect(popup, findsOneWidget);
      });
    }

    testWidgets('buttons can be hidden, the suffix stays', (tester) async {
      await pump(
        tester,
        const AmharicDatePicker(
          value: tikimt27,
          showCalendarIcon: false,
          suffixIcon: Icon(Icons.info, key: ValueKey('suf')),
        ),
      );
      expect(calendarBtn, findsNothing);
      expect(find.byKey(const ValueKey('suf')), findsOneWidget);
    });
  });

  group('scrolling', () {
    /// A page 400 × 800 with the picker [top] px down a long list.
    Future<ScrollController> scrollPage(WidgetTester tester, double top,
        {bool closeOnScrollAway = true,
        ValueChanged<Object?>? onChange}) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: ListView(
            controller: controller,
            children: [
              SizedBox(height: top),
              Align(
                alignment: Alignment.topLeft,
                child: AmharicDatePicker(
                  value: tikimt27,
                  closeOnScrollAway: closeOnScrollAway,
                  onChange: onChange,
                ),
              ),
              const SizedBox(height: 2000),
            ],
          ),
        ),
      ));
      return controller;
    }

    Future<void> scrollTo(
        WidgetTester tester, ScrollController c, double offset) async {
      c.jumpTo(offset);
      await tester.pumpAndSettle();
    }

    testWidgets('flips below / above the field as the page scrolls',
        (tester) async {
      final c = await scrollPage(tester, 560);
      await open(tester);
      // Not enough room below: above the field.
      expect(tester.getRect(popup).bottom,
          lessThanOrEqualTo(tester.getRect(pickerBox).top));
      // Scroll the field up near the top: now below it.
      await scrollTo(tester, c, 480);
      expect(popup, findsOneWidget);
      expect(tester.getRect(popup).top,
          greaterThanOrEqualTo(tester.getRect(pickerBox).bottom));
      // And back down: above again.
      await scrollTo(tester, c, 0);
      expect(tester.getRect(popup).bottom,
          lessThanOrEqualTo(tester.getRect(pickerBox).top));
      // Always fully on screen.
      expect(tester.getRect(popup).top, greaterThanOrEqualTo(0));
      expect(tester.getRect(popup).bottom, lessThanOrEqualTo(800));
    });

    testWidgets('stays above the on-screen keyboard', (tester) async {
      await scrollPage(tester, 200);
      await open(tester);
      tester.view.viewInsets = const FakeViewPadding(bottom: 400);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      expect(tester.getRect(popup).bottom, lessThanOrEqualTo(400));
    });

    testWidgets('closes, keeping the pick, when the field scrolls away',
        (tester) async {
      Object? emitted;
      final c = await scrollPage(tester, 100, onChange: (v) => emitted = v);
      await open(tester);
      await tester.tap(day(2017, 2, 3));
      await tester.pump();
      // Half of the field still shows: stays open.
      await scrollTo(tester, c, 100 + 10);
      expect(popup, findsOneWidget);
      // Mostly out of view: closes like a tap outside.
      await scrollTo(tester, c, 100 + 30);
      expect(popup, findsNothing);
      expect(emitted, const EthDateValue(2017, 2, 3));
    });

    testWidgets('closeOnScrollAway: false keeps it open', (tester) async {
      final c = await scrollPage(tester, 100, closeOnScrollAway: false);
      await open(tester);
      // The field is now mostly above the top of the screen.
      await scrollTo(tester, c, 100 + 30);
      expect(popup, findsOneWidget);
      expect(tester.getRect(popup).top, greaterThanOrEqualTo(0));
    });
  });
}
