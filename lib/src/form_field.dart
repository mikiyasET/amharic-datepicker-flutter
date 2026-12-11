import 'package:amharic_datepicker_utils/amharic_datepicker_utils.dart';
import 'package:flutter/widgets.dart';

import 'amharic_date_picker.dart';
import 'picker_types.dart';

/// An [AmharicDatePicker] inside a [FormField], for use in a [Form].
///
/// The field's value is what the picker emits (see
/// [AmharicDatePicker.onChange]): a single value, or `[start, end]` with
/// [selectsRange]. It starts empty unless [initialValue] is given, and works
/// with `validator`, `onSaved`, `autovalidateMode` and `Form.reset()`.
class AmharicDatePickerFormField extends FormField<Object?> {
  /// Creates a date picker form field. The picker options are the same as
  /// [AmharicDatePicker]'s.
  AmharicDatePickerFormField({
    super.key,
    super.initialValue,
    super.onSaved,
    super.validator,
    super.autovalidateMode,
    super.restorationId,
    super.enabled = true,
    ValueChanged<Object?>? onChange,
    bool showTime = false,
    bool showActions = true,
    CalendarType calendarType = CalendarType.ethiopian,
    CalendarType? outputFormat,
    PickerTheme theme = PickerTheme.light,
    Color? primaryColor,
    CustomColors? customColors,
    bool selectsRange = false,
    PickerSize size = PickerSize.medium,
    String? placeholder,
    bool allowManualInput = false,
    bool clearable = false,
    bool showTodayButton = true,
    bool showCalendarIcon = true,
    Object? minDate,
    Object? maxDate,
    bool useGeez = false,
    bool readOnly = false,
    FocusNode? focusNode,
    VoidCallback? onFocus,
    VoidCallback? onBlur,
    bool dualCalendar = false,
    EthLocale? locale,
    WeekdayNames weekdayNames = WeekdayNames.english,
    PickerLabels? labels,
    PickerValueType valueType = PickerValueType.object,
    int weekStartsOn = 0,
    HourCycle hourCycle = HourCycle.h12,
    String? semanticLabel,
  }) : super(
          builder: (field) {
            final v = field.value;
            final range = v is List ? v : const [null, null];
            return AmharicDatePicker(
              value: selectsRange ? AmharicDatePicker.unset : v,
              startDate: selectsRange
                  ? (range.isNotEmpty ? range[0] : null)
                  : AmharicDatePicker.unset,
              endDate: selectsRange
                  ? (range.length > 1 ? range[1] : null)
                  : AmharicDatePicker.unset,
              onChange: (value) {
                field.didChange(value);
                onChange?.call(value);
              },
              showTime: showTime,
              showActions: showActions,
              calendarType: calendarType,
              outputFormat: outputFormat,
              theme: theme,
              primaryColor: primaryColor,
              customColors: customColors,
              selectsRange: selectsRange,
              size: size,
              placeholder: placeholder,
              allowManualInput: allowManualInput,
              clearable: clearable,
              showTodayButton: showTodayButton,
              showCalendarIcon: showCalendarIcon,
              minDate: minDate,
              maxDate: maxDate,
              useGeez: useGeez,
              disabled: !field.widget.enabled,
              readOnly: readOnly,
              focusNode: focusNode,
              onFocus: onFocus,
              onBlur: onBlur,
              dualCalendar: dualCalendar,
              locale: locale,
              weekdayNames: weekdayNames,
              labels: labels,
              valueType: valueType,
              weekStartsOn: weekStartsOn,
              hourCycle: hourCycle,
              errorText: field.errorText,
              semanticLabel: semanticLabel,
            );
          },
        );
}
