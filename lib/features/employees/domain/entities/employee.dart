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
  bool isAllowedInArea(String areaId) =>
      allowedAreaIds.isEmpty || allowedAreaIds.contains(areaId);

  /// Soft rank for [areaId]: 0 = highest preference. Unlisted areas rank
  /// after every listed one. An empty preference list is neutral (all 0).
  int preferenceRank(String areaId) {
    if (preferredAreaIds.isEmpty) return 0;
    final index = preferredAreaIds.indexOf(areaId);
    return index >= 0 ? index : preferredAreaIds.length;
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
      employeeCode: employeeCode ?? this.employeeCode,
      notes: notes ?? this.notes,
      authUid: authUid ?? this.authUid,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
