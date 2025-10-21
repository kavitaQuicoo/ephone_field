import 'package:intl/intl.dart';

class DateFilterOptionModel {
  final String name;
  final String label;
  final DateTime from;
  final DateTime to;
  final String dateFormate;

  const DateFilterOptionModel._({
    required this.name,
    required this.label,
    required this.from,
    required this.to,
    required this.dateFormate,
  });

  static String formatDate(DateTime date) =>
      DateFormat('yyyy-MM-dd').format(date);

  static final DateTime _now = DateTime.now();

  /// Start of week (Monday)
  static DateTime get _startOfWeek =>
      _now.subtract(Duration(days: _now.weekday - 1));
  static DateTime get _endOfWeek =>
      _startOfWeek.add(const Duration(days: 6));

  /// Last week
  static DateTime get _startOfLastWeek =>
      _startOfWeek.subtract(const Duration(days: 7));
  static DateTime get _endOfLastWeek =>
      _startOfWeek.subtract(const Duration(days: 1));

  /// Start & end of current month
  static DateTime get _startOfMonth => DateTime(_now.year, _now.month, 1);
  static DateTime get _endOfMonth =>
      DateTime(_now.year, _now.month + 1, 0); // last day of month

  /// Last month
  static DateTime get _startOfLastMonth =>
      DateTime(_now.year, _now.month - 1, 1);
  static DateTime get _endOfLastMonth =>
      DateTime(_now.year, _now.month, 0);

  /// Start & end of year
  static DateTime get _startOfYear => DateTime(_now.year, 1, 1);
  static DateTime get _endOfYear => DateTime(_now.year, 12, 31);

  /// Last year
  static DateTime get _startOfLastYear => DateTime(_now.year - 1, 1, 1);
  static DateTime get _endOfLastYear => DateTime(_now.year - 1, 12, 31);

  static final List<DateFilterOptionModel> allOptions = [
    DateFilterOptionModel._(
      name: 'today',
      label: 'Today',
      from: DateTime(_now.year, _now.month, _now.day),
      to: DateTime(_now.year, _now.month, _now.day),
      dateFormate: DateFormat('dd MMM, yyyy').format(_now),
    ),
    DateFilterOptionModel._(
      name: 'yesterday',
      label: 'Yesterday',
      from: DateTime(_now.year, _now.month, _now.day).subtract(const Duration(days: 1)),
      to: DateTime(_now.year, _now.month, _now.day).subtract(const Duration(days: 1)),
      dateFormate: DateFormat('dd MMM, yyyy').format(_now.subtract(const Duration(days: 1))),
    ),
    DateFilterOptionModel._(
      name: 'last7Days',
      label: 'Last 7 Days',
      from: _now.subtract(const Duration(days: 7)),
      to: _now,
      dateFormate: "${DateFormat('dd MMM, yyyy').format(_now.subtract(const Duration(days: 7)))} - ${DateFormat('dd MMM, yyyy').format(_now)}",
    ),
    DateFilterOptionModel._(
      name: 'last30Days',
      label: 'Last 30 Days',
      from: _now.subtract(const Duration(days: 30)),
      to: _now,
      dateFormate: "${DateFormat('dd MMM, yyyy').format(_now.subtract(const Duration(days: 30)))} - ${DateFormat('dd MMM, yyyy').format(_now)}",
    ),

  
    DateFilterOptionModel._(
      name: 'custom',
      label: 'Custom Range',
      from: DateTime(0),
      to: DateTime(0),
      dateFormate: 'Custom',
    ),
  ];

  static DateFilterOptionModel get today => allOptions.firstWhere((e) => e.name == 'today');
  static DateFilterOptionModel get yesterday => allOptions.firstWhere((e) => e.name == 'yesterday');
  static DateFilterOptionModel get last7Days => allOptions.firstWhere((e) => e.name == 'last7Days');
  static DateFilterOptionModel get last30Days => allOptions.firstWhere((e) => e.name == 'last30Days');
  static DateFilterOptionModel get thisWeek => allOptions.firstWhere((e) => e.name == 'thisWeek');
  static DateFilterOptionModel get lastWeek => allOptions.firstWhere((e) => e.name == 'lastWeek');
  static DateFilterOptionModel get thisMonth => allOptions.firstWhere((e) => e.name == 'thisMonth');
  static DateFilterOptionModel get lastMonth => allOptions.firstWhere((e) => e.name == 'lastMonth');
  static DateFilterOptionModel get thisYear => allOptions.firstWhere((e) => e.name == 'thisYear');
  static DateFilterOptionModel get lastYear => allOptions.firstWhere((e) => e.name == 'lastYear');
  static DateFilterOptionModel get custom => allOptions.firstWhere((e) => e.name == 'custom');

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DateFilterOptionModel &&
          name == other.name &&
          from == other.from &&
          to == other.to;

  @override
  int get hashCode => Object.hash(name, from, to);
}
