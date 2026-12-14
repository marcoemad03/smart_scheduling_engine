import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Reception Scheduler'**
  String get appName;

  /// No description provided for @startingApp.
  ///
  /// In en, this message translates to:
  /// **'Starting Reception Scheduler…'**
  String get startingApp;

  /// No description provided for @firebaseInitFailed.
  ///
  /// In en, this message translates to:
  /// **'The app couldn\'t start. Check your internet and reload.'**
  String get firebaseInitFailed;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @errorPrefix.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String errorPrefix(String error);

  /// No description provided for @operationFailed.
  ///
  /// In en, this message translates to:
  /// **'Operation failed: {error}'**
  String operationFailed(String error);

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @loginToContinue.
  ///
  /// In en, this message translates to:
  /// **'Login to continue'**
  String get loginToContinue;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email required'**
  String get emailRequired;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password required'**
  String get passwordRequired;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email'**
  String get invalidEmail;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password too short'**
  String get passwordTooShort;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @logoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out?'**
  String get logoutConfirm;

  /// No description provided for @authWrongEmailOrPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password. Please try again.'**
  String get authWrongEmailOrPassword;

  /// No description provided for @authInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'That email address is not valid.'**
  String get authInvalidEmail;

  /// No description provided for @authAccountDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled.'**
  String get authAccountDisabled;

  /// No description provided for @authTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait and try again.'**
  String get authTooManyAttempts;

  /// No description provided for @authNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Network error. Check your connection and try again.'**
  String get authNetworkError;

  /// No description provided for @authEmailSigninDisabled.
  ///
  /// In en, this message translates to:
  /// **'Signing in with email is turned off for this app. Ask the person who set it up.'**
  String get authEmailSigninDisabled;

  /// No description provided for @authSigninFailedGeneric.
  ///
  /// In en, this message translates to:
  /// **'Sign-in failed. Check your email and password, then try again.'**
  String get authSigninFailedGeneric;

  /// No description provided for @authSigninFailedCode.
  ///
  /// In en, this message translates to:
  /// **'Sign-in failed ({code}).'**
  String authSigninFailedCode(String code);

  /// No description provided for @authFailed.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed: {error}'**
  String authFailed(String error);

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navEmployees.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get navEmployees;

  /// No description provided for @navAreas.
  ///
  /// In en, this message translates to:
  /// **'Areas'**
  String get navAreas;

  /// No description provided for @navShifts.
  ///
  /// In en, this message translates to:
  /// **'Shifts'**
  String get navShifts;

  /// No description provided for @navStaffing.
  ///
  /// In en, this message translates to:
  /// **'Staffing'**
  String get navStaffing;

  /// No description provided for @navSchedules.
  ///
  /// In en, this message translates to:
  /// **'Schedules'**
  String get navSchedules;

  /// No description provided for @navAiAssistant.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant'**
  String get navAiAssistant;

  /// No description provided for @navLeaves.
  ///
  /// In en, this message translates to:
  /// **'Leaves'**
  String get navLeaves;

  /// No description provided for @navSwaps.
  ///
  /// In en, this message translates to:
  /// **'Swaps'**
  String get navSwaps;

  /// No description provided for @navAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get navAttendance;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @navMySchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get navMySchedule;

  /// No description provided for @navAvailability.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get navAvailability;

  /// No description provided for @navNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get navNotifications;

  /// No description provided for @adminDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin Dashboard'**
  String get adminDashboardTitle;

  /// No description provided for @keyMetrics.
  ///
  /// In en, this message translates to:
  /// **'Key Metrics'**
  String get keyMetrics;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @activeEmployees.
  ///
  /// In en, this message translates to:
  /// **'Active Employees'**
  String get activeEmployees;

  /// No description provided for @scheduledToday.
  ///
  /// In en, this message translates to:
  /// **'Scheduled Today'**
  String get scheduledToday;

  /// No description provided for @requiredToday.
  ///
  /// In en, this message translates to:
  /// **'Required Today'**
  String get requiredToday;

  /// No description provided for @coverage.
  ///
  /// In en, this message translates to:
  /// **'Coverage'**
  String get coverage;

  /// No description provided for @understaffedAreas.
  ///
  /// In en, this message translates to:
  /// **'Understaffed Areas'**
  String get understaffedAreas;

  /// No description provided for @overstaffedAreas.
  ///
  /// In en, this message translates to:
  /// **'Overstaffed Areas'**
  String get overstaffedAreas;

  /// No description provided for @scheduleConflicts.
  ///
  /// In en, this message translates to:
  /// **'Schedule Conflicts'**
  String get scheduleConflicts;

  /// No description provided for @pendingRequests.
  ///
  /// In en, this message translates to:
  /// **'Pending Requests'**
  String get pendingRequests;

  /// No description provided for @totalWeeklyHours.
  ///
  /// In en, this message translates to:
  /// **'Total Weekly Hours'**
  String get totalWeeklyHours;

  /// No description provided for @overtime.
  ///
  /// In en, this message translates to:
  /// **'Overtime'**
  String get overtime;

  /// No description provided for @lateToday.
  ///
  /// In en, this message translates to:
  /// **'Late Today'**
  String get lateToday;

  /// No description provided for @absences.
  ///
  /// In en, this message translates to:
  /// **'Absences'**
  String get absences;

  /// No description provided for @todaysCoverage.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Coverage — {date}'**
  String todaysCoverage(String date);

  /// No description provided for @noRequirementsToday.
  ///
  /// In en, this message translates to:
  /// **'No staffing requirements defined for today.'**
  String get noRequirementsToday;

  /// No description provided for @colArea.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get colArea;

  /// No description provided for @colRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get colRequired;

  /// No description provided for @colScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get colScheduled;

  /// No description provided for @colStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get colStatus;

  /// No description provided for @statusCovered.
  ///
  /// In en, this message translates to:
  /// **'COVERED'**
  String get statusCovered;

  /// No description provided for @statusOverstaffed.
  ///
  /// In en, this message translates to:
  /// **'OVERSTAFFED'**
  String get statusOverstaffed;

  /// No description provided for @statusUnderstaffed.
  ///
  /// In en, this message translates to:
  /// **'UNDERSTAFFED'**
  String get statusUnderstaffed;

  /// No description provided for @weeklyWorkload.
  ///
  /// In en, this message translates to:
  /// **'Weekly Workload ({date})'**
  String weeklyWorkload(String date);

  /// No description provided for @teamAverage.
  ///
  /// In en, this message translates to:
  /// **'Team average: {hours}h'**
  String teamAverage(String hours);

  /// No description provided for @redRowsNote.
  ///
  /// In en, this message translates to:
  /// **'Red rows are significantly overloaded vs the team (>30% above average), have overtime, or excessive consecutive load.'**
  String get redRowsNote;

  /// No description provided for @noScheduleDataWeek.
  ///
  /// In en, this message translates to:
  /// **'No schedule data for this week.'**
  String get noScheduleDataWeek;

  /// No description provided for @colHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get colHours;

  /// No description provided for @colDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get colDays;

  /// No description provided for @colNights.
  ///
  /// In en, this message translates to:
  /// **'Nights'**
  String get colNights;

  /// No description provided for @colWeekend.
  ///
  /// In en, this message translates to:
  /// **'Weekend'**
  String get colWeekend;

  /// No description provided for @colLong.
  ///
  /// In en, this message translates to:
  /// **'Long'**
  String get colLong;

  /// No description provided for @colOvertime.
  ///
  /// In en, this message translates to:
  /// **'Overtime'**
  String get colOvertime;

  /// No description provided for @myDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'My Dashboard'**
  String get myDashboardTitle;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back!'**
  String get welcomeBack;

  /// No description provided for @noPublishedWeek.
  ///
  /// In en, this message translates to:
  /// **'No schedule has been published for this week yet.'**
  String get noPublishedWeek;

  /// No description provided for @mySchedule.
  ///
  /// In en, this message translates to:
  /// **'My Schedule'**
  String get mySchedule;

  /// No description provided for @setAvailability.
  ///
  /// In en, this message translates to:
  /// **'Set Availability'**
  String get setAvailability;

  /// No description provided for @leaveDayOff.
  ///
  /// In en, this message translates to:
  /// **'Leave / Day Off'**
  String get leaveDayOff;

  /// No description provided for @swapShift.
  ///
  /// In en, this message translates to:
  /// **'Swap Shift'**
  String get swapShift;

  /// No description provided for @myAttendance.
  ///
  /// In en, this message translates to:
  /// **'My Attendance'**
  String get myAttendance;

  /// No description provided for @employeesTitle.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get employeesTitle;

  /// No description provided for @searchEmployeesHint.
  ///
  /// In en, this message translates to:
  /// **'Search employees...'**
  String get searchEmployeesHint;

  /// No description provided for @hideInactive.
  ///
  /// In en, this message translates to:
  /// **'Hide inactive'**
  String get hideInactive;

  /// No description provided for @showInactive.
  ///
  /// In en, this message translates to:
  /// **'Show inactive'**
  String get showInactive;

  /// No description provided for @addEmployee.
  ///
  /// In en, this message translates to:
  /// **'Add Employee'**
  String get addEmployee;

  /// No description provided for @noEmployeesFound.
  ///
  /// In en, this message translates to:
  /// **'No employees found'**
  String get noEmployeesFound;

  /// No description provided for @colCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get colCode;

  /// No description provided for @colName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get colName;

  /// No description provided for @colEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get colEmail;

  /// No description provided for @colMaxHours.
  ///
  /// In en, this message translates to:
  /// **'Max Hours'**
  String get colMaxHours;

  /// No description provided for @colAllowedAreas.
  ///
  /// In en, this message translates to:
  /// **'Allowed Areas'**
  String get colAllowedAreas;

  /// No description provided for @colActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get colActions;

  /// No description provided for @allAreas.
  ///
  /// In en, this message translates to:
  /// **'All areas'**
  String get allAreas;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @deactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get deactivate;

  /// No description provided for @activate.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get activate;

  /// No description provided for @editEmployee.
  ///
  /// In en, this message translates to:
  /// **'Edit Employee'**
  String get editEmployee;

  /// No description provided for @firstName.
  ///
  /// In en, this message translates to:
  /// **'First Name *'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In en, this message translates to:
  /// **'Last Name *'**
  String get lastName;

  /// No description provided for @employeeCode.
  ///
  /// In en, this message translates to:
  /// **'Employee Code'**
  String get employeeCode;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @maxWeeklyHours.
  ///
  /// In en, this message translates to:
  /// **'Max Weekly Hours'**
  String get maxWeeklyHours;

  /// No description provided for @hireDate.
  ///
  /// In en, this message translates to:
  /// **'Hire Date'**
  String get hireDate;

  /// No description provided for @allowedAreas.
  ///
  /// In en, this message translates to:
  /// **'Allowed Areas'**
  String get allowedAreas;

  /// No description provided for @allowedAreasHint.
  ///
  /// In en, this message translates to:
  /// **'Leave all unchecked to allow every area.'**
  String get allowedAreasHint;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @shiftTemplatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Shift Templates'**
  String get shiftTemplatesTitle;

  /// No description provided for @noTemplatesYet.
  ///
  /// In en, this message translates to:
  /// **'No shift templates yet.\nTemplates are shortcuts — schedules always store actual start/end times.'**
  String get noTemplatesYet;

  /// No description provided for @colStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get colStart;

  /// No description provided for @colEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get colEnd;

  /// No description provided for @colDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get colDuration;

  /// No description provided for @colOvernight.
  ///
  /// In en, this message translates to:
  /// **'Overnight'**
  String get colOvernight;

  /// No description provided for @colActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get colActive;

  /// No description provided for @plusOneDay.
  ///
  /// In en, this message translates to:
  /// **'(+1 day)'**
  String get plusOneDay;

  /// No description provided for @deleteTemplateTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete template?'**
  String get deleteTemplateTitle;

  /// No description provided for @deleteTemplateBody.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be removed. Existing schedules are not affected.'**
  String deleteTemplateBody(String name);

  /// No description provided for @addShiftTemplate.
  ///
  /// In en, this message translates to:
  /// **'Add Shift Template'**
  String get addShiftTemplate;

  /// No description provided for @editShiftTemplate.
  ///
  /// In en, this message translates to:
  /// **'Edit Shift Template'**
  String get editShiftTemplate;

  /// No description provided for @templateName.
  ///
  /// In en, this message translates to:
  /// **'Template Name *'**
  String get templateName;

  /// No description provided for @startTime.
  ///
  /// In en, this message translates to:
  /// **'Start Time'**
  String get startTime;

  /// No description provided for @endTime.
  ///
  /// In en, this message translates to:
  /// **'End Time'**
  String get endTime;

  /// No description provided for @durationHours.
  ///
  /// In en, this message translates to:
  /// **'Duration (hours)'**
  String get durationHours;

  /// No description provided for @endsAt.
  ///
  /// In en, this message translates to:
  /// **'Ends at {time}'**
  String endsAt(String time);

  /// No description provided for @nextDay.
  ///
  /// In en, this message translates to:
  /// **'(next day)'**
  String get nextDay;

  /// No description provided for @overnightShift.
  ///
  /// In en, this message translates to:
  /// **'Overnight shift'**
  String get overnightShift;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @staffingTitle.
  ///
  /// In en, this message translates to:
  /// **'Staffing Requirements'**
  String get staffingTitle;

  /// No description provided for @addRequirement.
  ///
  /// In en, this message translates to:
  /// **'Add Requirement'**
  String get addRequirement;

  /// No description provided for @noRequirements.
  ///
  /// In en, this message translates to:
  /// **'No requirements defined. Add coverage requirements per area, day and time window.'**
  String get noRequirements;

  /// No description provided for @colDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get colDay;

  /// No description provided for @colTimeWindow.
  ///
  /// In en, this message translates to:
  /// **'Time Window'**
  String get colTimeWindow;

  /// No description provided for @duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicate;

  /// No description provided for @deleteRequirementTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete requirement?'**
  String get deleteRequirementTitle;

  /// No description provided for @deleteRequirementBody.
  ///
  /// In en, this message translates to:
  /// **'This staffing requirement will be removed.'**
  String get deleteRequirementBody;

  /// No description provided for @editRequirement.
  ///
  /// In en, this message translates to:
  /// **'Edit Requirement'**
  String get editRequirement;

  /// No description provided for @dayOfWeek.
  ///
  /// In en, this message translates to:
  /// **'Day of Week'**
  String get dayOfWeek;

  /// No description provided for @windowStart.
  ///
  /// In en, this message translates to:
  /// **'Window Start'**
  String get windowStart;

  /// No description provided for @windowEnd.
  ///
  /// In en, this message translates to:
  /// **'Window End'**
  String get windowEnd;

  /// No description provided for @midnightNote.
  ///
  /// In en, this message translates to:
  /// **'If End is before or equal to Start, the window spans midnight (e.g. 22:00 â†’ 06:00).'**
  String get midnightNote;

  /// No description provided for @requiredEmployees.
  ///
  /// In en, this message translates to:
  /// **'Required Employees'**
  String get requiredEmployees;

  /// No description provided for @requiredCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Required: {count}'**
  String requiredCountLabel(String count);

  /// No description provided for @aiAssistantTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Scheduling Assistant'**
  String get aiAssistantTitle;

  /// No description provided for @suggestion1.
  ///
  /// In en, this message translates to:
  /// **'Make Ahmed off on Tuesday.'**
  String get suggestion1;

  /// No description provided for @suggestion2.
  ///
  /// In en, this message translates to:
  /// **'Move Mohamed to Clinics on Wednesday.'**
  String get suggestion2;

  /// No description provided for @suggestion3.
  ///
  /// In en, this message translates to:
  /// **'I need two additional employees from 8 AM to 3 PM on Friday.'**
  String get suggestion3;

  /// No description provided for @suggestion4.
  ///
  /// In en, this message translates to:
  /// **'Do not assign Mina to night shifts this week.'**
  String get suggestion4;

  /// No description provided for @suggestion5.
  ///
  /// In en, this message translates to:
  /// **'Generate the best schedule for this week.'**
  String get suggestion5;

  /// No description provided for @assistantHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Make Ahmed off tomorrow, or Who works on Thursday?'**
  String get assistantHint;

  /// No description provided for @assistantEmptyState.
  ///
  /// In en, this message translates to:
  /// **'Tell me what to change in the schedule, or ask about it.\nNothing changes until you approve.'**
  String get assistantEmptyState;

  /// No description provided for @loadWeekFirst.
  ///
  /// In en, this message translates to:
  /// **'Load a week in the scheduler first.'**
  String get loadWeekFirst;

  /// No description provided for @iUnderstood.
  ///
  /// In en, this message translates to:
  /// **'I understood:'**
  String get iUnderstood;

  /// No description provided for @validationLabel.
  ///
  /// In en, this message translates to:
  /// **'Validation'**
  String get validationLabel;

  /// No description provided for @noBlockingConflicts.
  ///
  /// In en, this message translates to:
  /// **'no blocking conflicts'**
  String get noBlockingConflicts;

  /// No description provided for @issuesFound.
  ///
  /// In en, this message translates to:
  /// **'{count} issue(s) found'**
  String issuesFound(String count);

  /// No description provided for @coveragePercent.
  ///
  /// In en, this message translates to:
  /// **'Coverage {percent}%'**
  String coveragePercent(String percent);

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @discardedMsg.
  ///
  /// In en, this message translates to:
  /// **'Discarded — no changes applied.'**
  String get discardedMsg;

  /// No description provided for @proposedChanges.
  ///
  /// In en, this message translates to:
  /// **'Proposed Changes'**
  String get proposedChanges;

  /// No description provided for @coverageAfterChange.
  ///
  /// In en, this message translates to:
  /// **'Coverage after change'**
  String get coverageAfterChange;

  /// No description provided for @valid.
  ///
  /// In en, this message translates to:
  /// **'VALID'**
  String get valid;

  /// No description provided for @needsReview.
  ///
  /// In en, this message translates to:
  /// **'NEEDS REVIEW'**
  String get needsReview;

  /// No description provided for @addedCount.
  ///
  /// In en, this message translates to:
  /// **'Added ({count})'**
  String addedCount(String count);

  /// No description provided for @removedCount.
  ///
  /// In en, this message translates to:
  /// **'Removed ({count})'**
  String removedCount(String count);

  /// No description provided for @modifiedCount.
  ///
  /// In en, this message translates to:
  /// **'Modified ({count})'**
  String modifiedCount(String count);

  /// No description provided for @validationFindings.
  ///
  /// In en, this message translates to:
  /// **'Validation findings'**
  String get validationFindings;

  /// No description provided for @noConflicts.
  ///
  /// In en, this message translates to:
  /// **'No conflicts.'**
  String get noConflicts;

  /// No description provided for @approveApplyDraft.
  ///
  /// In en, this message translates to:
  /// **'Approve & Apply as Draft'**
  String get approveApplyDraft;

  /// No description provided for @appliedToDraft.
  ///
  /// In en, this message translates to:
  /// **'Changes applied to the DRAFT. Review them in the scheduler and save/publish when ready.'**
  String get appliedToDraft;

  /// No description provided for @areasTitle.
  ///
  /// In en, this message translates to:
  /// **'Areas Management'**
  String get areasTitle;

  /// No description provided for @noAreasYet.
  ///
  /// In en, this message translates to:
  /// **'No areas defined yet'**
  String get noAreasYet;

  /// No description provided for @addFirstArea.
  ///
  /// In en, this message translates to:
  /// **'Add your first reception area'**
  String get addFirstArea;

  /// No description provided for @noDescription.
  ///
  /// In en, this message translates to:
  /// **'No description'**
  String get noDescription;

  /// No description provided for @addArea.
  ///
  /// In en, this message translates to:
  /// **'Add Area'**
  String get addArea;

  /// No description provided for @editArea.
  ///
  /// In en, this message translates to:
  /// **'Edit Area'**
  String get editArea;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @iconOptional.
  ///
  /// In en, this message translates to:
  /// **'Icon (optional)'**
  String get iconOptional;

  /// No description provided for @deleteAreaTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Area'**
  String get deleteAreaTitle;

  /// No description provided for @deleteAreaConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"?'**
  String deleteAreaConfirm(String name);

  /// No description provided for @schedulingRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Scheduling Rules'**
  String get schedulingRulesTitle;

  /// No description provided for @settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved'**
  String get settingsSaved;

  /// No description provided for @sectionHoursLimits.
  ///
  /// In en, this message translates to:
  /// **'Hours & Limits'**
  String get sectionHoursLimits;

  /// No description provided for @maxWeeklyHoursDefault.
  ///
  /// In en, this message translates to:
  /// **'Maximum weekly hours (default)'**
  String get maxWeeklyHoursDefault;

  /// No description provided for @maxOvertimePerWeek.
  ///
  /// In en, this message translates to:
  /// **'Maximum overtime hours per week'**
  String get maxOvertimePerWeek;

  /// No description provided for @minRestHours.
  ///
  /// In en, this message translates to:
  /// **'Minimum rest hours between shifts'**
  String get minRestHours;

  /// No description provided for @maxConsecutiveDays.
  ///
  /// In en, this message translates to:
  /// **'Maximum consecutive working days'**
  String get maxConsecutiveDays;

  /// No description provided for @sectionPractices.
  ///
  /// In en, this message translates to:
  /// **'Allowed Scheduling Practices'**
  String get sectionPractices;

  /// No description provided for @allowOverride.
  ///
  /// In en, this message translates to:
  /// **'Allow Override'**
  String get allowOverride;

  /// No description provided for @allowOverrideDesc.
  ///
  /// In en, this message translates to:
  /// **'Admin may keep assignments that violate warnings'**
  String get allowOverrideDesc;

  /// No description provided for @allowLongShifts.
  ///
  /// In en, this message translates to:
  /// **'Allow long shifts (â‰¥ 12h)'**
  String get allowLongShifts;

  /// No description provided for @allowSplitShifts.
  ///
  /// In en, this message translates to:
  /// **'Allow split shifts'**
  String get allowSplitShifts;

  /// No description provided for @allowCustomSchedules.
  ///
  /// In en, this message translates to:
  /// **'Allow custom schedules'**
  String get allowCustomSchedules;

  /// No description provided for @allowCustomSchedulesDesc.
  ///
  /// In en, this message translates to:
  /// **'Custom start/end times beyond shift templates'**
  String get allowCustomSchedulesDesc;

  /// No description provided for @sectionGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get sectionGeneral;

  /// No description provided for @workingHoursStart.
  ///
  /// In en, this message translates to:
  /// **'Working hours start'**
  String get workingHoursStart;

  /// No description provided for @workingHoursEnd.
  ///
  /// In en, this message translates to:
  /// **'Working hours end'**
  String get workingHoursEnd;

  /// No description provided for @timezone.
  ///
  /// In en, this message translates to:
  /// **'Timezone'**
  String get timezone;

  /// No description provided for @weekStartsOn.
  ///
  /// In en, this message translates to:
  /// **'Week starts on'**
  String get weekStartsOn;

  /// No description provided for @monday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get monday;

  /// No description provided for @sunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get sunday;

  /// No description provided for @enableAttendanceTracking.
  ///
  /// In en, this message translates to:
  /// **'Enable attendance tracking'**
  String get enableAttendanceTracking;

  /// No description provided for @languageSection.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageSection;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'ط§ظ„ط¹ط±ط¨ظٹط©'**
  String get arabic;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @weeklyScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly Schedule'**
  String get weeklyScheduleTitle;

  /// No description provided for @addShift.
  ///
  /// In en, this message translates to:
  /// **'Add Shift'**
  String get addShift;

  /// No description provided for @unsavedChanges.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get unsavedChanges;

  /// No description provided for @employee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get employee;

  /// No description provided for @copyDayTooltip.
  ///
  /// In en, this message translates to:
  /// **'Copy this day to another'**
  String get copyDayTooltip;

  /// No description provided for @longShift.
  ///
  /// In en, this message translates to:
  /// **'Long shift'**
  String get longShift;

  /// No description provided for @splitShift.
  ///
  /// In en, this message translates to:
  /// **'Split Shift'**
  String get splitShift;

  /// No description provided for @draftGeneratedValid.
  ///
  /// In en, this message translates to:
  /// **'Draft generated — validated with no conflicts'**
  String get draftGeneratedValid;

  /// No description provided for @draftGeneratedReview.
  ///
  /// In en, this message translates to:
  /// **'Draft generated — review the report for unmet requirements'**
  String get draftGeneratedReview;

  /// No description provided for @concurrentModification.
  ///
  /// In en, this message translates to:
  /// **'Another admin changed this schedule. Reload the week to get their changes.'**
  String get concurrentModification;

  /// No description provided for @generate.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get generate;

  /// No description provided for @copyPrevWeek.
  ///
  /// In en, this message translates to:
  /// **'Copy Prev Week'**
  String get copyPrevWeek;

  /// No description provided for @bulkAssign.
  ///
  /// In en, this message translates to:
  /// **'Bulk Assign'**
  String get bulkAssign;

  /// No description provided for @saveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save Draft'**
  String get saveDraft;

  /// No description provided for @draftSaved.
  ///
  /// In en, this message translates to:
  /// **'Draft saved'**
  String get draftSaved;

  /// No description provided for @validate.
  ///
  /// In en, this message translates to:
  /// **'Validate'**
  String get validate;

  /// No description provided for @noConflictsFound.
  ///
  /// In en, this message translates to:
  /// **'No conflicts found'**
  String get noConflictsFound;

  /// No description provided for @conflictCount.
  ///
  /// In en, this message translates to:
  /// **'{count} conflict(s) detected'**
  String conflictCount(String count);

  /// No description provided for @unpublish.
  ///
  /// In en, this message translates to:
  /// **'Unpublish'**
  String get unpublish;

  /// No description provided for @publish.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get publish;

  /// No description provided for @newVersion.
  ///
  /// In en, this message translates to:
  /// **'New Version'**
  String get newVersion;

  /// No description provided for @templates.
  ///
  /// In en, this message translates to:
  /// **'Templates'**
  String get templates;

  /// No description provided for @splitTheShiftAt.
  ///
  /// In en, this message translates to:
  /// **'Split the shift at:'**
  String get splitTheShiftAt;

  /// No description provided for @splitTime.
  ///
  /// In en, this message translates to:
  /// **'Split Time'**
  String get splitTime;

  /// No description provided for @split.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get split;

  /// No description provided for @copyDay.
  ///
  /// In en, this message translates to:
  /// **'Copy Day'**
  String get copyDay;

  /// No description provided for @copyAllShiftsFrom.
  ///
  /// In en, this message translates to:
  /// **'Copy all shifts from this day to:'**
  String get copyAllShiftsFrom;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @statusDraft.
  ///
  /// In en, this message translates to:
  /// **'DRAFT'**
  String get statusDraft;

  /// No description provided for @statusPublished.
  ///
  /// In en, this message translates to:
  /// **'PUBLISHED'**
  String get statusPublished;

  /// No description provided for @statusArchived.
  ///
  /// In en, this message translates to:
  /// **'ARCHIVED'**
  String get statusArchived;

  /// No description provided for @statusOverridden.
  ///
  /// In en, this message translates to:
  /// **'OVERRIDDEN'**
  String get statusOverridden;

  /// No description provided for @nightShift.
  ///
  /// In en, this message translates to:
  /// **'Night shift'**
  String get nightShift;

  /// No description provided for @morningShift.
  ///
  /// In en, this message translates to:
  /// **'Morning shift'**
  String get morningShift;

  /// No description provided for @eveningShift.
  ///
  /// In en, this message translates to:
  /// **'Evening shift'**
  String get eveningShift;

  /// No description provided for @lateShift.
  ///
  /// In en, this message translates to:
  /// **'Late shift'**
  String get lateShift;

  /// No description provided for @noPublishedWeekYet.
  ///
  /// In en, this message translates to:
  /// **'No published schedule for this week yet.'**
  String get noPublishedWeekYet;

  /// No description provided for @noShiftsWeek.
  ///
  /// In en, this message translates to:
  /// **'No shifts assigned this week.'**
  String get noShiftsWeek;

  /// No description provided for @colShift.
  ///
  /// In en, this message translates to:
  /// **'Shift'**
  String get colShift;

  /// No description provided for @colDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get colDate;

  /// No description provided for @dayMon.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get dayMon;

  /// No description provided for @dayTue.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get dayTue;

  /// No description provided for @dayWed.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get dayWed;

  /// No description provided for @dayThu.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get dayThu;

  /// No description provided for @dayFri.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get dayFri;

  /// No description provided for @daySat.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get daySat;

  /// No description provided for @daySun.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get daySun;

  /// No description provided for @dayShortMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get dayShortMon;

  /// No description provided for @dayShortTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get dayShortTue;

  /// No description provided for @dayShortWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get dayShortWed;

  /// No description provided for @dayShortThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get dayShortThu;

  /// No description provided for @dayShortFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get dayShortFri;

  /// No description provided for @dayShortSat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get dayShortSat;

  /// No description provided for @dayShortSun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get dayShortSun;

  /// No description provided for @leaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave & Day Off'**
  String get leaveTitle;

  /// No description provided for @newRequest.
  ///
  /// In en, this message translates to:
  /// **'New Request'**
  String get newRequest;

  /// No description provided for @requestDayOff.
  ///
  /// In en, this message translates to:
  /// **'Request a Day Off'**
  String get requestDayOff;

  /// No description provided for @noRequestsYet.
  ///
  /// In en, this message translates to:
  /// **'No requests yet.'**
  String get noRequestsYet;

  /// No description provided for @vacation.
  ///
  /// In en, this message translates to:
  /// **'Vacation'**
  String get vacation;

  /// No description provided for @sickLeave.
  ///
  /// In en, this message translates to:
  /// **'Sick leave'**
  String get sickLeave;

  /// No description provided for @personal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get personal;

  /// No description provided for @leaveTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leaveTypeOther;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'pending'**
  String get statusPending;

  /// No description provided for @statusApproved.
  ///
  /// In en, this message translates to:
  /// **'approved'**
  String get statusApproved;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'rejected'**
  String get statusRejected;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'cancelled'**
  String get statusCancelled;

  /// No description provided for @requestDayOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Request a Day Off'**
  String get requestDayOffTitle;

  /// No description provided for @requestLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Request Leave'**
  String get requestLeaveTitle;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @dayOffNote.
  ///
  /// In en, this message translates to:
  /// **'Your requested day will be marked as unavailable until the admin approves.'**
  String get dayOffNote;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get day;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get to;

  /// No description provided for @notesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get notesOptional;

  /// No description provided for @leaveRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave Requests'**
  String get leaveRequestsTitle;

  /// No description provided for @noLeaveRequests.
  ///
  /// In en, this message translates to:
  /// **'No leave requests.'**
  String get noLeaveRequests;

  /// No description provided for @employeeIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Employee {id}'**
  String employeeIdLabel(String id);

  /// No description provided for @noNotes.
  ///
  /// In en, this message translates to:
  /// **'No notes'**
  String get noNotes;

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @leaveApprovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave approved'**
  String get leaveApprovedTitle;

  /// No description provided for @leaveRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave rejected'**
  String get leaveRejectedTitle;

  /// No description provided for @leaveApprovedBody.
  ///
  /// In en, this message translates to:
  /// **'Your {type} request starting {date} was approved.'**
  String leaveApprovedBody(String type, String date);

  /// No description provided for @leaveRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'Your {type} request starting {date} was rejected.'**
  String leaveRejectedBody(String type, String date);

  /// No description provided for @requestSwap.
  ///
  /// In en, this message translates to:
  /// **'Request Swap'**
  String get requestSwap;

  /// No description provided for @noUpcomingShiftsSwap.
  ///
  /// In en, this message translates to:
  /// **'You have no upcoming shifts to swap.'**
  String get noUpcomingShiftsSwap;

  /// No description provided for @noSwapRequestsYet.
  ///
  /// In en, this message translates to:
  /// **'No swap requests yet.'**
  String get noSwapRequestsYet;

  /// No description provided for @shiftOn.
  ///
  /// In en, this message translates to:
  /// **'Shift on {datetime}'**
  String shiftOn(String datetime);

  /// No description provided for @requestedOn.
  ///
  /// In en, this message translates to:
  /// **'Requested {date}'**
  String requestedOn(String date);

  /// No description provided for @requestShiftSwap.
  ///
  /// In en, this message translates to:
  /// **'Request Shift Swap'**
  String get requestShiftSwap;

  /// No description provided for @selectYourShift.
  ///
  /// In en, this message translates to:
  /// **'Select your shift:'**
  String get selectYourShift;

  /// No description provided for @reasonColleague.
  ///
  /// In en, this message translates to:
  /// **'Reason / preferred colleague (optional)'**
  String get reasonColleague;

  /// No description provided for @swapApprovalNote.
  ///
  /// In en, this message translates to:
  /// **'The swap takes effect only after admin approval.'**
  String get swapApprovalNote;

  /// No description provided for @swapRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Swap Requests'**
  String get swapRequestsTitle;

  /// No description provided for @noSwapRequests.
  ///
  /// In en, this message translates to:
  /// **'No swap requests.'**
  String get noSwapRequests;

  /// No description provided for @employeeShiftLabel.
  ///
  /// In en, this message translates to:
  /// **'Employee {id} • shift {datetime}'**
  String employeeShiftLabel(String id, String datetime);

  /// No description provided for @swapApprovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Swap approved'**
  String get swapApprovedTitle;

  /// No description provided for @swapRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Swap rejected'**
  String get swapRejectedTitle;

  /// No description provided for @swapApprovedBody.
  ///
  /// In en, this message translates to:
  /// **'Your shift swap for {date} was approved.'**
  String swapApprovedBody(String date);

  /// No description provided for @swapRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'Your swap request for {date} was rejected.'**
  String swapRejectedBody(String date);

  /// No description provided for @myAvailabilityTitle.
  ///
  /// In en, this message translates to:
  /// **'My Availability'**
  String get myAvailabilityTitle;

  /// No description provided for @addLabel.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addLabel;

  /// No description provided for @noAvailabilityEntries.
  ///
  /// In en, this message translates to:
  /// **'No availability entries. Add when you are unavailable or available.'**
  String get noAvailabilityEntries;

  /// No description provided for @available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get available;

  /// No description provided for @unavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get unavailable;

  /// No description provided for @recurringLabel.
  ///
  /// In en, this message translates to:
  /// **'(recurring)'**
  String get recurringLabel;

  /// No description provided for @setAvailabilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Set Availability'**
  String get setAvailabilityTitle;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @repeatWeeklyOn.
  ///
  /// In en, this message translates to:
  /// **'Repeat weekly on:'**
  String get repeatWeeklyOn;

  /// No description provided for @myAttendanceTitle.
  ///
  /// In en, this message translates to:
  /// **'My Attendance'**
  String get myAttendanceTitle;

  /// No description provided for @workingSince.
  ///
  /// In en, this message translates to:
  /// **'Working since {time}'**
  String workingSince(String time);

  /// No description provided for @lateMinutesLabel.
  ///
  /// In en, this message translates to:
  /// **'({minutes}m late)'**
  String lateMinutesLabel(String minutes);

  /// No description provided for @plannedEnd.
  ///
  /// In en, this message translates to:
  /// **'Planned end {time}'**
  String plannedEnd(String time);

  /// No description provided for @checkOut.
  ///
  /// In en, this message translates to:
  /// **'Check Out'**
  String get checkOut;

  /// No description provided for @noAttendanceRecords.
  ///
  /// In en, this message translates to:
  /// **'No attendance records.\nRecords are generated automatically from published schedules.'**
  String get noAttendanceRecords;

  /// No description provided for @lateChip.
  ///
  /// In en, this message translates to:
  /// **'Late {minutes}m'**
  String lateChip(String minutes);

  /// No description provided for @earlyLeaveChip.
  ///
  /// In en, this message translates to:
  /// **'Early leave {minutes}m'**
  String earlyLeaveChip(String minutes);

  /// No description provided for @overtimeChip.
  ///
  /// In en, this message translates to:
  /// **'Overtime +{minutes}m'**
  String overtimeChip(String minutes);

  /// No description provided for @checkIn.
  ///
  /// In en, this message translates to:
  /// **'Check In'**
  String get checkIn;

  /// No description provided for @planned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get planned;

  /// No description provided for @actual.
  ///
  /// In en, this message translates to:
  /// **'Actual'**
  String get actual;

  /// No description provided for @noteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note: {notes}'**
  String noteLabel(String notes);

  /// No description provided for @statusPresent.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get statusPresent;

  /// No description provided for @statusLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get statusLate;

  /// No description provided for @statusEarlyLeave.
  ///
  /// In en, this message translates to:
  /// **'Early Leave'**
  String get statusEarlyLeave;

  /// No description provided for @statusAbsent.
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get statusAbsent;

  /// No description provided for @statusScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get statusScheduled;

  /// No description provided for @summaryEarly.
  ///
  /// In en, this message translates to:
  /// **'Early'**
  String get summaryEarly;

  /// No description provided for @attendanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendanceTitle;

  /// No description provided for @syncFromSchedule.
  ///
  /// In en, this message translates to:
  /// **'Sync from published schedule'**
  String get syncFromSchedule;

  /// No description provided for @noRecordsWeek.
  ///
  /// In en, this message translates to:
  /// **'No attendance records this week.'**
  String get noRecordsWeek;

  /// No description provided for @colPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get colPlanned;

  /// No description provided for @colActual.
  ///
  /// In en, this message translates to:
  /// **'Actual'**
  String get colActual;

  /// No description provided for @colEarly.
  ///
  /// In en, this message translates to:
  /// **'Early'**
  String get colEarly;

  /// No description provided for @markAbsent.
  ///
  /// In en, this message translates to:
  /// **'Mark absent'**
  String get markAbsent;

  /// No description provided for @addNote.
  ///
  /// In en, this message translates to:
  /// **'Add Note'**
  String get addNote;

  /// No description provided for @markedAbsentNote.
  ///
  /// In en, this message translates to:
  /// **'Marked absent by admin'**
  String get markedAbsentNote;

  /// No description provided for @noNotificationsYet.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet.'**
  String get noNotificationsYet;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @noConflictsDetected.
  ///
  /// In en, this message translates to:
  /// **'No conflicts detected'**
  String get noConflictsDetected;

  /// No description provided for @conflictsDetected.
  ///
  /// In en, this message translates to:
  /// **'Conflicts Detected'**
  String get conflictsDetected;

  /// No description provided for @overridden.
  ///
  /// In en, this message translates to:
  /// **'Overridden'**
  String get overridden;

  /// No description provided for @employeeColon.
  ///
  /// In en, this message translates to:
  /// **'Employee: {name}'**
  String employeeColon(String name);

  /// No description provided for @areaColon.
  ///
  /// In en, this message translates to:
  /// **'Area: {name}'**
  String areaColon(String name);

  /// No description provided for @draftGeneratedTitle.
  ///
  /// In en, this message translates to:
  /// **'Draft Generated — DRAFT only'**
  String get draftGeneratedTitle;

  /// No description provided for @couldNotSatisfy.
  ///
  /// In en, this message translates to:
  /// **'Could not be satisfied'**
  String get couldNotSatisfy;

  /// No description provided for @noBlockingIssues.
  ///
  /// In en, this message translates to:
  /// **'No blocking issues; review warnings below.'**
  String get noBlockingIssues;

  /// No description provided for @missingCount.
  ///
  /// In en, this message translates to:
  /// **'missing {count}'**
  String missingCount(String count);

  /// No description provided for @warnings.
  ///
  /// In en, this message translates to:
  /// **'Warnings'**
  String get warnings;

  /// No description provided for @perEmployeeStats.
  ///
  /// In en, this message translates to:
  /// **'Per-employee statistics'**
  String get perEmployeeStats;

  /// No description provided for @colShifts.
  ///
  /// In en, this message translates to:
  /// **'Shifts'**
  String get colShifts;

  /// No description provided for @reviewDraft.
  ///
  /// In en, this message translates to:
  /// **'Review Draft'**
  String get reviewDraft;

  /// No description provided for @missingLabel.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get missingLabel;

  /// No description provided for @extraLabel.
  ///
  /// In en, this message translates to:
  /// **'Extra'**
  String get extraLabel;

  /// No description provided for @bulkAssignTitle.
  ///
  /// In en, this message translates to:
  /// **'Bulk Assign Employees'**
  String get bulkAssignTitle;

  /// No description provided for @selectEmployees.
  ///
  /// In en, this message translates to:
  /// **'Select Employees:'**
  String get selectEmployees;

  /// No description provided for @assign.
  ///
  /// In en, this message translates to:
  /// **'Assign'**
  String get assign;

  /// No description provided for @scheduleTemplate.
  ///
  /// In en, this message translates to:
  /// **'Schedule Template'**
  String get scheduleTemplate;

  /// No description provided for @saveTemplate.
  ///
  /// In en, this message translates to:
  /// **'Save Template'**
  String get saveTemplate;

  /// No description provided for @applyTemplate.
  ///
  /// In en, this message translates to:
  /// **'Apply Template'**
  String get applyTemplate;

  /// No description provided for @applyTemplateQuestion.
  ///
  /// In en, this message translates to:
  /// **'Apply the currently saved template to this week? (Coming from saved templates)'**
  String get applyTemplateQuestion;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @editShift.
  ///
  /// In en, this message translates to:
  /// **'Edit Shift'**
  String get editShift;

  /// No description provided for @inactiveArea.
  ///
  /// In en, this message translates to:
  /// **'(inactive)'**
  String get inactiveArea;

  /// No description provided for @overnightNote.
  ///
  /// In en, this message translates to:
  /// **'If End Time is before Start Time, the shift is treated as overnight (next day).'**
  String get overnightNote;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @currentArea.
  ///
  /// In en, this message translates to:
  /// **'Current area'**
  String get currentArea;

  /// No description provided for @timeRemaining.
  ///
  /// In en, this message translates to:
  /// **'Time remaining: {time}'**
  String timeRemaining(String time);

  /// No description provided for @noPublishedShiftNow.
  ///
  /// In en, this message translates to:
  /// **'No published shift right now.'**
  String get noPublishedShiftNow;

  /// No description provided for @notWorkingNow.
  ///
  /// In en, this message translates to:
  /// **'Not working at this moment.'**
  String get notWorkingNow;

  /// No description provided for @noUpcomingPublishedShifts.
  ///
  /// In en, this message translates to:
  /// **'No upcoming published shifts'**
  String get noUpcomingPublishedShifts;

  /// No description provided for @scheduleWillAppear.
  ///
  /// In en, this message translates to:
  /// **'Your schedule will appear here once admin publishes it.'**
  String get scheduleWillAppear;

  /// No description provided for @nextShiftLabel.
  ///
  /// In en, this message translates to:
  /// **'Next: {day} • {time}'**
  String nextShiftLabel(String day, String time);

  /// No description provided for @workingNow.
  ///
  /// In en, this message translates to:
  /// **'Working now'**
  String get workingNow;

  /// No description provided for @notStartedYet.
  ///
  /// In en, this message translates to:
  /// **'Not started yet'**
  String get notStartedYet;

  /// No description provided for @finishedForToday.
  ///
  /// In en, this message translates to:
  /// **'Finished for today'**
  String get finishedForToday;

  /// No description provided for @dayOff.
  ///
  /// In en, this message translates to:
  /// **'Day off'**
  String get dayOff;

  /// No description provided for @noUpcomingShifts.
  ///
  /// In en, this message translates to:
  /// **'No upcoming shifts'**
  String get noUpcomingShifts;

  /// No description provided for @hoursShort.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String hoursShort(String hours);

  /// No description provided for @accountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountSection;

  /// No description provided for @generateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create login account'**
  String get generateAccount;

  /// No description provided for @generateAccountDesc.
  ///
  /// In en, this message translates to:
  /// **'They will sign in to the app with this email and password.'**
  String get generateAccountDesc;

  /// No description provided for @temporaryPassword.
  ///
  /// In en, this message translates to:
  /// **'Temporary password'**
  String get temporaryPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @generatePassword.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get generatePassword;

  /// No description provided for @passwordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordMismatch;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters'**
  String get passwordMinLength;

  /// No description provided for @passwordNeverStored.
  ///
  /// In en, this message translates to:
  /// **'We don\'t keep the password anywhere you can see it. Give it to the employee now; they can change it later.'**
  String get passwordNeverStored;

  /// No description provided for @colAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get colAccount;

  /// No description provided for @colShiftsWeek.
  ///
  /// In en, this message translates to:
  /// **'Shifts'**
  String get colShiftsWeek;

  /// No description provided for @accountLinked.
  ///
  /// In en, this message translates to:
  /// **'Linked'**
  String get accountLinked;

  /// No description provided for @accountNotLinked.
  ///
  /// In en, this message translates to:
  /// **'No login'**
  String get accountNotLinked;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get viewDetails;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPassword;

  /// No description provided for @resetPasswordSent.
  ///
  /// In en, this message translates to:
  /// **'Password reset email sent to {email}'**
  String resetPasswordSent(String email);

  /// No description provided for @deleteEmployeeTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete employee?'**
  String get deleteEmployeeTitle;

  /// No description provided for @deleteEmployeeBody.
  ///
  /// In en, this message translates to:
  /// **'{name} will be removed permanently, including their login profile. Consider deactivating instead to keep history.'**
  String deleteEmployeeBody(String name);

  /// No description provided for @employeeSaved.
  ///
  /// In en, this message translates to:
  /// **'Employee saved'**
  String get employeeSaved;

  /// No description provided for @accountCreatedFor.
  ///
  /// In en, this message translates to:
  /// **'Login account created for {email}'**
  String accountCreatedFor(String email);

  /// No description provided for @accountReused.
  ///
  /// In en, this message translates to:
  /// **'Existing account linked for {email}'**
  String accountReused(String email);

  /// No description provided for @authErrEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'This email already has an account.'**
  String get authErrEmailInUse;

  /// No description provided for @authErrWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password is too weak.'**
  String get authErrWeakPassword;

  /// No description provided for @accountUnknownError.
  ///
  /// In en, this message translates to:
  /// **'Could not create the login account. Please try again.'**
  String get accountUnknownError;

  /// No description provided for @shiftsThisWeek.
  ///
  /// In en, this message translates to:
  /// **'{count} this week'**
  String shiftsThisWeek(String count);

  /// No description provided for @everyDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get everyDay;

  /// No description provided for @roleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get roleLabel;

  /// No description provided for @roleEmployee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get roleEmployee;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @roleAdminHint.
  ///
  /// In en, this message translates to:
  /// **'Admin: everything. Supervisor: builds and publishes schedules, decides requests and attendance, but cannot change areas, shifts, staffing, employees or settings. Employee: sees their own schedule.'**
  String get roleAdminHint;

  /// No description provided for @roleNeedsAccount.
  ///
  /// In en, this message translates to:
  /// **'Link a login account to assign a role.'**
  String get roleNeedsAccount;

  /// No description provided for @builderTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart Schedule Builder'**
  String get builderTitle;

  /// No description provided for @smartBuilderNav.
  ///
  /// In en, this message translates to:
  /// **'Builder'**
  String get smartBuilderNav;

  /// No description provided for @employeePool.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get employeePool;

  /// No description provided for @autoFill.
  ///
  /// In en, this message translates to:
  /// **'Auto Fill'**
  String get autoFill;

  /// No description provided for @autoFillDone.
  ///
  /// In en, this message translates to:
  /// **'Auto Fill created a DRAFT — review it before publishing.'**
  String get autoFillDone;

  /// No description provided for @suggestEmployees.
  ///
  /// In en, this message translates to:
  /// **'Suggested employees for this slot'**
  String get suggestEmployees;

  /// No description provided for @noSuggestions.
  ///
  /// In en, this message translates to:
  /// **'No eligible employees for this slot.'**
  String get noSuggestions;

  /// No description provided for @chooseTemplate.
  ///
  /// In en, this message translates to:
  /// **'Choose a saved template'**
  String get chooseTemplate;

  /// No description provided for @noSavedTemplates.
  ///
  /// In en, this message translates to:
  /// **'No saved templates yet. Save one from the menu.'**
  String get noSavedTemplates;

  /// No description provided for @requiredAssignedLabel.
  ///
  /// In en, this message translates to:
  /// **'Req {required} / Asg {assigned}'**
  String requiredAssignedLabel(String required, String assigned);

  /// No description provided for @templateSaved.
  ///
  /// In en, this message translates to:
  /// **'Template saved'**
  String get templateSaved;

  /// No description provided for @filterAllStatuses.
  ///
  /// In en, this message translates to:
  /// **'All statuses'**
  String get filterAllStatuses;

  /// No description provided for @filterByArea.
  ///
  /// In en, this message translates to:
  /// **'All areas'**
  String get filterByArea;

  /// No description provided for @employeeDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Employee Details'**
  String get employeeDetailsTitle;

  /// No description provided for @sectionProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get sectionProfile;

  /// No description provided for @sectionPermissions.
  ///
  /// In en, this message translates to:
  /// **'Work Permissions'**
  String get sectionPermissions;

  /// No description provided for @sectionStats.
  ///
  /// In en, this message translates to:
  /// **'Schedule Statistics'**
  String get sectionStats;

  /// No description provided for @allowedLabel.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get allowedLabel;

  /// No description provided for @notAllowedLabel.
  ///
  /// In en, this message translates to:
  /// **'Not Allowed'**
  String get notAllowedLabel;

  /// No description provided for @hoursThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Hours this week'**
  String get hoursThisWeek;

  /// No description provided for @hoursThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Hours this month'**
  String get hoursThisMonth;

  /// No description provided for @totalShifts.
  ///
  /// In en, this message translates to:
  /// **'Total shifts'**
  String get totalShifts;

  /// No description provided for @nightShiftsCount.
  ///
  /// In en, this message translates to:
  /// **'Night shifts'**
  String get nightShiftsCount;

  /// No description provided for @weekendShiftsCount.
  ///
  /// In en, this message translates to:
  /// **'Weekend shifts'**
  String get weekendShiftsCount;

  /// No description provided for @upcomingShifts.
  ///
  /// In en, this message translates to:
  /// **'Upcoming shifts'**
  String get upcomingShifts;

  /// No description provided for @accountStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Account status'**
  String get accountStatusLabel;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get myProfile;

  /// No description provided for @sectionAccountInfo.
  ///
  /// In en, this message translates to:
  /// **'Account Information'**
  String get sectionAccountInfo;

  /// No description provided for @permissionsNote.
  ///
  /// In en, this message translates to:
  /// **'Work permissions are managed by the administrator.'**
  String get permissionsNote;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @areaNotAllowedSuffix.
  ///
  /// In en, this message translates to:
  /// **'not allowed for this employee'**
  String get areaNotAllowedSuffix;

  /// No description provided for @areaNotAllowedWarning.
  ///
  /// In en, this message translates to:
  /// **'{name} is not in this employee\'s allowed areas. The conflict detector will flag it and you can override explicitly.'**
  String areaNotAllowedWarning(String name);

  /// No description provided for @leaveRequested.
  ///
  /// In en, this message translates to:
  /// **'Leave requested'**
  String get leaveRequested;

  /// No description provided for @alreadyAssigned.
  ///
  /// In en, this message translates to:
  /// **'Already assigned to {shift} — {area}'**
  String alreadyAssigned(String shift, String area);

  /// No description provided for @selectEmployee.
  ///
  /// In en, this message translates to:
  /// **'Select employee...'**
  String get selectEmployee;

  /// No description provided for @removeEmployee.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeEmployee;

  /// No description provided for @suitableEmployees.
  ///
  /// In en, this message translates to:
  /// **'Suitable employees'**
  String get suitableEmployees;

  /// No description provided for @unsuitableEmployees.
  ///
  /// In en, this message translates to:
  /// **'Unsuitable employees'**
  String get unsuitableEmployees;

  /// No description provided for @reasonOverloaded.
  ///
  /// In en, this message translates to:
  /// **'Overloaded'**
  String get reasonOverloaded;

  /// No description provided for @reasonNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Not allowed in area'**
  String get reasonNotAllowed;

  /// No description provided for @reasonConflict.
  ///
  /// In en, this message translates to:
  /// **'Shift conflict'**
  String get reasonConflict;

  /// No description provided for @reasonLeave.
  ///
  /// In en, this message translates to:
  /// **'On leave'**
  String get reasonLeave;

  /// No description provided for @reasonUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get reasonUnavailable;

  /// No description provided for @weeklyHours.
  ///
  /// In en, this message translates to:
  /// **'Weekly hours'**
  String get weeklyHours;

  /// No description provided for @allowedInArea.
  ///
  /// In en, this message translates to:
  /// **'Allowed in area'**
  String get allowedInArea;

  /// No description provided for @notAllowedInArea.
  ///
  /// In en, this message translates to:
  /// **'Not allowed in area'**
  String get notAllowedInArea;

  /// No description provided for @availabilityStatus.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get availabilityStatus;

  /// No description provided for @leaveStatus.
  ///
  /// In en, this message translates to:
  /// **'Leave status'**
  String get leaveStatus;

  /// No description provided for @preferredAreas.
  ///
  /// In en, this message translates to:
  /// **'Preferred areas (priority order)'**
  String get preferredAreas;

  /// No description provided for @preferredAreasHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder. The scheduler assigns the highest listed area first when the employee is eligible and the slot would not leave another area understaffed.'**
  String get preferredAreasHint;

  /// No description provided for @preferredAreasEmpty.
  ///
  /// In en, this message translates to:
  /// **'No preference order yet — the scheduler treats all allowed areas equally.'**
  String get preferredAreasEmpty;

  /// No description provided for @addPreferredArea.
  ///
  /// In en, this message translates to:
  /// **'Add area to preference list'**
  String get addPreferredArea;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @cannotRemoveOwnAdminRole.
  ///
  /// In en, this message translates to:
  /// **'You cannot remove your own admin role.'**
  String get cannotRemoveOwnAdminRole;

  /// No description provided for @firebaseOfflineBanner.
  ///
  /// In en, this message translates to:
  /// **'Not connected to the server. Running offline.'**
  String get firebaseOfflineBanner;

  /// No description provided for @navHelp.
  ///
  /// In en, this message translates to:
  /// **'Help & guide'**
  String get navHelp;

  /// No description provided for @groupOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get groupOverview;

  /// No description provided for @groupScheduling.
  ///
  /// In en, this message translates to:
  /// **'Scheduling'**
  String get groupScheduling;

  /// No description provided for @groupTeam.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get groupTeam;

  /// No description provided for @groupRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get groupRequests;

  /// No description provided for @groupSetup.
  ///
  /// In en, this message translates to:
  /// **'Setup'**
  String get groupSetup;

  /// No description provided for @groupMySchedule.
  ///
  /// In en, this message translates to:
  /// **'My work'**
  String get groupMySchedule;

  /// No description provided for @groupMyRequests.
  ///
  /// In en, this message translates to:
  /// **'My requests'**
  String get groupMyRequests;

  /// No description provided for @groupMyAccount.
  ///
  /// In en, this message translates to:
  /// **'My account'**
  String get groupMyAccount;

  /// No description provided for @boardTabDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get boardTabDay;

  /// No description provided for @boardTabWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get boardTabWeek;

  /// No description provided for @boardThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get boardThisWeek;

  /// No description provided for @boardAddPerson.
  ///
  /// In en, this message translates to:
  /// **'Add person'**
  String get boardAddPerson;

  /// No description provided for @boardNobodyYet.
  ///
  /// In en, this message translates to:
  /// **'Nobody is scheduled in this area on this day.'**
  String get boardNobodyYet;

  /// No description provided for @boardCoverageNone.
  ///
  /// In en, this message translates to:
  /// **'No staffing need'**
  String get boardCoverageNone;

  /// No description provided for @boardCoverageOk.
  ///
  /// In en, this message translates to:
  /// **'Covered'**
  String get boardCoverageOk;

  /// No description provided for @boardCoverageMissing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Needs 1 more} other{Needs {count} more}}'**
  String boardCoverageMissing(int count);

  /// No description provided for @boardCoverageExtra.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 extra} other{{count} extra}}'**
  String boardCoverageExtra(int count);

  /// No description provided for @boardMoreActions.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get boardMoreActions;

  /// No description provided for @boardAreaView.
  ///
  /// In en, this message translates to:
  /// **'Area & shift view'**
  String get boardAreaView;

  /// No description provided for @boardSetupMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish the setup first'**
  String get boardSetupMissingTitle;

  /// No description provided for @boardSetupMissingBody.
  ///
  /// In en, this message translates to:
  /// **'A schedule needs areas, shift templates, staffing needs and employees.'**
  String get boardSetupMissingBody;

  /// No description provided for @boardSetupAction.
  ///
  /// In en, this message translates to:
  /// **'Open the checklist'**
  String get boardSetupAction;

  /// No description provided for @boardEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'This week is empty'**
  String get boardEmptyTitle;

  /// No description provided for @boardEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Press \"Auto-generate\" and the system fills the week from your staffing needs.'**
  String get boardEmptyBody;

  /// No description provided for @boardIssuesTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 alert to review} other{{count} alerts to review}}'**
  String boardIssuesTitle(int count);

  /// No description provided for @boardIssuesBody.
  ///
  /// In en, this message translates to:
  /// **'Open the alerts list below and fix the red ones first, then save.'**
  String get boardIssuesBody;

  /// No description provided for @boardReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Looks good'**
  String get boardReadyTitle;

  /// No description provided for @boardReadyBody.
  ///
  /// In en, this message translates to:
  /// **'No alerts. Save the draft, then publish it so employees can see it.'**
  String get boardReadyBody;

  /// No description provided for @boardPublishedTitle.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get boardPublishedTitle;

  /// No description provided for @boardPublishedBody.
  ///
  /// In en, this message translates to:
  /// **'Employees can see this week. Unpublish to edit freely.'**
  String get boardPublishedBody;

  /// No description provided for @boardWeekHint.
  ///
  /// In en, this message translates to:
  /// **'Tap any cell to open that day.'**
  String get boardWeekHint;

  /// No description provided for @boardShiftDeleted.
  ///
  /// In en, this message translates to:
  /// **'Shift deleted'**
  String get boardShiftDeleted;

  /// No description provided for @boardUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get boardUndo;

  /// No description provided for @boardHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String boardHours(String hours);

  /// No description provided for @boardDayEmpty.
  ///
  /// In en, this message translates to:
  /// **'empty'**
  String get boardDayEmpty;

  /// No description provided for @boardDayOk.
  ///
  /// In en, this message translates to:
  /// **'covered'**
  String get boardDayOk;

  /// No description provided for @boardDayShort.
  ///
  /// In en, this message translates to:
  /// **'short of staff'**
  String get boardDayShort;

  /// No description provided for @boardDayIssues.
  ///
  /// In en, this message translates to:
  /// **'has alerts'**
  String get boardDayIssues;

  /// No description provided for @boardGenerateConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace the current draft?'**
  String get boardGenerateConfirmTitle;

  /// No description provided for @boardGenerateConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Auto-generate rebuilds this week. Nothing is saved until you press Save.'**
  String get boardGenerateConfirmBody;

  /// No description provided for @boardUnsavedBar.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes'**
  String get boardUnsavedBar;

  /// No description provided for @boardAlertsSection.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get boardAlertsSection;

  /// No description provided for @boardNoShiftDay.
  ///
  /// In en, this message translates to:
  /// **'No shifts on this day yet.'**
  String get boardNoShiftDay;

  /// No description provided for @checklistTitle.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get checklistTitle;

  /// No description provided for @checklistSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Do these steps in order. The highlighted one is next.'**
  String get checklistSubtitle;

  /// No description provided for @checklistProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String checklistProgress(int done, int total);

  /// No description provided for @ckAreas.
  ///
  /// In en, this message translates to:
  /// **'Add reception areas'**
  String get ckAreas;

  /// No description provided for @ckAreasHint.
  ///
  /// In en, this message translates to:
  /// **'Where people work, e.g. the Emergency window.'**
  String get ckAreasHint;

  /// No description provided for @ckShifts.
  ///
  /// In en, this message translates to:
  /// **'Define shift templates'**
  String get ckShifts;

  /// No description provided for @ckShiftsHint.
  ///
  /// In en, this message translates to:
  /// **'Work blocks like Morning 08:00–16:00.'**
  String get ckShiftsHint;

  /// No description provided for @ckStaffing.
  ///
  /// In en, this message translates to:
  /// **'Set staffing needs'**
  String get ckStaffing;

  /// No description provided for @ckStaffingHint.
  ///
  /// In en, this message translates to:
  /// **'How many people each area needs, per shift and day.'**
  String get ckStaffingHint;

  /// No description provided for @ckEmployees.
  ///
  /// In en, this message translates to:
  /// **'Add employees'**
  String get ckEmployees;

  /// No description provided for @ckEmployeesHint.
  ///
  /// In en, this message translates to:
  /// **'Everyone who will be scheduled; each gets a login.'**
  String get ckEmployeesHint;

  /// No description provided for @ckGenerate.
  ///
  /// In en, this message translates to:
  /// **'Build this week\'s schedule'**
  String get ckGenerate;

  /// No description provided for @ckGenerateHint.
  ///
  /// In en, this message translates to:
  /// **'Press Smart build, preview, then apply.'**
  String get ckGenerateHint;

  /// No description provided for @ckPublish.
  ///
  /// In en, this message translates to:
  /// **'Publish the schedule'**
  String get ckPublish;

  /// No description provided for @ckPublishHint.
  ///
  /// In en, this message translates to:
  /// **'So employees can see their shifts.'**
  String get ckPublishHint;

  /// No description provided for @ckOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get ckOpen;

  /// No description provided for @attnTitle.
  ///
  /// In en, this message translates to:
  /// **'Needs your attention'**
  String get attnTitle;

  /// No description provided for @attnAllGood.
  ///
  /// In en, this message translates to:
  /// **'Nothing needs your attention right now.'**
  String get attnAllGood;

  /// No description provided for @attnReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get attnReview;

  /// No description provided for @attnPendingLeaves.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 leave request is waiting} other{{count} leave requests are waiting}}'**
  String attnPendingLeaves(int count);

  /// No description provided for @attnPendingSwaps.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 swap request is waiting} other{{count} swap requests are waiting}}'**
  String attnPendingSwaps(int count);

  /// No description provided for @attnScheduleErrors.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 error in this week\'s schedule} other{{count} errors in this week\'s schedule}}'**
  String attnScheduleErrors(int count);

  /// No description provided for @attnShortToday.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 area is short of staff today} other{{count} areas are short of staff today}}'**
  String attnShortToday(int count);

  /// No description provided for @moreNumbers.
  ///
  /// In en, this message translates to:
  /// **'More numbers'**
  String get moreNumbers;

  /// No description provided for @loginHelp.
  ///
  /// In en, this message translates to:
  /// **'No account yet? Your manager creates it for you.'**
  String get loginHelp;

  /// No description provided for @emptyAttendanceHint.
  ///
  /// In en, this message translates to:
  /// **'Records appear when employees check in to published shifts.'**
  String get emptyAttendanceHint;

  /// No description provided for @emptyEmployeesHint.
  ///
  /// In en, this message translates to:
  /// **'Press \"Add employee\" to create the first one.'**
  String get emptyEmployeesHint;

  /// No description provided for @emptyLeavesHint.
  ///
  /// In en, this message translates to:
  /// **'Leave requests from employees will appear here.'**
  String get emptyLeavesHint;

  /// No description provided for @emptyMyLeavesHint.
  ///
  /// In en, this message translates to:
  /// **'Press \"Request leave\" to ask for time off.'**
  String get emptyMyLeavesHint;

  /// No description provided for @emptyRequirementsHint.
  ///
  /// In en, this message translates to:
  /// **'Tell the system how many people each area needs. Auto-generate relies on it.'**
  String get emptyRequirementsHint;

  /// No description provided for @emptySwapsHint.
  ///
  /// In en, this message translates to:
  /// **'Swap requests from employees will appear here.'**
  String get emptySwapsHint;

  /// No description provided for @emptyMySwapsHint.
  ///
  /// In en, this message translates to:
  /// **'Press \"Request swap\" to trade a shift with a colleague.'**
  String get emptyMySwapsHint;

  /// No description provided for @sbTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart build'**
  String get sbTitle;

  /// No description provided for @sbStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {n} of 2'**
  String sbStepOf(int n);

  /// No description provided for @sbChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'How should we build this week?'**
  String get sbChooseTitle;

  /// No description provided for @sbModeFill.
  ///
  /// In en, this message translates to:
  /// **'Keep my shifts and fill the gaps'**
  String get sbModeFill;

  /// No description provided for @sbModeFillDesc.
  ///
  /// In en, this message translates to:
  /// **'Shifts already on the board stay exactly as they are. The system only adds people where coverage is short.'**
  String get sbModeFillDesc;

  /// No description provided for @sbModeRebuild.
  ///
  /// In en, this message translates to:
  /// **'Rebuild the whole week'**
  String get sbModeRebuild;

  /// No description provided for @sbModeRebuildDesc.
  ///
  /// In en, this message translates to:
  /// **'Creates a fresh plan from your staffing needs. Only locked shifts are kept.'**
  String get sbModeRebuildDesc;

  /// No description provided for @sbChecksTitle.
  ///
  /// In en, this message translates to:
  /// **'What the system will respect'**
  String get sbChecksTitle;

  /// No description provided for @sbCheckAreas.
  ///
  /// In en, this message translates to:
  /// **'Areas: {count}'**
  String sbCheckAreas(int count);

  /// No description provided for @sbCheckNeeds.
  ///
  /// In en, this message translates to:
  /// **'Staffing rules: {count}'**
  String sbCheckNeeds(int count);

  /// No description provided for @sbCheckPeople.
  ///
  /// In en, this message translates to:
  /// **'People available: {count}'**
  String sbCheckPeople(int count);

  /// No description provided for @sbCheckLeaves.
  ///
  /// In en, this message translates to:
  /// **'Leave periods: {count}'**
  String sbCheckLeaves(int count);

  /// No description provided for @sbCheckBlocks.
  ///
  /// In en, this message translates to:
  /// **'Unavailable times: {count}'**
  String sbCheckBlocks(int count);

  /// No description provided for @sbRulesNote.
  ///
  /// In en, this message translates to:
  /// **'Always respected: weekly hour limits, rest between shifts, consecutive days, approved leave, availability and area permissions. Hours, nights and weekends are shared fairly.'**
  String get sbRulesNote;

  /// No description provided for @sbPeopleTitle.
  ///
  /// In en, this message translates to:
  /// **'Who can get shifts this week'**
  String get sbPeopleTitle;

  /// No description provided for @sbPeopleHint.
  ///
  /// In en, this message translates to:
  /// **'Untick anyone who should not receive new shifts.'**
  String get sbPeopleHint;

  /// No description provided for @sbPeopleCount.
  ///
  /// In en, this message translates to:
  /// **'{included} of {total} included'**
  String sbPeopleCount(int included, int total);

  /// No description provided for @sbPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview plan'**
  String get sbPreview;

  /// No description provided for @sbBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get sbBack;

  /// No description provided for @sbApply.
  ///
  /// In en, this message translates to:
  /// **'Apply to draft'**
  String get sbApply;

  /// No description provided for @sbReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review before applying'**
  String get sbReviewTitle;

  /// No description provided for @sbResultFull.
  ///
  /// In en, this message translates to:
  /// **'Every required slot is covered.'**
  String get sbResultFull;

  /// No description provided for @sbResultPartial.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 slot could not be covered} other{{count} slots could not be covered}}'**
  String sbResultPartial(int count);

  /// No description provided for @sbCoverage.
  ///
  /// In en, this message translates to:
  /// **'Coverage {percent}%'**
  String sbCoverage(String percent);

  /// No description provided for @sbAdded.
  ///
  /// In en, this message translates to:
  /// **'New shifts: {count}'**
  String sbAdded(int count);

  /// No description provided for @sbConflictsN.
  ///
  /// In en, this message translates to:
  /// **'Conflicts: {count}'**
  String sbConflictsN(int count);

  /// No description provided for @sbFairness.
  ///
  /// In en, this message translates to:
  /// **'Hours per person'**
  String get sbFairness;

  /// No description provided for @sbFairnessHint.
  ///
  /// In en, this message translates to:
  /// **'Each bar shows hours against that person\'s weekly limit.'**
  String get sbFairnessHint;

  /// No description provided for @sbUnfilledTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not be covered'**
  String get sbUnfilledTitle;

  /// No description provided for @sbUnfilledHint.
  ///
  /// In en, this message translates to:
  /// **'Nobody is eligible for these. Check leave, availability and area permissions, or add someone by hand.'**
  String get sbUnfilledHint;

  /// No description provided for @sbApplied.
  ///
  /// In en, this message translates to:
  /// **'Plan applied to the draft. Save it to keep it.'**
  String get sbApplied;

  /// No description provided for @sbGapsTitle.
  ///
  /// In en, this message translates to:
  /// **'Fill the gaps'**
  String get sbGapsTitle;

  /// No description provided for @sbGapsBanner.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 gap needs a person} other{{count} gaps need people}}'**
  String sbGapsBanner(int count);

  /// No description provided for @sbGapsBannerBody.
  ///
  /// In en, this message translates to:
  /// **'Open the list: each gap shows the best available people. One tap assigns.'**
  String get sbGapsBannerBody;

  /// No description provided for @sbGapsAction.
  ///
  /// In en, this message translates to:
  /// **'Fix gaps'**
  String get sbGapsAction;

  /// No description provided for @sbGapsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No gaps. Every required slot is covered.'**
  String get sbGapsEmpty;

  /// No description provided for @sbGapMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing {count}'**
  String sbGapMissing(int count);

  /// No description provided for @sbGapTitle.
  ///
  /// In en, this message translates to:
  /// **'{area} · {time}'**
  String sbGapTitle(String area, String time);

  /// No description provided for @sbNoCandidates.
  ///
  /// In en, this message translates to:
  /// **'Nobody is free for this slot under your rules. Add a shift by hand from the day view, or review availability.'**
  String get sbNoCandidates;

  /// No description provided for @sbTapToAssign.
  ///
  /// In en, this message translates to:
  /// **'Tap a name to assign'**
  String get sbTapToAssign;

  /// No description provided for @sbHoursAfter.
  ///
  /// In en, this message translates to:
  /// **'{hours}h of {limit}h'**
  String sbHoursAfter(String hours, String limit);

  /// No description provided for @sbPreferred.
  ///
  /// In en, this message translates to:
  /// **'Prefers this area'**
  String get sbPreferred;

  /// No description provided for @sbAutoFillAll.
  ///
  /// In en, this message translates to:
  /// **'Fill all automatically'**
  String get sbAutoFillAll;

  /// No description provided for @sbAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get sbAssigned;

  /// No description provided for @whatsappCountryCode.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp country code'**
  String get whatsappCountryCode;

  /// No description provided for @whatsappCountryCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Used for local numbers like 0100… (Egypt = 20)'**
  String get whatsappCountryCodeHint;

  /// No description provided for @boardTabStudio.
  ///
  /// In en, this message translates to:
  /// **'Drag & drop'**
  String get boardTabStudio;

  /// No description provided for @studioIntro.
  ///
  /// In en, this message translates to:
  /// **'Drag a person onto a shift. On a phone, press and hold first. Tap a shift for more.'**
  String get studioIntro;

  /// No description provided for @studioTrayTitle.
  ///
  /// In en, this message translates to:
  /// **'People: drag onto a shift'**
  String get studioTrayTitle;

  /// No description provided for @studioDropAssign.
  ///
  /// In en, this message translates to:
  /// **'Drop to assign {name}'**
  String studioDropAssign(String name);

  /// No description provided for @studioDropMove.
  ///
  /// In en, this message translates to:
  /// **'Drop to move {name} here'**
  String studioDropMove(String name);

  /// No description provided for @studioDropSwap.
  ///
  /// In en, this message translates to:
  /// **'Drop to swap with {name}'**
  String studioDropSwap(String name);

  /// No description provided for @studioDropRemove.
  ///
  /// In en, this message translates to:
  /// **'Drop here to remove the shift'**
  String get studioDropRemove;

  /// No description provided for @studioSeatEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty seat: drop a person or tap to choose'**
  String get studioSeatEmpty;

  /// No description provided for @studioSeatsOf.
  ///
  /// In en, this message translates to:
  /// **'{filled} of {required}'**
  String studioSeatsOf(int filled, int required);

  /// No description provided for @studioOtherShifts.
  ///
  /// In en, this message translates to:
  /// **'Other shifts'**
  String get studioOtherShifts;

  /// No description provided for @studioNoBlocks.
  ///
  /// In en, this message translates to:
  /// **'No staffing rule for this area on this day. You can still add people by hand.'**
  String get studioNoBlocks;

  /// No description provided for @studioOnLeave.
  ///
  /// In en, this message translates to:
  /// **'On leave'**
  String get studioOnLeave;

  /// No description provided for @studioFree.
  ///
  /// In en, this message translates to:
  /// **'Free today'**
  String get studioFree;

  /// No description provided for @studioWorkingAt.
  ///
  /// In en, this message translates to:
  /// **'Works {time}'**
  String studioWorkingAt(String time);

  /// No description provided for @studioMoved.
  ///
  /// In en, this message translates to:
  /// **'{name} moved'**
  String studioMoved(String name);

  /// No description provided for @studioMovedToDay.
  ///
  /// In en, this message translates to:
  /// **'{name} moved to {day}'**
  String studioMovedToDay(String name, String day);

  /// No description provided for @studioSwapped.
  ///
  /// In en, this message translates to:
  /// **'Swapped {a} and {b}'**
  String studioSwapped(String a, String b);

  /// No description provided for @blkInactive.
  ///
  /// In en, this message translates to:
  /// **'Not active'**
  String get blkInactive;

  /// No description provided for @blkArea.
  ///
  /// In en, this message translates to:
  /// **'Not allowed in this area'**
  String get blkArea;

  /// No description provided for @blkOverlap.
  ///
  /// In en, this message translates to:
  /// **'Already working at that time'**
  String get blkOverlap;

  /// No description provided for @blkRest.
  ///
  /// In en, this message translates to:
  /// **'Not enough rest since another shift'**
  String get blkRest;

  /// No description provided for @blkWeeklyHours.
  ///
  /// In en, this message translates to:
  /// **'Would pass the weekly hour limit'**
  String get blkWeeklyHours;

  /// No description provided for @blkAvailability.
  ///
  /// In en, this message translates to:
  /// **'Marked unavailable then'**
  String get blkAvailability;

  /// No description provided for @blkLeave.
  ///
  /// In en, this message translates to:
  /// **'On approved leave'**
  String get blkLeave;

  /// No description provided for @blkConsecutive.
  ///
  /// In en, this message translates to:
  /// **'Too many days in a row'**
  String get blkConsecutive;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Staff schedules'**
  String get reportTitle;

  /// No description provided for @reportWeek.
  ///
  /// In en, this message translates to:
  /// **'Week of {from} to {to}'**
  String reportWeek(String from, String to);

  /// No description provided for @reportSearch.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get reportSearch;

  /// No description provided for @reportHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String reportHours(String hours);

  /// No description provided for @reportDaysN.
  ///
  /// In en, this message translates to:
  /// **'Days: {count}'**
  String reportDaysN(int count);

  /// No description provided for @reportNightsN.
  ///
  /// In en, this message translates to:
  /// **'Nights: {count}'**
  String reportNightsN(int count);

  /// No description provided for @reportWeekendN.
  ///
  /// In en, this message translates to:
  /// **'Weekend: {count}'**
  String reportWeekendN(int count);

  /// No description provided for @reportNoShifts.
  ///
  /// In en, this message translates to:
  /// **'No shifts this week'**
  String get reportNoShifts;

  /// No description provided for @reportOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get reportOff;

  /// No description provided for @reportCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get reportCopy;

  /// No description provided for @reportCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied to the clipboard'**
  String get reportCopied;

  /// No description provided for @reportSendWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Send on WhatsApp'**
  String get reportSendWhatsApp;

  /// No description provided for @reportEmpty.
  ///
  /// In en, this message translates to:
  /// **'There is no schedule to report yet. Build the week first.'**
  String get reportEmpty;

  /// No description provided for @waTitle.
  ///
  /// In en, this message translates to:
  /// **'Send schedules on WhatsApp'**
  String get waTitle;

  /// No description provided for @waIntro.
  ///
  /// In en, this message translates to:
  /// **'Each person gets only their own shifts, in their own chat. WhatsApp opens with the message already written and you tap send.'**
  String get waIntro;

  /// No description provided for @waNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note for everyone (optional)'**
  String get waNoteLabel;

  /// No description provided for @waNoteHint.
  ///
  /// In en, this message translates to:
  /// **'For example: please arrive 10 minutes early'**
  String get waNoteHint;

  /// No description provided for @waSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get waSend;

  /// No description provided for @waResend.
  ///
  /// In en, this message translates to:
  /// **'Open again'**
  String get waResend;

  /// No description provided for @waSent.
  ///
  /// In en, this message translates to:
  /// **'Chat opened'**
  String get waSent;

  /// No description provided for @waChanged.
  ///
  /// In en, this message translates to:
  /// **'Shifts changed since you sent'**
  String get waChanged;

  /// No description provided for @waNoPhone.
  ///
  /// In en, this message translates to:
  /// **'No phone number on file'**
  String get waNoPhone;

  /// No description provided for @waBadPhone.
  ///
  /// In en, this message translates to:
  /// **'The phone number is not valid'**
  String get waBadPhone;

  /// No description provided for @waNoShiftsNothing.
  ///
  /// In en, this message translates to:
  /// **'No shifts, nothing to send'**
  String get waNoShiftsNothing;

  /// No description provided for @waNext.
  ///
  /// In en, this message translates to:
  /// **'Next person'**
  String get waNext;

  /// No description provided for @waProgress.
  ///
  /// In en, this message translates to:
  /// **'{sent} of {total} chats opened'**
  String waProgress(int sent, int total);

  /// No description provided for @waAllDone.
  ///
  /// In en, this message translates to:
  /// **'Everyone has their schedule.'**
  String get waAllDone;

  /// No description provided for @waPreview.
  ///
  /// In en, this message translates to:
  /// **'Message preview'**
  String get waPreview;

  /// No description provided for @waCouldNotOpen.
  ///
  /// In en, this message translates to:
  /// **'Could not open WhatsApp'**
  String get waCouldNotOpen;

  /// No description provided for @waAfterPublishTitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule published'**
  String get waAfterPublishTitle;

  /// No description provided for @waAfterPublishBody.
  ///
  /// In en, this message translates to:
  /// **'Everyone gets the new schedule in the app and as a notification. Also send it on WhatsApp?'**
  String get waAfterPublishBody;

  /// No description provided for @waAfterPublishYes.
  ///
  /// In en, this message translates to:
  /// **'Each person privately'**
  String get waAfterPublishYes;

  /// No description provided for @waAfterPublishLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get waAfterPublishLater;

  /// No description provided for @waMsgGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello {name},'**
  String waMsgGreeting(String name);

  /// No description provided for @waMsgIntro.
  ///
  /// In en, this message translates to:
  /// **'Your schedule for {from} to {to}:'**
  String waMsgIntro(String from, String to);

  /// No description provided for @waMsgLine.
  ///
  /// In en, this message translates to:
  /// **'• {day}: {time}, {area}'**
  String waMsgLine(String day, String time, String area);

  /// No description provided for @waMsgNextDay.
  ///
  /// In en, this message translates to:
  /// **'next day'**
  String get waMsgNextDay;

  /// No description provided for @waMsgTotal.
  ///
  /// In en, this message translates to:
  /// **'Total: {hours} hours'**
  String waMsgTotal(String hours);

  /// No description provided for @waMsgClosing.
  ///
  /// In en, this message translates to:
  /// **'If you have any question, contact your manager. Thank you.'**
  String get waMsgClosing;

  /// No description provided for @fxSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get fxSaving;

  /// No description provided for @fxSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Check your connection and try again.'**
  String get fxSaveFailed;

  /// No description provided for @fxNameTaken.
  ///
  /// In en, this message translates to:
  /// **'There is already one named “{name}”.'**
  String fxNameTaken(String name);

  /// No description provided for @fxDeactivateInstead.
  ///
  /// In en, this message translates to:
  /// **'Deactivate instead'**
  String get fxDeactivateInstead;

  /// No description provided for @fxDeleted.
  ///
  /// In en, this message translates to:
  /// **'“{name}” deleted'**
  String fxDeleted(String name);

  /// No description provided for @fxMoreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get fxMoreActions;

  /// No description provided for @fxAreaReorderHint.
  ///
  /// In en, this message translates to:
  /// **'Drag the handle to change the order used on every schedule screen.'**
  String get fxAreaReorderHint;

  /// No description provided for @fxAreaUsedTitle.
  ///
  /// In en, this message translates to:
  /// **'“{name}” is in use'**
  String fxAreaUsedTitle(String name);

  /// No description provided for @fxAreaUsedBody.
  ///
  /// In en, this message translates to:
  /// **'It is used by {rules} staffing rules, {people} employees and {shifts} scheduled shifts. Deleting it would break them. You can deactivate it instead: it stays in the history but is no longer offered.'**
  String fxAreaUsedBody(int rules, int people, int shifts);

  /// No description provided for @fxEndTime.
  ///
  /// In en, this message translates to:
  /// **'End time'**
  String get fxEndTime;

  /// No description provided for @fxHoursShort.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String fxHoursShort(String hours);

  /// No description provided for @fxShiftSameTime.
  ///
  /// In en, this message translates to:
  /// **'Start and end cannot be the same time.'**
  String get fxShiftSameTime;

  /// No description provided for @fxQuickStart.
  ///
  /// In en, this message translates to:
  /// **'Quick start'**
  String get fxQuickStart;

  /// No description provided for @fxPresetMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get fxPresetMorning;

  /// No description provided for @fxPresetEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get fxPresetEvening;

  /// No description provided for @fxPresetNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get fxPresetNight;

  /// No description provided for @fxTemplateUsedTitle.
  ///
  /// In en, this message translates to:
  /// **'“{name}” is in use'**
  String fxTemplateUsedTitle(String name);

  /// No description provided for @fxTemplateUsedBody.
  ///
  /// In en, this message translates to:
  /// **'It is used by {rules} staffing rules and {shifts} scheduled shifts. Deleting it would break them. You can deactivate it instead.'**
  String fxTemplateUsedBody(int rules, int shifts);

  /// No description provided for @fxPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid mobile number, for example 01001234567.'**
  String get fxPhoneInvalid;

  /// No description provided for @fxPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Used to send the schedule on WhatsApp.'**
  String get fxPhoneHint;

  /// No description provided for @fxHoursInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number of hours between 1 and 80.'**
  String get fxHoursInvalid;

  /// No description provided for @fxEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'This email already belongs to {name}.'**
  String fxEmailTaken(String name);

  /// No description provided for @fxCodeTaken.
  ///
  /// In en, this message translates to:
  /// **'This code already belongs to {name}.'**
  String fxCodeTaken(String name);

  /// No description provided for @fxEmployeeShiftsWarn.
  ///
  /// In en, this message translates to:
  /// **'They have {count} scheduled shifts. Deleting removes those shifts from the schedules.'**
  String fxEmployeeShiftsWarn(int count);

  /// No description provided for @fxClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get fxClearFilters;

  /// No description provided for @fxRoleNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The employee was saved, but the role could not be changed.'**
  String get fxRoleNotSaved;

  /// No description provided for @suTitle.
  ///
  /// In en, this message translates to:
  /// **'Guided setup'**
  String get suTitle;

  /// No description provided for @suStart.
  ///
  /// In en, this message translates to:
  /// **'Guided setup'**
  String get suStart;

  /// No description provided for @suStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {n} of {total}'**
  String suStepOf(int n, int total);

  /// No description provided for @suStepAreas.
  ///
  /// In en, this message translates to:
  /// **'Areas'**
  String get suStepAreas;

  /// No description provided for @suStepShifts.
  ///
  /// In en, this message translates to:
  /// **'Shifts'**
  String get suStepShifts;

  /// No description provided for @suStepHeadcount.
  ///
  /// In en, this message translates to:
  /// **'Staffing'**
  String get suStepHeadcount;

  /// No description provided for @suStepEmployees.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get suStepEmployees;

  /// No description provided for @suStepDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get suStepDone;

  /// No description provided for @suAreasHint.
  ///
  /// In en, this message translates to:
  /// **'Pick the places that need staff. Tap to select, or add your own below.'**
  String get suAreasHint;

  /// No description provided for @suShiftsHint.
  ///
  /// In en, this message translates to:
  /// **'Pick the shifts you run. You can change the times later.'**
  String get suShiftsHint;

  /// No description provided for @suHeadcountHint.
  ///
  /// In en, this message translates to:
  /// **'How many people does each area need on every shift, every day? Use 0 for none. Day-specific rules can be added later.'**
  String get suHeadcountHint;

  /// No description provided for @suEmployeesHint.
  ///
  /// In en, this message translates to:
  /// **'Paste your team from Excel or Sheets: name, phone, email, weekly hours (one person per line). You can skip this and add people later.'**
  String get suEmployeesHint;

  /// No description provided for @suAddOwnHint.
  ///
  /// In en, this message translates to:
  /// **'Add your own (separate with commas)'**
  String get suAddOwnHint;

  /// No description provided for @suAddOwnAction.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get suAddOwnAction;

  /// No description provided for @suAlreadyThere.
  ///
  /// In en, this message translates to:
  /// **'Already in the system'**
  String get suAlreadyThere;

  /// No description provided for @suNext.
  ///
  /// In en, this message translates to:
  /// **'Save and continue'**
  String get suNext;

  /// No description provided for @suBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get suBack;

  /// No description provided for @suSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get suSkip;

  /// No description provided for @suFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get suFinish;

  /// No description provided for @suNeedAreas.
  ///
  /// In en, this message translates to:
  /// **'Add at least one area first.'**
  String get suNeedAreas;

  /// No description provided for @suNeedShifts.
  ///
  /// In en, this message translates to:
  /// **'Add at least one shift first.'**
  String get suNeedShifts;

  /// No description provided for @suPasteHint.
  ///
  /// In en, this message translates to:
  /// **'Mona Ali, 01001234567, mona@example.com, 40'**
  String get suPasteHint;

  /// No description provided for @suPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get suPreview;

  /// No description provided for @suImportN.
  ///
  /// In en, this message translates to:
  /// **'Import {count} people'**
  String suImportN(int count);

  /// No description provided for @suImported.
  ///
  /// In en, this message translates to:
  /// **'{count} people added'**
  String suImported(int count);

  /// No description provided for @suCreated.
  ///
  /// In en, this message translates to:
  /// **'{count} created'**
  String suCreated(int count);

  /// No description provided for @suNothingNew.
  ///
  /// In en, this message translates to:
  /// **'Nothing new to add'**
  String get suNothingNew;

  /// No description provided for @suRowLine.
  ///
  /// In en, this message translates to:
  /// **'Line {n}'**
  String suRowLine(int n);

  /// No description provided for @suErrMissingName.
  ///
  /// In en, this message translates to:
  /// **'Name is missing'**
  String get suErrMissingName;

  /// No description provided for @suErrBadEmail.
  ///
  /// In en, this message translates to:
  /// **'Email is not valid'**
  String get suErrBadEmail;

  /// No description provided for @suErrBadHours.
  ///
  /// In en, this message translates to:
  /// **'Hours must be between 1 and 80'**
  String get suErrBadHours;

  /// No description provided for @suErrDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Already in the system or repeated'**
  String get suErrDuplicate;

  /// No description provided for @suWarnPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone not valid: it will be left empty'**
  String get suWarnPhone;

  /// No description provided for @suDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Your setup is ready'**
  String get suDoneTitle;

  /// No description provided for @suDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Next, build the first weekly schedule. The smart builder fills it from the rules you just set.'**
  String get suDoneBody;

  /// No description provided for @suGoBuilder.
  ///
  /// In en, this message translates to:
  /// **'Build the schedule'**
  String get suGoBuilder;

  /// No description provided for @suGoDashboard.
  ///
  /// In en, this message translates to:
  /// **'Back to dashboard'**
  String get suGoDashboard;

  /// No description provided for @suPeople.
  ///
  /// In en, this message translates to:
  /// **'people'**
  String get suPeople;

  /// No description provided for @suEveryDay.
  ///
  /// In en, this message translates to:
  /// **'every day'**
  String get suEveryDay;

  /// No description provided for @rdTitle.
  ///
  /// In en, this message translates to:
  /// **'Setup health'**
  String get rdTitle;

  /// No description provided for @rdBroken.
  ///
  /// In en, this message translates to:
  /// **'{count} staffing rules point to a deleted area or shift and are ignored.'**
  String rdBroken(int count);

  /// No description provided for @rdBare.
  ///
  /// In en, this message translates to:
  /// **'{count} active areas have no staffing rule, so nobody is scheduled there.'**
  String rdBare(int count);

  /// No description provided for @rdCapacity.
  ///
  /// In en, this message translates to:
  /// **'Rules need about {demand} hours a week but your team can work {capacity}. Some shifts will stay short.'**
  String rdCapacity(int demand, int capacity);

  /// No description provided for @rdNoPhone.
  ///
  /// In en, this message translates to:
  /// **'{count} active employees have no phone number, so they cannot receive their schedule on WhatsApp.'**
  String rdNoPhone(int count);

  /// No description provided for @rdFix.
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get rdFix;

  /// No description provided for @stNeedAreasShifts.
  ///
  /// In en, this message translates to:
  /// **'Before adding staffing rules you need at least one area and one shift.'**
  String get stNeedAreasShifts;

  /// No description provided for @stNeedAreasAction.
  ///
  /// In en, this message translates to:
  /// **'Add areas'**
  String get stNeedAreasAction;

  /// No description provided for @stNeedShiftsAction.
  ///
  /// In en, this message translates to:
  /// **'Add shifts'**
  String get stNeedShiftsAction;

  /// No description provided for @stDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get stDays;

  /// No description provided for @stPickDay.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one day.'**
  String get stPickDay;

  /// No description provided for @stCountLabel.
  ///
  /// In en, this message translates to:
  /// **'People needed'**
  String get stCountLabel;

  /// No description provided for @stCountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from 1 to 50.'**
  String get stCountInvalid;

  /// No description provided for @stBrokenRule.
  ///
  /// In en, this message translates to:
  /// **'Its area or shift was deleted. Edit or delete this rule.'**
  String get stBrokenRule;

  /// No description provided for @stSavedMany.
  ///
  /// In en, this message translates to:
  /// **'{count} rules saved'**
  String stSavedMany(int count);

  /// No description provided for @stSameExists.
  ///
  /// In en, this message translates to:
  /// **'A rule for this area, shift and day already exists: its headcount will be updated.'**
  String get stSameExists;

  /// No description provided for @stRuleDeleted.
  ///
  /// In en, this message translates to:
  /// **'Rule deleted'**
  String get stRuleDeleted;

  /// No description provided for @stUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get stUndo;

  /// No description provided for @plHint.
  ///
  /// In en, this message translates to:
  /// **'Tap cells to select them, then choose how many people they need. Tap a day or a shift name to select its whole row or column.'**
  String get plHint;

  /// No description provided for @plSelected.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String plSelected(int count);

  /// No description provided for @plSetTo.
  ///
  /// In en, this message translates to:
  /// **'People needed'**
  String get plSetTo;

  /// No description provided for @plMixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get plMixed;

  /// No description provided for @plClearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get plClearSelection;

  /// No description provided for @plSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get plSelectAll;

  /// No description provided for @plSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get plSaveChanges;

  /// No description provided for @plDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get plDiscard;

  /// No description provided for @plUnsaved.
  ///
  /// In en, this message translates to:
  /// **'{count} unsaved changes'**
  String plUnsaved(int count);

  /// No description provided for @plSaved.
  ///
  /// In en, this message translates to:
  /// **'Staffing saved'**
  String get plSaved;

  /// No description provided for @plDemand.
  ///
  /// In en, this message translates to:
  /// **'Weekly demand'**
  String get plDemand;

  /// No description provided for @plCapacity.
  ///
  /// In en, this message translates to:
  /// **'Team capacity'**
  String get plCapacity;

  /// No description provided for @plHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String plHours(String hours);

  /// No description provided for @plSlots.
  ///
  /// In en, this message translates to:
  /// **'{count} people-shifts a week'**
  String plSlots(int count);

  /// No description provided for @plCapOk.
  ///
  /// In en, this message translates to:
  /// **'Your team can cover this plan'**
  String get plCapOk;

  /// No description provided for @plCapShort.
  ///
  /// In en, this message translates to:
  /// **'Short by {hours} h a week. Hire, raise hours, or lower the numbers.'**
  String plCapShort(String hours);

  /// No description provided for @plCapNoTeam.
  ///
  /// In en, this message translates to:
  /// **'Add employees to see if the team can cover this plan'**
  String get plCapNoTeam;

  /// No description provided for @plCellLabel.
  ///
  /// In en, this message translates to:
  /// **'{area}, {shift}, {day}: {count} people'**
  String plCellLabel(String area, String shift, String day, int count);

  /// No description provided for @plSuggest.
  ///
  /// In en, this message translates to:
  /// **'Fill empty cells from the hospital preset'**
  String get plSuggest;

  /// No description provided for @plSuggestNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing to suggest for this area'**
  String get plSuggestNone;

  /// No description provided for @plSuggested.
  ///
  /// In en, this message translates to:
  /// **'Filled {count} cells'**
  String plSuggested(int count);

  /// No description provided for @plCopyFrom.
  ///
  /// In en, this message translates to:
  /// **'Copy from another area'**
  String get plCopyFrom;

  /// No description provided for @plCopyTitle.
  ///
  /// In en, this message translates to:
  /// **'Copy staffing from'**
  String get plCopyTitle;

  /// No description provided for @plCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied. Review and save.'**
  String get plCopied;

  /// No description provided for @plTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get plTotal;

  /// No description provided for @plBrokenTitle.
  ///
  /// In en, this message translates to:
  /// **'Rules to clean up'**
  String get plBrokenTitle;

  /// No description provided for @plAreaTotal.
  ///
  /// In en, this message translates to:
  /// **'{name} · {count}'**
  String plAreaTotal(String name, int count);

  /// No description provided for @plNoAreaPick.
  ///
  /// In en, this message translates to:
  /// **'Pick an area above'**
  String get plNoAreaPick;

  /// No description provided for @plSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save all changes. Try again.'**
  String get plSaveFailed;

  /// No description provided for @ptTitle.
  ///
  /// In en, this message translates to:
  /// **'Patterns'**
  String get ptTitle;

  /// No description provided for @ptCopyDay.
  ///
  /// In en, this message translates to:
  /// **'Copy one day to other days'**
  String get ptCopyDay;

  /// No description provided for @ptFrom.
  ///
  /// In en, this message translates to:
  /// **'Copy from'**
  String get ptFrom;

  /// No description provided for @ptTo.
  ///
  /// In en, this message translates to:
  /// **'Paste into'**
  String get ptTo;

  /// No description provided for @ptAllOthers.
  ///
  /// In en, this message translates to:
  /// **'All other days'**
  String get ptAllOthers;

  /// No description provided for @ptAdjust.
  ///
  /// In en, this message translates to:
  /// **'Raise or lower whole days'**
  String get ptAdjust;

  /// No description provided for @ptApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get ptApply;

  /// No description provided for @ptRaise.
  ///
  /// In en, this message translates to:
  /// **'Add 1'**
  String get ptRaise;

  /// No description provided for @ptLower.
  ///
  /// In en, this message translates to:
  /// **'Remove 1'**
  String get ptLower;

  /// No description provided for @ptApplyHint.
  ///
  /// In en, this message translates to:
  /// **'Applies to every shift of this area. Nothing is saved until you press Save changes.'**
  String get ptApplyHint;

  /// No description provided for @pfSummary.
  ///
  /// In en, this message translates to:
  /// **'Before you generate: {first}'**
  String pfSummary(String first);

  /// No description provided for @pfMore.
  ///
  /// In en, this message translates to:
  /// **'{count} more checks on the dashboard.'**
  String pfMore(int count);

  /// No description provided for @auTitle.
  ///
  /// In en, this message translates to:
  /// **'Change history'**
  String get auTitle;

  /// No description provided for @navAudit.
  ///
  /// In en, this message translates to:
  /// **'Change history'**
  String get navAudit;

  /// No description provided for @auEmpty.
  ///
  /// In en, this message translates to:
  /// **'No changes recorded yet'**
  String get auEmpty;

  /// No description provided for @auSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get auSaved;

  /// No description provided for @auDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get auDeleted;

  /// No description provided for @auPublished.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get auPublished;

  /// No description provided for @auUnpublished.
  ///
  /// In en, this message translates to:
  /// **'Unpublished'**
  String get auUnpublished;

  /// No description provided for @auEmployee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get auEmployee;

  /// No description provided for @auArea.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get auArea;

  /// No description provided for @auShift.
  ///
  /// In en, this message translates to:
  /// **'Shift'**
  String get auShift;

  /// No description provided for @auStaffing.
  ///
  /// In en, this message translates to:
  /// **'Staffing'**
  String get auStaffing;

  /// No description provided for @auSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get auSchedule;

  /// No description provided for @inTitle.
  ///
  /// In en, this message translates to:
  /// **'Fairness and workload'**
  String get inTitle;

  /// No description provided for @navInsights.
  ///
  /// In en, this message translates to:
  /// **'Fairness'**
  String get navInsights;

  /// No description provided for @inWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{This week} other{Last {count} weeks}}'**
  String inWeeks(int count);

  /// No description provided for @inWeekend.
  ///
  /// In en, this message translates to:
  /// **'Weekend days'**
  String get inWeekend;

  /// No description provided for @inEmpty.
  ///
  /// In en, this message translates to:
  /// **'No shifts in this period yet'**
  String get inEmpty;

  /// No description provided for @inName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get inName;

  /// No description provided for @inHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get inHours;

  /// No description provided for @inShifts.
  ///
  /// In en, this message translates to:
  /// **'Shifts'**
  String get inShifts;

  /// No description provided for @inNights.
  ///
  /// In en, this message translates to:
  /// **'Nights'**
  String get inNights;

  /// No description provided for @inWeekends.
  ///
  /// In en, this message translates to:
  /// **'Weekends'**
  String get inWeekends;

  /// No description provided for @inOvertime.
  ///
  /// In en, this message translates to:
  /// **'Overtime'**
  String get inOvertime;

  /// No description provided for @inScore.
  ///
  /// In en, this message translates to:
  /// **'{label} fairness: {score}%'**
  String inScore(String label, int score);

  /// No description provided for @inScoreHint.
  ///
  /// In en, this message translates to:
  /// **'100% means everyone carries the same share.'**
  String get inScoreHint;

  /// No description provided for @inCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy for Excel'**
  String get inCopy;

  /// No description provided for @inCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied. Paste it into Excel or Google Sheets.'**
  String get inCopied;

  /// No description provided for @inCopyShifts.
  ///
  /// In en, this message translates to:
  /// **'Copy shift list'**
  String get inCopyShifts;

  /// No description provided for @inDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get inDate;

  /// No description provided for @inStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get inStart;

  /// No description provided for @inEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get inEnd;

  /// No description provided for @inArea.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get inArea;

  /// No description provided for @inCoverage.
  ///
  /// In en, this message translates to:
  /// **'Coverage by week'**
  String get inCoverage;

  /// No description provided for @inCoverageHint.
  ///
  /// In en, this message translates to:
  /// **'Compared with the current staffing needs.'**
  String get inCoverageHint;

  /// No description provided for @inWeekOf.
  ///
  /// In en, this message translates to:
  /// **'Week of {date}'**
  String inWeekOf(String date);

  /// No description provided for @spTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved patterns'**
  String get spTitle;

  /// No description provided for @spHint.
  ///
  /// In en, this message translates to:
  /// **'Save this area\'s week under a name (for example \"Ramadan\" or \"Eid\"), then apply it to any area in one tap. Applying only changes the grid; press Save to keep it.'**
  String get spHint;

  /// No description provided for @spName.
  ///
  /// In en, this message translates to:
  /// **'Pattern name'**
  String get spName;

  /// No description provided for @spSave.
  ///
  /// In en, this message translates to:
  /// **'Save this week'**
  String get spSave;

  /// No description provided for @spReplaces.
  ///
  /// In en, this message translates to:
  /// **'A pattern with this name will be replaced.'**
  String get spReplaces;

  /// No description provided for @spEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved patterns yet.'**
  String get spEmpty;

  /// No description provided for @spSaved.
  ///
  /// In en, this message translates to:
  /// **'Pattern \"{name}\" saved'**
  String spSaved(String name);

  /// No description provided for @spApplied.
  ///
  /// In en, this message translates to:
  /// **'Pattern \"{name}\" applied. Review, then press Save.'**
  String spApplied(String name);

  /// No description provided for @spDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}'**
  String spDelete(String name);

  /// No description provided for @spSlots.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 post a week} other{{count} posts a week}}'**
  String spSlots(int count);

  /// No description provided for @ntPublished.
  ///
  /// In en, this message translates to:
  /// **'Your schedule is out'**
  String get ntPublished;

  /// No description provided for @ntChanged.
  ///
  /// In en, this message translates to:
  /// **'Your schedule changed'**
  String get ntChanged;

  /// No description provided for @ntWeekShifts.
  ///
  /// In en, this message translates to:
  /// **'Week of {date}: {count, plural, =1{1 shift} other{{count} shifts}}'**
  String ntWeekShifts(String date, int count);

  /// No description provided for @ntWeekNone.
  ///
  /// In en, this message translates to:
  /// **'Week of {date}: you have no shifts'**
  String ntWeekNone(String date);

  /// No description provided for @ntLeaveApproved.
  ///
  /// In en, this message translates to:
  /// **'Your leave was approved'**
  String get ntLeaveApproved;

  /// No description provided for @ntLeaveRejected.
  ///
  /// In en, this message translates to:
  /// **'Your leave was not approved'**
  String get ntLeaveRejected;

  /// No description provided for @ntSwapApproved.
  ///
  /// In en, this message translates to:
  /// **'Your swap was approved'**
  String get ntSwapApproved;

  /// No description provided for @ntSwapRejected.
  ///
  /// In en, this message translates to:
  /// **'Your swap was not approved'**
  String get ntSwapRejected;

  /// No description provided for @ntUnread.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get ntUnread;

  /// No description provided for @prMenu.
  ///
  /// In en, this message translates to:
  /// **'Print or save as PDF'**
  String get prMenu;

  /// No description provided for @prNothing.
  ///
  /// In en, this message translates to:
  /// **'This week has no shifts to print yet.'**
  String get prNothing;

  /// No description provided for @prTitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule, week of {week}'**
  String prTitle(String week);

  /// No description provided for @prTitleDraft.
  ///
  /// In en, this message translates to:
  /// **'Schedule (draft), week of {week}'**
  String prTitleDraft(String week);

  /// No description provided for @prOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get prOff;

  /// No description provided for @prPrinted.
  ///
  /// In en, this message translates to:
  /// **'Printed {when}'**
  String prPrinted(String when);

  /// No description provided for @prFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not prepare the PDF. Try again.'**
  String get prFailed;

  /// No description provided for @roleSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Supervisor'**
  String get roleSupervisor;

  /// No description provided for @bkTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get bkTitle;

  /// No description provided for @bkHint.
  ///
  /// In en, this message translates to:
  /// **'Download all scheduling data (areas, shifts, staffing, employees, schedules, requests, attendance) as one file. Keep it somewhere safe. Logins are not included.'**
  String get bkHint;

  /// No description provided for @bkDownload.
  ///
  /// In en, this message translates to:
  /// **'Download backup'**
  String get bkDownload;

  /// No description provided for @bkDone.
  ///
  /// In en, this message translates to:
  /// **'Backup saved: {where}'**
  String bkDone(String where);

  /// No description provided for @bkFailed.
  ///
  /// In en, this message translates to:
  /// **'The backup could not be made. Try again.'**
  String get bkFailed;

  /// No description provided for @auTabChanges.
  ///
  /// In en, this message translates to:
  /// **'Changes'**
  String get auTabChanges;

  /// No description provided for @auTabErrors.
  ///
  /// In en, this message translates to:
  /// **'App errors'**
  String get auTabErrors;

  /// No description provided for @auErrorsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No app errors reported'**
  String get auErrorsEmpty;

  /// No description provided for @auErrorsHint.
  ///
  /// In en, this message translates to:
  /// **'Errors that happened on someone\'s screen. Send these to whoever maintains the app.'**
  String get auErrorsHint;

  /// No description provided for @imMenu.
  ///
  /// In en, this message translates to:
  /// **'Schedule picture for WhatsApp'**
  String get imMenu;

  /// No description provided for @imTitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule picture'**
  String get imTitle;

  /// No description provided for @imMaking.
  ///
  /// In en, this message translates to:
  /// **'Making the picture…'**
  String get imMaking;

  /// No description provided for @imHint.
  ///
  /// In en, this message translates to:
  /// **'Share it to the staff WhatsApp group, or save it and attach it in the group.'**
  String get imHint;

  /// No description provided for @imShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get imShare;

  /// No description provided for @imSave.
  ///
  /// In en, this message translates to:
  /// **'Save picture'**
  String get imSave;

  /// No description provided for @imSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved: {where}'**
  String imSaved(String where);

  /// No description provided for @imFailed.
  ///
  /// In en, this message translates to:
  /// **'The picture could not be made. Try again.'**
  String get imFailed;

  /// No description provided for @imPrivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Private message to each person'**
  String get imPrivateTitle;

  /// No description provided for @puTitle.
  ///
  /// In en, this message translates to:
  /// **'Get notified on this device'**
  String get puTitle;

  /// No description provided for @puWhy.
  ///
  /// In en, this message translates to:
  /// **'Your new schedule, request decisions and a reminder before each clock-in and clock-out, even when the app is closed.'**
  String get puWhy;

  /// No description provided for @puTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get puTurnOn;

  /// No description provided for @puOn.
  ///
  /// In en, this message translates to:
  /// **'Notifications are on for this device.'**
  String get puOn;

  /// No description provided for @puOnDone.
  ///
  /// In en, this message translates to:
  /// **'Notifications turned on.'**
  String get puOnDone;

  /// No description provided for @puBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked for this site. Allow them in the browser\'s site settings, then reopen the app.'**
  String get puBlocked;

  /// No description provided for @puFailed.
  ///
  /// In en, this message translates to:
  /// **'Notifications could not be turned on.'**
  String get puFailed;

  /// No description provided for @puIphone.
  ///
  /// In en, this message translates to:
  /// **'On iPhone: in Safari tap Share, then \"Add to Home Screen\", and open the app from that icon. Then turn notifications on here.'**
  String get puIphone;

  /// No description provided for @puUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This browser cannot show notifications. Use Chrome, Edge or Safari, or install the app from the browser menu.'**
  String get puUnsupported;

  /// No description provided for @rmSection.
  ///
  /// In en, this message translates to:
  /// **'Clock-in reminders'**
  String get rmSection;

  /// No description provided for @rmHint.
  ///
  /// In en, this message translates to:
  /// **'Sent automatically as a phone notification before each shift starts and ends, to everyone on the published schedule who turned notifications on.'**
  String get rmHint;

  /// No description provided for @rmEnabled.
  ///
  /// In en, this message translates to:
  /// **'Send reminders'**
  String get rmEnabled;

  /// No description provided for @rmBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'Minutes before the shift starts'**
  String get rmBeforeStart;

  /// No description provided for @rmBeforeEnd.
  ///
  /// In en, this message translates to:
  /// **'Minutes before the shift ends'**
  String get rmBeforeEnd;

  /// No description provided for @rmLastRun.
  ///
  /// In en, this message translates to:
  /// **'Sender last ran: {when}'**
  String rmLastRun(String when);

  /// No description provided for @rmNeverRan.
  ///
  /// In en, this message translates to:
  /// **'The sender has not run yet. It starts once the GitHub key is added (see docs/NOTIFICATIONS_SETUP.md).'**
  String get rmNeverRan;

  /// No description provided for @rmSaved.
  ///
  /// In en, this message translates to:
  /// **'Reminder settings saved.'**
  String get rmSaved;

  /// No description provided for @waAfterPublishGroup.
  ///
  /// In en, this message translates to:
  /// **'Picture for the group'**
  String get waAfterPublishGroup;

  /// No description provided for @puTest.
  ///
  /// In en, this message translates to:
  /// **'Test notification'**
  String get puTest;

  /// No description provided for @puTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications work ✅'**
  String get puTestTitle;

  /// No description provided for @puTestBody.
  ///
  /// In en, this message translates to:
  /// **'This is how your reminders will look.'**
  String get puTestBody;

  /// No description provided for @puTestSent.
  ///
  /// In en, this message translates to:
  /// **'Did a notification appear? In 5–10 minutes a second one comes from the server: that one proves reminders will reach you.'**
  String get puTestSent;

  /// No description provided for @puServerTitle.
  ///
  /// In en, this message translates to:
  /// **'Server test ✅'**
  String get puServerTitle;

  /// No description provided for @puServerBody.
  ///
  /// In en, this message translates to:
  /// **'Reminders will reach this device.'**
  String get puServerBody;

  /// No description provided for @wsSection.
  ///
  /// In en, this message translates to:
  /// **'How they work'**
  String get wsSection;

  /// No description provided for @wsSectionHint.
  ///
  /// In en, this message translates to:
  /// **'The automatic schedule follows these settings.'**
  String get wsSectionHint;

  /// No description provided for @wsAuto.
  ///
  /// In en, this message translates to:
  /// **'Placed by the automatic schedule'**
  String get wsAuto;

  /// No description provided for @wsAutoOff.
  ///
  /// In en, this message translates to:
  /// **'Left out of the automatic schedule (like the reception manager). You can still place them by hand.'**
  String get wsAutoOff;

  /// No description provided for @wsHomeMorning.
  ///
  /// In en, this message translates to:
  /// **'Fixed place, morning'**
  String get wsHomeMorning;

  /// No description provided for @wsHomeEvening.
  ///
  /// In en, this message translates to:
  /// **'Fixed place, evening'**
  String get wsHomeEvening;

  /// No description provided for @wsHomeNight.
  ///
  /// In en, this message translates to:
  /// **'Fixed place, night'**
  String get wsHomeNight;

  /// No description provided for @wsNoHome.
  ///
  /// In en, this message translates to:
  /// **'None, anywhere'**
  String get wsNoHome;

  /// No description provided for @wsUsualShifts.
  ///
  /// In en, this message translates to:
  /// **'Shifts they work'**
  String get wsUsualShifts;

  /// No description provided for @wsUsualShiftsHint.
  ///
  /// In en, this message translates to:
  /// **'If none is picked, they get the plain shift of the part of the day.'**
  String get wsUsualShiftsHint;

  /// No description provided for @periodMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get periodMorning;

  /// No description provided for @periodEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get periodEvening;

  /// No description provided for @periodNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get periodNight;

  /// No description provided for @rpButton.
  ///
  /// In en, this message translates to:
  /// **'Set up reception'**
  String get rpButton;

  /// No description provided for @rpTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up reception'**
  String get rpTitle;

  /// No description provided for @rpIntro.
  ///
  /// In en, this message translates to:
  /// **'Adds the missing shifts and sets these numbers for every day of the week. Other places are not changed.'**
  String get rpIntro;

  /// No description provided for @rpShifts.
  ///
  /// In en, this message translates to:
  /// **'Shifts to add'**
  String get rpShifts;

  /// No description provided for @rpNoShifts.
  ///
  /// In en, this message translates to:
  /// **'All shifts already exist.'**
  String get rpNoShifts;

  /// No description provided for @rpPlaces.
  ///
  /// In en, this message translates to:
  /// **'Numbers: morning / evening / night'**
  String get rpPlaces;

  /// No description provided for @rpRow.
  ///
  /// In en, this message translates to:
  /// **'{place}: {morning} / {evening} / {night}'**
  String rpRow(String place, int morning, int evening, int night);

  /// No description provided for @rpMissing.
  ///
  /// In en, this message translates to:
  /// **'These places were not found; add them under Places and come back: {names}'**
  String rpMissing(String names);

  /// No description provided for @rpNote.
  ///
  /// In en, this message translates to:
  /// **'Change the evening review and anything that varies afterwards, per day, in the grid.'**
  String get rpNote;

  /// No description provided for @rpApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get rpApply;

  /// No description provided for @rpDone.
  ///
  /// In en, this message translates to:
  /// **'Reception is set up'**
  String get rpDone;

  /// No description provided for @rpFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Try again.'**
  String get rpFailed;

  /// No description provided for @wgHint.
  ///
  /// In en, this message translates to:
  /// **'Drag a shift onto another cell to move it; onto a cell with a shift to swap them. Tap an empty cell to add a shift.'**
  String get wgHint;

  /// No description provided for @wgManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get wgManual;

  /// No description provided for @wgExtraHours.
  ///
  /// In en, this message translates to:
  /// **'+{hours}h extra'**
  String wgExtraHours(String hours);

  /// No description provided for @wgCoverage.
  ///
  /// In en, this message translates to:
  /// **'Coverage: filled / needed'**
  String get wgCoverage;

  /// No description provided for @wgMoved.
  ///
  /// In en, this message translates to:
  /// **'Shift moved'**
  String get wgMoved;

  /// No description provided for @wgSwapped.
  ///
  /// In en, this message translates to:
  /// **'Shifts swapped'**
  String get wgSwapped;

  /// No description provided for @wgForce.
  ///
  /// In en, this message translates to:
  /// **'Do it anyway'**
  String get wgForce;

  /// No description provided for @wgScrollHint.
  ///
  /// In en, this message translates to:
  /// **'Scroll the days sideways; names stay put.'**
  String get wgScrollHint;

  /// No description provided for @boardIssuesSplit.
  ///
  /// In en, this message translates to:
  /// **'{errors} to fix • {notes} notes'**
  String boardIssuesSplit(int errors, int notes);

  /// No description provided for @boardIssuesShow.
  ///
  /// In en, this message translates to:
  /// **'Show alerts'**
  String get boardIssuesShow;

  /// No description provided for @ntMarkAll.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get ntMarkAll;

  /// No description provided for @ntMarkedAll.
  ///
  /// In en, this message translates to:
  /// **'All notifications marked as read.'**
  String get ntMarkedAll;

  /// No description provided for @cfOverlap.
  ///
  /// In en, this message translates to:
  /// **'Has two shifts at the same time on {day}'**
  String cfOverlap(String day);

  /// No description provided for @cfOverHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h this week, over the limit ({limit} h)'**
  String cfOverHours(String hours, String limit);

  /// No description provided for @cfOvertime.
  ///
  /// In en, this message translates to:
  /// **'Overtime: {hours} h, regular limit {limit} h'**
  String cfOvertime(String hours, String limit);

  /// No description provided for @cfUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Said they are not available at this time'**
  String get cfUnavailable;

  /// No description provided for @cfOnLeave.
  ///
  /// In en, this message translates to:
  /// **'Has approved leave at this time'**
  String get cfOnLeave;

  /// No description provided for @cfStreak.
  ///
  /// In en, this message translates to:
  /// **'Works {days} days in a row, the limit is {limit}'**
  String cfStreak(int days, int limit);

  /// No description provided for @cfInactiveArea.
  ///
  /// In en, this message translates to:
  /// **'“{area}” is switched off'**
  String cfInactiveArea(String area);

  /// No description provided for @cfNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Not allowed to work in “{area}”'**
  String cfNotAllowed(String area);

  /// No description provided for @cfShortage.
  ///
  /// In en, this message translates to:
  /// **'“{area}” is short on {day}: {have} of {need}'**
  String cfShortage(String area, String day, int have, int need);

  /// No description provided for @puAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications?'**
  String get puAskTitle;

  /// No description provided for @puAskLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get puAskLater;

  /// No description provided for @puAskAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get puAskAllow;

  /// No description provided for @puAskHint.
  ///
  /// In en, this message translates to:
  /// **'We ask only once. You can turn them on later from the Notifications page.'**
  String get puAskHint;

  /// No description provided for @cfDayOff.
  ///
  /// In en, this message translates to:
  /// **'Working on their day off ({day})'**
  String cfDayOff(String day);

  /// No description provided for @daysOffLabel.
  ///
  /// In en, this message translates to:
  /// **'Weekly days off'**
  String get daysOffLabel;

  /// No description provided for @daysOffHelp.
  ///
  /// In en, this message translates to:
  /// **'Auto-build leaves these days free. If you place them by hand, the report shows it.'**
  String get daysOffHelp;

  /// No description provided for @reportDayOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Working on their day off'**
  String get reportDayOffTitle;

  /// No description provided for @reportDayOffNone.
  ///
  /// In en, this message translates to:
  /// **'Nobody works on their day off this week.'**
  String get reportDayOffNone;

  /// No description provided for @clearWeek.
  ///
  /// In en, this message translates to:
  /// **'Clear week'**
  String get clearWeek;

  /// No description provided for @clearWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove everyone from this week?'**
  String get clearWeekTitle;

  /// No description provided for @clearWeekBody.
  ///
  /// In en, this message translates to:
  /// **'{count} shifts will be removed so you can start from zero. Nothing is saved until you tap Save draft.'**
  String clearWeekBody(int count);

  /// No description provided for @clearWeekConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove all'**
  String get clearWeekConfirm;

  /// No description provided for @clearWeekDone.
  ///
  /// In en, this message translates to:
  /// **'Week cleared.'**
  String get clearWeekDone;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @photoChange.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get photoChange;

  /// No description provided for @photoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get photoRemove;

  /// No description provided for @photoFailed.
  ///
  /// In en, this message translates to:
  /// **'The photo was not saved. Try another picture.'**
  String get photoFailed;

  /// No description provided for @suggestion6.
  ///
  /// In en, this message translates to:
  /// **'Where are the gaps?'**
  String get suggestion6;

  /// No description provided for @suggestion7.
  ///
  /// In en, this message translates to:
  /// **'Who works tomorrow?'**
  String get suggestion7;

  /// No description provided for @suggestion8.
  ///
  /// In en, this message translates to:
  /// **'Fill the gaps'**
  String get suggestion8;

  /// No description provided for @publishChanges.
  ///
  /// In en, this message translates to:
  /// **'Publish changes'**
  String get publishChanges;

  /// No description provided for @saveEdits.
  ///
  /// In en, this message translates to:
  /// **'Save without publishing'**
  String get saveEdits;

  /// No description provided for @editsSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes saved. Employees still see the published week until you publish the changes.'**
  String get editsSaved;

  /// No description provided for @statusPublishedEdited.
  ///
  /// In en, this message translates to:
  /// **'PUBLISHED · CHANGES NOT PUBLISHED'**
  String get statusPublishedEdited;

  /// No description provided for @boardEditsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your changes are not published yet'**
  String get boardEditsTitle;

  /// No description provided for @boardEditsBody.
  ///
  /// In en, this message translates to:
  /// **'Employees still see the previous version. Publish the changes so they get the new schedule and a notification.'**
  String get boardEditsBody;

  /// No description provided for @publishedUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get publishedUpToDate;

  /// No description provided for @unpublishConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Unpublish this week?'**
  String get unpublishConfirmTitle;

  /// No description provided for @unpublishConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Employees will no longer see this week\'s schedule until you publish it again.'**
  String get unpublishConfirmBody;

  /// No description provided for @errOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check the connection and try again.'**
  String get errOffline;

  /// No description provided for @errPermission.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission for this. Sign in again or ask the admin.'**
  String get errPermission;

  /// No description provided for @errConflict.
  ///
  /// In en, this message translates to:
  /// **'This was changed from somewhere else. Load the latest version and try again.'**
  String get errConflict;

  /// No description provided for @errNotFound.
  ///
  /// In en, this message translates to:
  /// **'This item no longer exists.'**
  String get errNotFound;

  /// No description provided for @errUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again; if it keeps happening, tell the admin.'**
  String get errUnknown;

  /// No description provided for @conflictTitle.
  ///
  /// In en, this message translates to:
  /// **'The schedule was changed from somewhere else'**
  String get conflictTitle;

  /// No description provided for @conflictBody.
  ///
  /// In en, this message translates to:
  /// **'Someone saved this week (from another tab, device or admin) after you opened it. Your edits are still here. Load the latest version and your edits will be applied on top of it; then review and save or publish again.'**
  String get conflictBody;

  /// No description provided for @conflictReload.
  ///
  /// In en, this message translates to:
  /// **'Load latest and apply my edits'**
  String get conflictReload;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @conflictReapplied.
  ///
  /// In en, this message translates to:
  /// **'Latest version loaded and {count, plural, =0{no edits needed re-applying} =1{1 edit re-applied} other{{count} edits re-applied}}. Review, then save or publish again.'**
  String conflictReapplied(int count);

  /// No description provided for @durHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String durHours(int hours);

  /// No description provided for @durMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String durMinutes(int minutes);

  /// No description provided for @durHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String durHoursMinutes(int hours, int minutes);

  /// No description provided for @durHoursText.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String durHoursText(String hours);

  /// No description provided for @myCantCome.
  ///
  /// In en, this message translates to:
  /// **'Can\'t come?'**
  String get myCantCome;

  /// No description provided for @myCantComeBody.
  ///
  /// In en, this message translates to:
  /// **'Your shift is already confirmed, you don\'t need to do anything. If you can\'t come, ask your manager:'**
  String get myCantComeBody;

  /// No description provided for @myAskDayOff.
  ///
  /// In en, this message translates to:
  /// **'Ask for a day off'**
  String get myAskDayOff;

  /// No description provided for @myAskSwap.
  ///
  /// In en, this message translates to:
  /// **'Ask to swap with a colleague'**
  String get myAskSwap;

  /// No description provided for @cfTooLong.
  ///
  /// In en, this message translates to:
  /// **'Works {hours} h in a row (two shifts back to back); the limit is {limit} h'**
  String cfTooLong(String hours, String limit);

  /// No description provided for @cfShortRest.
  ///
  /// In en, this message translates to:
  /// **'Only {hours} h of rest between two shifts; at least {limit} h needed'**
  String cfShortRest(String hours, String limit);

  /// No description provided for @blkDailyHours.
  ///
  /// In en, this message translates to:
  /// **'Would work two shifts back to back'**
  String get blkDailyHours;

  /// No description provided for @ntShiftAssigned.
  ///
  /// In en, this message translates to:
  /// **'You have a new shift'**
  String get ntShiftAssigned;

  /// No description provided for @decisionApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get decisionApprove;

  /// No description provided for @decisionReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get decisionReject;

  /// No description provided for @decisionNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Note to the employee (optional)'**
  String get decisionNotesLabel;

  /// No description provided for @leaveApproveTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve this leave?'**
  String get leaveApproveTitle;

  /// No description provided for @leaveRejectTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject this leave?'**
  String get leaveRejectTitle;

  /// No description provided for @leaveNoShifts.
  ///
  /// In en, this message translates to:
  /// **'{name} has no shifts during this leave.'**
  String leaveNoShifts(String name);

  /// No description provided for @leaveShiftsIntro.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{name} has 1 shift during this leave. Choose who covers it, or leave it empty to fill later.} other{{name} has {count} shifts during this leave. Choose who covers each one, or leave it empty to fill later.}}'**
  String leaveShiftsIntro(int count, String name);

  /// No description provided for @leaveGapOption.
  ///
  /// In en, this message translates to:
  /// **'Leave it empty'**
  String get leaveGapOption;

  /// No description provided for @leaveNoOneFree.
  ///
  /// In en, this message translates to:
  /// **'Nobody is free for this shift — it will stay empty.'**
  String get leaveNoOneFree;

  /// No description provided for @leaveApprovedDone.
  ///
  /// In en, this message translates to:
  /// **'Leave approved. Handed over: {moved}. Left empty: {gaps}.'**
  String leaveApprovedDone(int moved, int gaps);

  /// No description provided for @requestRejectedDone.
  ///
  /// In en, this message translates to:
  /// **'Request rejected. The employee was notified.'**
  String get requestRejectedDone;

  /// No description provided for @swapApproveTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve this swap?'**
  String get swapApproveTitle;

  /// No description provided for @swapRejectTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject this swap?'**
  String get swapRejectTitle;

  /// No description provided for @swapWhoTakes.
  ///
  /// In en, this message translates to:
  /// **'Who takes this shift?'**
  String get swapWhoTakes;

  /// No description provided for @swapRequestedBusy.
  ///
  /// In en, this message translates to:
  /// **'{name}, whom the employee asked for, can\'t take it: {reason}'**
  String swapRequestedBusy(String name, String reason);

  /// No description provided for @swapNoOneFree.
  ///
  /// In en, this message translates to:
  /// **'Nobody can take this shift without breaking a rule. You can reject the request or change the schedule by hand.'**
  String get swapNoOneFree;

  /// No description provided for @swapShiftGone.
  ///
  /// In en, this message translates to:
  /// **'This shift is no longer on the schedule, so it can\'t be swapped.'**
  String get swapShiftGone;

  /// No description provided for @swapApprovedDone.
  ///
  /// In en, this message translates to:
  /// **'Done. {name} now has the shift, and both were notified.'**
  String swapApprovedDone(String name);

  /// No description provided for @swapAskedFor.
  ///
  /// In en, this message translates to:
  /// **'Asked for: {name}'**
  String swapAskedFor(String name);

  /// No description provided for @swapPickColleague.
  ///
  /// In en, this message translates to:
  /// **'A colleague (optional)'**
  String get swapPickColleague;

  /// No description provided for @swapAnyColleague.
  ///
  /// In en, this message translates to:
  /// **'Anyone free — the manager picks'**
  String get swapAnyColleague;

  /// No description provided for @swapColleagueHint.
  ///
  /// In en, this message translates to:
  /// **'Only colleagues free at that time are listed.'**
  String get swapColleagueHint;

  /// No description provided for @managerNote.
  ///
  /// In en, this message translates to:
  /// **'Manager\'s note: {note}'**
  String managerNote(String note);

  /// No description provided for @leaveShiftsUnknown.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check this employee\'s shifts. Approving won\'t change the schedule.'**
  String get leaveShiftsUnknown;

  /// No description provided for @publishProblemsTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 problem must be fixed} other{{count} problems must be fixed}}'**
  String publishProblemsTitle(int count);

  /// No description provided for @publishProblemsMore.
  ///
  /// In en, this message translates to:
  /// **'…and {count} more.'**
  String publishProblemsMore(int count);

  /// No description provided for @publishProblemsAsk.
  ///
  /// In en, this message translates to:
  /// **'Employees will get this schedule as it is. Publish anyway?'**
  String get publishProblemsAsk;

  /// No description provided for @publishProblemsBlocked.
  ///
  /// In en, this message translates to:
  /// **'Publishing is blocked until these are fixed (Scheduling rules).'**
  String get publishProblemsBlocked;

  /// No description provided for @publishProblemsFix.
  ///
  /// In en, this message translates to:
  /// **'Go back and fix'**
  String get publishProblemsFix;

  /// No description provided for @publishAnyway.
  ///
  /// In en, this message translates to:
  /// **'Publish anyway'**
  String get publishAnyway;

  /// No description provided for @sectionDailyRules.
  ///
  /// In en, this message translates to:
  /// **'Daily hours and rest'**
  String get sectionDailyRules;

  /// No description provided for @baseDailyHoursLabel.
  ///
  /// In en, this message translates to:
  /// **'Normal working day (hours); more counts as extra'**
  String get baseDailyHoursLabel;

  /// No description provided for @maxDailyHoursLabel.
  ///
  /// In en, this message translates to:
  /// **'Most hours in a row (two shifts back to back)'**
  String get maxDailyHoursLabel;

  /// No description provided for @minRestHoursLabel.
  ///
  /// In en, this message translates to:
  /// **'Least rest between two shifts (hours)'**
  String get minRestHoursLabel;

  /// No description provided for @allowDoubleShiftsLabel.
  ///
  /// In en, this message translates to:
  /// **'Allow doubles'**
  String get allowDoubleShiftsLabel;

  /// No description provided for @allowDoubleShiftsDesc.
  ///
  /// In en, this message translates to:
  /// **'When on, the two limits above are not checked.'**
  String get allowDoubleShiftsDesc;

  /// No description provided for @blockPublishLabel.
  ///
  /// In en, this message translates to:
  /// **'Block publishing while there are must-fix problems'**
  String get blockPublishLabel;

  /// No description provided for @blockPublishDesc.
  ///
  /// In en, this message translates to:
  /// **'When off, publishing lists the problems and asks you to confirm.'**
  String get blockPublishDesc;

  /// No description provided for @shiftTemplate.
  ///
  /// In en, this message translates to:
  /// **'Shift'**
  String get shiftTemplate;

  /// No description provided for @customTimeOption.
  ///
  /// In en, this message translates to:
  /// **'Custom time'**
  String get customTimeOption;

  /// No description provided for @shiftsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No shifts} =1{1 shift} other{{count} shifts}}'**
  String shiftsCount(int count);

  /// No description provided for @puHowButton.
  ///
  /// In en, this message translates to:
  /// **'How to turn them on'**
  String get puHowButton;

  /// No description provided for @puHowTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn notifications back on'**
  String get puHowTitle;

  /// No description provided for @puHowSteps.
  ///
  /// In en, this message translates to:
  /// **'1. Tap the lock (or settings) icon next to the site address.\n2. Open Notifications and choose Allow.\n3. Come back here and tap \"I turned them on\".\n\nOn a phone app from the Home Screen: open the phone\'s Settings, then Notifications, find this app and allow it.'**
  String get puHowSteps;

  /// No description provided for @puCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'I turned them on'**
  String get puCheckAgain;

  /// No description provided for @lateCheckInTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re late'**
  String get lateCheckInTitle;

  /// No description provided for @lateCheckInBody.
  ///
  /// In en, this message translates to:
  /// **'Your shift started {late} ago. Checking in now records the lateness, and your manager will see it. Tell them the reason directly if you need to.'**
  String lateCheckInBody(String late);

  /// No description provided for @checkInNow.
  ///
  /// In en, this message translates to:
  /// **'Check in now'**
  String get checkInNow;

  /// No description provided for @rmStale.
  ///
  /// In en, this message translates to:
  /// **'Notifications have not been sent since {when}. Employees won\'t get reminders or schedule alerts until the sender runs again: on GitHub open Actions → Reminders → Run workflow.'**
  String rmStale(String when);

  /// No description provided for @rmStaleTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications stopped'**
  String get rmStaleTitle;

  /// No description provided for @rmOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Notification settings'**
  String get rmOpenSettings;

  /// No description provided for @navWhoIsIn.
  ///
  /// In en, this message translates to:
  /// **'Who\'s at the hospital'**
  String get navWhoIsIn;

  /// No description provided for @prNote.
  ///
  /// In en, this message translates to:
  /// **'We check where you are only when you open the app, to know if you\'re at the hospital or not.'**
  String get prNote;

  /// No description provided for @prNoteOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get prNoteOk;

  /// No description provided for @prInside.
  ///
  /// In en, this message translates to:
  /// **'Inside'**
  String get prInside;

  /// No description provided for @prOutside.
  ///
  /// In en, this message translates to:
  /// **'Outside'**
  String get prOutside;

  /// No description provided for @prNotToday.
  ///
  /// In en, this message translates to:
  /// **'Hasn\'t opened the app today'**
  String get prNotToday;

  /// No description provided for @prLocationOff.
  ///
  /// In en, this message translates to:
  /// **'Location is off'**
  String get prLocationOff;

  /// No description provided for @prEntered.
  ///
  /// In en, this message translates to:
  /// **'In {time}'**
  String prEntered(String time);

  /// No description provided for @prLeft.
  ///
  /// In en, this message translates to:
  /// **'Out {time}'**
  String prLeft(String time);

  /// No description provided for @prUpdatedNow.
  ///
  /// In en, this message translates to:
  /// **'Updated just now'**
  String get prUpdatedNow;

  /// No description provided for @prUpdatedAgo.
  ///
  /// In en, this message translates to:
  /// **'Last update {ago} ago'**
  String prUpdatedAgo(String ago);

  /// No description provided for @prUpdatedOn.
  ///
  /// In en, this message translates to:
  /// **'Last update {when}'**
  String prUpdatedOn(String when);

  /// No description provided for @prInsideNow.
  ///
  /// In en, this message translates to:
  /// **'At the hospital now: {count}'**
  String prInsideNow(int count);

  /// No description provided for @prHonest.
  ///
  /// In en, this message translates to:
  /// **'Each status is from the last time the employee opened the app or pressed check-in/out.'**
  String get prHonest;

  /// No description provided for @prCardHint.
  ///
  /// In en, this message translates to:
  /// **'From the last time each employee opened the app'**
  String get prCardHint;

  /// No description provided for @prSearch.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get prSearch;

  /// No description provided for @prFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get prFilterAll;

  /// No description provided for @prNoOne.
  ///
  /// In en, this message translates to:
  /// **'No one here'**
  String get prNoOne;

  /// No description provided for @prTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get prTodayTitle;

  /// No description provided for @prOpenMap.
  ///
  /// In en, this message translates to:
  /// **'Open on the map'**
  String get prOpenMap;

  /// No description provided for @prByOpen.
  ///
  /// In en, this message translates to:
  /// **'Opened the app'**
  String get prByOpen;

  /// No description provided for @prByCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Checked in'**
  String get prByCheckIn;

  /// No description provided for @prByCheckOut.
  ///
  /// In en, this message translates to:
  /// **'Checked out'**
  String get prByCheckOut;

  /// No description provided for @prPlaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Hospital location'**
  String get prPlaceTitle;

  /// No description provided for @prPlaceHint.
  ///
  /// In en, this message translates to:
  /// **'Used to show who is at the hospital. The employee\'s location is read only when they open the app or press check-in/out.'**
  String get prPlaceHint;

  /// No description provided for @prPlaceNotSet.
  ///
  /// In en, this message translates to:
  /// **'The hospital location is not set yet.'**
  String get prPlaceNotSet;

  /// No description provided for @prOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Set it in settings'**
  String get prOpenSettings;

  /// No description provided for @prUseHere.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get prUseHere;

  /// No description provided for @prHereDone.
  ///
  /// In en, this message translates to:
  /// **'Location taken (accurate to about {meters} m). Press Save.'**
  String prHereDone(int meters);

  /// No description provided for @prHereFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get your location. Allow location in the browser, or type the numbers.'**
  String get prHereFailed;

  /// No description provided for @prLat.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get prLat;

  /// No description provided for @prLng.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get prLng;

  /// No description provided for @prRadius.
  ///
  /// In en, this message translates to:
  /// **'Distance that counts as inside (meters)'**
  String get prRadius;

  /// No description provided for @prBadPoint.
  ///
  /// In en, this message translates to:
  /// **'Check the latitude and longitude numbers.'**
  String get prBadPoint;

  /// No description provided for @prSaved.
  ///
  /// In en, this message translates to:
  /// **'Hospital location saved'**
  String get prSaved;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
