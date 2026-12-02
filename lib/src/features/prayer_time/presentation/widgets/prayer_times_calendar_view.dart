import "package:adhan_dart/adhan_dart.dart";
import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/core/utils/number_localization.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";
import "package:hijri/hijri_calendar.dart";
import "package:intl/intl.dart";

class PrayerTimesCalenderView extends StatefulWidget {
  final PrayerTimes prayerTimes;
  const PrayerTimesCalenderView({super.key, required this.prayerTimes});

  @override
  State<PrayerTimesCalenderView> createState() =>
      _PrayerTimesCalenderViewState();
}

class _PrayerTimesCalenderViewState extends State<PrayerTimesCalenderView> {
  static const double _rowHeight = 56.0;
  static const double _dateColWidth = 124.0;
  static const double _prayerColWidth = 92.0;

  late DateTime _selectedMonth;
  late final ScrollController _headerHScroll;
  late final ScrollController _bodyHScroll;
  late final ScrollController _verticalController;
  bool _isSyncingScroll = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month, 1);
    _headerHScroll = ScrollController()..addListener(_syncFromHeader);
    _bodyHScroll = ScrollController()..addListener(_syncFromBody);
    _verticalController = ScrollController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _verticalController.hasClients) {
        final targetOffset = ((now.day - 1) * _rowHeight).clamp(
          0.0,
          _verticalController.position.maxScrollExtent,
        );
        _verticalController.jumpTo(targetOffset);
      }
    });
  }

  void _syncFromHeader() {
    if (_isSyncingScroll || !_bodyHScroll.hasClients) return;
    _isSyncingScroll = true;
    _bodyHScroll.jumpTo(_headerHScroll.offset);
    _isSyncingScroll = false;
  }

  void _syncFromBody() {
    if (_isSyncingScroll || !_headerHScroll.hasClients) return;
    _isSyncingScroll = true;
    _headerHScroll.jumpTo(_bodyHScroll.offset);
    _isSyncingScroll = false;
  }

  @override
  void dispose() {
    _headerHScroll.dispose();
    _bodyHScroll.dispose();
    _verticalController.dispose();
    super.dispose();
  }

  void _previousMonth() {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month - 1,
        1,
      );
    });
  }

  void _nextMonth() {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + 1,
        1,
      );
    });
  }

  void _jumpToToday() {
    final now = DateTime.now();
    setState(() {
      _selectedMonth = DateTime(now.year, now.month, 1);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_verticalController.hasClients) {
        final targetOffset = ((now.day - 1) * _rowHeight).clamp(
          0.0,
          _verticalController.position.maxScrollExtent,
        );
        _verticalController.animateTo(
          targetOffset,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeState = context.watch<ThemeCubit>().state;
    final isDark = Theme.brightnessOf(context) == Brightness.dark;
    final l10n = AppLocalizations.of(context);

    final daysInMonth = DateUtils.getDaysInMonth(
      _selectedMonth.year,
      _selectedMonth.month,
    );
    final monthTitle = DateFormat(
      "MMMM yyyy",
      l10n.localeName,
    ).format(_selectedMonth);
    final today = DateTime.now();

    final prayers = [
      Prayer.fajr,
      Prayer.sunrise,
      Prayer.dhuhr,
      Prayer.asr,
      Prayer.maghrib,
      Prayer.isha,
    ];

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF121212)
          : const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(
          l10n.prayerTimesCalender,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            tooltip: l10n.jumpToToday,
            onPressed: _jumpToToday,
            icon: Icon(
              FluentIcons.calendar_today_24_regular,
              color: themeState.primary,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 1. Month Switcher Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : Colors.grey.shade200,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isDark ? 0.2 : 0.03,
                      ),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: _previousMonth,
                      icon: const Icon(FluentIcons.chevron_left_20_regular),
                      splashRadius: 20,
                    ),
                    Text(
                      monthTitle,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.grey.shade900,
                      ),
                    ),
                    IconButton(
                      onPressed: _nextMonth,
                      icon: const Icon(FluentIcons.chevron_right_20_regular),
                      splashRadius: 20,
                    ),
                  ],
                ),
              ),
            ),

            const Gap(4),

            // 2. Table Container
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : Colors.grey.shade200,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isDark ? 0.2 : 0.04,
                        ),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Frozen Top Header: Sticky Date Header + Horizontally Synced Prayer Headers
                      Container(
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF242424)
                              : const Color(0xFFF3F5F7),
                          border: Border(
                            bottom: BorderSide(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.08)
                                  : Colors.grey.shade300,
                            ),
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          children: [
                            Container(
                              width: _dateColWidth,
                              padding: const EdgeInsets.only(left: 12, right: 6),
                              decoration: BoxDecoration(
                                border: Border(
                                  right: BorderSide(
                                    color: isDark
                                        ? Colors.white.withValues(alpha: 0.08)
                                        : Colors.grey.shade300,
                                  ),
                                ),
                              ),
                              child: Text(
                                l10n.dateAndHijri,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? Colors.white
                                      : Colors.grey.shade900,
                                ),
                              ),
                            ),
                            Expanded(
                              child: SingleChildScrollView(
                                controller: _headerHScroll,
                                scrollDirection: Axis.horizontal,
                                physics: const ClampingScrollPhysics(),
                                child: Row(
                                  children: prayers
                                      .map(
                                        (prayer) => _buildHeaderCell(
                                          _getPrayerName(prayer, l10n),
                                          _prayerColWidth,
                                          isDark,
                                          themeState,
                                        ),
                                      )
                                      .toList(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Body: Vertically Scrollable Rows with Sticky Date Column on Left
                      Expanded(
                        child: Scrollbar(
                          controller: _verticalController,
                          child: SingleChildScrollView(
                            controller: _verticalController,
                            child: Builder(
                              builder: (context) {
                                final timeFormatter = DateFormat.jm(
                                  l10n.localeName,
                                );
                                final gregorianFormatter = DateFormat(
                                  "d EEE",
                                  l10n.localeName,
                                );
                                final dayPrayerList = List.generate(
                                  daysInMonth,
                                  (index) {
                                    final date = DateTime(
                                      _selectedMonth.year,
                                      _selectedMonth.month,
                                      index + 1,
                                    );
                                    return PrayerTimes(
                                      date: date,
                                      coordinates:
                                          widget.prayerTimes.coordinates,
                                      calculationParameters: widget
                                          .prayerTimes
                                          .calculationParameters,
                                    );
                                  },
                                );

                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Sticky Left Column (Gregorian + Hijri Date)
                                    SizedBox(
                                      width: _dateColWidth,
                                      child: Column(
                                        children: List.generate(daysInMonth, (
                                          index,
                                        ) {
                                          final date = DateTime(
                                            _selectedMonth.year,
                                            _selectedMonth.month,
                                            index + 1,
                                          );
                                          final isToday =
                                              date.year == today.year &&
                                              date.month == today.month &&
                                              date.day == today.day;
                                          final hijri = HijriCalendar.fromDate(
                                            date,
                                          );
                                          final gregorianStr =
                                              gregorianFormatter.format(date);
                                          final hijriStr =
                                              "${localizedNumber(context, hijri.hDay)} ${hijri.shortMonthName}";

                                          return Container(
                                            height: _rowHeight,
                                            padding: const EdgeInsets.only(
                                              left: 12,
                                              right: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: isToday
                                                  ? themeState.primary
                                                        .withValues(
                                                          alpha: isDark
                                                              ? 0.18
                                                              : 0.08,
                                                        )
                                                  : (index.isEven
                                                        ? (isDark
                                                              ? Colors
                                                                    .transparent
                                                              : Colors.white)
                                                        : (isDark
                                                              ? Colors.white
                                                                    .withValues(
                                                                      alpha:
                                                                          0.02,
                                                                    )
                                                              : const Color(
                                                                  0xFFFAFBFC,
                                                                ))),
                                              border: Border(
                                                left: isToday
                                                    ? BorderSide(
                                                        color:
                                                            themeState.primary,
                                                        width: 3.5,
                                                      )
                                                    : BorderSide.none,
                                                right: BorderSide(
                                                  color: isDark
                                                      ? Colors.white.withValues(
                                                          alpha: 0.08,
                                                        )
                                                      : Colors.grey.shade200,
                                                ),
                                                bottom: BorderSide(
                                                  color: isDark
                                                      ? Colors.white.withValues(
                                                          alpha: 0.04,
                                                        )
                                                      : Colors.grey.shade100,
                                                ),
                                              ),
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Row(
                                                  children: [
                                                    Flexible(
                                                      child: Text(
                                                        gregorianStr,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: TextStyle(
                                                          fontSize: 12.5,
                                                          fontWeight: isToday
                                                              ? FontWeight.bold
                                                              : FontWeight.w600,
                                                          color: isToday
                                                              ? themeState
                                                                    .primary
                                                              : (isDark
                                                                    ? Colors
                                                                          .white
                                                                    : Colors
                                                                          .grey
                                                                          .shade900),
                                                        ),
                                                      ),
                                                    ),
                                                    if (isToday) ...[
                                                      const Gap(4),
                                                      Container(
                                                        padding:
                                                            const EdgeInsets.symmetric(
                                                              horizontal: 4,
                                                              vertical: 1,
                                                            ),
                                                        decoration: BoxDecoration(
                                                          color: themeState
                                                              .primary,
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                4,
                                                              ),
                                                        ),
                                                        child: Text(
                                                          l10n.today
                                                              .toUpperCase(),
                                                          style:
                                                              const TextStyle(
                                                                fontSize: 7.5,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                color: Colors
                                                                    .white,
                                                              ),
                                                        ),
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                                const Gap(1),
                                                Text(
                                                  hijriStr,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 10.5,
                                                    color: isDark
                                                        ? Colors.grey.shade400
                                                        : Colors.grey.shade500,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }),
                                      ),
                                    ),

                                    // Horizontally Scrollable Prayer Columns
                                    Expanded(
                                      child: Scrollbar(
                                        controller: _bodyHScroll,
                                        thumbVisibility: true,
                                        child: SingleChildScrollView(
                                          controller: _bodyHScroll,
                                          scrollDirection: Axis.horizontal,
                                          physics:
                                              const ClampingScrollPhysics(),
                                          child: Column(
                                            children: List.generate(
                                              daysInMonth,
                                              (index) {
                                                final date = DateTime(
                                                  _selectedMonth.year,
                                                  _selectedMonth.month,
                                                  index + 1,
                                                );
                                                final isToday =
                                                    date.year == today.year &&
                                                    date.month == today.month &&
                                                    date.day == today.day;
                                                final dailyPrayerTimes =
                                                    dayPrayerList[index];

                                                return Container(
                                                  height: _rowHeight,
                                                  decoration: BoxDecoration(
                                                    color: isToday
                                                        ? themeState.primary
                                                              .withValues(
                                                                alpha: isDark
                                                                    ? 0.18
                                                                    : 0.08,
                                                              )
                                                        : (index.isEven
                                                              ? (isDark
                                                                    ? Colors
                                                                          .transparent
                                                                    : Colors
                                                                          .white)
                                                              : (isDark
                                                                    ? Colors
                                                                          .white
                                                                          .withValues(
                                                                            alpha:
                                                                                0.02,
                                                                          )
                                                                    : const Color(
                                                                        0xFFFAFBFC,
                                                                      ))),
                                                    border: Border(
                                                      bottom: BorderSide(
                                                        color: isDark
                                                            ? Colors.white
                                                                  .withValues(
                                                                    alpha: 0.04,
                                                                  )
                                                            : Colors
                                                                  .grey
                                                                  .shade100,
                                                      ),
                                                    ),
                                                  ),
                                                  child: Row(
                                                    children: prayers.map((
                                                      prayer,
                                                    ) {
                                                      final time =
                                                          dailyPrayerTimes
                                                              .timeForPrayer(
                                                                prayer,
                                                              );
                                                      final timeStr =
                                                          time != null
                                                          ? timeFormatter
                                                                .format(
                                                                  time.toLocal(),
                                                                )
                                                          : "--";

                                                      return SizedBox(
                                                        width: _prayerColWidth,
                                                        child: Center(
                                                          child: Text(
                                                            timeStr,
                                                            style: TextStyle(
                                                              fontSize: 12.5,
                                                              fontWeight:
                                                                  isToday
                                                                  ? FontWeight
                                                                        .bold
                                                                  : FontWeight
                                                                        .w500,
                                                              color: isToday
                                                                  ? themeState
                                                                        .primary
                                                                  : (isDark
                                                                        ? Colors
                                                                              .grey
                                                                              .shade200
                                                                        : Colors
                                                                              .grey
                                                                              .shade800),
                                                            ),
                                                          ),
                                                        ),
                                                      );
                                                    }).toList(),
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Gap(12),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCell(
    String title,
    double width,
    bool isDark,
    dynamic themeState,
  ) {
    return SizedBox(
      width: width,
      child: Center(
        child: Text(
          title,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.grey.shade900,
          ),
        ),
      ),
    );
  }

  String _getPrayerName(Prayer prayer, AppLocalizations l10n) {
    switch (prayer) {
      case Prayer.fajr:
        return l10n.fajr;
      case Prayer.sunrise:
        return l10n.sunrise;
      case Prayer.dhuhr:
        return l10n.dhuhr;
      case Prayer.asr:
        return l10n.asr;
      case Prayer.maghrib:
        return l10n.maghrib;
      case Prayer.isha:
        return l10n.isha;
      default:
        return prayer.name;
    }
  }
}
