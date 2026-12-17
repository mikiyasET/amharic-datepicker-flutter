import 'package:amharic_datepicker_utils/amharic_datepicker_utils.dart';
import 'package:flutter/material.dart';

import 'picker_types.dart';

/// App-wide defaults for every [AmharicDatePicker] below.
///
/// Every option a picker leaves `null` is looked up in this order:
/// the widget's own value → the nearest [AmharicDatePickerTheme] →
/// the [AmharicDatePickerThemeData] in `ThemeData.extensions` → the built-in
/// default. So an app can set its calendar, language, value type and field
/// look once:
///
/// ```dart
/// MaterialApp(
///   theme: ThemeData(extensions: const [
///     AmharicDatePickerThemeData(
///       valueType: PickerValueType.date,
///       matchAppTheme: true,
///       expand: true,
///       inputDecoration: InputDecoration(),
///     ),
///   ]),
///   builder: (context, child) => AmharicDatePickerTheme(
///     data: AmharicDatePickerThemeData(calendarType: CalendarType.ethiopian),
///     child: child!,
///   ),
/// )
/// ```
@immutable
class AmharicDatePickerThemeData
    extends ThemeExtension<AmharicDatePickerThemeData> {
  /// Creates a set of picker defaults. Leave an option `null` to not set it.
  const AmharicDatePickerThemeData({
    this.calendarType,
    this.outputFormat,
    this.showCalendarSwitch,
    this.locale,
    this.valueType,
    this.weekdayNames,
    this.weekStartsOn,
    this.hourCycle,
    this.useGeez,
    this.dualCalendar,
    this.allowManualInput,
    this.theme,
    this.matchAppTheme,
    this.primaryColor,
    this.customColors,
    this.size,
    this.expand,
    this.width,
    this.height,
    this.inputDecoration,
    this.inputStyle,
    this.iconColor,
    this.prefixIcon,
    this.showActions,
    this.showTodayButton,
    this.clearable,
    this.showCalendarIcon,
    this.popupDecoration,
    this.saveButtonStyle,
    this.cancelButtonStyle,
    this.todayButtonStyle,
    this.closeOnScrollAway,
  });

  /// See [AmharicDatePicker.calendarType].
  final CalendarType? calendarType;

  /// See [AmharicDatePicker.outputFormat].
  final CalendarType? outputFormat;

  /// See [AmharicDatePicker.showCalendarSwitch].
  final bool? showCalendarSwitch;

  /// See [AmharicDatePicker.locale].
  final EthLocale? locale;

  /// See [AmharicDatePicker.valueType].
  final PickerValueType? valueType;

  /// See [AmharicDatePicker.weekdayNames].
  final WeekdayNames? weekdayNames;

  /// See [AmharicDatePicker.weekStartsOn].
  final int? weekStartsOn;

  /// See [AmharicDatePicker.hourCycle].
  final HourCycle? hourCycle;

  /// See [AmharicDatePicker.useGeez].
  final bool? useGeez;

  /// See [AmharicDatePicker.dualCalendar].
  final bool? dualCalendar;

  /// See [AmharicDatePicker.allowManualInput].
  final bool? allowManualInput;

  /// See [AmharicDatePicker.theme].
  final PickerTheme? theme;

  /// See [AmharicDatePicker.matchAppTheme].
  final bool? matchAppTheme;

  /// See [AmharicDatePicker.primaryColor].
  final Color? primaryColor;

  /// See [AmharicDatePicker.customColors].
  final CustomColors? customColors;

  /// See [AmharicDatePicker.size].
  final PickerSize? size;

  /// See [AmharicDatePicker.expand].
  final bool? expand;

  /// See [AmharicDatePicker.width].
  final double? width;

  /// See [AmharicDatePicker.height].
  final double? height;

  /// See [AmharicDatePicker.inputDecoration].
  final InputDecoration? inputDecoration;

  /// See [AmharicDatePicker.inputStyle].
  final TextStyle? inputStyle;

  /// See [AmharicDatePicker.iconColor].
  final Color? iconColor;

  /// See [AmharicDatePicker.prefixIcon].
  final Widget? prefixIcon;

  /// See [AmharicDatePicker.showActions].
  final bool? showActions;

  /// See [AmharicDatePicker.showTodayButton].
  final bool? showTodayButton;

  /// See [AmharicDatePicker.clearable].
  final bool? clearable;

  /// See [AmharicDatePicker.showCalendarIcon].
  final bool? showCalendarIcon;

  /// See [AmharicDatePicker.popupDecoration].
  final BoxDecoration? popupDecoration;

  /// See [AmharicDatePicker.saveButtonStyle].
  final ButtonStyle? saveButtonStyle;

  /// See [AmharicDatePicker.cancelButtonStyle].
  final ButtonStyle? cancelButtonStyle;

  /// See [AmharicDatePicker.todayButtonStyle].
  final ButtonStyle? todayButtonStyle;

  /// See [AmharicDatePicker.closeOnScrollAway].
  final bool? closeOnScrollAway;

  /// The options of [other] that are set, over these.
  AmharicDatePickerThemeData merge(AmharicDatePickerThemeData? other) {
    if (other == null) return this;
    return AmharicDatePickerThemeData(
      calendarType: other.calendarType ?? calendarType,
      outputFormat: other.outputFormat ?? outputFormat,
      showCalendarSwitch: other.showCalendarSwitch ?? showCalendarSwitch,
      locale: other.locale ?? locale,
      valueType: other.valueType ?? valueType,
      weekdayNames: other.weekdayNames ?? weekdayNames,
      weekStartsOn: other.weekStartsOn ?? weekStartsOn,
      hourCycle: other.hourCycle ?? hourCycle,
      useGeez: other.useGeez ?? useGeez,
      dualCalendar: other.dualCalendar ?? dualCalendar,
      allowManualInput: other.allowManualInput ?? allowManualInput,
      theme: other.theme ?? theme,
      matchAppTheme: other.matchAppTheme ?? matchAppTheme,
      primaryColor: other.primaryColor ?? primaryColor,
      customColors: other.customColors ?? customColors,
      size: other.size ?? size,
      expand: other.expand ?? expand,
      width: other.width ?? width,
      height: other.height ?? height,
      inputDecoration: other.inputDecoration ?? inputDecoration,
      inputStyle: inputStyle?.merge(other.inputStyle) ?? other.inputStyle,
      iconColor: other.iconColor ?? iconColor,
      prefixIcon: other.prefixIcon ?? prefixIcon,
      showActions: other.showActions ?? showActions,
      showTodayButton: other.showTodayButton ?? showTodayButton,
      clearable: other.clearable ?? clearable,
      showCalendarIcon: other.showCalendarIcon ?? showCalendarIcon,
      popupDecoration: other.popupDecoration ?? popupDecoration,
      saveButtonStyle: saveButtonStyle?.merge(other.saveButtonStyle) ??
          other.saveButtonStyle,
      cancelButtonStyle: cancelButtonStyle?.merge(other.cancelButtonStyle) ??
          other.cancelButtonStyle,
      todayButtonStyle: todayButtonStyle?.merge(other.todayButtonStyle) ??
          other.todayButtonStyle,
      closeOnScrollAway: other.closeOnScrollAway ?? closeOnScrollAway,
    );
  }

  @override
  AmharicDatePickerThemeData copyWith({
    CalendarType? calendarType,
    CalendarType? outputFormat,
    bool? showCalendarSwitch,
    EthLocale? locale,
    PickerValueType? valueType,
    WeekdayNames? weekdayNames,
    int? weekStartsOn,
    HourCycle? hourCycle,
    bool? useGeez,
    bool? dualCalendar,
    bool? allowManualInput,
    PickerTheme? theme,
    bool? matchAppTheme,
    Color? primaryColor,
    CustomColors? customColors,
    PickerSize? size,
    bool? expand,
    double? width,
    double? height,
    InputDecoration? inputDecoration,
    TextStyle? inputStyle,
    Color? iconColor,
    Widget? prefixIcon,
    bool? showActions,
    bool? showTodayButton,
    bool? clearable,
    bool? showCalendarIcon,
    BoxDecoration? popupDecoration,
    ButtonStyle? saveButtonStyle,
    ButtonStyle? cancelButtonStyle,
    ButtonStyle? todayButtonStyle,
    bool? closeOnScrollAway,
  }) =>
      AmharicDatePickerThemeData(
        calendarType: calendarType ?? this.calendarType,
        outputFormat: outputFormat ?? this.outputFormat,
        showCalendarSwitch: showCalendarSwitch ?? this.showCalendarSwitch,
        locale: locale ?? this.locale,
        valueType: valueType ?? this.valueType,
        weekdayNames: weekdayNames ?? this.weekdayNames,
        weekStartsOn: weekStartsOn ?? this.weekStartsOn,
        hourCycle: hourCycle ?? this.hourCycle,
        useGeez: useGeez ?? this.useGeez,
        dualCalendar: dualCalendar ?? this.dualCalendar,
        allowManualInput: allowManualInput ?? this.allowManualInput,
        theme: theme ?? this.theme,
        matchAppTheme: matchAppTheme ?? this.matchAppTheme,
        primaryColor: primaryColor ?? this.primaryColor,
        customColors: customColors ?? this.customColors,
        size: size ?? this.size,
        expand: expand ?? this.expand,
        width: width ?? this.width,
        height: height ?? this.height,
        inputDecoration: inputDecoration ?? this.inputDecoration,
        inputStyle: inputStyle ?? this.inputStyle,
        iconColor: iconColor ?? this.iconColor,
        prefixIcon: prefixIcon ?? this.prefixIcon,
        showActions: showActions ?? this.showActions,
        showTodayButton: showTodayButton ?? this.showTodayButton,
        clearable: clearable ?? this.clearable,
        showCalendarIcon: showCalendarIcon ?? this.showCalendarIcon,
        popupDecoration: popupDecoration ?? this.popupDecoration,
        saveButtonStyle: saveButtonStyle ?? this.saveButtonStyle,
        cancelButtonStyle: cancelButtonStyle ?? this.cancelButtonStyle,
        todayButtonStyle: todayButtonStyle ?? this.todayButtonStyle,
        closeOnScrollAway: closeOnScrollAway ?? this.closeOnScrollAway,
      );

  /// Colors and sizes jump halfway: the options are mostly choices, not
  /// values that can be blended.
  @override
  AmharicDatePickerThemeData lerp(
      covariant AmharicDatePickerThemeData? other, double t) {
    if (other == null) return this;
    return t < 0.5 ? this : other;
  }
}

/// Overrides the app's [AmharicDatePickerThemeData] for the pickers below it.
///
/// Its options that are set win over the `ThemeData.extensions` entry;
/// options a picker sets itself win over both. A good place is
/// `MaterialApp.builder`, for values that come from app state (for example
/// the language the user picked).
class AmharicDatePickerTheme extends InheritedTheme {
  /// Applies [data] to the pickers in [child].
  const AmharicDatePickerTheme({
    super.key,
    required this.data,
    required super.child,
  });

  /// The defaults for the pickers below.
  final AmharicDatePickerThemeData data;

  /// The merged defaults for a picker at [context]: the `ThemeData`
  /// extension, then every [AmharicDatePickerTheme] above it, the nearest
  /// last.
  static AmharicDatePickerThemeData of(BuildContext context) {
    final fromTheme =
        Theme.of(context).extension<AmharicDatePickerThemeData>() ??
            const AmharicDatePickerThemeData();
    final inherited =
        context.dependOnInheritedWidgetOfExactType<AmharicDatePickerTheme>();
    if (inherited == null) return fromTheme;
    return fromTheme.merge(inherited._merged(context));
  }

  /// This theme's data over any [AmharicDatePickerTheme]s further up.
  AmharicDatePickerThemeData _merged(BuildContext context) {
    AmharicDatePickerThemeData? outer;
    context.visitAncestorElements((e) {
      if (e.widget is AmharicDatePickerTheme && e.widget != this) {
        outer = (e.widget as AmharicDatePickerTheme)._merged(e);
        return false;
      }
      return true;
    });
    return (outer ?? const AmharicDatePickerThemeData()).merge(data);
  }

  @override
  Widget wrap(BuildContext context, Widget child) =>
      AmharicDatePickerTheme(data: data, child: child);

  @override
  bool updateShouldNotify(AmharicDatePickerTheme oldWidget) =>
      data != oldWidget.data;
}
