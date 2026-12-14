import 'package:cloud_firestore/cloud_firestore.dart';

class SystemSettings {
  final String settingsId;
  final double maxWeeklyHours;
  final int workingHoursStart;
  final int workingHoursEnd;
  final bool allowCustomSchedules;
  final bool enableAttendanceTracking;
  final String timezone;
  final int weekStartDay;

  // Scheduling rules.
  final int maxConsecutiveWorkingDays;
  final double maxOvertimeHoursPerWeek;
  final bool allowScheduleOverride;
  final bool allowLongShifts;
  final bool allowSplitShifts;

  /// Longest continuous stretch of work in hours (back-to-back shifts count
  /// as one). 0 = no limit.
  final double maxDailyHours;

  /// Shortest rest between two shifts of the same person, in hours. 0 = off.
  final double minRestHours;

  /// Lets one person work two shifts back to back (a "double", e.g. 16 or 24
  /// hours). Off by default: the daily and rest limits apply.
  final bool allowDoubleShifts;

  /// Hours of a normal working day; hours worked beyond it on one day are
  /// shown as extra.
  final double baseDailyHours;

  /// Publishing is refused while the week has must-fix problems. When off,
  /// the manager sees them and must confirm "publish anyway".
  final bool blockPublishWithErrors;

  /// Country calling code used to turn local phone numbers (0100...) into
  /// WhatsApp numbers. Digits only, no "+".
  final String whatsappCountryCode;

  final DateTime updatedAt;
  final String updatedBy;

  SystemSettings({
    required this.settingsId,
    required this.maxWeeklyHours,
    required this.workingHoursStart,
    required this.workingHoursEnd,
    required this.allowCustomSchedules,
    required this.enableAttendanceTracking,
    required this.timezone,
    required this.weekStartDay,
    this.maxConsecutiveWorkingDays = 6,
    this.maxOvertimeHoursPerWeek = 0,
    this.allowScheduleOverride = true,
    this.allowLongShifts = true,
    this.allowSplitShifts = true,
    this.maxDailyHours = 12,
    this.minRestHours = 11,
    this.allowDoubleShifts = false,
    this.baseDailyHours = 8,
    this.blockPublishWithErrors = false,
    this.whatsappCountryCode = '20',
    required this.updatedAt,
    required this.updatedBy,
  });

  /// Single source of truth for the built-in defaults, used whenever the
  /// settings document does not exist yet.
  factory SystemSettings.defaults({String updatedBy = ''}) => SystemSettings(
        settingsId: 'default',
        maxWeeklyHours: 48,
        workingHoursStart: 480,
        workingHoursEnd: 1320,
        allowCustomSchedules: true,
        enableAttendanceTracking: false,
        timezone: 'UTC',
        weekStartDay: 6,
        updatedAt: DateTime.now(),
        updatedBy: updatedBy,
      );

  factory SystemSettings.fromMap(String id, Map<String, dynamic> d) {
    return SystemSettings(
      settingsId: id,
      maxWeeklyHours: (d['maxWeeklyHours'] as num?)?.toDouble() ?? 48,
      workingHoursStart: d['workingHoursStart'] as int? ?? 480,
      workingHoursEnd: d['workingHoursEnd'] as int? ?? 1320,
      allowCustomSchedules: d['allowCustomSchedules'] as bool? ?? true,
      enableAttendanceTracking: d['enableAttendanceTracking'] as bool? ?? false,
      timezone: d['timezone'] as String? ?? 'UTC',
      weekStartDay: d['weekStartDay'] as int? ?? 6,
      maxConsecutiveWorkingDays: d['maxConsecutiveWorkingDays'] as int? ?? 6,
      maxOvertimeHoursPerWeek:
          (d['maxOvertimeHoursPerWeek'] as num?)?.toDouble() ?? 0,
      allowScheduleOverride: d['allowScheduleOverride'] as bool? ?? true,
      allowLongShifts: d['allowLongShifts'] as bool? ?? true,
      allowSplitShifts: d['allowSplitShifts'] as bool? ?? true,
      maxDailyHours: (d['maxDailyHours'] as num?)?.toDouble() ?? 12,
      minRestHours: (d['minRestHours'] as num?)?.toDouble() ?? 11,
      allowDoubleShifts: d['allowDoubleShifts'] as bool? ?? false,
      baseDailyHours: (d['baseDailyHours'] as num?)?.toDouble() ?? 8,
      blockPublishWithErrors: d['blockPublishWithErrors'] as bool? ?? false,
      whatsappCountryCode: d['whatsappCountryCode'] as String? ?? '20',
      updatedAt: d['updatedAt'] != null
          ? (d['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedBy: d['updatedBy'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'maxWeeklyHours': maxWeeklyHours,
        'workingHoursStart': workingHoursStart,
        'workingHoursEnd': workingHoursEnd,
        'allowCustomSchedules': allowCustomSchedules,
        'enableAttendanceTracking': enableAttendanceTracking,
        'timezone': timezone,
        'weekStartDay': weekStartDay,
        'maxConsecutiveWorkingDays': maxConsecutiveWorkingDays,
        'maxOvertimeHoursPerWeek': maxOvertimeHoursPerWeek,
        'allowScheduleOverride': allowScheduleOverride,
        'allowLongShifts': allowLongShifts,
        'allowSplitShifts': allowSplitShifts,
        'maxDailyHours': maxDailyHours,
        'minRestHours': minRestHours,
        'allowDoubleShifts': allowDoubleShifts,
        'baseDailyHours': baseDailyHours,
        'blockPublishWithErrors': blockPublishWithErrors,
        'whatsappCountryCode': whatsappCountryCode,
        'updatedAt': Timestamp.fromDate(updatedAt),
        'updatedBy': updatedBy,
      };
}
