// Colors, shapes and sizes of AmharicDatePicker, taken from the React
// component's AmharicDatePicker.css (the light and dark themes, the ten named
// themes and the three sizes).
import 'package:flutter/material.dart';

import 'picker_types.dart';

/// The default primary color (teal).
const Color kDefaultPrimaryColor = Color(0xFF0B7077);

/// How today's date is marked when it is not selected.
enum TodayMark {
  /// A small dot under the number.
  dot,

  /// A ring around the day.
  ring,

  /// A short bar under the number.
  bar,
}

const _serifFallback = <String>[
  'Noto Serif Ethiopic',
  'Abyssinica SIL',
  'Georgia',
  'Times New Roman',
];

/// The shape side of a theme: corners, borders, shadows, header, typeface and
/// markers. Colors are in [PickerPalette].
@immutable
class PickerLook {
  const PickerLook({
    this.fontFamily,
    this.fontFamilyFallback,
    this.popupRadius = 12,
    this.popupBorderWidth = 1,
    this.inputRadius = 8,
    this.inputBorderWidth = 1,
    this.dayRadius,
    this.dualDayRadius = 10,
    this.gridRadius = 8,
    this.buttonRadius = 6,
    this.buttonBorderWidth = 1,
    this.dividerWidth = 1,
    this.headerBand = false,
    this.headerWeight = FontWeight.w600,
    this.headerBottomBorder = 0,
    this.weekdayUppercase = false,
    this.weekdayLetterSpacing = 0.24,
    this.weekdayWeight = FontWeight.w600,
    this.weekdayFontDelta = 0,
    this.dayWeight = FontWeight.w400,
    this.todayMark = TodayMark.dot,
    this.ringSelection = false,
    this.selectedBorderWidth = 0,
    this.gradientSelection = false,
    this.gradientSave = false,
    this.hardShadow = false,
    this.stripe = false,
  });

  /// Font family, or `null` for the platform default.
  final String? fontFamily;
  final List<String>? fontFamilyFallback;

  final double popupRadius, popupBorderWidth, inputRadius, inputBorderWidth;

  /// Corner radius of a day cell; `null` makes it a circle.
  final double? dayRadius;
  final double dualDayRadius, gridRadius, buttonRadius;
  final double buttonBorderWidth, dividerWidth;

  /// The header is a colored band ([PickerPalette.headerBg] /
  /// [PickerPalette.headerGradient]) with space under it.
  final bool headerBand;
  final FontWeight headerWeight;

  /// Width of a line under the header (0 for none).
  final double headerBottomBorder;

  final bool weekdayUppercase;
  final double weekdayLetterSpacing;
  final FontWeight weekdayWeight;
  final double weekdayFontDelta;
  final FontWeight dayWeight;
  final TodayMark todayMark;

  /// Selection is drawn as a ring in the primary color, with no fill.
  final bool ringSelection;

  /// Width of an ink border around a selected (filled) day.
  final double selectedBorderWidth;

  /// Selected days and the Save button use a gradient of the primary color.
  final bool gradientSelection, gradientSave;

  /// Hard, offset shadows instead of soft ones (neo-brutalist).
  final bool hardShadow;

  /// A woven green / gold / red stripe at the top and bottom of the popup.
  final bool stripe;

  static PickerLook of(PickerTheme theme) => switch (theme) {
        PickerTheme.light || PickerTheme.dark => const PickerLook(),
        PickerTheme.abay => const PickerLook(
            inputRadius: 12,
            popupRadius: 18,
            buttonRadius: 999,
            gridRadius: 999,
            headerBand: true,
            todayMark: TodayMark.ring,
            gradientSave: true),
        PickerTheme.meskel => const PickerLook(
            inputRadius: 12,
            popupRadius: 20,
            dayRadius: 12,
            gridRadius: 12,
            buttonRadius: 10,
            headerWeight: FontWeight.w700,
            todayMark: TodayMark.bar),
        PickerTheme.lelit => const PickerLook(
            inputRadius: 12,
            popupRadius: 16,
            buttonRadius: 10,
            gridRadius: 10,
            todayMark: TodayMark.ring),
        PickerTheme.buna => const PickerLook(
            inputRadius: 10,
            inputBorderWidth: 1.5,
            popupRadius: 14,
            popupBorderWidth: 1.5,
            dayRadius: 9,
            dualDayRadius: 9,
            buttonRadius: 8),
        PickerTheme.kebero => const PickerLook(
            inputRadius: 0,
            inputBorderWidth: 2,
            popupRadius: 0,
            popupBorderWidth: 2,
            dayRadius: 0,
            dualDayRadius: 0,
            gridRadius: 0,
            buttonRadius: 0,
            buttonBorderWidth: 2,
            dividerWidth: 2,
            headerBand: true,
            headerWeight: FontWeight.w800,
            headerBottomBorder: 2,
            weekdayWeight: FontWeight.w800,
            dayWeight: FontWeight.w600,
            todayMark: TodayMark.bar,
            selectedBorderWidth: 2,
            hardShadow: true),
        PickerTheme.tibeb => const PickerLook(
            fontFamily: 'serif',
            fontFamilyFallback: _serifFallback,
            inputRadius: 4,
            popupRadius: 6,
            dayRadius: 4,
            dualDayRadius: 4,
            gridRadius: 4,
            buttonRadius: 4,
            headerWeight: FontWeight.w700,
            todayMark: TodayMark.ring,
            stripe: true),
        PickerTheme.kelal => const PickerLook(
            inputRadius: 6,
            popupRadius: 8,
            dayRadius: 6,
            dualDayRadius: 6,
            gridRadius: 6,
            buttonRadius: 6,
            headerWeight: FontWeight.w500,
            weekdayUppercase: true,
            weekdayLetterSpacing: 1.05,
            weekdayWeight: FontWeight.w500,
            weekdayFontDelta: -1.5,
            todayMark: TodayMark.bar),
        PickerTheme.abeba => const PickerLook(
            inputRadius: 999,
            popupRadius: 26,
            buttonRadius: 999,
            gridRadius: 999,
            dualDayRadius: 14,
            headerBand: true,
            headerWeight: FontWeight.w700,
            todayMark: TodayMark.ring),
        PickerTheme.fidel => const PickerLook(
            fontFamily: 'serif',
            fontFamilyFallback: _serifFallback,
            inputRadius: 2,
            popupRadius: 2,
            buttonRadius: 2,
            gridRadius: 2,
            headerWeight: FontWeight.w700,
            weekdayWeight: FontWeight.w700,
            todayMark: TodayMark.bar,
            ringSelection: true),
        PickerTheme.semay => const PickerLook(
            inputRadius: 14,
            popupRadius: 22,
            buttonRadius: 12,
            gridRadius: 14,
            dualDayRadius: 14,
            gradientSelection: true,
            gradientSave: true),
      };
}

/// The colors one theme starts from, before `primaryColor` and
/// `customColors`. `null` entries derive from the primary color.
class _Base {
  const _Base({
    required this.primary,
    required this.text,
    this.dayText,
    this.selectedText = const Color(0xFFFFFFFF),
    this.selectedHoverText,
    required this.hoverBg,
    required this.hoverText,
    required this.disabledText,
    this.emptyDayText,
    required this.monthHeader,
    this.saveText = const Color(0xFFFFFFFF),
    this.saveBorder,
    required this.cancelBg,
    required this.cancelText,
    required this.cancelBorder,
    this.todayText,
    this.todayIndicator,
    this.inRangeBg,
    this.inRangeAlpha = 0.16,
    required this.inputBg,
    required this.inputBorder,
    this.inputDisabledBg = const Color(0xFFF8FAFC),
    this.placeholder = const Color(0xFF9CA3AF),
    required this.popupBg,
    this.popupGradient,
    required this.popupBorder,
    this.headerBg,
    this.headerGradient,
    required this.pillHoverBg,
    this.pillHoverText,
    required this.iconButton,
    required this.iconHover,
    required this.weekday,
    required this.mutedText,
    required this.actionsBg,
    required this.divider,
    required this.timeSectionBg,
    required this.timeBorder,
    required this.selectBg,
    required this.selectBorder,
    this.selectText,
    this.ink,
    required this.popupShadow,
    this.selectedShadow,
    this.buttonShadow = const [],
  });

  final Color primary, text, hoverBg, hoverText, disabledText, monthHeader;
  final Color? dayText, selectedHoverText, emptyDayText, saveBorder;
  final Color selectedText, saveText, cancelBg, cancelText, cancelBorder;
  final Color? todayText, todayIndicator, inRangeBg;
  final double inRangeAlpha;
  final Color inputBg, inputBorder, inputDisabledBg, placeholder;
  final Color popupBg, popupBorder;
  final Gradient? popupGradient, headerGradient;
  final Color? headerBg, pillHoverText;
  final Color pillHoverBg, iconButton, iconHover, weekday, mutedText;
  final Color actionsBg, divider, timeSectionBg, timeBorder;
  final Color selectBg, selectBorder;
  final Color? selectText, ink;
  final List<BoxShadow> popupShadow;

  /// `null`: a soft shadow in the primary color.
  final List<BoxShadow>? selectedShadow;
  final List<BoxShadow> buttonShadow;

  static const _softShadow = [
    BoxShadow(
        color: Color(0x1A000000),
        blurRadius: 25,
        offset: Offset(0, 10),
        spreadRadius: -5),
  ];

  static _Base of(PickerTheme theme) => switch (theme) {
        PickerTheme.light => const _Base(
            primary: kDefaultPrimaryColor,
            text: Color(0xFF1F2937),
            hoverBg: Color(0xFFF3F4F6),
            hoverText: Color(0xFF111827),
            disabledText: Color(0xFFCBD5E1),
            monthHeader: Color(0xFF111827),
            cancelBg: Color(0xFFFFFFFF),
            cancelText: Color(0xFF4B5563),
            cancelBorder: Color(0xFFCBD5E1),
            inputBg: Color(0xFFFFFFFF),
            inputBorder: Color(0xFFE2E8F0),
            popupBg: Color(0xFFFFFFFF),
            popupBorder: Color(0xFFE2E8F0),
            pillHoverBg: Color(0xFFF1F5F9),
            iconButton: Color(0xFF475569),
            iconHover: Color(0xFF0F172A),
            weekday: Color(0xFF64748B),
            mutedText: Color(0xFF475569),
            actionsBg: Color(0xFFF8FAFC),
            divider: Color(0xFFE2E8F0),
            timeSectionBg: Color(0xFFFAFAFA),
            timeBorder: Color(0xFFF1F5F9),
            selectBg: Color(0xFFFFFFFF),
            selectBorder: Color(0xFFCBD5E1),
            popupShadow: _softShadow,
          ),
        PickerTheme.dark => const _Base(
            primary: kDefaultPrimaryColor,
            text: Color(0xFFF8FAFC),
            dayText: Color(0xFFF1F5F9),
            hoverBg: Color(0xFF334155),
            hoverText: Color(0xFFFFFFFF),
            disabledText: Color(0xFF475569),
            emptyDayText: Color(0xFF334155),
            monthHeader: Color(0xFFF8FAFC),
            cancelBg: Color(0xFF1E293B),
            cancelText: Color(0xFFCBD5E1),
            cancelBorder: Color(0xFF334155),
            inRangeAlpha: 0.24,
            inputBg: Color(0xFF1E293B),
            inputBorder: Color(0xFF334155),
            inputDisabledBg: Color(0xFF1E293B),
            placeholder: Color(0xFF64748B),
            popupBg: Color(0xFF0F172A),
            popupBorder: Color(0xFF334155),
            pillHoverBg: Color(0xFF1E293B),
            iconButton: Color(0xFF94A3B8),
            iconHover: Color(0xFFF8FAFC),
            weekday: Color(0xFF94A3B8),
            mutedText: Color(0xFF94A3B8),
            actionsBg: Color(0xFF0F172A),
            divider: Color(0xFF334155),
            timeSectionBg: Color(0xFF1E293B),
            timeBorder: Color(0xFF334155),
            selectBg: Color(0xFF0F172A),
            selectBorder: Color(0xFF334155),
            selectText: Color(0xFFF8FAFC),
            popupShadow: [
              BoxShadow(
                  color: Color(0x66000000),
                  blurRadius: 25,
                  offset: Offset(0, 10),
                  spreadRadius: -5),
            ],
          ),
        PickerTheme.abay => const _Base(
            primary: Color(0xFF1D4ED8),
            text: Color(0xFF0F172A),
            hoverBg: Color(0xFFEFF6FF),
            hoverText: Color(0xFF1E3A8A),
            disabledText: Color(0xFFCBD5E1),
            monthHeader: Color(0xFFFFFFFF),
            cancelBg: Color(0xFFFFFFFF),
            cancelText: Color(0xFF4B5563),
            cancelBorder: Color(0xFFBFDBFE),
            inputBg: Color(0xFFFFFFFF),
            inputBorder: Color(0xFFBFDBFE),
            popupBg: Color(0xFFFFFFFF),
            popupBorder: Color(0xFFDBEAFE),
            headerGradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1E3A8A), Color(0xFF2563EB), Color(0xFF0EA5E9)],
              stops: [0, 0.55, 1],
            ),
            pillHoverBg: Color(0x2EFFFFFF),
            pillHoverText: Color(0xFFFFFFFF),
            iconButton: Color(0xFFDBEAFE),
            iconHover: Color(0xFFFFFFFF),
            weekday: Color(0xFF3B82F6),
            mutedText: Color(0xFF475569),
            actionsBg: Color(0xFFF8FBFF),
            divider: Color(0xFFE0ECFF),
            timeSectionBg: Color(0xFFF8FBFF),
            timeBorder: Color(0xFFE0ECFF),
            selectBg: Color(0xFFFFFFFF),
            selectBorder: Color(0xFFBFDBFE),
            popupShadow: [
              BoxShadow(
                  color: Color(0x591E40AF),
                  blurRadius: 48,
                  offset: Offset(0, 24),
                  spreadRadius: -12),
            ],
          ),
        PickerTheme.meskel => const _Base(
            primary: Color(0xFFF59E0B),
            text: Color(0xFF451A03),
            selectedText: Color(0xFF451A03),
            saveText: Color(0xFF451A03),
            hoverBg: Color(0xFFFEF3C7),
            hoverText: Color(0xFF78350F),
            disabledText: Color(0xFFE7D3A8),
            monthHeader: Color(0xFF78350F),
            cancelBg: Color(0xFFFFFBEB),
            cancelText: Color(0xFF92400E),
            cancelBorder: Color(0xFFFCD34D),
            todayText: Color(0xFFB45309),
            todayIndicator: Color(0xFFD97706),
            inputBg: Color(0xFFFFFBEB),
            inputBorder: Color(0xFFFCD34D),
            popupBg: Color(0xFFFFFBEB),
            popupBorder: Color(0xFFFDE68A),
            pillHoverBg: Color(0xFFFEF3C7),
            pillHoverText: Color(0xFFB45309),
            iconButton: Color(0xFFB45309),
            iconHover: Color(0xFF78350F),
            weekday: Color(0xFFD97706),
            mutedText: Color(0xFF92400E),
            actionsBg: Color(0xFFFEF3C7),
            divider: Color(0xFFFDE68A),
            timeSectionBg: Color(0xFFFEF9E7),
            timeBorder: Color(0xFFFDE68A),
            selectBg: Color(0xFFFFFBEB),
            selectBorder: Color(0xFFFCD34D),
            popupShadow: [
              BoxShadow(
                  color: Color(0x59B45309),
                  blurRadius: 40,
                  offset: Offset(0, 18),
                  spreadRadius: -12),
            ],
            selectedShadow: [
              BoxShadow(
                  color: Color(0x73F59E0B),
                  blurRadius: 10,
                  offset: Offset(0, 3)),
            ],
          ),
        PickerTheme.lelit => const _Base(
            primary: Color(0xFF8B5CF6),
            text: Color(0xFFE9E5FF),
            hoverBg: Color(0xFF1E1A3A),
            hoverText: Color(0xFFFFFFFF),
            disabledText: Color(0xFF3F3A66),
            emptyDayText: Color(0xFF2B2750),
            monthHeader: Color(0xFFF5F3FF),
            cancelBg: Color(0xFF17142F),
            cancelText: Color(0xFFC9C5F0),
            cancelBorder: Color(0xFF2E2A55),
            todayText: Color(0xFFC4B5FD),
            todayIndicator: Color(0xFFA78BFA),
            inRangeAlpha: 0.22,
            inputBg: Color(0xFF13112A),
            inputBorder: Color(0xFF2E2A55),
            inputDisabledBg: Color(0xFF13112A),
            placeholder: Color(0xFF5F5A94),
            popupBg: Color(0xFF0D0B1F),
            popupBorder: Color(0xFF2E2A55),
            pillHoverBg: Color(0xFF1E1A3A),
            pillHoverText: Color(0xFFC4B5FD),
            iconButton: Color(0xFFA5A1D6),
            iconHover: Color(0xFFFFFFFF),
            weekday: Color(0xFF7C78B8),
            mutedText: Color(0xFFA5A1D6),
            actionsBg: Color(0xFF110E26),
            divider: Color(0xFF231F45),
            timeSectionBg: Color(0xFF110E26),
            timeBorder: Color(0xFF231F45),
            selectBg: Color(0xFF0D0B1F),
            selectBorder: Color(0xFF2E2A55),
            selectText: Color(0xFFE9E5FF),
            popupShadow: [
              BoxShadow(color: Color(0x2E8B5CF6), spreadRadius: 1),
              BoxShadow(
                  color: Color(0x738B5CF6),
                  blurRadius: 50,
                  offset: Offset(0, 22),
                  spreadRadius: -12),
            ],
            selectedShadow: [
              BoxShadow(color: Color(0x59C4B5FD), spreadRadius: 2),
              BoxShadow(color: Color(0xBF8B5CF6), blurRadius: 16),
            ],
            buttonShadow: [BoxShadow(color: Color(0x738B5CF6), blurRadius: 14)],
          ),
        PickerTheme.buna => const _Base(
            primary: Color(0xFF6F4E37),
            text: Color(0xFF3B2A1E),
            hoverBg: Color(0xFFEFE2D0),
            hoverText: Color(0xFF3B2A1E),
            disabledText: Color(0xFFD8C7B2),
            monthHeader: Color(0xFF3B2A1E),
            cancelBg: Color(0xFFFBF6EF),
            cancelText: Color(0xFF6F4E37),
            cancelBorder: Color(0xFFDCC8B0),
            todayText: Color(0xFF8B5E34),
            todayIndicator: Color(0xFFC0843D),
            inRangeBg: Color(0xFFEAD9C2),
            inputBg: Color(0xFFFBF6EF),
            inputBorder: Color(0xFFDCC8B0),
            popupBg: Color(0xFFFBF6EF),
            popupBorder: Color(0xFFDCC8B0),
            pillHoverBg: Color(0xFFEFE2D0),
            pillHoverText: Color(0xFF6F4E37),
            iconButton: Color(0xFF8B6B52),
            iconHover: Color(0xFF3B2A1E),
            weekday: Color(0xFFA07D5E),
            mutedText: Color(0xFF8B6B52),
            actionsBg: Color(0xFFF3E8DA),
            divider: Color(0xFFE3D3BF),
            timeSectionBg: Color(0xFFF6EDE2),
            timeBorder: Color(0xFFE3D3BF),
            selectBg: Color(0xFFFBF6EF),
            selectBorder: Color(0xFFDCC8B0),
            popupShadow: [
              BoxShadow(
                  color: Color(0x593B2A1E),
                  blurRadius: 30,
                  offset: Offset(0, 14),
                  spreadRadius: -10),
            ],
            selectedShadow: [
              BoxShadow(color: Color(0xFF3B2A1E), offset: Offset(0, 2)),
            ],
          ),
        PickerTheme.kebero => const _Base(
            primary: Color(0xFFE11D48),
            text: Color(0xFF111111),
            hoverBg: Color(0xFFFDE047),
            hoverText: Color(0xFF111111),
            disabledText: Color(0xFFC7C2B0),
            monthHeader: Color(0xFF111111),
            saveBorder: Color(0xFF111111),
            cancelBg: Color(0xFFFFFFFF),
            cancelText: Color(0xFF111111),
            cancelBorder: Color(0xFF111111),
            todayText: Color(0xFF111111),
            todayIndicator: Color(0xFF111111),
            inRangeBg: Color(0xFFFECDD3),
            inputBg: Color(0xFFFFFDF5),
            inputBorder: Color(0xFF111111),
            popupBg: Color(0xFFFFFDF5),
            popupBorder: Color(0xFF111111),
            headerBg: Color(0xFFFACC15),
            pillHoverBg: Color(0xFF111111),
            pillHoverText: Color(0xFFFACC15),
            iconButton: Color(0xFF111111),
            iconHover: Color(0xFFFACC15),
            weekday: Color(0xFF111111),
            mutedText: Color(0xFF111111),
            actionsBg: Color(0xFFFFFDF5),
            divider: Color(0xFF111111),
            timeSectionBg: Color(0xFFFFFDF5),
            timeBorder: Color(0xFF111111),
            selectBg: Color(0xFFFFFFFF),
            selectBorder: Color(0xFF111111),
            ink: Color(0xFF111111),
            popupShadow: [
              BoxShadow(color: Color(0xFF111111), offset: Offset(6, 6))
            ],
            selectedShadow: [
              BoxShadow(color: Color(0xFF111111), offset: Offset(3, 3)),
            ],
            buttonShadow: [
              BoxShadow(color: Color(0xFF111111), offset: Offset(3, 3)),
            ],
          ),
        PickerTheme.tibeb => const _Base(
            primary: Color(0xFF078930),
            text: Color(0xFF1C2A1F),
            hoverBg: Color(0xFFECF7EF),
            hoverText: Color(0xFF065F24),
            disabledText: Color(0xFFCBD5E1),
            monthHeader: Color(0xFF065F24),
            cancelBg: Color(0xFFFFFFFF),
            cancelText: Color(0xFF065F24),
            cancelBorder: Color(0xFFB7D9C0),
            todayText: Color(0xFFDA121A),
            todayIndicator: Color(0xFFDA121A),
            inRangeBg: Color(0x59FCDD09),
            inputBg: Color(0xFFFFFFFF),
            inputBorder: Color(0xFFB7D9C0),
            popupBg: Color(0xFFFFFFFF),
            popupBorder: Color(0xFFD6E6DA),
            pillHoverBg: Color(0xFFECF7EF),
            iconButton: Color(0xFF3F6B4B),
            iconHover: Color(0xFF0F172A),
            weekday: Color(0xFFB45309),
            mutedText: Color(0xFF3F6B4B),
            actionsBg: Color(0xFFFBFDF9),
            divider: Color(0xFFE3EEE5),
            timeSectionBg: Color(0xFFFBFDF9),
            timeBorder: Color(0xFFE3EEE5),
            selectBg: Color(0xFFFFFFFF),
            selectBorder: Color(0xFFCBD5E1),
            popupShadow: [
              BoxShadow(
                  color: Color(0x4D065F24),
                  blurRadius: 28,
                  offset: Offset(0, 12),
                  spreadRadius: -10),
            ],
          ),
        PickerTheme.kelal => const _Base(
            primary: Color(0xFF18181B),
            text: Color(0xFF27272A),
            hoverBg: Color(0xFFF4F4F5),
            hoverText: Color(0xFF18181B),
            disabledText: Color(0xFFD4D4D8),
            monthHeader: Color(0xFF18181B),
            cancelBg: Color(0xFFFFFFFF),
            cancelText: Color(0xFF52525B),
            cancelBorder: Color(0xFFE4E4E7),
            todayText: Color(0xFF18181B),
            todayIndicator: Color(0xFF18181B),
            inRangeBg: Color(0xFFF4F4F5),
            inputBg: Color(0xFFFFFFFF),
            inputBorder: Color(0xFFE4E4E7),
            popupBg: Color(0xFFFFFFFF),
            popupBorder: Color(0xFFE4E4E7),
            pillHoverBg: Color(0xFFF4F4F5),
            pillHoverText: Color(0xFF18181B),
            iconButton: Color(0xFF71717A),
            iconHover: Color(0xFF18181B),
            weekday: Color(0xFFA1A1AA),
            mutedText: Color(0xFF71717A),
            actionsBg: Color(0xFFFFFFFF),
            divider: Color(0xFFF4F4F5),
            timeSectionBg: Color(0xFFFFFFFF),
            timeBorder: Color(0xFFF4F4F5),
            selectBg: Color(0xFFFFFFFF),
            selectBorder: Color(0xFFE4E4E7),
            popupShadow: [
              BoxShadow(
                  color: Color(0x0F000000),
                  blurRadius: 3,
                  offset: Offset(0, 1)),
              BoxShadow(
                  color: Color(0x0A000000),
                  blurRadius: 2,
                  offset: Offset(0, 1)),
            ],
            selectedShadow: [],
          ),
        PickerTheme.abeba => const _Base(
            primary: Color(0xFFEC4899),
            text: Color(0xFF500724),
            hoverBg: Color(0xFFFCE7F3),
            hoverText: Color(0xFF9D174D),
            disabledText: Color(0xFFF5C6DD),
            monthHeader: Color(0xFFBE185D),
            cancelBg: Color(0xFFFFFFFF),
            cancelText: Color(0xFFBE185D),
            cancelBorder: Color(0xFFFBCFE8),
            todayText: Color(0xFFDB2777),
            todayIndicator: Color(0xFFF472B6),
            inRangeBg: Color(0xFFFDE3F0),
            inputBg: Color(0xFFFFF7FB),
            inputBorder: Color(0xFFFBCFE8),
            popupBg: Color(0xFFFFF7FB),
            popupBorder: Color(0xFFFBCFE8),
            headerBg: Color(0xFFFCE7F3),
            pillHoverBg: Color(0xFFFFFFFF),
            pillHoverText: Color(0xFFDB2777),
            iconButton: Color(0xFFDB2777),
            iconHover: Color(0xFF9D174D),
            weekday: Color(0xFFF472B6),
            mutedText: Color(0xFFBE185D),
            actionsBg: Color(0xFFFFF0F7),
            divider: Color(0xFFFCE7F3),
            timeSectionBg: Color(0xFFFFF0F7),
            timeBorder: Color(0xFFFCE7F3),
            selectBg: Color(0xFFFFFFFF),
            selectBorder: Color(0xFFFBCFE8),
            popupShadow: [
              BoxShadow(
                  color: Color(0x73EC4899),
                  blurRadius: 44,
                  offset: Offset(0, 20),
                  spreadRadius: -14),
            ],
            selectedShadow: [
              BoxShadow(
                  color: Color(0x80EC4899),
                  blurRadius: 12,
                  offset: Offset(0, 4)),
            ],
          ),
        PickerTheme.fidel => const _Base(
            primary: Color(0xFFB91C1C),
            text: Color(0xFF1C1917),
            selectedText: Color(0xFFB91C1C),
            selectedHoverText: Color(0xFF7F1D1D),
            hoverBg: Color(0xFFEFE4CC),
            hoverText: Color(0xFF1C1917),
            disabledText: Color(0xFFCBBD9F),
            monthHeader: Color(0xFF1C1917),
            cancelBg: Color(0x00000000),
            cancelText: Color(0xFF1C1917),
            cancelBorder: Color(0xFFA8916A),
            todayIndicator: Color(0xFFB91C1C),
            inRangeBg: Color(0x1AB91C1C),
            inputBg: Color(0xFFF8F1E1),
            inputBorder: Color(0xFFC9B68F),
            popupBg: Color(0xFFF8F1E1),
            popupBorder: Color(0xFFA8916A),
            pillHoverBg: Color(0xFFEFE4CC),
            pillHoverText: Color(0xFFB91C1C),
            iconButton: Color(0xFF57534E),
            iconHover: Color(0xFFB91C1C),
            weekday: Color(0xFFB91C1C),
            mutedText: Color(0xFF57534E),
            actionsBg: Color(0xFFF2E8D2),
            divider: Color(0xFFD9C8A5),
            timeSectionBg: Color(0xFFF2E8D2),
            timeBorder: Color(0xFFD9C8A5),
            selectBg: Color(0xFFF8F1E1),
            selectBorder: Color(0xFFC9B68F),
            // A second frame line around the page, like a manuscript border.
            popupShadow: [
              BoxShadow(color: Color(0xFFA8916A), spreadRadius: 5),
              BoxShadow(
                  color: Color(0x73443316),
                  blurRadius: 32,
                  offset: Offset(0, 16),
                  spreadRadius: -12),
            ],
            selectedShadow: [],
          ),
        PickerTheme.semay => const _Base(
            primary: Color(0xFF0284C7),
            text: Color(0xFF0C4A6E),
            hoverBg: Color(0xD9FFFFFF),
            hoverText: Color(0xFF075985),
            disabledText: Color(0xFFB4D6EA),
            monthHeader: Color(0xFF0C4A6E),
            cancelBg: Color(0xCCFFFFFF),
            cancelText: Color(0xFF075985),
            cancelBorder: Color(0xFFBAE6FD),
            todayIndicator: Color(0xFFF59E0B),
            inRangeAlpha: 0.14,
            inputBg: Color(0xE6FFFFFF),
            inputBorder: Color(0xFFBAE6FD),
            popupBg: Color(0xFFEEF7FF),
            popupGradient: LinearGradient(
              begin: Alignment(-0.17, -1),
              end: Alignment(0.17, 1),
              colors: [Color(0xFFDBEEFE), Color(0xFFEEF7FF), Color(0xFFFFFFFF)],
              stops: [0, 0.42, 1],
            ),
            popupBorder: Color(0xE6FFFFFF),
            pillHoverBg: Color(0xCCFFFFFF),
            pillHoverText: Color(0xFF0284C7),
            iconButton: Color(0xFF0369A1),
            iconHover: Color(0xFF0C4A6E),
            weekday: Color(0xFF38BDF8),
            mutedText: Color(0xFF0369A1),
            actionsBg: Color(0x99FFFFFF),
            divider: Color(0xB3BAE6FD),
            timeSectionBg: Color(0x73FFFFFF),
            timeBorder: Color(0xB3BAE6FD),
            selectBg: Color(0xE6FFFFFF),
            selectBorder: Color(0xFFBAE6FD),
            popupShadow: [
              BoxShadow(color: Color(0x140E7490), spreadRadius: 1),
              BoxShadow(
                  color: Color(0x660284C7),
                  blurRadius: 50,
                  offset: Offset(0, 24),
                  spreadRadius: -14),
            ],
          ),
      };
}

/// Every color the picker draws with, after applying the theme,
/// `primaryColor` and `customColors`.
@immutable
class PickerPalette {
  const PickerPalette._({
    required this.primary,
    required this.text,
    required this.selectedText,
    required this.hoverBg,
    required this.hoverText,
    required this.selectedHoverText,
    required this.disabledText,
    required this.monthHeader,
    required this.saveBg,
    required this.saveText,
    required this.saveBorder,
    required this.cancelBg,
    required this.cancelText,
    required this.cancelBorder,
    required this.todayBg,
    required this.todayText,
    required this.inRangeBg,
    required this.todayIndicator,
    required this.inputBg,
    required this.inputBorder,
    required this.inputFocusBorder,
    required this.inputDisabledBg,
    required this.inputDisabledText,
    required this.placeholder,
    required this.popupBg,
    required this.popupGradient,
    required this.popupBorder,
    required this.headerBg,
    required this.headerGradient,
    required this.dayText,
    required this.emptyDayText,
    required this.weekday,
    required this.iconButton,
    required this.iconHover,
    required this.pillHoverBg,
    required this.pillHoverText,
    required this.timeSectionBg,
    required this.timeBorder,
    required this.selectBg,
    required this.selectBorder,
    required this.selectText,
    required this.mutedText,
    required this.actionsBg,
    required this.divider,
    required this.ink,
    required this.popupShadow,
    required this.selectedShadow,
    required this.buttonShadow,
    required this.inputFocusShadow,
  });

  factory PickerPalette.resolve({
    required PickerTheme theme,
    Color? primaryColor,
    CustomColors? custom,
  }) {
    final b = _Base.of(theme);
    final look = PickerLook.of(theme);
    final primary = primaryColor ?? b.primary;
    final c = custom ?? const CustomColors();
    final text = c.text ?? b.text;
    final selectedText = c.selectedText ?? b.selectedText;
    return PickerPalette._(
      primary: primary,
      text: text,
      selectedText: selectedText,
      hoverBg: c.hoverBg ?? b.hoverBg,
      hoverText: c.hoverText ?? b.hoverText,
      selectedHoverText:
          c.selectedHoverText ?? b.selectedHoverText ?? selectedText,
      disabledText: c.disabledText ?? b.disabledText,
      monthHeader: c.monthHeader ?? b.monthHeader,
      saveBg: c.saveBtnBg ?? primary,
      saveText: c.saveBtnText ?? b.saveText,
      saveBorder: b.saveBorder,
      cancelBg: c.cancelBtnBg ?? b.cancelBg,
      cancelText: c.cancelBtnText ?? b.cancelText,
      cancelBorder: b.cancelBorder,
      todayBg: c.todayBtnBg ?? const Color(0x00000000),
      todayText: c.todayBtnText ?? b.todayText ?? primary,
      inRangeBg: c.inRangeBg ??
          b.inRangeBg ??
          primary.withValues(alpha: b.inRangeAlpha),
      todayIndicator: c.todayIndicator ?? b.todayIndicator ?? primary,
      inputBg: c.inputBg ?? b.inputBg,
      inputBorder: c.inputBorder ?? b.inputBorder,
      inputFocusBorder: c.inputFocusBorder ?? primary,
      inputDisabledBg: b.inputDisabledBg,
      inputDisabledText: const Color(0xFF94A3B8),
      placeholder: b.placeholder,
      popupBg: b.popupBg,
      popupGradient: b.popupGradient,
      popupBorder: b.popupBorder,
      headerBg: b.headerBg,
      headerGradient: b.headerGradient,
      dayText: c.text ?? b.dayText ?? text,
      emptyDayText: c.disabledText ?? b.emptyDayText ?? b.disabledText,
      weekday: b.weekday,
      iconButton: b.iconButton,
      iconHover: b.iconHover,
      pillHoverBg: b.pillHoverBg,
      pillHoverText: b.pillHoverText ?? primary,
      timeSectionBg: b.timeSectionBg,
      timeBorder: b.timeBorder,
      selectBg: b.selectBg,
      selectBorder: b.selectBorder,
      selectText: b.selectText ?? text,
      mutedText: b.mutedText,
      actionsBg: b.actionsBg,
      divider: b.divider,
      ink: b.ink,
      popupShadow: b.popupShadow,
      selectedShadow: b.selectedShadow ??
          [
            BoxShadow(
                color: primary.withValues(alpha: 0.35),
                blurRadius: 6,
                offset: const Offset(0, 2)),
          ],
      buttonShadow: b.buttonShadow,
      inputFocusShadow: look.hardShadow
          ? [BoxShadow(color: b.ink ?? text, offset: const Offset(3, 3))]
          : [
              BoxShadow(
                  color: primary.withValues(
                      alpha: theme == PickerTheme.kelal ? 0.08 : 0.18),
                  spreadRadius: 3),
            ],
    );
  }

  /// Colors from the app's [Theme] (see `AmharicDatePicker.matchAppTheme`).
  /// [primaryColor] and [custom] still apply on top.
  factory PickerPalette.fromApp(
    ThemeData app, {
    required PickerTheme theme,
    Color? primaryColor,
    CustomColors? custom,
  }) {
    final cs = app.colorScheme;
    final c = custom ?? const CustomColors();
    final primary = primaryColor ?? cs.primary;
    final onPrimary = primaryColor == null
        ? cs.onPrimary
        : (ThemeData.estimateBrightnessForColor(primary) == Brightness.dark
            ? const Color(0xFFFFFFFF)
            : const Color(0xFF000000));
    final text = c.text ?? cs.onSurface;
    final muted = cs.onSurfaceVariant;
    final disabled = cs.onSurface.withValues(alpha: 0.38);
    final hover = cs.onSurface.withValues(alpha: 0.08);
    final border = cs.outlineVariant;
    final selectedText = c.selectedText ?? onPrimary;
    final look = PickerLook.of(theme);
    return PickerPalette._(
      primary: primary,
      text: text,
      selectedText: selectedText,
      hoverBg: c.hoverBg ?? hover,
      hoverText: c.hoverText ?? text,
      selectedHoverText: c.selectedHoverText ?? selectedText,
      disabledText: c.disabledText ?? disabled,
      monthHeader: c.monthHeader ?? text,
      saveBg: c.saveBtnBg ?? primary,
      saveText: c.saveBtnText ?? onPrimary,
      saveBorder: null,
      cancelBg: c.cancelBtnBg ?? cs.surface,
      cancelText: c.cancelBtnText ?? text,
      cancelBorder: cs.outline,
      todayBg: c.todayBtnBg ?? const Color(0x00000000),
      todayText: c.todayBtnText ?? primary,
      inRangeBg: c.inRangeBg ?? primary.withValues(alpha: 0.16),
      todayIndicator: c.todayIndicator ?? primary,
      inputBg: c.inputBg ?? cs.surface,
      inputBorder: c.inputBorder ?? cs.outline,
      inputFocusBorder: c.inputFocusBorder ?? primary,
      inputDisabledBg: cs.onSurface.withValues(alpha: 0.04),
      inputDisabledText: disabled,
      placeholder: app.hintColor,
      popupBg: cs.surface,
      popupGradient: null,
      popupBorder: border,
      headerBg: null,
      headerGradient: null,
      dayText: c.text ?? text,
      emptyDayText: c.disabledText ?? disabled,
      weekday: muted,
      iconButton: muted,
      iconHover: primary,
      pillHoverBg: hover,
      pillHoverText: primary,
      timeSectionBg: cs.surfaceContainerHighest.withValues(alpha: 0.4),
      timeBorder: border,
      selectBg: cs.surface,
      selectBorder: border,
      selectText: text,
      mutedText: muted,
      actionsBg: cs.surface,
      divider: app.dividerColor,
      ink: null,
      popupShadow: const [
        BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 24,
            offset: Offset(0, 8),
            spreadRadius: -4),
      ],
      selectedShadow: const [],
      buttonShadow: const [],
      inputFocusShadow: look.hardShadow
          ? [BoxShadow(color: text, offset: const Offset(3, 3))]
          : [
              BoxShadow(color: primary.withValues(alpha: 0.18), spreadRadius: 3)
            ],
    );
  }

  final Color primary, text, selectedText, hoverBg, hoverText;
  final Color selectedHoverText, disabledText, monthHeader;
  final Color saveBg, saveText, cancelBg, cancelText, cancelBorder;
  final Color? saveBorder;
  final Color todayBg, todayText, inRangeBg, todayIndicator;
  final Color inputBg, inputBorder, inputFocusBorder;
  final Color inputDisabledBg, inputDisabledText, placeholder;
  final Color popupBg, popupBorder, dayText, emptyDayText, weekday;
  final Gradient? popupGradient, headerGradient;
  final Color? headerBg;
  final Color iconButton, iconHover, pillHoverBg, pillHoverText;
  final Color timeSectionBg, timeBorder;
  final Color selectBg, selectBorder, selectText, mutedText;
  final Color actionsBg, divider;

  /// The outline color of the brutalist theme (kebero), else `null`.
  final Color? ink;
  final List<BoxShadow> popupShadow, selectedShadow, buttonShadow;
  final List<BoxShadow> inputFocusShadow;

  /// A gradient from a lighter tint of [color] to [color], or from a darker
  /// shade when [darker] is true.
  static Gradient tint(Color color, {bool darker = false}) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          darker
              ? Color.lerp(color, const Color(0xFF000000), 0.3)!
              : Color.lerp(color, const Color(0xFFFFFFFF), 0.45)!,
          color,
        ],
      );
}

/// Paints the woven green / gold / red tibeb stripe.
class TibebStripe extends StatelessWidget {
  const TibebStripe({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(
        height: 7,
        width: double.infinity,
        child: CustomPaint(painter: _StripePainter()),
      );
}

class _StripePainter extends CustomPainter {
  const _StripePainter();

  static const _colors = [
    Color(0xFF078930),
    Color(0xFFFCDD09),
    Color(0xFFDA121A)
  ];

  @override
  void paint(Canvas canvas, Size size) {
    const block = 14.0;
    final paint = Paint();
    var i = 0;
    for (var x = 0.0; x < size.width; x += block, i++) {
      paint.color = _colors[i % 3];
      canvas.drawRect(Rect.fromLTWH(x, 0, block, size.height), paint);
    }
    // Light diagonal threads over the blocks.
    final thread = Paint()
      ..color = const Color(0x8CFFFFFF)
      ..strokeWidth = 1.4;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (var x = -size.height; x < size.width + size.height; x += 6) {
      canvas.drawLine(
          Offset(x, size.height), Offset(x + size.height, 0), thread);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StripePainter oldDelegate) => false;
}

/// Dimensions for one [PickerSize].
@immutable
class PickerMetrics {
  const PickerMetrics._({
    required this.width,
    required this.daySize,
    required this.dualDayHeight,
    required this.dayFont,
    required this.altDayFont,
    required this.inputFont,
    required this.pillFont,
    required this.weekdayFont,
    required this.gridFont,
    required this.buttonFont,
    required this.inputVPadding,
    required this.controlHeight,
  });

  factory PickerMetrics.of(PickerSize size) => switch (size) {
        PickerSize.small => const PickerMetrics._(
            width: 270,
            daySize: 30,
            dualDayHeight: 34,
            dayFont: 12.5, //
            altDayFont: 8.5,
            inputFont: 13,
            pillFont: 13.5,
            weekdayFont: 11,
            gridFont: 12.5,
            buttonFont: 12,
            inputVPadding: 7,
            controlHeight: 34),
        PickerSize.medium => const PickerMetrics._(
            width: 320,
            daySize: 36,
            dualDayHeight: 40,
            dayFont: 14, //
            altDayFont: 9.5,
            inputFont: 14,
            pillFont: 15,
            weekdayFont: 12,
            gridFont: 13.5,
            buttonFont: 13,
            inputVPadding: 9,
            controlHeight: 38),
        PickerSize.large => const PickerMetrics._(
            width: 360,
            daySize: 40,
            dualDayHeight: 44,
            dayFont: 15, //
            altDayFont: 10.5,
            inputFont: 15,
            pillFont: 16,
            weekdayFont: 13,
            gridFont: 14.5,
            buttonFont: 13.5,
            inputVPadding: 11,
            controlHeight: 42),
      };

  final double width, daySize, dualDayHeight, dayFont, altDayFont;
  final double inputFont, pillFont, weekdayFont, gridFont, buttonFont;
  final double inputVPadding;

  /// Height of the time selectors and the period toggle.
  final double controlHeight;
}
