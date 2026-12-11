import 'package:amharic_datepicker_utils/amharic_datepicker_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';

import 'picker_logic.dart';
import 'picker_style.dart';
import 'picker_types.dart';

class _Unset {
  const _Unset();
}

enum _ViewState { date, month, year }

enum _Target { single, start, end }

/// An Ethiopian / Gregorian date (and time, and range) picker: a text field
/// that opens a calendar popup.
///
/// The Flutter version of the React `<AmharicDatePicker>` from the
/// `amharic-datepicker` npm package, with the same options.
///
/// ```dart
/// AmharicDatePicker(
///   value: date,
///   onChange: (v) => setState(() => date = v as EthDateValue?),
///   showTime: true,
/// )
/// ```
///
/// Leave [value] out to let the picker keep its own state, starting on today.
/// Pass `null` for an empty picker. [onChange] is called on Save, on a tap
/// outside the popup, on Clear, and when a typed date is committed. Range mode
/// ([selectsRange]) emits a two-element list `[start, end]`.
class AmharicDatePicker extends StatefulWidget {
  /// Creates a date picker.
  const AmharicDatePicker({
    super.key,
    this.value = unset,
    this.startDate = unset,
    this.endDate = unset,
    this.onChange,
    this.showTime = false,
    this.showActions = true,
    this.calendarType = CalendarType.ethiopian,
    this.outputFormat,
    this.theme = PickerTheme.light,
    this.primaryColor,
    this.customColors,
    this.selectsRange = false,
    this.size = PickerSize.medium,
    this.placeholder,
    this.allowManualInput = false,
    this.clearable = false,
    this.showTodayButton = true,
    this.showCalendarIcon = true,
    this.minDate,
    this.maxDate,
    this.useGeez = false,
    this.disabled = false,
    this.readOnly = false,
    this.focusNode,
    this.autofocus = false,
    this.onFocus,
    this.onBlur,
    this.dualCalendar = false,
    this.locale,
    this.weekdayNames = WeekdayNames.english,
    this.labels,
    this.valueType = PickerValueType.object,
    this.weekStartsOn = 0,
    this.hourCycle = HourCycle.h12,
    this.errorText,
    this.semanticLabel,
  }) : assert(weekStartsOn >= 0 && weekStartsOn <= 6,
            'weekStartsOn must be 0 (Sunday) … 6 (Saturday)');

  /// Default of [value], [startDate] and [endDate]: "not given".
  static const Object unset = _Unset();

  /// The selected date: an [EthDateValue], [EthDate], [GregDate], [DateTime],
  /// a string, or `null` (empty). Leave it out ([unset]) to let the picker
  /// manage its own state, starting on today.
  final Object? value;

  /// Start of the range (with [selectsRange]). Same types as [value].
  final Object? startDate;

  /// End of the range (with [selectsRange]). Same types as [value].
  final Object? endDate;

  /// Called with the new value: an [EthDateValue], a [DateTime] or an ISO
  /// string depending on [valueType]; `[start, end]` in range mode; `null`
  /// (or `[null, null]`) when cleared.
  final ValueChanged<Object?>? onChange;

  /// Adds hour : minute : period selectors.
  final bool showTime;

  /// Shows the Cancel / Save bar (default `true`). Without it, and without
  /// [showTime], tapping a day commits at once.
  final bool showActions;

  /// The calendar shown. When it changes, the held selection is converted so
  /// the same day stays selected.
  final CalendarType calendarType;

  /// The calendar [onChange] emits and [value] is read in, whatever
  /// [calendarType] shows. Without it, values are in the calendar shown.
  final CalendarType? outputFormat;

  /// Light or dark colors.
  final PickerTheme theme;

  /// Color of selections and accents.
  final Color? primaryColor;

  /// Per-color overrides.
  final CustomColors? customColors;

  /// Selects a start and an end date.
  final bool selectsRange;

  /// Size of the input and popup.
  final PickerSize size;

  /// Placeholder of the empty input.
  final String? placeholder;

  /// Allows typing a date, read on Enter or when the field loses focus.
  /// Off by default: the field then only opens the calendar and never shows
  /// a keyboard. On a phone, with this on, the first tap opens the calendar
  /// and a second tap on the field brings up the keyboard.
  final bool allowManualInput;

  /// Shows a clear (×) button while a date is selected.
  final bool clearable;

  /// Shows the ዛሬ / Today button.
  final bool showTodayButton;

  /// Shows the calendar button in the input.
  final bool showCalendarIcon;

  /// Earliest selectable date. Same types as [value].
  final Object? minDate;

  /// Latest selectable date. Same types as [value].
  final Object? maxDate;

  /// Ethiopian day numbers in Ge'ez numerals (፩, ፪, ፫ …).
  final bool useGeez;

  /// Disables all interaction.
  final bool disabled;

  /// Prevents typing; the popup still opens.
  final bool readOnly;

  /// Focus node of the text field.
  final FocusNode? focusNode;

  /// Focuses the text field on first build.
  final bool autofocus;

  /// Called when the text field gains focus.
  final VoidCallback? onFocus;

  /// Called when the text field loses focus.
  final VoidCallback? onBlur;

  /// Also shows each day's date in the other calendar, plus a preview line.
  final bool dualCalendar;

  /// Language of names, buttons and tooltips. Default: Amharic for the
  /// Ethiopian calendar, English for Gregorian. Gregorian month names always
  /// stay in English.
  final EthLocale? locale;

  /// With an English locale: Sun, Mon … or Ehu, Seg ….
  final WeekdayNames weekdayNames;

  /// Overrides for any single text.
  final PickerLabels? labels;

  /// What [onChange] emits. The date props accept the same type.
  final PickerValueType valueType;

  /// First column of the grid: 0 = Sunday … 6 = Saturday.
  final int weekStartsOn;

  /// Gregorian time selector: 12-hour with AM/PM, or 24-hour.
  final HourCycle hourCycle;

  /// Error text shown under the input (used by [AmharicDatePickerFormField]).
  final String? errorText;

  /// Semantic label of the text field (the equivalent of an HTML `name`/label).
  final String? semanticLabel;

  @override
  State<AmharicDatePicker> createState() => _AmharicDatePickerState();
}

class _AmharicDatePickerState extends State<AmharicDatePicker> {
  final _overlay = OverlayPortalController();
  final _link = LayerLink();
  final _fieldKey = GlobalKey();
  final _popupKey = GlobalKey();
  final _controller = TextEditingController();
  FocusNode? _ownFocusNode;
  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  bool _isOpen = false;
  bool _popupAbove = false;

  /// Horizontal shift that keeps the popup inside the screen.
  double _popupShift = 0;

  /// Vertical shift that keeps the popup inside the screen when it fits
  /// neither below nor above the field (a short phone screen).
  double _popupShiftY = 0;

  /// False from opening until the first vertical fit has run. The popup is
  /// painted invisibly until then, so it never shows for a frame at its
  /// unadjusted position before jumping into place.
  bool _popupPlaced = false;

  /// On touch platforms the field stays read-only (no keyboard) until the
  /// user taps it again while the calendar is open, so the first tap never
  /// flashes the keyboard. Reset when the field loses focus.
  bool _keyboardAllowed = false;

  bool get _isTouchPlatform =>
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.fuchsia;
  bool _typing = false;
  bool _focused = false;

  EthDateValue? _currentDate;
  EthDateValue? _tempDate;
  EthDateValue? _currentStart;
  EthDateValue? _currentEnd;
  EthDateValue? _tempStart;
  EthDateValue? _tempEnd;
  EthDateValue? _hoverDate;
  EthDateValue? _peekDate;
  late EthDateValue _viewDate;
  _ViewState _viewState = _ViewState.date;
  late int _yearRangeStart;

  late PickerLogic _logic;

  /// Shapes of the current theme; set at the start of every build.
  PickerLook _look = const PickerLook();

  bool get _isGreg => widget.calendarType == CalendarType.gregorian;

  PickerLogic _makeLogic() => PickerLogic(
        isGreg: _isGreg,
        showTime: widget.showTime,
        outputFormat: widget.outputFormat,
        valueType: widget.valueType,
        locale: widget.locale,
        weekdayNames: widget.weekdayNames,
        labels: widget.labels,
        hourCycle: widget.hourCycle,
      );

  EthDateValue? _norm(Object? v) =>
      v is _Unset ? null : _logic.normalizeProp(v);

  EthDateValue get _today => _logic.todayValue();

  EthDateValue get _initialDate => _norm(widget.value) ?? _today;

  EthDateValue? get _minDate => _norm(widget.minDate);
  EthDateValue? get _maxDate => _norm(widget.maxDate);

  bool _isDateDisabled(EthDate d) {
    final min = _minDate, max = _maxDate;
    if (min != null && compareEthDates(d, min) < 0) return true;
    if (max != null && compareEthDates(d, max) > 0) return true;
    return false;
  }

  static int _decade(int year) => (year - year % 12);

  @override
  void initState() {
    super.initState();
    _logic = _makeLogic();
    final initial = _initialDate;
    _currentDate = widget.value is _Unset ? initial : _norm(widget.value);
    _tempDate = _currentDate ?? initial;
    _currentStart = _norm(widget.startDate);
    _currentEnd = _norm(widget.endDate);
    _tempStart = _currentStart;
    _tempEnd = _currentEnd;
    _viewDate = _currentStart ?? _currentDate ?? initial;
    _yearRangeStart = _decade((_currentDate ?? initial).year);
    _controller.text = _formattedDisplay();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(AmharicDatePicker old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownFocusNode)?.removeListener(_onFocusChange);
      _focusNode.addListener(_onFocusChange);
    }
    _logic = _makeLogic();

    // calendarType changed: convert the held selection so the same real-world
    // day stays selected. Re-reading `value` instead would be wrong for a plain
    // {year, month, day}, which carries no hint of its calendar.
    if (old.calendarType != widget.calendarType) {
      EthDateValue? convert(EthDateValue? d) =>
          d == null ? null : _logic.convertFromOther(d);
      _currentDate = convert(_currentDate);
      _tempDate = convert(_tempDate);
      _currentStart = convert(_currentStart);
      _currentEnd = convert(_currentEnd);
      _tempStart = convert(_tempStart);
      _tempEnd = convert(_tempEnd);
      _viewDate = convert(_viewDate) ?? _viewDate;
      _hoverDate = null;
      _peekDate = null;
      _viewState = _ViewState.date;
    }

    if (widget.value is! _Unset && widget.value != old.value) {
      final norm = _norm(widget.value);
      _currentDate = norm;
      if (norm != null) {
        _tempDate = norm;
        _viewDate = norm;
      }
    }
    if (widget.startDate is! _Unset && widget.startDate != old.startDate) {
      final norm = _norm(widget.startDate);
      _currentStart = norm;
      _tempStart = norm;
      if (norm != null) _viewDate = norm;
    }
    if (widget.endDate is! _Unset && widget.endDate != old.endDate) {
      final norm = _norm(widget.endDate);
      _currentEnd = norm;
      _tempEnd = norm;
    }
    if (widget.disabled && _isOpen) _close();
    _syncInput();
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _ownFocusNode?.dispose();
    _controller.dispose();
    super.dispose();
  }

  // ── Display text ───────────────────────────────────────────────────

  String _formattedDisplay() => widget.selectsRange
      ? _logic.formatRange(_currentStart, _currentEnd)
      : _logic.formatSingle(_currentDate);

  void _syncInput() {
    if (_typing) return;
    final text = _formattedDisplay();
    if (_controller.text != text) _controller.text = text;
  }

  void _setInput(String text) {
    if (_controller.text != text) _controller.text = text;
  }

  /// setState, then refresh the input text unless the user is typing.
  void _update(VoidCallback fn) {
    setState(fn);
    _syncInput();
  }

  void _emit(Object? v) => widget.onChange?.call(v);

  // ── Open / close ───────────────────────────────────────────────────

  void _open() {
    _isOpen = true;
    _overlay.show();
  }

  void _close() {
    // On a touch device the field was read-only (no keyboard) while the popup
    // was open; making it editable again while focused would pop the keyboard
    // up, so let go of the focus instead.
    if (_isOpen &&
        _isTouchPlatform &&
        !_keyboardAllowed &&
        _focusNode.hasFocus) {
      _focusNode.unfocus();
    }
    _isOpen = false;
    _peekDate = null;
    _hoverDate = null;
    if (_overlay.isShowing) _overlay.hide();
  }

  void _togglePopup() {
    if (widget.disabled) return;
    if (!_isOpen) {
      final box = _fieldKey.currentContext?.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize) {
        final origin = box.localToGlobal(Offset.zero);
        final top = origin.dy;
        final bottom = top + box.size.height;
        final screen = MediaQuery.sizeOf(context);
        final spaceBelow = screen.height - bottom;
        _popupAbove = spaceBelow < 380 && top > spaceBelow;
        final popupWidth = PickerMetrics.of(widget.size).width;
        const margin = 8.0;
        final overflow = origin.dx + popupWidth - (screen.width - margin);
        _popupShift = overflow > 0
            ? -(overflow < origin.dx - margin ? overflow : origin.dx - margin)
            : 0;
        if (_popupShift > 0) _popupShift = 0;
        _popupShiftY = 0;
      }
      _popupPlaced = false;
      _keyboardAllowed = false;
      final target = widget.selectsRange
          ? (_currentStart ?? _currentDate ?? _initialDate)
          : (_currentDate ?? _initialDate);
      _update(() {
        if (widget.selectsRange) {
          _tempStart = _currentStart;
          _tempEnd = _currentEnd;
        } else {
          _tempDate = _currentDate;
        }
        _viewDate = target;
        _yearRangeStart = _decade(target.year);
        _viewState = _ViewState.date;
        _open();
      });
    } else {
      _update(_close);
    }
  }

  // ── Commit / cancel / clear ────────────────────────────────────────

  /// The time selectors show 12 : 00 : first period for a date with no time
  /// yet. Saving commits what they show instead of dropping the time.
  EthDateValue? _withShownTime(EthDateValue? d) {
    if (d == null || !widget.showTime || (d.hour ?? 0) != 0) return d;
    return EthDateValue(d.year, d.month, d.day,
        hour: 12, minute: d.minute ?? 0, ampm: d.ampm ?? _logic.activeAMPMs[0]);
  }

  void _handleSave() {
    if (widget.selectsRange) {
      final start = _withShownTime(_tempStart);
      final end = _withShownTime(_tempEnd);
      _update(() {
        _currentStart = start;
        _currentEnd = end;
        _close();
      });
      _emit([_logic.formatOutput(start), _logic.formatOutput(end)]);
    } else {
      final d = _withShownTime(_tempDate);
      _update(() {
        _currentDate = d;
        _close();
      });
      _emit(_logic.formatOutput(d));
    }
  }

  void _handleCancel() {
    _typing = false;
    setState(() {
      if (widget.selectsRange) {
        _tempStart = _currentStart;
        _tempEnd = _currentEnd;
        if (_currentStart != null) _viewDate = _currentStart!;
      } else {
        _tempDate = _currentDate;
        if (_currentDate != null) _viewDate = _currentDate!;
      }
      _close();
    });
    _setInput(_formattedDisplay());
  }

  void _handleClear() {
    if (widget.disabled) return;
    _typing = false;
    setState(() {
      if (widget.selectsRange) {
        _currentStart = _currentEnd = _tempStart = _tempEnd = null;
      } else {
        _currentDate = _tempDate = null;
      }
      _close();
    });
    _setInput('');
    _emit(widget.selectsRange ? const [null, null] : null);
  }

  void _handleJumpToToday() {
    if (widget.disabled) return;
    final today = _today;
    if (_isDateDisabled(today)) return;
    final commit = !widget.showActions && !widget.showTime;
    _update(() {
      _viewDate = today;
      _yearRangeStart = _decade(today.year);
      _viewState = _ViewState.date;
      if (widget.selectsRange) {
        _tempStart = today;
        _tempEnd = null;
        if (commit) {
          _currentStart = today;
          _currentEnd = null;
        }
      } else {
        _tempDate = today;
        if (commit) {
          _currentDate = today;
          _close();
        }
      }
    });
    if (commit) {
      _emit(widget.selectsRange
          ? [_logic.formatOutput(today), null]
          : _logic.formatOutput(today));
    }
  }

  // ── Navigation ─────────────────────────────────────────────────────

  void _handlePrevious() {
    _update(() {
      switch (_viewState) {
        case _ViewState.date:
          var m = _viewDate.month - 1, y = _viewDate.year;
          if (m < 1) {
            m = _logic.monthsInYear;
            y -= 1;
          }
          _viewDate = _viewDate.copyWith(year: y, month: m);
        case _ViewState.month:
          _viewDate = _viewDate.copyWith(year: _viewDate.year - 1);
        case _ViewState.year:
          _yearRangeStart -= 12;
      }
    });
  }

  void _handleNext() {
    _update(() {
      switch (_viewState) {
        case _ViewState.date:
          var m = _viewDate.month + 1, y = _viewDate.year;
          if (m > _logic.monthsInYear) {
            m = 1;
            y += 1;
          }
          _viewDate = _viewDate.copyWith(year: y, month: m);
        case _ViewState.month:
          _viewDate = _viewDate.copyWith(year: _viewDate.year + 1);
        case _ViewState.year:
          _yearRangeStart += 12;
      }
    });
  }

  // ── Selection ──────────────────────────────────────────────────────

  void _handleDateSelect(int day) {
    final base = widget.selectsRange
        ? (_tempStart ?? _tempDate ?? _initialDate)
        : (_tempDate ?? _initialDate);
    final newDate =
        base.copyWith(year: _viewDate.year, month: _viewDate.month, day: day);
    if (_isDateDisabled(newDate)) return;
    final commit = !widget.showActions && !widget.showTime;

    if (widget.selectsRange) {
      final start = _tempStart;
      if (start == null ||
          _tempEnd != null ||
          compareEthDates(newDate, start) < 0) {
        _update(() {
          _tempStart = newDate;
          _tempEnd = null;
        });
        if (commit) _emit([_logic.formatOutput(newDate), null]);
      } else {
        _update(() {
          _tempEnd = newDate;
          _hoverDate = null;
          if (commit) {
            _currentStart = start;
            _currentEnd = newDate;
            _close();
          }
        });
        if (commit) {
          _emit([_logic.formatOutput(start), _logic.formatOutput(newDate)]);
        }
      }
    } else {
      _update(() {
        _tempDate = newDate;
        if (commit) {
          _currentDate = newDate;
          _close();
        }
      });
      if (commit) _emit(_logic.formatOutput(newDate));
    }
  }

  void _handleTimeChange(_Target target,
      {int? hour, int? minute, String? ampm}) {
    // The selectors show 12 : 00 : first period when a date has no time yet.
    // Fill those defaults in, otherwise changing only the minute drops the time.
    EthDateValue withTime(EthDateValue d) => EthDateValue(
          d.year,
          d.month,
          d.day,
          hour: hour ?? ((d.hour ?? 0) == 0 ? 12 : d.hour),
          minute: minute ?? d.minute ?? 0,
          ampm: ampm ?? d.ampm ?? _logic.activeAMPMs[0],
        );
    _update(() {
      switch (target) {
        case _Target.start:
          if (_tempStart != null) _tempStart = withTime(_tempStart!);
        case _Target.end:
          if (_tempEnd != null) _tempEnd = withTime(_tempEnd!);
        case _Target.single:
          _tempDate = withTime(_tempDate ?? _initialDate);
      }
    });
  }

  // ── Typed input ────────────────────────────────────────────────────

  bool get _canType =>
      widget.allowManualInput && !widget.readOnly && !widget.disabled;

  /// Whether the text field takes typing right now. On a touch device it is
  /// read-only until a second tap, so the tap that opens the calendar does
  /// not open the keyboard for a moment first.
  bool get _editable => _canType && (!_isTouchPlatform || _keyboardAllowed);

  void _commitManualInput(String raw) {
    _typing = false;
    final trimmed = raw.trim();

    if (trimmed.isEmpty) {
      if (widget.clearable) {
        _handleClear();
      } else {
        _setInput(_formattedDisplay());
      }
      return;
    }

    if (widget.selectsRange) {
      // Split on the arrow, or on a dash surrounded by spaces, so dashes inside
      // ISO dates ("2017-01-01 - 2017-01-05") are not separators.
      final parts = trimmed
          .split(RegExp(r'\s*→\s*|\s+[-–—]\s+'))
          .map((p) => p.trim())
          .toList();
      if (parts.length == 2) {
        final p1 = _logic.normalizeDate(parts[0]);
        final p2 = _logic.normalizeDate(parts[1]);
        if (p1 != null &&
            p2 != null &&
            !_isDateDisabled(p1) &&
            !_isDateDisabled(p2)) {
          final (start, end) =
              compareEthDates(p1, p2) <= 0 ? (p1, p2) : (p2, p1);
          setState(() {
            _currentStart = _tempStart = start;
            _currentEnd = _tempEnd = end;
            _viewDate = start;
          });
          _setInput(_logic.formatRange(start, end));
          _emit([_logic.formatOutput(start), _logic.formatOutput(end)]);
          return;
        }
      }
      _setInput(_formattedDisplay());
      return;
    }

    var parsed = _logic.normalizeDate(trimmed);
    if (parsed != null && !_isDateDisabled(parsed)) {
      final cur = _currentDate;
      if (widget.showTime && (cur?.hour ?? 0) != 0 && (parsed.hour ?? 0) == 0) {
        parsed = EthDateValue(parsed.year, parsed.month, parsed.day,
            hour: cur!.hour, minute: cur.minute, ampm: cur.ampm);
      }
      final p = parsed;
      setState(() {
        _currentDate = _tempDate = p;
        _viewDate = p;
      });
      _setInput(_logic.formatSingle(p));
      _emit(_logic.formatOutput(p));
    } else {
      _setInput(_formattedDisplay());
    }
  }

  void _onFocusChange() {
    final has = _focusNode.hasFocus;
    if (has == _focused) return;
    setState(() {
      _focused = has;
      if (!has) _keyboardAllowed = false;
    });
    if (has) {
      widget.onFocus?.call();
    } else {
      // Only re-parse when the user actually typed.
      if (_canType && _typing) _commitManualInput(_controller.text);
      widget.onBlur?.call();
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      if (_isOpen || _typing) {
        _handleCancel();
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  void _onSubmitted(String value) {
    if (_canType && _typing) _commitManualInput(value);
    if (_isOpen) setState(_close);
  }

  // ── Click outside ──────────────────────────────────────────────────

  bool _hitInside(GlobalKey key, Offset global) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || !box.attached) return false;
    final local = box.globalToLocal(global);
    return (Offset.zero & box.size).contains(local);
  }

  /// A pointer that went down outside the popup and the field. It closes
  /// the popup only if it comes up as a tap; if it moves further than a tap
  /// can (the user is scrolling the page), the popup stays open.
  int? _outsidePointer;
  Offset _outsideDownAt = Offset.zero;

  void _onPointerDownAnywhere(PointerDownEvent e) {
    _outsidePointer = null;
    if (!_isOpen) return;
    if (_hitInside(_popupKey, e.position) ||
        _hitInside(_fieldKey, e.position)) {
      return;
    }
    _outsidePointer = e.pointer;
    _outsideDownAt = e.position;
  }

  void _onPointerMoveAnywhere(PointerMoveEvent e) {
    if (e.pointer != _outsidePointer) return;
    final slop =
        e.kind == PointerDeviceKind.mouse ? kPrecisePointerHitSlop : kTouchSlop;
    if ((e.position - _outsideDownAt).distance > slop) _outsidePointer = null;
  }

  void _onPointerUpAnywhere(PointerUpEvent e) {
    if (e.pointer != _outsidePointer) return;
    _outsidePointer = null;
    if (_isOpen) _handleSave();
  }

  // ── Build ──────────────────────────────────────────────────────────

  bool get _hasValue => widget.selectsRange
      ? (_currentStart != null || _currentEnd != null)
      : _currentDate != null;

  @override
  Widget build(BuildContext context) {
    final palette = PickerPalette.resolve(
        theme: widget.theme,
        primaryColor: widget.primaryColor,
        custom: widget.customColors);
    final metrics = PickerMetrics.of(widget.size);
    final text = _logic.text;
    _look = PickerLook.of(widget.theme);

    final field = _themedText(_buildField(palette, metrics, text));

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: metrics.width),
      child: Opacity(
        opacity: widget.disabled ? 0.6 : 1,
        child: OverlayPortal(
          controller: _overlay,
          overlayChildBuilder: (context) =>
              _themedText(_buildOverlay(palette, metrics, text)),
          child: CompositedTransformTarget(link: _link, child: field),
        ),
      ),
    );
  }

  /// Applies the theme's typeface, if it has one.
  Widget _themedText(Widget child) => _look.fontFamily == null
      ? child
      : DefaultTextStyle.merge(
          style: TextStyle(
              fontFamily: _look.fontFamily,
              fontFamilyFallback: _look.fontFamilyFallback),
          child: child,
        );

  Widget _buildField(PickerPalette p, PickerMetrics m, ResolvedText text) {
    final borderColor = widget.errorText != null
        ? const Color(0xFFEF4444)
        : (_focused ? p.inputFocusBorder : p.inputBorder);
    final textStyle = TextStyle(
      fontFamily: _look.fontFamily,
      fontFamilyFallback: _look.fontFamilyFallback,
      fontSize: m.inputFont,
      color: widget.disabled ? p.inputDisabledText : p.text,
      height: 1.5,
    );
    final field = Container(
      key: _fieldKey,
      decoration: BoxDecoration(
        color: widget.disabled ? p.inputDisabledBg : p.inputBg,
        borderRadius: BorderRadius.circular(_look.inputRadius),
        border: Border.all(color: borderColor, width: _look.inputBorderWidth),
        boxShadow: _focused && !widget.disabled ? p.inputFocusShadow : null,
      ),
      padding:
          EdgeInsets.only(left: _look.inputRadius > 100 ? 18 : 13, right: 6),
      child: Row(
        children: [
          Expanded(
            child: Focus(
              onKeyEvent: _onKey,
              skipTraversal: true,
              canRequestFocus: false,
              child: Semantics(
                label: widget.semanticLabel,
                textField: true,
                child: TextField(
                  key: const ValueKey('eth-dp-input'),
                  controller: _controller,
                  focusNode: _focusNode,
                  autofocus: widget.autofocus,
                  enabled: !widget.disabled,
                  readOnly: !_editable,
                  enableInteractiveSelection: _editable,
                  style: textStyle,
                  cursorColor: p.primary,
                  decoration: InputDecoration.collapsed(
                    hintText: widget.placeholder ?? text.placeholder,
                    hintStyle: TextStyle(
                        fontFamily: _look.fontFamily,
                        fontFamilyFallback: _look.fontFamilyFallback,
                        fontSize: m.inputFont - 0.5,
                        color: p.placeholder),
                  ).copyWith(
                    isDense: true,
                    contentPadding:
                        EdgeInsets.symmetric(vertical: m.inputVPadding),
                  ),
                  onChanged: (_) {
                    if (_canType) _typing = true;
                  },
                  onSubmitted: _onSubmitted,
                  onTapAlwaysCalled: true,
                  onTap: () {
                    if (!_isOpen) {
                      _togglePopup();
                    } else if (_isTouchPlatform &&
                        _canType &&
                        !_keyboardAllowed) {
                      setState(() => _keyboardAllowed = true);
                    }
                  },
                ),
              ),
            ),
          ),
          if (widget.clearable && _hasValue && !widget.disabled)
            _IconBtn(
              key: const ValueKey('eth-dp-clear'),
              icon: Icons.close_rounded,
              size: 15,
              tooltip: text.clear,
              color: const Color(0xFF64748B),
              hoverColor: const Color(0xFFEF4444),
              onTap: _handleClear,
            ),
          if (widget.showCalendarIcon)
            _IconBtn(
              key: const ValueKey('eth-dp-calendar'),
              icon: Icons.calendar_today_outlined,
              size: 16,
              tooltip: text.openCalendar,
              color: const Color(0xFF64748B),
              hoverColor: p.primary,
              onTap: widget.disabled ? null : _togglePopup,
            ),
        ],
      ),
    );

    if (widget.errorText == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        field,
        Padding(
          padding: const EdgeInsets.only(top: 4, left: 4),
          child: Text(widget.errorText!,
              style: const TextStyle(fontSize: 12, color: Color(0xFFEF4444))),
        ),
      ],
    );
  }

  /// After the popup is laid out, moves it up or down so that it stays
  /// inside the screen (and its safe area). Runs after every popup build, as
  /// its height changes with the view (days, months, years) and the time row.
  void _fitPopupVertically() {
    if (!mounted || !_isOpen) return;
    final box = _popupKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || !box.attached) {
      if (!_popupPlaced) setState(() => _popupPlaced = true);
      return;
    }
    // The screen's own size and insets: a Scaffold removes the top padding
    // from its body's MediaQuery, which would let the popup slide under the
    // status bar.
    final view = MediaQueryData.fromView(View.of(context));
    final screen = view.size;
    final safe = view.padding;
    const margin = 8.0;
    final top = box.localToGlobal(Offset.zero).dy;
    final bottom = top + box.size.height;
    final maxBottom = screen.height - safe.bottom - margin;
    final minTop = safe.top + margin;
    var dy = 0.0;
    if (bottom > maxBottom) dy = maxBottom - bottom;
    if (top + dy < minTop) dy = minTop - top;
    if (dy.abs() > 0.5 || !_popupPlaced) {
      setState(() {
        _popupShiftY += dy;
        _popupPlaced = true;
      });
    }
  }

  Widget _buildOverlay(PickerPalette p, PickerMetrics m, ResolvedText text) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _fitPopupVertically());
    final popup = CompositedTransformFollower(
      link: _link,
      showWhenUnlinked: false,
      targetAnchor: _popupAbove ? Alignment.topLeft : Alignment.bottomLeft,
      followerAnchor: _popupAbove ? Alignment.bottomLeft : Alignment.topLeft,
      offset: Offset(_popupShift, (_popupAbove ? -8 : 8) + _popupShiftY),
      child: Align(
        alignment: _popupAbove ? Alignment.bottomLeft : Alignment.topLeft,
        child: Opacity(
          opacity: _popupPlaced ? 1 : 0,
          child: _buildPopup(p, m, text),
        ),
      ),
    );
    return Stack(
      children: [
        // Sees every pointer on the screen without blocking it: a tap outside
        // commits and closes, a drag (scrolling the page) leaves it open.
        Positioned.fill(
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: _onPointerDownAnywhere,
            onPointerMove: _onPointerMoveAnywhere,
            onPointerUp: _onPointerUpAnywhere,
            onPointerCancel: (_) => _outsidePointer = null,
          ),
        ),
        popup,
      ],
    );
  }

  Widget _buildPopup(PickerPalette p, PickerMetrics m, ResolvedText text) {
    final isDate = _viewState == _ViewState.date;
    return Material(
      key: _popupKey,
      type: MaterialType.transparency,
      child: Container(
        key: const ValueKey('eth-dp-popup'),
        width: m.width,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: p.popupBg,
          gradient: p.popupGradient,
          borderRadius: BorderRadius.circular(_look.popupRadius),
          border:
              Border.all(color: p.popupBorder, width: _look.popupBorderWidth),
          boxShadow: p.popupShadow,
        ),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: p.text, fontSize: m.dayFont),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_look.stripe) const TibebStripe(),
              _buildHeader(p, m, text),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                child: switch (_viewState) {
                  _ViewState.date => _buildDateView(p, m, text),
                  _ViewState.month => _buildMonths(p, m),
                  _ViewState.year => _buildYears(p, m),
                },
              ),
              if (widget.showTime && isDate) _buildTimeSection(p, m, text),
              if (widget.showTodayButton || widget.showActions)
                _buildActions(p, m, text),
              if (_look.stripe) const TibebStripe(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(PickerPalette p, PickerMetrics m, ResolvedText text) {
    Widget pill(String label, VoidCallback onTap, Key key) => _HoverBox(
          key: key,
          onTap: onTap,
          radius: 6,
          hoverColor: p.pillHoverBg,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          builder: (hover) => Text(label,
              style: TextStyle(
                  fontSize: m.pillFont,
                  fontWeight: _look.headerWeight,
                  color: hover ? p.pillHoverText : p.monthHeader)),
        );
    void toYears() => _update(() {
          _yearRangeStart = _decade(_viewDate.year);
          _viewState = _ViewState.year;
        });

    final left = <Widget>[
      if (_viewState == _ViewState.date) ...[
        pill(
            _logic.monthNames[_viewDate.month - 1],
            () => _update(() => _viewState = _ViewState.month),
            const ValueKey('eth-dp-month-pill')),
        const SizedBox(width: 6),
        pill('${_viewDate.year}', toYears, const ValueKey('eth-dp-year-pill')),
      ],
      if (_viewState == _ViewState.month)
        pill('${_viewDate.year}', toYears, const ValueKey('eth-dp-year-pill')),
      if (_viewState == _ViewState.year)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Text('$_yearRangeStart - ${_yearRangeStart + 11}',
              style: TextStyle(
                  fontSize: m.pillFont,
                  fontWeight: _look.headerWeight,
                  color: p.monthHeader)),
        ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: p.headerBg,
        gradient: p.headerGradient,
        border: _look.headerBottomBorder > 0
            ? Border(
                bottom: BorderSide(
                    color: p.ink ?? p.divider, width: _look.headerBottomBorder))
            : null,
      ),
      margin: EdgeInsets.only(bottom: _look.headerBand ? 10 : 0),
      padding: EdgeInsets.fromLTRB(16, 14, 16, _look.headerBand ? 12 : 10),
      child: Row(
        children: [
          ...left,
          const Spacer(),
          _IconBtn(
            key: const ValueKey('eth-dp-prev'),
            icon: Icons.chevron_left_rounded,
            size: 20,
            tooltip: text.previous,
            color: p.iconButton,
            hoverColor: p.iconHover,
            hoverBg: p.pillHoverBg,
            circle: true,
            onTap: _handlePrevious,
          ),
          const SizedBox(width: 4),
          _IconBtn(
            key: const ValueKey('eth-dp-next'),
            icon: Icons.chevron_right_rounded,
            size: 20,
            tooltip: text.next,
            color: p.iconButton,
            hoverColor: p.iconHover,
            hoverBg: p.pillHoverBg,
            circle: true,
            onTap: _handleNext,
          ),
        ],
      ),
    );
  }

  Widget _buildDateView(PickerPalette p, PickerMetrics m, ResolvedText text) {
    final headers = _logic.weekdayHeaders;
    final ordered = [
      ...headers.sublist(widget.weekStartsOn),
      ...headers.sublist(0, widget.weekStartsOn),
    ];
    final previewDate = _peekDate ??
        (widget.selectsRange ? (_tempEnd ?? _tempStart) : _tempDate);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.dualCalendar)
          Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 8),
            child: Text(_logic.otherMonthSpan(_viewDate.year, _viewDate.month),
                key: const ValueKey('eth-dp-header-alt'),
                style: TextStyle(fontSize: 12, color: p.weekday)),
          ),
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              for (final d in ordered)
                Expanded(
                  child: Text(_look.weekdayUppercase ? d.toUpperCase() : d,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: p.weekday,
                          fontSize: m.weekdayFont + _look.weekdayFontDelta,
                          letterSpacing: _look.weekdayLetterSpacing,
                          fontWeight: _look.weekdayWeight)),
                ),
            ],
          ),
        ),
        MouseRegion(
          onExit: (_) {
            if (_peekDate != null) setState(() => _peekDate = null);
          },
          child: _buildDaysGrid(p, m, text),
        ),
        if (widget.dualCalendar)
          Container(
            key: const ValueKey('eth-dp-dual-preview'),
            constraints: const BoxConstraints(minHeight: 30),
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: p.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(
                  _look.gridRadius > 100 ? 14 : _look.gridRadius),
            ),
            child: previewDate == null
                ? const SizedBox.shrink()
                : Row(
                    children: [
                      Text(text.otherCalendar.toUpperCase(),
                          style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                              color: p.primary)),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(_logic.formatOtherDate(previewDate),
                            style: TextStyle(fontSize: 12.5, color: p.text)),
                      ),
                    ],
                  ),
          ),
      ],
    );
  }

  Widget _buildDaysGrid(PickerPalette p, PickerMetrics m, ResolvedText text) {
    final y = _viewDate.year, mo = _viewDate.month;
    final firstDay = _logic.firstDayOfMonth(y, mo);
    final daysInMonth = _logic.daysInMonth(y, mo);
    var prevMonth = mo - 1, prevYear = y;
    if (prevMonth < 1) {
      prevMonth = _logic.monthsInYear;
      prevYear -= 1;
    }
    final prevMonthDays = _logic.daysInMonth(prevYear, prevMonth);
    final leading = (firstDay - widget.weekStartsOn + 7) % 7;
    final today = _today;
    final cellHeight = widget.dualCalendar ? m.dualDayHeight : m.daySize;

    final cells = <Widget>[];
    for (var i = leading - 1; i >= 0; i--) {
      cells.add(_emptyCell('${prevMonthDays - i}', p, m, cellHeight));
    }
    for (var day = 1; day <= daysInMonth; day++) {
      cells.add(_dayCell(day, today, p, m, text, cellHeight));
    }
    var next = 1;
    while (cells.length < 42) {
      cells.add(_emptyCell('${next++}', p, m, cellHeight));
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var r = 0; r < 6; r++)
          Padding(
            padding: EdgeInsets.only(bottom: r < 5 ? 3 : 0),
            child: Row(
              children: [
                for (var c = 0; c < 7; c++) Expanded(child: cells[r * 7 + c])
              ],
            ),
          ),
      ],
    );
  }

  Widget _emptyCell(String label, PickerPalette p, PickerMetrics m, double h) =>
      SizedBox(
        height: h,
        child: Center(
          child: Text(label,
              style: TextStyle(color: p.emptyDayText, fontSize: m.dayFont)),
        ),
      );

  Widget _dayCell(int day, EthDateValue today, PickerPalette p, PickerMetrics m,
      ResolvedText text, double height) {
    final y = _viewDate.year, mo = _viewDate.month;
    final current = EthDateValue(y, mo, day);
    var isSelected = false, isInRange = false, isStart = false, isEnd = false;

    if (widget.selectsRange) {
      final s = _tempStart, e = _tempEnd, h = _hoverDate;
      isStart = s != null && compareEthDates(s, current) == 0;
      isEnd = e != null && compareEthDates(e, current) == 0;
      isSelected = isStart || isEnd;
      isInRange = (s != null &&
              e != null &&
              compareEthDates(current, s) > 0 &&
              compareEthDates(current, e) < 0) ||
          (s != null &&
              e == null &&
              h != null &&
              compareEthDates(current, s) > 0 &&
              compareEthDates(current, h) <= 0);
    } else {
      final t = _tempDate;
      isSelected = t != null && t.year == y && t.month == mo && t.day == day;
    }
    final isToday = today.year == y && today.month == mo && today.day == day;
    final isDisabled = _isDateDisabled(current);

    final display = !_isGreg && widget.useGeez ? toGeez(day) : '$day';
    String? alt;
    if (widget.dualCalendar) {
      final other = _logic.toOther(current);
      alt = _isGreg && widget.useGeez ? toGeez(other.day) : '${other.day}';
    }

    final dual = widget.dualCalendar;
    final round =
        dual ? _look.dualDayRadius : (_look.dayRadius ?? m.daySize / 2);
    BorderRadius radius;
    if (isStart && isEnd) {
      radius = BorderRadius.circular(round);
    } else if (isStart) {
      radius = BorderRadius.horizontal(left: Radius.circular(round));
    } else if (isEnd) {
      radius = BorderRadius.horizontal(right: Radius.circular(round));
    } else if (isInRange) {
      radius = BorderRadius.zero;
    } else {
      radius = BorderRadius.circular(round);
    }

    final cell = _HoverBox(
      key: ValueKey('eth-dp-day-$y-$mo-$day'),
      onTap: isDisabled ? null : () => _handleDateSelect(day),
      onEnter: () {
        if (widget.selectsRange && _tempEnd == null) {
          setState(() => _hoverDate = current);
        }
        if (dual) setState(() => _peekDate = current);
      },
      radius: 0,
      hoverColor: null,
      builder: (hover) {
        Color? bg;
        Color fg = p.dayText;
        final ring = _look.ringSelection;
        if (isSelected) {
          // A ring selection keeps the range tint behind a range's ends.
          bg = ring ? (isStart != isEnd ? p.inRangeBg : null) : p.primary;
          fg = hover ? p.selectedHoverText : p.selectedText;
        } else if (isInRange) {
          bg = p.inRangeBg;
        } else if (hover && !isDisabled) {
          bg = p.hoverBg;
          fg = p.hoverText;
        }
        if (isDisabled) fg = p.disabledText;
        final weight = isSelected
            ? (ring ? FontWeight.w700 : FontWeight.w600)
            : _look.dayWeight;

        Widget content = alt == null
            ? Text(display,
                style: TextStyle(
                    color: fg, fontSize: m.dayFont, fontWeight: weight))
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(display,
                      style: TextStyle(
                          color: fg,
                          fontSize: m.dayFont,
                          fontWeight: weight,
                          height: 1.05)),
                  const SizedBox(height: 1),
                  Text(alt,
                      key: ValueKey('eth-dp-day-alt-$y-$mo-$day'),
                      style: TextStyle(
                          color: isSelected
                              ? fg.withValues(alpha: 0.85)
                              : p.weekday,
                          fontSize: m.altDayFont,
                          height: 1.05)),
                ],
              );

        final box = Container(
          width: dual ? double.infinity : m.daySize,
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            gradient: isSelected && !ring && _look.gradientSelection
                ? PickerPalette.tint(p.primary)
                : null,
            borderRadius: radius,
            border: isSelected && ring
                ? Border.all(color: p.primary, width: 2)
                : isSelected && _look.selectedBorderWidth > 0
                    ? Border.all(
                        color: p.ink ?? p.text,
                        width: _look.selectedBorderWidth)
                    : null,
            boxShadow: isSelected && !ring ? p.selectedShadow : null,
          ),
          child: content,
        );
        Widget? todayMark;
        if (isToday && !isSelected) {
          todayMark = switch (_look.todayMark) {
            TodayMark.ring => Positioned.fill(
                child: Center(
                  child: Container(
                    key: const ValueKey('eth-dp-today-dot'),
                    width: dual ? double.infinity : m.daySize,
                    height: height,
                    decoration: BoxDecoration(
                      borderRadius: radius,
                      border: Border.all(color: p.todayIndicator, width: 1.5),
                    ),
                  ),
                ),
              ),
            TodayMark.dot || TodayMark.bar => Positioned(
                bottom: dual ? null : 3,
                top: dual ? 4 : null,
                right: dual ? 5 : null,
                child: Container(
                  key: const ValueKey('eth-dp-today-dot'),
                  width: _look.todayMark == TodayMark.bar ? 14 : 4,
                  height: _look.todayMark == TodayMark.bar ? 2 : 4,
                  decoration: BoxDecoration(
                      color: p.todayIndicator,
                      borderRadius: BorderRadius.circular(2)),
                ),
              ),
          };
        }
        return Opacity(
          opacity: isDisabled ? 0.45 : 1,
          child: Stack(
            alignment: Alignment.center,
            children: [
              box,
              if (todayMark != null) todayMark,
            ],
          ),
        );
      },
    );

    return Center(
      child: isToday
          ? Tooltip(
              message: text.todayTitle,
              waitDuration: const Duration(milliseconds: 600),
              child: cell)
          : cell,
    );
  }

  Widget _gridButton(String label, bool selected, VoidCallback onTap,
          PickerPalette p, PickerMetrics m, Key key) =>
      _HoverBox(
        key: key,
        onTap: onTap,
        radius: _look.gridRadius,
        hoverColor: selected ? null : p.hoverBg,
        color: selected && !_look.ringSelection ? p.primary : null,
        gradient: selected && _look.gradientSelection
            ? PickerPalette.tint(p.primary)
            : null,
        border: selected && _look.ringSelection ? p.primary : null,
        borderWidth: 2,
        shadow: selected && !_look.ringSelection ? p.selectedShadow : null,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        builder: (hover) => Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: m.gridFont,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color:
                selected ? p.selectedText : (hover ? p.hoverText : p.dayText),
          ),
        ),
      );

  Widget _grid3(List<Widget> children) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var r = 0; r < (children.length / 3).ceil(); r++)
              Padding(
                padding: EdgeInsets.only(top: r == 0 ? 0 : 8),
                child: Row(
                  children: [
                    for (var c = 0; c < 3; c++) ...[
                      if (c > 0) const SizedBox(width: 8),
                      Expanded(
                        child: r * 3 + c < children.length
                            ? children[r * 3 + c]
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      );

  Widget _buildMonths(PickerPalette p, PickerMetrics m) {
    final names = _logic.monthNames;
    return _grid3([
      for (var i = 0; i < names.length; i++)
        _gridButton(names[i], _viewDate.month == i + 1, () {
          _update(() {
            _viewDate = _viewDate.copyWith(month: i + 1);
            _viewState = _ViewState.date;
          });
        }, p, m, ValueKey('eth-dp-month-${i + 1}')),
    ]);
  }

  Widget _buildYears(PickerPalette p, PickerMetrics m) => _grid3([
        for (var i = 0; i < 12; i++)
          _gridButton(
              '${_yearRangeStart + i}', _viewDate.year == _yearRangeStart + i,
              () {
            _update(() {
              _viewDate = _viewDate.copyWith(year: _yearRangeStart + i);
              _viewState = _ViewState.month;
            });
          }, p, m, ValueKey('eth-dp-year-${_yearRangeStart + i}')),
      ]);

  Widget _buildTimeSection(
      PickerPalette p, PickerMetrics m, ResolvedText text) {
    Widget label(String s) => Text(s,
        style: TextStyle(
            fontSize: 12.5, fontWeight: FontWeight.w500, color: p.mutedText));
    return Container(
      decoration: BoxDecoration(
        color: p.timeSectionBg,
        border: Border(
            top: BorderSide(color: p.timeBorder, width: _look.dividerWidth)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: !widget.selectsRange
          ? Row(children: [_timeInputs(_tempDate, _Target.single, false, p, m)])
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(child: label(text.rangeStart)),
                    _timeInputs(
                        _tempStart, _Target.start, _tempStart == null, p, m),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(child: label(text.rangeEnd)),
                    _timeInputs(_tempEnd, _Target.end, _tempEnd == null, p, m),
                  ],
                ),
              ],
            ),
    );
  }

  /// Hour : minute : period selectors for one date. With [HourCycle.h24]
  /// (Gregorian only) a single 00–23 selector replaces hour + AM/PM; the value
  /// is still stored as 12-hour + AM/PM.
  Widget _timeInputs(EthDateValue? d, _Target target, bool disabled,
      PickerPalette p, PickerMetrics m) {
    final ampm = d?.ampm ?? _logic.activeAMPMs[0];
    final hour12 = (d?.hour ?? 0) == 0 ? 12 : d!.hour!;
    String pad2(int n) => n.toString().padLeft(2, '0');
    final name = target.name;

    final hourSelect = _logic.use24h
        ? _Select<int>(
            key: ValueKey('eth-dp-hour-$name'),
            value: hour24(hour12, ampm),
            items: {for (var h = 0; h < 24; h++) h: pad2(h)},
            enabled: !disabled,
            palette: p,
            fontSize: m.gridFont,
            radius: _look.buttonRadius.clamp(0, 10),
            borderWidth: _look.hardShadow ? 2 : 1,
            onChanged: (h) {
              final t = toGregorianTime12h(h);
              _handleTimeChange(target, hour: t.hour, ampm: t.ampm.label);
            },
          )
        : _Select<int>(
            key: ValueKey('eth-dp-hour-$name'),
            value: hour12,
            items: {for (var h = 1; h <= 12; h++) h: pad2(h)},
            enabled: !disabled,
            palette: p,
            fontSize: m.gridFont,
            radius: _look.buttonRadius.clamp(0, 10),
            borderWidth: _look.hardShadow ? 2 : 1,
            onChanged: (h) => _handleTimeChange(target, hour: h),
          );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        hourSelect,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(':',
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: p.mutedText,
                  fontSize: 14)),
        ),
        _Select<int>(
          key: ValueKey('eth-dp-minute-$name'),
          value: d?.minute ?? 0,
          items: {for (var i = 0; i < 60; i++) i: pad2(i)},
          enabled: !disabled,
          palette: p,
          fontSize: m.gridFont,
          radius: _look.buttonRadius.clamp(0, 10),
          borderWidth: _look.hardShadow ? 2 : 1,
          onChanged: (v) => _handleTimeChange(target, minute: v),
        ),
        if (!_logic.use24h) ...[
          const SizedBox(width: 6),
          _Select<String>(
            key: ValueKey('eth-dp-ampm-$name'),
            value: _logic.activeAMPMs.contains(ampm)
                ? ampm
                : _logic.activeAMPMs[0],
            items: {for (final a in _logic.activeAMPMs) a: _logic.ampmLabel(a)},
            enabled: !disabled,
            palette: p,
            fontSize: m.gridFont,
            radius: _look.buttonRadius.clamp(0, 10),
            borderWidth: _look.hardShadow ? 2 : 1,
            onChanged: (v) => _handleTimeChange(target, ampm: v),
          ),
        ],
      ],
    );
  }

  Widget _buildActions(PickerPalette p, PickerMetrics m, ResolvedText text) {
    Widget button(String label, Key key, VoidCallback onTap,
            {required Color bg,
            required Color fg,
            Color? border,
            Gradient? gradient,
            List<BoxShadow>? shadow,
            FontWeight weight = FontWeight.w600,
            double hPad = 12}) =>
        _HoverBox(
          key: key,
          onTap: onTap,
          radius: _look.buttonRadius,
          color: bg,
          gradient: gradient,
          shadow: shadow,
          hoverColor: Color.alphaBlend(p.primary.withValues(alpha: 0.10), bg),
          border: border,
          borderWidth: border == null ? 1 : _look.buttonBorderWidth,
          padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 6),
          builder: (_) => Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: m.buttonFont, fontWeight: weight, color: fg)),
        );

    return Container(
      decoration: BoxDecoration(
        color: p.actionsBg,
        border: Border(
            top: BorderSide(color: p.divider, width: _look.dividerWidth)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          // Both sides are Expanded so the row is always filled and the
          // Cancel / Save pair sits at the right edge (a loose Flexible here
          // left its unused share as a gap at the end of the row).
          if (widget.showTodayButton) ...[
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: button(text.today, const ValueKey('eth-dp-today'),
                    _handleJumpToToday,
                    bg: p.todayBg, fg: p.todayText),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerRight,
              child: widget.showActions
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: button(text.cancel,
                              const ValueKey('eth-dp-cancel'), _handleCancel,
                              bg: p.cancelBg,
                              fg: p.cancelText,
                              border: p.cancelBorder,
                              shadow: _look.hardShadow ? p.buttonShadow : null,
                              weight: FontWeight.w500,
                              hPad: 14),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: button(text.save,
                              const ValueKey('eth-dp-save'), _handleSave,
                              bg: p.saveBg,
                              fg: p.saveText,
                              border: p.saveBorder ?? p.saveBg,
                              gradient: _look.gradientSave
                                  ? PickerPalette.tint(p.saveBg,
                                      darker: widget.theme == PickerTheme.abay)
                                  : null,
                              shadow: p.buttonShadow,
                              hPad: 16),
                        ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }
}

/// A tappable box that knows when it is hovered.
class _HoverBox extends StatefulWidget {
  const _HoverBox({
    super.key,
    required this.builder,
    this.onTap,
    this.onEnter,
    this.radius = 0,
    this.color,
    this.hoverColor,
    this.border,
    this.borderWidth = 1,
    this.gradient,
    this.shadow,
    this.padding,
  });

  final Widget Function(bool hover) builder;
  final VoidCallback? onTap;
  final VoidCallback? onEnter;
  final double radius;
  final Color? color;
  final Color? hoverColor;
  final Color? border;
  final double borderWidth;
  final Gradient? gradient;
  final List<BoxShadow>? shadow;
  final EdgeInsetsGeometry? padding;

  @override
  State<_HoverBox> createState() => _HoverBoxState();
}

class _HoverBoxState extends State<_HoverBox> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final bg = _hover && enabled && widget.hoverColor != null
        ? widget.hoverColor
        : widget.color;
    Widget child = widget.builder(_hover && enabled);
    final hovering = _hover && enabled && widget.hoverColor != null;
    if (widget.padding != null ||
        bg != null ||
        widget.border != null ||
        widget.gradient != null) {
      child = Container(
        padding: widget.padding,
        decoration: BoxDecoration(
          color: bg,
          // A hover color replaces the gradient so the hover still shows.
          gradient: hovering ? null : widget.gradient,
          borderRadius: BorderRadius.circular(widget.radius),
          border: widget.border == null
              ? null
              : Border.all(color: widget.border!, width: widget.borderWidth),
          boxShadow: widget.shadow,
        ),
        child: child,
      );
    }
    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) {
        setState(() => _hover = true);
        widget.onEnter?.call();
      },
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: child,
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  const _IconBtn({
    super.key,
    required this.icon,
    required this.size,
    required this.tooltip,
    required this.color,
    required this.hoverColor,
    this.hoverBg,
    this.circle = false,
    this.onTap,
  });

  final IconData icon;
  final double size;
  final String tooltip;
  final Color color;
  final Color hoverColor;
  final Color? hoverBg;
  final bool circle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      waitDuration: const Duration(milliseconds: 500),
      child: Semantics(
        button: true,
        label: tooltip,
        child: _HoverBox(
          onTap: onTap,
          radius: circle ? 99 : 6,
          hoverColor: hoverBg ?? hoverColor.withValues(alpha: 0.08),
          padding: EdgeInsets.all(circle ? 4 : 5),
          builder: (hover) => Opacity(
            opacity: onTap == null ? 0.5 : 1,
            child: Icon(icon, size: size, color: hover ? hoverColor : color),
          ),
        ),
      ),
    );
  }
}

/// A compact dropdown, styled like the React picker's `<select>`.
class _Select<T> extends StatelessWidget {
  const _Select({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    required this.enabled,
    required this.palette,
    required this.fontSize,
    required this.radius,
    required this.borderWidth,
  });

  final T value;
  final Map<T, String> items;
  final ValueChanged<T> onChanged;
  final bool enabled;
  final PickerPalette palette;
  final double fontSize;
  final double radius;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Container(
        height: 30,
        padding: const EdgeInsets.only(left: 8, right: 4),
        decoration: BoxDecoration(
          color: p.selectBg,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: p.selectBorder, width: borderWidth),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T>(
            value: items.containsKey(value) ? value : items.keys.first,
            isDense: true,
            menuMaxHeight: 280,
            dropdownColor: p.selectBg,
            borderRadius: BorderRadius.circular(radius.clamp(0, 12)),
            iconSize: 16,
            iconEnabledColor: p.weekday,
            style: DefaultTextStyle.of(
              context,
            ).style.copyWith(fontSize: fontSize, color: p.selectText),
            onChanged: enabled
                ? (v) {
                    if (v != null) onChanged(v);
                  }
                : null,
            items: [
              for (final e in items.entries)
                DropdownMenuItem<T>(value: e.key, child: Text(e.value)),
            ],
          ),
        ),
      ),
    );
  }
}
