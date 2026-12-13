import 'package:reception_workforce_scheduler/features/shifts/domain/work_periods.dart';

class Employee {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final DateTime hireDate;
  final double maxWeeklyHours;

  /// Areas this employee is qualified to work. Empty means every area.
  final List<String> allowedAreaIds;

  /// Preferred areas in priority order (index 0 = highest). Independent of
  /// [allowedAreaIds]; the generator only uses ranks as a soft score.
  final List<String> preferredAreaIds;

  final bool isActive;

  /// False for people the generator must leave out (e.g. the reception
  /// manager). They can still be placed by hand when needed.
  final bool autoSchedule;

  /// Fixed place per part of the day ('morning' / 'evening' / 'night' to an
  /// area id). A part with no entry has no fixed place.
  final Map<String, String> homeAreas;

  /// Shift templates this person normally works (e.g. 8-3, 8-10). Empty
  /// means the plain shift of whatever part of the day is being filled.
  final List<String> usualShiftIds;

  /// Weekly days off (DateTime.monday ... DateTime.sunday). The generator
  /// leaves these days free; a shift placed by hand on one is allowed but
  /// shows up in the alerts and the week report.
  final List<int> daysOff;

  /// Small profile photo: base64 JPEG, empty when there is none.
  final String photo;

  final String employeeCode;
  final String notes;
  final String authUid;
  final DateTime createdAt;
  final DateTime updatedAt;

  Employee({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.hireDate,
    required this.maxWeeklyHours,
    this.allowedAreaIds = const [],
    this.preferredAreaIds = const [],
    required this.isActive,
    this.autoSchedule = true,
    this.homeAreas = const {},
    this.usualShiftIds = const [],
    this.daysOff = const [DateTime.friday],
    this.photo = '',
    this.employeeCode = '',
    this.notes = '',
    this.authUid = '',
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  String get fullName => '$firstName $lastName'.trim();

  /// Whether this employee profile is linked to a Firebase Auth account.
  bool get hasAccount => authUid.isNotEmpty;

  /// Whether the employee is allowed to work in [areaId]. An employee with
  /// no explicit allowed areas may work everywhere (existing behavior).
  /// A fixed place always counts as allowed.
  bool isAllowedInArea(String areaId) =>
      allowedAreaIds.isEmpty ||
      allowedAreaIds.contains(areaId) ||
      homeAreas.containsValue(areaId);

  /// Soft rank for [areaId]: 0 = highest preference. Unlisted areas rank
  /// after every listed one. An empty preference list is neutral (all 0).
  int preferenceRank(String areaId) {
    if (preferredAreaIds.isEmpty) return 0;
    final index = preferredAreaIds.indexOf(areaId);
    return index >= 0 ? index : preferredAreaIds.length;
  }

  /// The fixed place for [period], or null when there is none.
  String? homeAreaFor(WorkPeriod period) {
    final id = homeAreas[period.name];
    return (id == null || id.isEmpty) ? null : id;
  }

  bool get hasHomeArea => homeAreas.values.any((v) => v.isNotEmpty);

  /// Whether [day] is one of this person's weekly days off.
  bool isDayOff(DateTime day) => daysOff.contains(day.weekday);

  static List<int> _days(dynamic value) {
    if (value is! List) return const [DateTime.friday];
    return [
      for (final v in value)
        if (v is num && v >= 1 && v <= 7) v.toInt()
    ];
  }

  static Map<String, String> _homeAreas(dynamic value) {
    if (value is! Map) return const {};
    return {
      for (final e in value.entries)
        if (e.value is String && (e.value as String).isNotEmpty)
          '${e.key}': e.value as String,
    };
  }

  static List<String> _ids(dynamic value) {
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    return const [];
  }

  factory Employee.fromMap(String id, Map<String, dynamic> d) {
    final allowedExplicit = d.containsKey('allowedAreaIds');
    final allowed = _ids(d['allowedAreaIds']);
    final legacyAllowed = _ids(d['preferredAreas']);
    return Employee(
      id: d['employeeId'] as String? ?? d['id'] as String? ?? id,
      firstName: d['firstName'] as String? ?? '',
      lastName: d['lastName'] as String? ?? '',
      email: d['email'] as String? ?? '',
      phone: d['phone'] as String? ?? '',
      hireDate: d['hireDate'] != null
          ? (d['hireDate'] as dynamic).toDate() as DateTime
          : DateTime.now(),
      maxWeeklyHours: (d['maxWeeklyHours'] as num?)?.toDouble() ?? 48,
      allowedAreaIds: allowedExplicit ? allowed : legacyAllowed,
      preferredAreaIds: _ids(d['preferredAreaIds']),
      isActive: d['isActive'] as bool? ?? true,
      autoSchedule: d['autoSchedule'] as bool? ?? true,
      homeAreas: _homeAreas(d['homeAreas']),
      usualShiftIds: _ids(d['usualShiftIds']),
      daysOff: _days(d['daysOff']),
      photo: d['photo'] as String? ?? '',
      employeeCode: d['employeeCode'] as String? ?? '',
      notes: d['notes'] as String? ?? '',
      authUid: d['authUid'] as String? ?? '',
      createdAt: d['createdAt'] != null
          ? (d['createdAt'] as dynamic).toDate() as DateTime
          : DateTime.now(),
      updatedAt: d['updatedAt'] != null
          ? (d['updatedAt'] as dynamic).toDate() as DateTime
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestoreMap() => {
        'employeeId': id,
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'phone': phone,
        'maxWeeklyHours': maxWeeklyHours,
        'allowedAreaIds': allowedAreaIds,
        'preferredAreaIds': preferredAreaIds,
        // Legacy readers treated this list as qualification, not preference.
        'preferredAreas': allowedAreaIds,
        'isActive': isActive,
        'autoSchedule': autoSchedule,
        'homeAreas': homeAreas,
        'usualShiftIds': usualShiftIds,
        'daysOff': daysOff,
        'photo': photo,
        'employeeCode': employeeCode,
        'notes': notes,
        'authUid': authUid,
      };

  Employee copyWith({
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    double? maxWeeklyHours,
    List<String>? allowedAreaIds,
    List<String>? preferredAreaIds,
    bool? isActive,
    bool? autoSchedule,
    Map<String, String>? homeAreas,
    List<String>? usualShiftIds,
    List<int>? daysOff,
    String? photo,
    String? employeeCode,
    String? notes,
    String? authUid,
  }) {
    return Employee(
      id: id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      hireDate: hireDate,
      maxWeeklyHours: maxWeeklyHours ?? this.maxWeeklyHours,
      allowedAreaIds: allowedAreaIds ?? this.allowedAreaIds,
      preferredAreaIds: preferredAreaIds ?? this.preferredAreaIds,
      isActive: isActive ?? this.isActive,
      autoSchedule: autoSchedule ?? this.autoSchedule,
      homeAreas: homeAreas ?? this.homeAreas,
      usualShiftIds: usualShiftIds ?? this.usualShiftIds,
      daysOff: daysOff ?? this.daysOff,
      photo: photo ?? this.photo,
      employeeCode: employeeCode ?? this.employeeCode,
      notes: notes ?? this.notes,
      authUid: authUid ?? this.authUid,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
