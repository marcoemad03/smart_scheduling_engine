// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Reception Scheduler';

  @override
  String get startingApp => 'Starting Reception Scheduler…';

  @override
  String get firebaseInitFailed =>
      'The app couldn\'t start. Check your internet and reload.';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get add => 'Add';

  @override
  String get submit => 'Submit';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get required => 'Required';

  @override
  String errorPrefix(String error) {
    return 'Error: $error';
  }

  @override
  String operationFailed(String error) {
    return 'Operation failed: $error';
  }

  @override
  String get login => 'Login';

  @override
  String get loginToContinue => 'Login to continue';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get emailRequired => 'Email required';

  @override
  String get passwordRequired => 'Password required';

  @override
  String get invalidEmail => 'Invalid email';

  @override
  String get passwordTooShort => 'Password too short';

  @override
  String get signIn => 'Sign In';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get logout => 'Logout';

  @override
  String get logoutConfirm => 'Are you sure you want to sign out?';

  @override
  String get authWrongEmailOrPassword =>
      'Wrong email or password. Please try again.';

  @override
  String get authInvalidEmail => 'That email address is not valid.';

  @override
  String get authAccountDisabled => 'This account has been disabled.';

  @override
  String get authTooManyAttempts =>
      'Too many attempts. Please wait and try again.';

  @override
  String get authNetworkError =>
      'Network error. Check your connection and try again.';

  @override
  String get authEmailSigninDisabled =>
      'Signing in with email is turned off for this app. Ask the person who set it up.';

  @override
  String get authSigninFailedGeneric =>
      'Sign-in failed. Check your email and password, then try again.';

  @override
  String authSigninFailedCode(String code) {
    return 'Sign-in failed ($code).';
  }

  @override
  String authFailed(String error) {
    return 'Authentication failed: $error';
  }

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navEmployees => 'Employees';

  @override
  String get navAreas => 'Areas';

  @override
  String get navShifts => 'Shifts';

  @override
  String get navStaffing => 'Staffing';

  @override
  String get navSchedules => 'Schedules';

  @override
  String get navAiAssistant => 'AI Assistant';

  @override
  String get navLeaves => 'Leaves';

  @override
  String get navSwaps => 'Swaps';

  @override
  String get navAttendance => 'Attendance';

  @override
  String get navSettings => 'Settings';

  @override
  String get navMySchedule => 'Schedule';

  @override
  String get navAvailability => 'Availability';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get adminDashboardTitle => 'Admin Dashboard';

  @override
  String get keyMetrics => 'Key Metrics';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get activeEmployees => 'Active Employees';

  @override
  String get scheduledToday => 'Scheduled Today';

  @override
  String get requiredToday => 'Required Today';

  @override
  String get coverage => 'Coverage';

  @override
  String get understaffedAreas => 'Understaffed Areas';

  @override
  String get overstaffedAreas => 'Overstaffed Areas';

  @override
  String get scheduleConflicts => 'Schedule Conflicts';

  @override
  String get pendingRequests => 'Pending Requests';

  @override
  String get totalWeeklyHours => 'Total Weekly Hours';

  @override
  String get overtime => 'Overtime';

  @override
  String get lateToday => 'Late Today';

  @override
  String get absences => 'Absences';

  @override
  String todaysCoverage(String date) {
    return 'Today\'s Coverage — $date';
  }

  @override
  String get noRequirementsToday =>
      'No staffing requirements defined for today.';

  @override
  String get colArea => 'Area';

  @override
  String get colRequired => 'Required';

  @override
  String get colScheduled => 'Scheduled';

  @override
  String get colStatus => 'Status';

  @override
  String get statusCovered => 'COVERED';

  @override
  String get statusOverstaffed => 'OVERSTAFFED';

  @override
  String get statusUnderstaffed => 'UNDERSTAFFED';

  @override
  String weeklyWorkload(String date) {
    return 'Weekly Workload ($date)';
  }

  @override
  String teamAverage(String hours) {
    return 'Team average: ${hours}h';
  }

  @override
  String get redRowsNote =>
      'Red rows are significantly overloaded vs the team (>30% above average), have overtime, or excessive consecutive load.';

  @override
  String get noScheduleDataWeek => 'No schedule data for this week.';

  @override
  String get colHours => 'Hours';

  @override
  String get colDays => 'Days';

  @override
  String get colNights => 'Nights';

  @override
  String get colWeekend => 'Weekend';

  @override
  String get colLong => 'Long';

  @override
  String get colOvertime => 'Overtime';

  @override
  String get myDashboardTitle => 'My Dashboard';

  @override
  String get welcomeBack => 'Welcome Back!';

  @override
  String get noPublishedWeek =>
      'No schedule has been published for this week yet.';

  @override
  String get mySchedule => 'My Schedule';

  @override
  String get setAvailability => 'Set Availability';

  @override
  String get leaveDayOff => 'Leave / Day Off';

  @override
  String get swapShift => 'Swap Shift';

  @override
  String get myAttendance => 'My Attendance';

  @override
  String get employeesTitle => 'Employees';

  @override
  String get searchEmployeesHint => 'Search employees...';

  @override
  String get hideInactive => 'Hide inactive';

  @override
  String get showInactive => 'Show inactive';

  @override
  String get addEmployee => 'Add Employee';

  @override
  String get noEmployeesFound => 'No employees found';

  @override
  String get colCode => 'Code';

  @override
  String get colName => 'Name';

  @override
  String get colEmail => 'Email';

  @override
  String get colMaxHours => 'Max Hours';

  @override
  String get colAllowedAreas => 'Allowed Areas';

  @override
  String get colActions => 'Actions';

  @override
  String get allAreas => 'All areas';

  @override
  String get active => 'Active';

  @override
  String get inactive => 'Inactive';

  @override
  String get deactivate => 'Deactivate';

  @override
  String get activate => 'Activate';

  @override
  String get editEmployee => 'Edit Employee';

  @override
  String get firstName => 'First Name *';

  @override
  String get lastName => 'Last Name *';

  @override
  String get employeeCode => 'Employee Code';

  @override
  String get phone => 'Phone';

  @override
  String get maxWeeklyHours => 'Max Weekly Hours';

  @override
  String get hireDate => 'Hire Date';

  @override
  String get allowedAreas => 'Allowed Areas';

  @override
  String get allowedAreasHint => 'Leave all unchecked to allow every area.';

  @override
  String get notes => 'Notes';

  @override
  String get shiftTemplatesTitle => 'Shift Templates';

  @override
  String get noTemplatesYet =>
      'No shift templates yet.\nTemplates are shortcuts — schedules always store actual start/end times.';

  @override
  String get colStart => 'Start';

  @override
  String get colEnd => 'End';

  @override
  String get colDuration => 'Duration';

  @override
  String get colOvernight => 'Overnight';

  @override
  String get colActive => 'Active';

  @override
  String get plusOneDay => '(+1 day)';

  @override
  String get deleteTemplateTitle => 'Delete template?';

  @override
  String deleteTemplateBody(String name) {
    return '\"$name\" will be removed. Existing schedules are not affected.';
  }

  @override
  String get addShiftTemplate => 'Add Shift Template';

  @override
  String get editShiftTemplate => 'Edit Shift Template';

  @override
  String get templateName => 'Template Name *';

  @override
  String get startTime => 'Start Time';

  @override
  String get endTime => 'End Time';

  @override
  String get durationHours => 'Duration (hours)';

  @override
  String endsAt(String time) {
    return 'Ends at $time';
  }

  @override
  String get nextDay => '(next day)';

  @override
  String get overnightShift => 'Overnight shift';

  @override
  String get color => 'Color';

  @override
  String get staffingTitle => 'Staffing Requirements';

  @override
  String get addRequirement => 'Add Requirement';

  @override
  String get noRequirements =>
      'No requirements defined. Add coverage requirements per area, day and time window.';

  @override
  String get colDay => 'Day';

  @override
  String get colTimeWindow => 'Time Window';

  @override
  String get duplicate => 'Duplicate';

  @override
  String get deleteRequirementTitle => 'Delete requirement?';

  @override
  String get deleteRequirementBody =>
      'This staffing requirement will be removed.';

  @override
  String get editRequirement => 'Edit Requirement';

  @override
  String get dayOfWeek => 'Day of Week';

  @override
  String get windowStart => 'Window Start';

  @override
  String get windowEnd => 'Window End';

  @override
  String get midnightNote =>
      'If End is before or equal to Start, the window spans midnight (e.g. 22:00 â†’ 06:00).';

  @override
  String get requiredEmployees => 'Required Employees';

  @override
  String requiredCountLabel(String count) {
    return 'Required: $count';
  }

  @override
  String get aiAssistantTitle => 'AI Scheduling Assistant';

  @override
  String get suggestion1 => 'Make Ahmed off on Tuesday.';

  @override
  String get suggestion2 => 'Move Mohamed to Clinics on Wednesday.';

  @override
  String get suggestion3 =>
      'I need two additional employees from 8 AM to 3 PM on Friday.';

  @override
  String get suggestion4 => 'Do not assign Mina to night shifts this week.';

  @override
  String get suggestion5 => 'Generate the best schedule for this week.';

  @override
  String get assistantHint =>
      'e.g. Make Ahmed off tomorrow, or Who works on Thursday?';

  @override
  String get assistantEmptyState =>
      'Tell me what to change in the schedule, or ask about it.\nNothing changes until you approve.';

  @override
  String get loadWeekFirst => 'Load a week in the scheduler first.';

  @override
  String get iUnderstood => 'I understood:';

  @override
  String get validationLabel => 'Validation';

  @override
  String get noBlockingConflicts => 'no blocking conflicts';

  @override
  String issuesFound(String count) {
    return '$count issue(s) found';
  }

  @override
  String coveragePercent(String percent) {
    return 'Coverage $percent%';
  }

  @override
  String get preview => 'Preview';

  @override
  String get discard => 'Discard';

  @override
  String get discardedMsg => 'Discarded — no changes applied.';

  @override
  String get proposedChanges => 'Proposed Changes';

  @override
  String get coverageAfterChange => 'Coverage after change';

  @override
  String get valid => 'VALID';

  @override
  String get needsReview => 'NEEDS REVIEW';

  @override
  String addedCount(String count) {
    return 'Added ($count)';
  }

  @override
  String removedCount(String count) {
    return 'Removed ($count)';
  }

  @override
  String modifiedCount(String count) {
    return 'Modified ($count)';
  }

  @override
  String get validationFindings => 'Validation findings';

  @override
  String get noConflicts => 'No conflicts.';

  @override
  String get approveApplyDraft => 'Approve & Apply as Draft';

  @override
  String get appliedToDraft =>
      'Changes applied to the DRAFT. Review them in the scheduler and save/publish when ready.';

  @override
  String get areasTitle => 'Areas Management';

  @override
  String get noAreasYet => 'No areas defined yet';

  @override
  String get addFirstArea => 'Add your first reception area';

  @override
  String get noDescription => 'No description';

  @override
  String get addArea => 'Add Area';

  @override
  String get editArea => 'Edit Area';

  @override
  String get name => 'Name';

  @override
  String get description => 'Description';

  @override
  String get iconOptional => 'Icon (optional)';

  @override
  String get deleteAreaTitle => 'Delete Area';

  @override
  String deleteAreaConfirm(String name) {
    return 'Are you sure you want to delete \"$name\"?';
  }

  @override
  String get schedulingRulesTitle => 'Scheduling Rules';

  @override
  String get settingsSaved => 'Settings saved';

  @override
  String get sectionHoursLimits => 'Hours & Limits';

  @override
  String get maxWeeklyHoursDefault => 'Maximum weekly hours (default)';

  @override
  String get maxOvertimePerWeek => 'Maximum overtime hours per week';

  @override
  String get minRestHours => 'Minimum rest hours between shifts';

  @override
  String get maxConsecutiveDays => 'Maximum consecutive working days';

  @override
  String get sectionPractices => 'Allowed Scheduling Practices';

  @override
  String get allowOverride => 'Allow Override';

  @override
  String get allowOverrideDesc =>
      'Admin may keep assignments that violate warnings';

  @override
  String get allowLongShifts => 'Allow long shifts (â‰¥ 12h)';

  @override
  String get allowSplitShifts => 'Allow split shifts';

  @override
  String get allowCustomSchedules => 'Allow custom schedules';

  @override
  String get allowCustomSchedulesDesc =>
      'Custom start/end times beyond shift templates';

  @override
  String get sectionGeneral => 'General';

  @override
  String get workingHoursStart => 'Working hours start';

  @override
  String get workingHoursEnd => 'Working hours end';

  @override
  String get timezone => 'Timezone';

  @override
  String get weekStartsOn => 'Week starts on';

  @override
  String get monday => 'Monday';

  @override
  String get sunday => 'Sunday';

  @override
  String get enableAttendanceTracking => 'Enable attendance tracking';

  @override
  String get languageSection => 'Language';

  @override
  String get language => 'Language';

  @override
  String get arabic => 'ط§ظ„ط¹ط±ط¨ظٹط©';

  @override
  String get english => 'English';

  @override
  String get weeklyScheduleTitle => 'Weekly Schedule';

  @override
  String get addShift => 'Add Shift';

  @override
  String get unsavedChanges => 'Unsaved changes';

  @override
  String get employee => 'Employee';

  @override
  String get copyDayTooltip => 'Copy this day to another';

  @override
  String get longShift => 'Long shift';

  @override
  String get splitShift => 'Split Shift';

  @override
  String get draftGeneratedValid =>
      'Draft generated — validated with no conflicts';

  @override
  String get draftGeneratedReview =>
      'Draft generated — review the report for unmet requirements';

  @override
  String get concurrentModification =>
      'Another admin changed this schedule. Reload the week to get their changes.';

  @override
  String get generate => 'Generate';

  @override
  String get copyPrevWeek => 'Copy Prev Week';

  @override
  String get bulkAssign => 'Bulk Assign';

  @override
  String get saveDraft => 'Save Draft';

  @override
  String get draftSaved => 'Draft saved';

  @override
  String get validate => 'Validate';

  @override
  String get noConflictsFound => 'No conflicts found';

  @override
  String conflictCount(String count) {
    return '$count conflict(s) detected';
  }

  @override
  String get unpublish => 'Unpublish';

  @override
  String get publish => 'Publish';

  @override
  String get newVersion => 'New Version';

  @override
  String get templates => 'Templates';

  @override
  String get splitTheShiftAt => 'Split the shift at:';

  @override
  String get splitTime => 'Split Time';

  @override
  String get split => 'Split';

  @override
  String get copyDay => 'Copy Day';

  @override
  String get copyAllShiftsFrom => 'Copy all shifts from this day to:';

  @override
  String get copy => 'Copy';

  @override
  String get statusDraft => 'DRAFT';

  @override
  String get statusPublished => 'PUBLISHED';

  @override
  String get statusArchived => 'ARCHIVED';

  @override
  String get statusOverridden => 'OVERRIDDEN';

  @override
  String get nightShift => 'Night shift';

  @override
  String get morningShift => 'Morning shift';

  @override
  String get eveningShift => 'Evening shift';

  @override
  String get lateShift => 'Late shift';

  @override
  String get noPublishedWeekYet => 'No published schedule for this week yet.';

  @override
  String get noShiftsWeek => 'No shifts assigned this week.';

  @override
  String get colShift => 'Shift';

  @override
  String get colDate => 'Date';

  @override
  String get dayMon => 'Monday';

  @override
  String get dayTue => 'Tuesday';

  @override
  String get dayWed => 'Wednesday';

  @override
  String get dayThu => 'Thursday';

  @override
  String get dayFri => 'Friday';

  @override
  String get daySat => 'Saturday';

  @override
  String get daySun => 'Sunday';

  @override
  String get dayShortMon => 'Mon';

  @override
  String get dayShortTue => 'Tue';

  @override
  String get dayShortWed => 'Wed';

  @override
  String get dayShortThu => 'Thu';

  @override
  String get dayShortFri => 'Fri';

  @override
  String get dayShortSat => 'Sat';

  @override
  String get dayShortSun => 'Sun';

  @override
  String get leaveTitle => 'Leave & Day Off';

  @override
  String get newRequest => 'New Request';

  @override
  String get requestDayOff => 'Request a Day Off';

  @override
  String get noRequestsYet => 'No requests yet.';

  @override
  String get vacation => 'Vacation';

  @override
  String get sickLeave => 'Sick leave';

  @override
  String get personal => 'Personal';

  @override
  String get leaveTypeOther => 'Leave';

  @override
  String get statusPending => 'pending';

  @override
  String get statusApproved => 'approved';

  @override
  String get statusRejected => 'rejected';

  @override
  String get statusCancelled => 'cancelled';

  @override
  String get requestDayOffTitle => 'Request a Day Off';

  @override
  String get requestLeaveTitle => 'Request Leave';

  @override
  String get type => 'Type';

  @override
  String get dayOffNote =>
      'Your requested day will be marked as unavailable until the admin approves.';

  @override
  String get day => 'Day';

  @override
  String get from => 'From';

  @override
  String get to => 'To';

  @override
  String get notesOptional => 'Notes (optional)';

  @override
  String get leaveRequestsTitle => 'Leave Requests';

  @override
  String get noLeaveRequests => 'No leave requests.';

  @override
  String employeeIdLabel(String id) {
    return 'Employee $id';
  }

  @override
  String get noNotes => 'No notes';

  @override
  String get approve => 'Approve';

  @override
  String get reject => 'Reject';

  @override
  String get leaveApprovedTitle => 'Leave approved';

  @override
  String get leaveRejectedTitle => 'Leave rejected';

  @override
  String leaveApprovedBody(String type, String date) {
    return 'Your $type request starting $date was approved.';
  }

  @override
  String leaveRejectedBody(String type, String date) {
    return 'Your $type request starting $date was rejected.';
  }

  @override
  String get requestSwap => 'Request Swap';

  @override
  String get noUpcomingShiftsSwap => 'You have no upcoming shifts to swap.';

  @override
  String get noSwapRequestsYet => 'No swap requests yet.';

  @override
  String shiftOn(String datetime) {
    return 'Shift on $datetime';
  }

  @override
  String requestedOn(String date) {
    return 'Requested $date';
  }

  @override
  String get requestShiftSwap => 'Request Shift Swap';

  @override
  String get selectYourShift => 'Select your shift:';

  @override
  String get reasonColleague => 'Reason / preferred colleague (optional)';

  @override
  String get swapApprovalNote =>
      'The swap takes effect only after admin approval.';

  @override
  String get swapRequestsTitle => 'Swap Requests';

  @override
  String get noSwapRequests => 'No swap requests.';

  @override
  String employeeShiftLabel(String id, String datetime) {
    return 'Employee $id • shift $datetime';
  }

  @override
  String get swapApprovedTitle => 'Swap approved';

  @override
  String get swapRejectedTitle => 'Swap rejected';

  @override
  String swapApprovedBody(String date) {
    return 'Your shift swap for $date was approved.';
  }

  @override
  String swapRejectedBody(String date) {
    return 'Your swap request for $date was rejected.';
  }

  @override
  String get myAvailabilityTitle => 'My Availability';

  @override
  String get addLabel => 'Add';

  @override
  String get noAvailabilityEntries =>
      'No availability entries. Add when you are unavailable or available.';

  @override
  String get available => 'Available';

  @override
  String get unavailable => 'Unavailable';

  @override
  String get recurringLabel => '(recurring)';

  @override
  String get setAvailabilityTitle => 'Set Availability';

  @override
  String get date => 'Date';

  @override
  String get repeatWeeklyOn => 'Repeat weekly on:';

  @override
  String get myAttendanceTitle => 'My Attendance';

  @override
  String workingSince(String time) {
    return 'Working since $time';
  }

  @override
  String lateMinutesLabel(String minutes) {
    return '(${minutes}m late)';
  }

  @override
  String plannedEnd(String time) {
    return 'Planned end $time';
  }

  @override
  String get checkOut => 'Check Out';

  @override
  String get noAttendanceRecords =>
      'No attendance records.\nRecords are generated automatically from published schedules.';

  @override
  String lateChip(String minutes) {
    return 'Late ${minutes}m';
  }

  @override
  String earlyLeaveChip(String minutes) {
    return 'Early leave ${minutes}m';
  }

  @override
  String overtimeChip(String minutes) {
    return 'Overtime +${minutes}m';
  }

  @override
  String get checkIn => 'Check In';

  @override
  String get planned => 'Planned';

  @override
  String get actual => 'Actual';

  @override
  String noteLabel(String notes) {
    return 'Note: $notes';
  }

  @override
  String get statusPresent => 'Present';

  @override
  String get statusLate => 'Late';

  @override
  String get statusEarlyLeave => 'Early Leave';

  @override
  String get statusAbsent => 'Absent';

  @override
  String get statusScheduled => 'Scheduled';

  @override
  String get summaryEarly => 'Early';

  @override
  String get attendanceTitle => 'Attendance';

  @override
  String get syncFromSchedule => 'Sync from published schedule';

  @override
  String get noRecordsWeek => 'No attendance records this week.';

  @override
  String get colPlanned => 'Planned';

  @override
  String get colActual => 'Actual';

  @override
  String get colEarly => 'Early';

  @override
  String get markAbsent => 'Mark absent';

  @override
  String get addNote => 'Add Note';

  @override
  String get markedAbsentNote => 'Marked absent by admin';

  @override
  String get noNotificationsYet => 'No notifications yet.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get noConflictsDetected => 'No conflicts detected';

  @override
  String get conflictsDetected => 'Conflicts Detected';

  @override
  String get overridden => 'Overridden';

  @override
  String employeeColon(String name) {
    return 'Employee: $name';
  }

  @override
  String areaColon(String name) {
    return 'Area: $name';
  }

  @override
  String get draftGeneratedTitle => 'Draft Generated — DRAFT only';

  @override
  String get couldNotSatisfy => 'Could not be satisfied';

  @override
  String get noBlockingIssues => 'No blocking issues; review warnings below.';

  @override
  String missingCount(String count) {
    return 'missing $count';
  }

  @override
  String get warnings => 'Warnings';

  @override
  String get perEmployeeStats => 'Per-employee statistics';

  @override
  String get colShifts => 'Shifts';

  @override
  String get reviewDraft => 'Review Draft';

  @override
  String get missingLabel => 'Missing';

  @override
  String get extraLabel => 'Extra';

  @override
  String get bulkAssignTitle => 'Bulk Assign Employees';

  @override
  String get selectEmployees => 'Select Employees:';

  @override
  String get assign => 'Assign';

  @override
  String get scheduleTemplate => 'Schedule Template';

  @override
  String get saveTemplate => 'Save Template';

  @override
  String get applyTemplate => 'Apply Template';

  @override
  String get applyTemplateQuestion =>
      'Apply the currently saved template to this week? (Coming from saved templates)';

  @override
  String get apply => 'Apply';

  @override
  String get editShift => 'Edit Shift';

  @override
  String get inactiveArea => '(inactive)';

  @override
  String get overnightNote =>
      'If End Time is before Start Time, the shift is treated as overnight (next day).';

  @override
  String get today => 'Today';

  @override
  String get currentArea => 'Current area';

  @override
  String timeRemaining(String time) {
    return 'Time remaining: $time';
  }

  @override
  String get noPublishedShiftNow => 'No published shift right now.';

  @override
  String get notWorkingNow => 'Not working at this moment.';

  @override
  String get noUpcomingPublishedShifts => 'No upcoming published shifts';

  @override
  String get scheduleWillAppear =>
      'Your schedule will appear here once admin publishes it.';

  @override
  String nextShiftLabel(String day, String time) {
    return 'Next: $day • $time';
  }

  @override
  String get workingNow => 'Working now';

  @override
  String get notStartedYet => 'Not started yet';

  @override
  String get finishedForToday => 'Finished for today';

  @override
  String get dayOff => 'Day off';

  @override
  String get noUpcomingShifts => 'No upcoming shifts';

  @override
  String hoursShort(String hours) {
    return '$hours h';
  }

  @override
  String get accountSection => 'Account';

  @override
  String get generateAccount => 'Create login account';

  @override
  String get generateAccountDesc =>
      'They will sign in to the app with this email and password.';

  @override
  String get temporaryPassword => 'Temporary password';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get generatePassword => 'Generate';

  @override
  String get passwordMismatch => 'Passwords do not match';

  @override
  String get passwordMinLength => 'At least 6 characters';

  @override
  String get passwordNeverStored =>
      'We don\'t keep the password anywhere you can see it. Give it to the employee now; they can change it later.';

  @override
  String get colAccount => 'Account';

  @override
  String get colShiftsWeek => 'Shifts';

  @override
  String get accountLinked => 'Linked';

  @override
  String get accountNotLinked => 'No login';

  @override
  String get viewDetails => 'Details';

  @override
  String get resetPassword => 'Reset password';

  @override
  String resetPasswordSent(String email) {
    return 'Password reset email sent to $email';
  }

  @override
  String get deleteEmployeeTitle => 'Delete employee?';

  @override
  String deleteEmployeeBody(String name) {
    return '$name will be removed permanently, including their login profile. Consider deactivating instead to keep history.';
  }

  @override
  String get employeeSaved => 'Employee saved';

  @override
  String accountCreatedFor(String email) {
    return 'Login account created for $email';
  }

  @override
  String accountReused(String email) {
    return 'Existing account linked for $email';
  }

  @override
  String get authErrEmailInUse => 'This email already has an account.';

  @override
  String get authErrWeakPassword => 'Password is too weak.';

  @override
  String get accountUnknownError =>
      'Could not create the login account. Please try again.';

  @override
  String shiftsThisWeek(String count) {
    return '$count this week';
  }

  @override
  String get everyDay => 'Every day';

  @override
  String get roleLabel => 'Role';

  @override
  String get roleEmployee => 'Employee';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleAdminHint =>
      'Admin: everything. Supervisor: builds and publishes schedules, decides requests and attendance, but cannot change areas, shifts, staffing, employees or settings. Employee: sees their own schedule.';

  @override
  String get roleNeedsAccount => 'Link a login account to assign a role.';

  @override
  String get builderTitle => 'Smart Schedule Builder';

  @override
  String get smartBuilderNav => 'Builder';

  @override
  String get employeePool => 'Employees';

  @override
  String get autoFill => 'Auto Fill';

  @override
  String get autoFillDone =>
      'Auto Fill created a DRAFT — review it before publishing.';

  @override
  String get suggestEmployees => 'Suggested employees for this slot';

  @override
  String get noSuggestions => 'No eligible employees for this slot.';

  @override
  String get chooseTemplate => 'Choose a saved template';

  @override
  String get noSavedTemplates =>
      'No saved templates yet. Save one from the menu.';

  @override
  String requiredAssignedLabel(String required, String assigned) {
    return 'Req $required / Asg $assigned';
  }

  @override
  String get templateSaved => 'Template saved';

  @override
  String get filterAllStatuses => 'All statuses';

  @override
  String get filterByArea => 'All areas';

  @override
  String get employeeDetailsTitle => 'Employee Details';

  @override
  String get sectionProfile => 'Profile';

  @override
  String get sectionPermissions => 'Work Permissions';

  @override
  String get sectionStats => 'Schedule Statistics';

  @override
  String get allowedLabel => 'Allowed';

  @override
  String get notAllowedLabel => 'Not Allowed';

  @override
  String get hoursThisWeek => 'Hours this week';

  @override
  String get hoursThisMonth => 'Hours this month';

  @override
  String get totalShifts => 'Total shifts';

  @override
  String get nightShiftsCount => 'Night shifts';

  @override
  String get weekendShiftsCount => 'Weekend shifts';

  @override
  String get upcomingShifts => 'Upcoming shifts';

  @override
  String get accountStatusLabel => 'Account status';

  @override
  String get myProfile => 'My Profile';

  @override
  String get sectionAccountInfo => 'Account Information';

  @override
  String get permissionsNote =>
      'Work permissions are managed by the administrator.';

  @override
  String get notSet => 'Not set';

  @override
  String get areaNotAllowedSuffix => 'not allowed for this employee';

  @override
  String areaNotAllowedWarning(String name) {
    return '$name is not in this employee\'s allowed areas. The conflict detector will flag it and you can override explicitly.';
  }

  @override
  String get leaveRequested => 'Leave requested';

  @override
  String alreadyAssigned(String shift, String area) {
    return 'Already assigned to $shift — $area';
  }

  @override
  String get selectEmployee => 'Select employee...';

  @override
  String get removeEmployee => 'Remove';

  @override
  String get suitableEmployees => 'Suitable employees';

  @override
  String get unsuitableEmployees => 'Unsuitable employees';

  @override
  String get reasonOverloaded => 'Overloaded';

  @override
  String get reasonNotAllowed => 'Not allowed in area';

  @override
  String get reasonConflict => 'Shift conflict';

  @override
  String get reasonLeave => 'On leave';

  @override
  String get reasonUnavailable => 'Unavailable';

  @override
  String get weeklyHours => 'Weekly hours';

  @override
  String get allowedInArea => 'Allowed in area';

  @override
  String get notAllowedInArea => 'Not allowed in area';

  @override
  String get availabilityStatus => 'Availability';

  @override
  String get leaveStatus => 'Leave status';

  @override
  String get preferredAreas => 'Preferred areas (priority order)';

  @override
  String get preferredAreasHint =>
      'Drag to reorder. The scheduler assigns the highest listed area first when the employee is eligible and the slot would not leave another area understaffed.';

  @override
  String get preferredAreasEmpty =>
      'No preference order yet — the scheduler treats all allowed areas equally.';

  @override
  String get addPreferredArea => 'Add area to preference list';

  @override
  String get more => 'More';

  @override
  String get cannotRemoveOwnAdminRole =>
      'You cannot remove your own admin role.';

  @override
  String get firebaseOfflineBanner =>
      'Not connected to the server. Running offline.';

  @override
  String get navHelp => 'Help & guide';

  @override
  String get groupOverview => 'Overview';

  @override
  String get groupScheduling => 'Scheduling';

  @override
  String get groupTeam => 'Team';

  @override
  String get groupRequests => 'Requests';

  @override
  String get groupSetup => 'Setup';

  @override
  String get groupMySchedule => 'My work';

  @override
  String get groupMyRequests => 'My requests';

  @override
  String get groupMyAccount => 'My account';

  @override
  String get boardTabDay => 'Day';

  @override
  String get boardTabWeek => 'Week';

  @override
  String get boardThisWeek => 'This week';

  @override
  String get boardAddPerson => 'Add person';

  @override
  String get boardNobodyYet => 'Nobody is scheduled in this area on this day.';

  @override
  String get boardCoverageNone => 'No staffing need';

  @override
  String get boardCoverageOk => 'Covered';

  @override
  String boardCoverageMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Needs $count more',
      one: 'Needs 1 more',
    );
    return '$_temp0';
  }

  @override
  String boardCoverageExtra(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count extra',
      one: '1 extra',
    );
    return '$_temp0';
  }

  @override
  String get boardMoreActions => 'More';

  @override
  String get boardAreaView => 'Area & shift view';

  @override
  String get boardSetupMissingTitle => 'Finish the setup first';

  @override
  String get boardSetupMissingBody =>
      'A schedule needs areas, shift templates, staffing needs and employees.';

  @override
  String get boardSetupAction => 'Open the checklist';

  @override
  String get boardEmptyTitle => 'This week is empty';

  @override
  String get boardEmptyBody =>
      'Press \"Auto-generate\" and the system fills the week from your staffing needs.';

  @override
  String boardIssuesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alerts to review',
      one: '1 alert to review',
    );
    return '$_temp0';
  }

  @override
  String get boardIssuesBody =>
      'Open the alerts list below and fix the red ones first, then save.';

  @override
  String get boardReadyTitle => 'Looks good';

  @override
  String get boardReadyBody =>
      'No alerts. Save the draft, then publish it so employees can see it.';

  @override
  String get boardPublishedTitle => 'Published';

  @override
  String get boardPublishedBody =>
      'Employees can see this week. Unpublish to edit freely.';

  @override
  String get boardWeekHint => 'Tap any cell to open that day.';

  @override
  String get boardShiftDeleted => 'Shift deleted';

  @override
  String get boardUndo => 'Undo';

  @override
  String boardHours(String hours) {
    return '$hours h';
  }

  @override
  String get boardDayEmpty => 'empty';

  @override
  String get boardDayOk => 'covered';

  @override
  String get boardDayShort => 'short of staff';

  @override
  String get boardDayIssues => 'has alerts';

  @override
  String get boardGenerateConfirmTitle => 'Replace the current draft?';

  @override
  String get boardGenerateConfirmBody =>
      'Auto-generate rebuilds this week. Nothing is saved until you press Save.';

  @override
  String get boardUnsavedBar => 'You have unsaved changes';

  @override
  String get boardAlertsSection => 'Alerts';

  @override
  String get boardNoShiftDay => 'No shifts on this day yet.';

  @override
  String get checklistTitle => 'Get started';

  @override
  String get checklistSubtitle =>
      'Do these steps in order. The highlighted one is next.';

  @override
  String checklistProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get ckAreas => 'Add reception areas';

  @override
  String get ckAreasHint => 'Where people work, e.g. the Emergency window.';

  @override
  String get ckShifts => 'Define shift templates';

  @override
  String get ckShiftsHint => 'Work blocks like Morning 08:00–16:00.';

  @override
  String get ckStaffing => 'Set staffing needs';

  @override
  String get ckStaffingHint =>
      'How many people each area needs, per shift and day.';

  @override
  String get ckEmployees => 'Add employees';

  @override
  String get ckEmployeesHint =>
      'Everyone who will be scheduled; each gets a login.';

  @override
  String get ckGenerate => 'Build this week\'s schedule';

  @override
  String get ckGenerateHint => 'Press Smart build, preview, then apply.';

  @override
  String get ckPublish => 'Publish the schedule';

  @override
  String get ckPublishHint => 'So employees can see their shifts.';

  @override
  String get ckOpen => 'Open';

  @override
  String get attnTitle => 'Needs your attention';

  @override
  String get attnAllGood => 'Nothing needs your attention right now.';

  @override
  String get attnReview => 'Review';

  @override
  String attnPendingLeaves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count leave requests are waiting',
      one: '1 leave request is waiting',
    );
    return '$_temp0';
  }

  @override
  String attnPendingSwaps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count swap requests are waiting',
      one: '1 swap request is waiting',
    );
    return '$_temp0';
  }

  @override
  String attnScheduleErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errors in this week\'s schedule',
      one: '1 error in this week\'s schedule',
    );
    return '$_temp0';
  }

  @override
  String attnShortToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count areas are short of staff today',
      one: '1 area is short of staff today',
    );
    return '$_temp0';
  }

  @override
  String get moreNumbers => 'More numbers';

  @override
  String get loginHelp => 'No account yet? Your manager creates it for you.';

  @override
  String get emptyAttendanceHint =>
      'Records appear when employees check in to published shifts.';

  @override
  String get emptyEmployeesHint =>
      'Press \"Add employee\" to create the first one.';

  @override
  String get emptyLeavesHint =>
      'Leave requests from employees will appear here.';

  @override
  String get emptyMyLeavesHint =>
      'Press \"Request leave\" to ask for time off.';

  @override
  String get emptyRequirementsHint =>
      'Tell the system how many people each area needs. Auto-generate relies on it.';

  @override
  String get emptySwapsHint => 'Swap requests from employees will appear here.';

  @override
  String get emptyMySwapsHint =>
      'Press \"Request swap\" to trade a shift with a colleague.';

  @override
  String get sbTitle => 'Smart build';

  @override
  String sbStepOf(int n) {
    return 'Step $n of 2';
  }

  @override
  String get sbChooseTitle => 'How should we build this week?';

  @override
  String get sbModeFill => 'Keep my shifts and fill the gaps';

  @override
  String get sbModeFillDesc =>
      'Shifts already on the board stay exactly as they are. The system only adds people where coverage is short.';

  @override
  String get sbModeRebuild => 'Rebuild the whole week';

  @override
  String get sbModeRebuildDesc =>
      'Creates a fresh plan from your staffing needs. Only locked shifts are kept.';

  @override
  String get sbChecksTitle => 'What the system will respect';

  @override
  String sbCheckAreas(int count) {
    return 'Areas: $count';
  }

  @override
  String sbCheckNeeds(int count) {
    return 'Staffing rules: $count';
  }

  @override
  String sbCheckPeople(int count) {
    return 'People available: $count';
  }

  @override
  String sbCheckLeaves(int count) {
    return 'Leave periods: $count';
  }

  @override
  String sbCheckBlocks(int count) {
    return 'Unavailable times: $count';
  }

  @override
  String get sbRulesNote =>
      'Always respected: weekly hour limits, rest between shifts, consecutive days, approved leave, availability and area permissions. Hours, nights and weekends are shared fairly.';

  @override
  String get sbPeopleTitle => 'Who can get shifts this week';

  @override
  String get sbPeopleHint => 'Untick anyone who should not receive new shifts.';

  @override
  String sbPeopleCount(int included, int total) {
    return '$included of $total included';
  }

  @override
  String get sbPreview => 'Preview plan';

  @override
  String get sbBack => 'Back';

  @override
  String get sbApply => 'Apply to draft';

  @override
  String get sbReviewTitle => 'Review before applying';

  @override
  String get sbResultFull => 'Every required slot is covered.';

  @override
  String sbResultPartial(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count slots could not be covered',
      one: '1 slot could not be covered',
    );
    return '$_temp0';
  }

  @override
  String sbCoverage(String percent) {
    return 'Coverage $percent%';
  }

  @override
  String sbAdded(int count) {
    return 'New shifts: $count';
  }

  @override
  String sbConflictsN(int count) {
    return 'Conflicts: $count';
  }

  @override
  String get sbFairness => 'Hours per person';

  @override
  String get sbFairnessHint =>
      'Each bar shows hours against that person\'s weekly limit.';

  @override
  String get sbUnfilledTitle => 'Could not be covered';

  @override
  String get sbUnfilledHint =>
      'Nobody is eligible for these. Check leave, availability and area permissions, or add someone by hand.';

  @override
  String get sbApplied => 'Plan applied to the draft. Save it to keep it.';

  @override
  String get sbGapsTitle => 'Fill the gaps';

  @override
  String sbGapsBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gaps need people',
      one: '1 gap needs a person',
    );
    return '$_temp0';
  }

  @override
  String get sbGapsBannerBody =>
      'Open the list: each gap shows the best available people. One tap assigns.';

  @override
  String get sbGapsAction => 'Fix gaps';

  @override
  String get sbGapsEmpty => 'No gaps. Every required slot is covered.';

  @override
  String sbGapMissing(int count) {
    return 'Missing $count';
  }

  @override
  String sbGapTitle(String area, String time) {
    return '$area · $time';
  }

  @override
  String get sbNoCandidates =>
      'Nobody is free for this slot under your rules. Add a shift by hand from the day view, or review availability.';

  @override
  String get sbTapToAssign => 'Tap a name to assign';

  @override
  String sbHoursAfter(String hours, String limit) {
    return '${hours}h of ${limit}h';
  }

  @override
  String get sbPreferred => 'Prefers this area';

  @override
  String get sbAutoFillAll => 'Fill all automatically';

  @override
  String get sbAssigned => 'Assigned';

  @override
  String get whatsappCountryCode => 'WhatsApp country code';

  @override
  String get whatsappCountryCodeHint =>
      'Used for local numbers like 0100… (Egypt = 20)';

  @override
  String get boardTabStudio => 'Drag & drop';

  @override
  String get studioIntro =>
      'Drag a person onto a shift. On a phone, press and hold first. Tap a shift for more.';

  @override
  String get studioTrayTitle => 'People: drag onto a shift';

  @override
  String studioDropAssign(String name) {
    return 'Drop to assign $name';
  }

  @override
  String studioDropMove(String name) {
    return 'Drop to move $name here';
  }

  @override
  String studioDropSwap(String name) {
    return 'Drop to swap with $name';
  }

  @override
  String get studioDropRemove => 'Drop here to remove the shift';

  @override
  String get studioSeatEmpty => 'Empty seat: drop a person or tap to choose';

  @override
  String studioSeatsOf(int filled, int required) {
    return '$filled of $required';
  }

  @override
  String get studioOtherShifts => 'Other shifts';

  @override
  String get studioNoBlocks =>
      'No staffing rule for this area on this day. You can still add people by hand.';

  @override
  String get studioOnLeave => 'On leave';

  @override
  String get studioFree => 'Free today';

  @override
  String studioWorkingAt(String time) {
    return 'Works $time';
  }

  @override
  String studioMoved(String name) {
    return '$name moved';
  }

  @override
  String studioMovedToDay(String name, String day) {
    return '$name moved to $day';
  }

  @override
  String studioSwapped(String a, String b) {
    return 'Swapped $a and $b';
  }

  @override
  String get blkInactive => 'Not active';

  @override
  String get blkArea => 'Not allowed in this area';

  @override
  String get blkOverlap => 'Already working at that time';

  @override
  String get blkRest => 'Not enough rest since another shift';

  @override
  String get blkWeeklyHours => 'Would pass the weekly hour limit';

  @override
  String get blkAvailability => 'Marked unavailable then';

  @override
  String get blkLeave => 'On approved leave';

  @override
  String get blkConsecutive => 'Too many days in a row';

  @override
  String get reportTitle => 'Staff schedules';

  @override
  String reportWeek(String from, String to) {
    return 'Week of $from to $to';
  }

  @override
  String get reportSearch => 'Search by name';

  @override
  String reportHours(String hours) {
    return '$hours h';
  }

  @override
  String reportDaysN(int count) {
    return 'Days: $count';
  }

  @override
  String reportNightsN(int count) {
    return 'Nights: $count';
  }

  @override
  String reportWeekendN(int count) {
    return 'Weekend: $count';
  }

  @override
  String get reportNoShifts => 'No shifts this week';

  @override
  String get reportOff => 'Off';

  @override
  String get reportCopy => 'Copy';

  @override
  String get reportCopied => 'Copied to the clipboard';

  @override
  String get reportSendWhatsApp => 'Send on WhatsApp';

  @override
  String get reportEmpty =>
      'There is no schedule to report yet. Build the week first.';

  @override
  String get waTitle => 'Send schedules on WhatsApp';

  @override
  String get waIntro =>
      'Each person gets only their own shifts, in their own chat. WhatsApp opens with the message already written and you tap send.';

  @override
  String get waNoteLabel => 'Note for everyone (optional)';

  @override
  String get waNoteHint => 'For example: please arrive 10 minutes early';

  @override
  String get waSend => 'Send';

  @override
  String get waResend => 'Open again';

  @override
  String get waSent => 'Chat opened';

  @override
  String get waChanged => 'Shifts changed since you sent';

  @override
  String get waNoPhone => 'No phone number on file';

  @override
  String get waBadPhone => 'The phone number is not valid';

  @override
  String get waNoShiftsNothing => 'No shifts, nothing to send';

  @override
  String get waNext => 'Next person';

  @override
  String waProgress(int sent, int total) {
    return '$sent of $total chats opened';
  }

  @override
  String get waAllDone => 'Everyone has their schedule.';

  @override
  String get waPreview => 'Message preview';

  @override
  String get waCouldNotOpen => 'Could not open WhatsApp';

  @override
  String get waAfterPublishTitle => 'Schedule published';

  @override
  String get waAfterPublishBody =>
      'Everyone gets the new schedule in the app and as a notification. Also send it on WhatsApp?';

  @override
  String get waAfterPublishYes => 'Each person privately';

  @override
  String get waAfterPublishLater => 'Later';

  @override
  String waMsgGreeting(String name) {
    return 'Hello $name,';
  }

  @override
  String waMsgIntro(String from, String to) {
    return 'Your schedule for $from to $to:';
  }

  @override
  String waMsgLine(String day, String time, String area) {
    return '• $day: $time, $area';
  }

  @override
  String get waMsgNextDay => 'next day';

  @override
  String waMsgTotal(String hours) {
    return 'Total: $hours hours';
  }

  @override
  String get waMsgClosing =>
      'If you have any question, contact your manager. Thank you.';

  @override
  String get fxSaving => 'Saving…';

  @override
  String get fxSaveFailed =>
      'Could not save. Check your connection and try again.';

  @override
  String fxNameTaken(String name) {
    return 'There is already one named “$name”.';
  }

  @override
  String get fxDeactivateInstead => 'Deactivate instead';

  @override
  String fxDeleted(String name) {
    return '“$name” deleted';
  }

  @override
  String get fxMoreActions => 'More actions';

  @override
  String get fxAreaReorderHint =>
      'Drag the handle to change the order used on every schedule screen.';

  @override
  String fxAreaUsedTitle(String name) {
    return '“$name” is in use';
  }

  @override
  String fxAreaUsedBody(int rules, int people, int shifts) {
    return 'It is used by $rules staffing rules, $people employees and $shifts scheduled shifts. Deleting it would break them. You can deactivate it instead: it stays in the history but is no longer offered.';
  }

  @override
  String get fxEndTime => 'End time';

  @override
  String fxHoursShort(String hours) {
    return '$hours h';
  }

  @override
  String get fxShiftSameTime => 'Start and end cannot be the same time.';

  @override
  String get fxQuickStart => 'Quick start';

  @override
  String get fxPresetMorning => 'Morning';

  @override
  String get fxPresetEvening => 'Evening';

  @override
  String get fxPresetNight => 'Night';

  @override
  String fxTemplateUsedTitle(String name) {
    return '“$name” is in use';
  }

  @override
  String fxTemplateUsedBody(int rules, int shifts) {
    return 'It is used by $rules staffing rules and $shifts scheduled shifts. Deleting it would break them. You can deactivate it instead.';
  }

  @override
  String get fxPhoneInvalid =>
      'Enter a valid mobile number, for example 01001234567.';

  @override
  String get fxPhoneHint => 'Used to send the schedule on WhatsApp.';

  @override
  String get fxHoursInvalid => 'Enter a number of hours between 1 and 80.';

  @override
  String fxEmailTaken(String name) {
    return 'This email already belongs to $name.';
  }

  @override
  String fxCodeTaken(String name) {
    return 'This code already belongs to $name.';
  }

  @override
  String fxEmployeeShiftsWarn(int count) {
    return 'They have $count scheduled shifts. Deleting removes those shifts from the schedules.';
  }

  @override
  String get fxClearFilters => 'Clear filters';

  @override
  String get fxRoleNotSaved =>
      'The employee was saved, but the role could not be changed.';

  @override
  String get suTitle => 'Guided setup';

  @override
  String get suStart => 'Guided setup';

  @override
  String suStepOf(int n, int total) {
    return 'Step $n of $total';
  }

  @override
  String get suStepAreas => 'Areas';

  @override
  String get suStepShifts => 'Shifts';

  @override
  String get suStepHeadcount => 'Staffing';

  @override
  String get suStepEmployees => 'Team';

  @override
  String get suStepDone => 'Done';

  @override
  String get suAreasHint =>
      'Pick the places that need staff. Tap to select, or add your own below.';

  @override
  String get suShiftsHint =>
      'Pick the shifts you run. You can change the times later.';

  @override
  String get suHeadcountHint =>
      'How many people does each area need on every shift, every day? Use 0 for none. Day-specific rules can be added later.';

  @override
  String get suEmployeesHint =>
      'Paste your team from Excel or Sheets: name, phone, email, weekly hours (one person per line). You can skip this and add people later.';

  @override
  String get suAddOwnHint => 'Add your own (separate with commas)';

  @override
  String get suAddOwnAction => 'Add';

  @override
  String get suAlreadyThere => 'Already in the system';

  @override
  String get suNext => 'Save and continue';

  @override
  String get suBack => 'Back';

  @override
  String get suSkip => 'Skip';

  @override
  String get suFinish => 'Finish';

  @override
  String get suNeedAreas => 'Add at least one area first.';

  @override
  String get suNeedShifts => 'Add at least one shift first.';

  @override
  String get suPasteHint => 'Mona Ali, 01001234567, mona@example.com, 40';

  @override
  String get suPreview => 'Preview';

  @override
  String suImportN(int count) {
    return 'Import $count people';
  }

  @override
  String suImported(int count) {
    return '$count people added';
  }

  @override
  String suCreated(int count) {
    return '$count created';
  }

  @override
  String get suNothingNew => 'Nothing new to add';

  @override
  String suRowLine(int n) {
    return 'Line $n';
  }

  @override
  String get suErrMissingName => 'Name is missing';

  @override
  String get suErrBadEmail => 'Email is not valid';

  @override
  String get suErrBadHours => 'Hours must be between 1 and 80';

  @override
  String get suErrDuplicate => 'Already in the system or repeated';

  @override
  String get suWarnPhone => 'Phone not valid: it will be left empty';

  @override
  String get suDoneTitle => 'Your setup is ready';

  @override
  String get suDoneBody =>
      'Next, build the first weekly schedule. The smart builder fills it from the rules you just set.';

  @override
  String get suGoBuilder => 'Build the schedule';

  @override
  String get suGoDashboard => 'Back to dashboard';

  @override
  String get suPeople => 'people';

  @override
  String get suEveryDay => 'every day';

  @override
  String get rdTitle => 'Setup health';

  @override
  String rdBroken(int count) {
    return '$count staffing rules point to a deleted area or shift and are ignored.';
  }

  @override
  String rdBare(int count) {
    return '$count active areas have no staffing rule, so nobody is scheduled there.';
  }

  @override
  String rdCapacity(int demand, int capacity) {
    return 'Rules need about $demand hours a week but your team can work $capacity. Some shifts will stay short.';
  }

  @override
  String rdNoPhone(int count) {
    return '$count active employees have no phone number, so they cannot receive their schedule on WhatsApp.';
  }

  @override
  String get rdFix => 'Fix';

  @override
  String get stNeedAreasShifts =>
      'Before adding staffing rules you need at least one area and one shift.';

  @override
  String get stNeedAreasAction => 'Add areas';

  @override
  String get stNeedShiftsAction => 'Add shifts';

  @override
  String get stDays => 'Days';

  @override
  String get stPickDay => 'Pick at least one day.';

  @override
  String get stCountLabel => 'People needed';

  @override
  String get stCountInvalid => 'Enter a number from 1 to 50.';

  @override
  String get stBrokenRule =>
      'Its area or shift was deleted. Edit or delete this rule.';

  @override
  String stSavedMany(int count) {
    return '$count rules saved';
  }

  @override
  String get stSameExists =>
      'A rule for this area, shift and day already exists: its headcount will be updated.';

  @override
  String get stRuleDeleted => 'Rule deleted';

  @override
  String get stUndo => 'Undo';

  @override
  String get plHint =>
      'Tap cells to select them, then choose how many people they need. Tap a day or a shift name to select its whole row or column.';

  @override
  String plSelected(int count) {
    return '$count selected';
  }

  @override
  String get plSetTo => 'People needed';

  @override
  String get plMixed => 'Mixed';

  @override
  String get plClearSelection => 'Clear selection';

  @override
  String get plSelectAll => 'Select all';

  @override
  String get plSaveChanges => 'Save changes';

  @override
  String get plDiscard => 'Discard';

  @override
  String plUnsaved(int count) {
    return '$count unsaved changes';
  }

  @override
  String get plSaved => 'Staffing saved';

  @override
  String get plDemand => 'Weekly demand';

  @override
  String get plCapacity => 'Team capacity';

  @override
  String plHours(String hours) {
    return '$hours h';
  }

  @override
  String plSlots(int count) {
    return '$count people-shifts a week';
  }

  @override
  String get plCapOk => 'Your team can cover this plan';

  @override
  String plCapShort(String hours) {
    return 'Short by $hours h a week. Hire, raise hours, or lower the numbers.';
  }

  @override
  String get plCapNoTeam =>
      'Add employees to see if the team can cover this plan';

  @override
  String plCellLabel(String area, String shift, String day, int count) {
    return '$area, $shift, $day: $count people';
  }

  @override
  String get plSuggest => 'Fill empty cells from the hospital preset';

  @override
  String get plSuggestNone => 'Nothing to suggest for this area';

  @override
  String plSuggested(int count) {
    return 'Filled $count cells';
  }

  @override
  String get plCopyFrom => 'Copy from another area';

  @override
  String get plCopyTitle => 'Copy staffing from';

  @override
  String get plCopied => 'Copied. Review and save.';

  @override
  String get plTotal => 'Total';

  @override
  String get plBrokenTitle => 'Rules to clean up';

  @override
  String plAreaTotal(String name, int count) {
    return '$name · $count';
  }

  @override
  String get plNoAreaPick => 'Pick an area above';

  @override
  String get plSaveFailed => 'Could not save all changes. Try again.';

  @override
  String get ptTitle => 'Patterns';

  @override
  String get ptCopyDay => 'Copy one day to other days';

  @override
  String get ptFrom => 'Copy from';

  @override
  String get ptTo => 'Paste into';

  @override
  String get ptAllOthers => 'All other days';

  @override
  String get ptAdjust => 'Raise or lower whole days';

  @override
  String get ptApply => 'Apply';

  @override
  String get ptRaise => 'Add 1';

  @override
  String get ptLower => 'Remove 1';

  @override
  String get ptApplyHint =>
      'Applies to every shift of this area. Nothing is saved until you press Save changes.';

  @override
  String pfSummary(String first) {
    return 'Before you generate: $first';
  }

  @override
  String pfMore(int count) {
    return '$count more checks on the dashboard.';
  }

  @override
  String get auTitle => 'Change history';

  @override
  String get navAudit => 'Change history';

  @override
  String get auEmpty => 'No changes recorded yet';

  @override
  String get auSaved => 'Saved';

  @override
  String get auDeleted => 'Deleted';

  @override
  String get auPublished => 'Published';

  @override
  String get auUnpublished => 'Unpublished';

  @override
  String get auEmployee => 'Employee';

  @override
  String get auArea => 'Area';

  @override
  String get auShift => 'Shift';

  @override
  String get auStaffing => 'Staffing';

  @override
  String get auSchedule => 'Schedule';

  @override
  String get inTitle => 'Fairness and workload';

  @override
  String get navInsights => 'Fairness';

  @override
  String inWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Last $count weeks',
      one: 'This week',
    );
    return '$_temp0';
  }

  @override
  String get inWeekend => 'Weekend days';

  @override
  String get inEmpty => 'No shifts in this period yet';

  @override
  String get inName => 'Name';

  @override
  String get inHours => 'Hours';

  @override
  String get inShifts => 'Shifts';

  @override
  String get inNights => 'Nights';

  @override
  String get inWeekends => 'Weekends';

  @override
  String get inOvertime => 'Overtime';

  @override
  String inScore(String label, int score) {
    return '$label fairness: $score%';
  }

  @override
  String get inScoreHint => '100% means everyone carries the same share.';

  @override
  String get inCopy => 'Copy for Excel';

  @override
  String get inCopied => 'Copied. Paste it into Excel or Google Sheets.';

  @override
  String get inCopyShifts => 'Copy shift list';

  @override
  String get inDate => 'Date';

  @override
  String get inStart => 'Start';

  @override
  String get inEnd => 'End';

  @override
  String get inArea => 'Area';

  @override
  String get inCoverage => 'Coverage by week';

  @override
  String get inCoverageHint => 'Compared with the current staffing needs.';

  @override
  String inWeekOf(String date) {
    return 'Week of $date';
  }

  @override
  String get spTitle => 'Saved patterns';

  @override
  String get spHint =>
      'Save this area\'s week under a name (for example \"Ramadan\" or \"Eid\"), then apply it to any area in one tap. Applying only changes the grid; press Save to keep it.';

  @override
  String get spName => 'Pattern name';

  @override
  String get spSave => 'Save this week';

  @override
  String get spReplaces => 'A pattern with this name will be replaced.';

  @override
  String get spEmpty => 'No saved patterns yet.';

  @override
  String spSaved(String name) {
    return 'Pattern \"$name\" saved';
  }

  @override
  String spApplied(String name) {
    return 'Pattern \"$name\" applied. Review, then press Save.';
  }

  @override
  String spDelete(String name) {
    return 'Delete $name';
  }

  @override
  String spSlots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count posts a week',
      one: '1 post a week',
    );
    return '$_temp0';
  }

  @override
  String get ntPublished => 'Your schedule is out';

  @override
  String get ntChanged => 'Your schedule changed';

  @override
  String ntWeekShifts(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shifts',
      one: '1 shift',
    );
    return 'Week of $date: $_temp0';
  }

  @override
  String ntWeekNone(String date) {
    return 'Week of $date: you have no shifts';
  }

  @override
  String get ntLeaveApproved => 'Your leave was approved';

  @override
  String get ntLeaveRejected => 'Your leave was not approved';

  @override
  String get ntSwapApproved => 'Your swap was approved';

  @override
  String get ntSwapRejected => 'Your swap was not approved';

  @override
  String get ntUnread => 'New';

  @override
  String get prMenu => 'Print or save as PDF';

  @override
  String get prNothing => 'This week has no shifts to print yet.';

  @override
  String prTitle(String week) {
    return 'Schedule, week of $week';
  }

  @override
  String prTitleDraft(String week) {
    return 'Schedule (draft), week of $week';
  }

  @override
  String get prOff => 'Off';

  @override
  String prPrinted(String when) {
    return 'Printed $when';
  }

  @override
  String get prFailed => 'Could not prepare the PDF. Try again.';

  @override
  String get roleSupervisor => 'Supervisor';

  @override
  String get bkTitle => 'Backup';

  @override
  String get bkHint =>
      'Download all scheduling data (areas, shifts, staffing, employees, schedules, requests, attendance) as one file. Keep it somewhere safe. Logins are not included.';

  @override
  String get bkDownload => 'Download backup';

  @override
  String bkDone(String where) {
    return 'Backup saved: $where';
  }

  @override
  String get bkFailed => 'The backup could not be made. Try again.';

  @override
  String get auTabChanges => 'Changes';

  @override
  String get auTabErrors => 'App errors';

  @override
  String get auErrorsEmpty => 'No app errors reported';

  @override
  String get auErrorsHint =>
      'Errors that happened on someone\'s screen. Send these to whoever maintains the app.';

  @override
  String get imMenu => 'Schedule picture for WhatsApp';

  @override
  String get imTitle => 'Schedule picture';

  @override
  String get imMaking => 'Making the picture…';

  @override
  String get imHint =>
      'Share it to the staff WhatsApp group, or save it and attach it in the group.';

  @override
  String get imShare => 'Share';

  @override
  String get imSave => 'Save picture';

  @override
  String imSaved(String where) {
    return 'Saved: $where';
  }

  @override
  String get imFailed => 'The picture could not be made. Try again.';

  @override
  String get imPrivateTitle => 'Private message to each person';

  @override
  String get puTitle => 'Get notified on this device';

  @override
  String get puWhy =>
      'Your new schedule, request decisions and a reminder before each clock-in and clock-out, even when the app is closed.';

  @override
  String get puTurnOn => 'Turn on';

  @override
  String get puOn => 'Notifications are on for this device.';

  @override
  String get puOnDone => 'Notifications turned on.';

  @override
  String get puBlocked =>
      'Notifications are blocked for this site. Allow them in the browser\'s site settings, then reopen the app.';

  @override
  String get puFailed => 'Notifications could not be turned on.';

  @override
  String get puIphone =>
      'On iPhone: in Safari tap Share, then \"Add to Home Screen\", and open the app from that icon. Then turn notifications on here.';

  @override
  String get puUnsupported =>
      'This browser cannot show notifications. Use Chrome, Edge or Safari, or install the app from the browser menu.';

  @override
  String get rmSection => 'Clock-in reminders';

  @override
  String get rmHint =>
      'Sent automatically as a phone notification before each shift starts and ends, to everyone on the published schedule who turned notifications on.';

  @override
  String get rmEnabled => 'Send reminders';

  @override
  String get rmBeforeStart => 'Minutes before the shift starts';

  @override
  String get rmBeforeEnd => 'Minutes before the shift ends';

  @override
  String rmLastRun(String when) {
    return 'Sender last ran: $when';
  }

  @override
  String get rmNeverRan =>
      'The sender has not run yet. It starts once the GitHub key is added (see docs/NOTIFICATIONS_SETUP.md).';

  @override
  String get rmSaved => 'Reminder settings saved.';

  @override
  String get waAfterPublishGroup => 'Picture for the group';

  @override
  String get puTest => 'Test notification';

  @override
  String get puTestTitle => 'Notifications work ✅';

  @override
  String get puTestBody => 'This is how your reminders will look.';

  @override
  String get puTestSent =>
      'Did a notification appear? In 5–10 minutes a second one comes from the server: that one proves reminders will reach you.';

  @override
  String get puServerTitle => 'Server test ✅';

  @override
  String get puServerBody => 'Reminders will reach this device.';

  @override
  String get wsSection => 'How they work';

  @override
  String get wsSectionHint => 'The automatic schedule follows these settings.';

  @override
  String get wsAuto => 'Placed by the automatic schedule';

  @override
  String get wsAutoOff =>
      'Left out of the automatic schedule (like the reception manager). You can still place them by hand.';

  @override
  String get wsHomeMorning => 'Fixed place, morning';

  @override
  String get wsHomeEvening => 'Fixed place, evening';

  @override
  String get wsHomeNight => 'Fixed place, night';

  @override
  String get wsNoHome => 'None, anywhere';

  @override
  String get wsUsualShifts => 'Shifts they work';

  @override
  String get wsUsualShiftsHint =>
      'If none is picked, they get the plain shift of the part of the day.';

  @override
  String get periodMorning => 'Morning';

  @override
  String get periodEvening => 'Evening';

  @override
  String get periodNight => 'Night';

  @override
  String get rpButton => 'Set up reception';

  @override
  String get rpTitle => 'Set up reception';

  @override
  String get rpIntro =>
      'Adds the missing shifts and sets these numbers for every day of the week. Other places are not changed.';

  @override
  String get rpShifts => 'Shifts to add';

  @override
  String get rpNoShifts => 'All shifts already exist.';

  @override
  String get rpPlaces => 'Numbers: morning / evening / night';

  @override
  String rpRow(String place, int morning, int evening, int night) {
    return '$place: $morning / $evening / $night';
  }

  @override
  String rpMissing(String names) {
    return 'These places were not found; add them under Places and come back: $names';
  }

  @override
  String get rpNote =>
      'Change the evening review and anything that varies afterwards, per day, in the grid.';

  @override
  String get rpApply => 'Apply';

  @override
  String get rpDone => 'Reception is set up';

  @override
  String get rpFailed => 'Could not save. Try again.';

  @override
  String get wgHint =>
      'Drag a shift onto another cell to move it; onto a cell with a shift to swap them. Tap an empty cell to add a shift.';

  @override
  String get wgManual => 'Manual';

  @override
  String wgExtraHours(String hours) {
    return '+${hours}h extra';
  }

  @override
  String get wgCoverage => 'Coverage: filled / needed';

  @override
  String get wgMoved => 'Shift moved';

  @override
  String get wgSwapped => 'Shifts swapped';

  @override
  String get wgForce => 'Do it anyway';

  @override
  String get wgScrollHint => 'Scroll the days sideways; names stay put.';

  @override
  String boardIssuesSplit(int errors, int notes) {
    return '$errors to fix • $notes notes';
  }

  @override
  String get boardIssuesShow => 'Show alerts';

  @override
  String get ntMarkAll => 'Mark all as read';

  @override
  String get ntMarkedAll => 'All notifications marked as read.';

  @override
  String cfOverlap(String day) {
    return 'Has two shifts at the same time on $day';
  }

  @override
  String cfOverHours(String hours, String limit) {
    return '$hours h this week, over the limit ($limit h)';
  }

  @override
  String cfOvertime(String hours, String limit) {
    return 'Overtime: $hours h, regular limit $limit h';
  }

  @override
  String get cfUnavailable => 'Said they are not available at this time';

  @override
  String get cfOnLeave => 'Has approved leave at this time';

  @override
  String cfStreak(int days, int limit) {
    return 'Works $days days in a row, the limit is $limit';
  }

  @override
  String cfInactiveArea(String area) {
    return '“$area” is switched off';
  }

  @override
  String cfNotAllowed(String area) {
    return 'Not allowed to work in “$area”';
  }

  @override
  String cfShortage(String area, String day, int have, int need) {
    return '“$area” is short on $day: $have of $need';
  }

  @override
  String get puAskTitle => 'Turn on notifications?';

  @override
  String get puAskLater => 'Not now';

  @override
  String get puAskAllow => 'Allow notifications';

  @override
  String get puAskHint =>
      'We ask only once. You can turn them on later from the Notifications page.';

  @override
  String cfDayOff(String day) {
    return 'Working on their day off ($day)';
  }

  @override
  String get daysOffLabel => 'Weekly days off';

  @override
  String get daysOffHelp =>
      'Auto-build leaves these days free. If you place them by hand, the report shows it.';

  @override
  String get reportDayOffTitle => 'Working on their day off';

  @override
  String get reportDayOffNone => 'Nobody works on their day off this week.';

  @override
  String get clearWeek => 'Clear week';

  @override
  String get clearWeekTitle => 'Remove everyone from this week?';

  @override
  String clearWeekBody(int count) {
    return '$count shifts will be removed so you can start from zero. Nothing is saved until you tap Save draft.';
  }

  @override
  String get clearWeekConfirm => 'Remove all';

  @override
  String get clearWeekDone => 'Week cleared.';

  @override
  String get undo => 'Undo';

  @override
  String get photoChange => 'Change photo';

  @override
  String get photoRemove => 'Remove photo';

  @override
  String get photoFailed => 'The photo was not saved. Try another picture.';

  @override
  String get suggestion6 => 'Where are the gaps?';

  @override
  String get suggestion7 => 'Who works tomorrow?';

  @override
  String get suggestion8 => 'Fill the gaps';

  @override
  String get publishChanges => 'Publish changes';

  @override
  String get saveEdits => 'Save without publishing';

  @override
  String get editsSaved =>
      'Changes saved. Employees still see the published week until you publish the changes.';

  @override
  String get statusPublishedEdited => 'PUBLISHED · CHANGES NOT PUBLISHED';

  @override
  String get boardEditsTitle => 'Your changes are not published yet';

  @override
  String get boardEditsBody =>
      'Employees still see the previous version. Publish the changes so they get the new schedule and a notification.';

  @override
  String get publishedUpToDate => 'Published';

  @override
  String get unpublishConfirmTitle => 'Unpublish this week?';

  @override
  String get unpublishConfirmBody =>
      'Employees will no longer see this week\'s schedule until you publish it again.';

  @override
  String get errOffline =>
      'No internet connection. Check the connection and try again.';

  @override
  String get errPermission =>
      'You don\'t have permission for this. Sign in again or ask the admin.';

  @override
  String get errConflict =>
      'This was changed from somewhere else. Load the latest version and try again.';

  @override
  String get errNotFound => 'This item no longer exists.';

  @override
  String get errUnknown =>
      'Something went wrong. Try again; if it keeps happening, tell the admin.';

  @override
  String get conflictTitle => 'The schedule was changed from somewhere else';

  @override
  String get conflictBody =>
      'Someone saved this week (from another tab, device or admin) after you opened it. Your edits are still here. Load the latest version and your edits will be applied on top of it; then review and save or publish again.';

  @override
  String get conflictReload => 'Load latest and apply my edits';

  @override
  String get notNow => 'Not now';

  @override
  String conflictReapplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count edits re-applied',
      one: '1 edit re-applied',
      zero: 'no edits needed re-applying',
    );
    return 'Latest version loaded and $_temp0. Review, then save or publish again.';
  }

  @override
  String durHours(int hours) {
    return '$hours h';
  }

  @override
  String durMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String durHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String durHoursText(String hours) {
    return '$hours h';
  }

  @override
  String get myCantCome => 'Can\'t come?';

  @override
  String get myCantComeBody =>
      'Your shift is already confirmed, you don\'t need to do anything. If you can\'t come, ask your manager:';

  @override
  String get myAskDayOff => 'Ask for a day off';

  @override
  String get myAskSwap => 'Ask to swap with a colleague';

  @override
  String cfTooLong(String hours, String limit) {
    return 'Works $hours h in a row (two shifts back to back); the limit is $limit h';
  }

  @override
  String cfShortRest(String hours, String limit) {
    return 'Only $hours h of rest between two shifts; at least $limit h needed';
  }

  @override
  String get blkDailyHours => 'Would work two shifts back to back';

  @override
  String get ntShiftAssigned => 'You have a new shift';

  @override
  String get decisionApprove => 'Approve';

  @override
  String get decisionReject => 'Reject';

  @override
  String get decisionNotesLabel => 'Note to the employee (optional)';

  @override
  String get leaveApproveTitle => 'Approve this leave?';

  @override
  String get leaveRejectTitle => 'Reject this leave?';

  @override
  String leaveNoShifts(String name) {
    return '$name has no shifts during this leave.';
  }

  @override
  String leaveShiftsIntro(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$name has $count shifts during this leave. Choose who covers each one, or leave it empty to fill later.',
      one:
          '$name has 1 shift during this leave. Choose who covers it, or leave it empty to fill later.',
    );
    return '$_temp0';
  }

  @override
  String get leaveGapOption => 'Leave it empty';

  @override
  String get leaveNoOneFree =>
      'Nobody is free for this shift — it will stay empty.';

  @override
  String leaveApprovedDone(int moved, int gaps) {
    return 'Leave approved. Handed over: $moved. Left empty: $gaps.';
  }

  @override
  String get requestRejectedDone =>
      'Request rejected. The employee was notified.';

  @override
  String get swapApproveTitle => 'Approve this swap?';

  @override
  String get swapRejectTitle => 'Reject this swap?';

  @override
  String get swapWhoTakes => 'Who takes this shift?';

  @override
  String swapRequestedBusy(String name, String reason) {
    return '$name, whom the employee asked for, can\'t take it: $reason';
  }

  @override
  String get swapNoOneFree =>
      'Nobody can take this shift without breaking a rule. You can reject the request or change the schedule by hand.';

  @override
  String get swapShiftGone =>
      'This shift is no longer on the schedule, so it can\'t be swapped.';

  @override
  String swapApprovedDone(String name) {
    return 'Done. $name now has the shift, and both were notified.';
  }

  @override
  String swapAskedFor(String name) {
    return 'Asked for: $name';
  }

  @override
  String get swapPickColleague => 'A colleague (optional)';

  @override
  String get swapAnyColleague => 'Anyone free — the manager picks';

  @override
  String get swapColleagueHint =>
      'Only colleagues free at that time are listed.';

  @override
  String managerNote(String note) {
    return 'Manager\'s note: $note';
  }

  @override
  String get leaveShiftsUnknown =>
      'Couldn\'t check this employee\'s shifts. Approving won\'t change the schedule.';

  @override
  String publishProblemsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count problems must be fixed',
      one: '1 problem must be fixed',
    );
    return '$_temp0';
  }

  @override
  String publishProblemsMore(int count) {
    return '…and $count more.';
  }

  @override
  String get publishProblemsAsk =>
      'Employees will get this schedule as it is. Publish anyway?';

  @override
  String get publishProblemsBlocked =>
      'Publishing is blocked until these are fixed (Scheduling rules).';

  @override
  String get publishProblemsFix => 'Go back and fix';

  @override
  String get publishAnyway => 'Publish anyway';

  @override
  String get sectionDailyRules => 'Daily hours and rest';

  @override
  String get baseDailyHoursLabel =>
      'Normal working day (hours); more counts as extra';

  @override
  String get maxDailyHoursLabel =>
      'Most hours in a row (two shifts back to back)';

  @override
  String get minRestHoursLabel => 'Least rest between two shifts (hours)';

  @override
  String get allowDoubleShiftsLabel => 'Allow doubles';

  @override
  String get allowDoubleShiftsDesc =>
      'When on, the two limits above are not checked.';

  @override
  String get blockPublishLabel =>
      'Block publishing while there are must-fix problems';

  @override
  String get blockPublishDesc =>
      'When off, publishing lists the problems and asks you to confirm.';

  @override
  String get shiftTemplate => 'Shift';

  @override
  String get customTimeOption => 'Custom time';

  @override
  String shiftsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shifts',
      one: '1 shift',
      zero: 'No shifts',
    );
    return '$_temp0';
  }

  @override
  String get puHowButton => 'How to turn them on';

  @override
  String get puHowTitle => 'Turn notifications back on';

  @override
  String get puHowSteps =>
      '1. Tap the lock (or settings) icon next to the site address.\n2. Open Notifications and choose Allow.\n3. Come back here and tap \"I turned them on\".\n\nOn a phone app from the Home Screen: open the phone\'s Settings, then Notifications, find this app and allow it.';

  @override
  String get puCheckAgain => 'I turned them on';

  @override
  String get lateCheckInTitle => 'You\'re late';

  @override
  String lateCheckInBody(String late) {
    return 'Your shift started $late ago. Checking in now records the lateness, and your manager will see it. Tell them the reason directly if you need to.';
  }

  @override
  String get checkInNow => 'Check in now';

  @override
  String rmStale(String when) {
    return 'Notifications have not been sent since $when. Employees won\'t get reminders or schedule alerts until the sender runs again: on GitHub open Actions → Reminders → Run workflow.';
  }

  @override
  String get rmStaleTitle => 'Notifications stopped';

  @override
  String get rmOpenSettings => 'Notification settings';

  @override
  String get navWhoIsIn => 'Who\'s at the hospital';

  @override
  String get prNote =>
      'We check where you are only when you open the app, to know if you\'re at the hospital or not.';

  @override
  String get prNoteOk => 'OK';

  @override
  String get prInside => 'Inside';

  @override
  String get prOutside => 'Outside';

  @override
  String get prNotToday => 'Hasn\'t opened the app today';

  @override
  String get prLocationOff => 'Location is off';

  @override
  String prEntered(String time) {
    return 'In $time';
  }

  @override
  String prLeft(String time) {
    return 'Out $time';
  }

  @override
  String get prUpdatedNow => 'Updated just now';

  @override
  String prUpdatedAgo(String ago) {
    return 'Last update $ago ago';
  }

  @override
  String prUpdatedOn(String when) {
    return 'Last update $when';
  }

  @override
  String prInsideNow(int count) {
    return 'At the hospital now: $count';
  }

  @override
  String get prHonest =>
      'Each status is from the last time the employee opened the app or pressed check-in/out.';

  @override
  String get prCardHint => 'From the last time each employee opened the app';

  @override
  String get prSearch => 'Search by name';

  @override
  String get prFilterAll => 'All';

  @override
  String get prNoOne => 'No one here';

  @override
  String get prTodayTitle => 'Today';

  @override
  String get prOpenMap => 'Open on the map';

  @override
  String get prByOpen => 'Opened the app';

  @override
  String get prByCheckIn => 'Checked in';

  @override
  String get prByCheckOut => 'Checked out';

  @override
  String get prPlaceTitle => 'Hospital location';

  @override
  String get prPlaceHint =>
      'Used to show who is at the hospital. The employee\'s location is read only when they open the app or press check-in/out.';

  @override
  String get prPlaceNotSet => 'The hospital location is not set yet.';

  @override
  String get prOpenSettings => 'Set it in settings';

  @override
  String get prUseHere => 'Use my current location';

  @override
  String prHereDone(int meters) {
    return 'Location taken (accurate to about $meters m). Press Save.';
  }

  @override
  String get prHereFailed =>
      'Couldn\'t get your location. Allow location in the browser, or type the numbers.';

  @override
  String get prLat => 'Latitude';

  @override
  String get prLng => 'Longitude';

  @override
  String get prRadius => 'Distance that counts as inside (meters)';

  @override
  String get prBadPoint => 'Check the latitude and longitude numbers.';

  @override
  String get prSaved => 'Hospital location saved';
}
