// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'جدول الاستقبال';

  @override
  String get startingApp => 'جارٍ تشغيل جدول الاستقبال…';

  @override
  String get firebaseInitFailed =>
      'البرنامج معرفش يشتغل. اتأكد من النت واعمل تحديث للصفحة.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get delete => 'حذف';

  @override
  String get edit => 'تعديل';

  @override
  String get add => 'إضافة';

  @override
  String get submit => 'إرسال';

  @override
  String get yes => 'نعم';

  @override
  String get no => 'لا';

  @override
  String get required => 'مطلوب';

  @override
  String errorPrefix(String error) {
    return 'خطأ: $error';
  }

  @override
  String operationFailed(String error) {
    return 'فشلت العملية: $error';
  }

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get loginToContinue => 'سجّل الدخول للمتابعة';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get emailRequired => 'البريد الإلكتروني مطلوب';

  @override
  String get passwordRequired => 'كلمة المرور مطلوبة';

  @override
  String get invalidEmail => 'بريد إلكتروني غير صالح';

  @override
  String get passwordTooShort => 'كلمة المرور قصيرة جداً';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get logoutConfirm => 'هل أنت متأكد أنك تريد تسجيل الخروج؟';

  @override
  String get authWrongEmailOrPassword =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة. حاول مرة أخرى.';

  @override
  String get authInvalidEmail => 'عنوان البريد الإلكتروني غير صالح.';

  @override
  String get authAccountDisabled => 'تم تعطيل هذا الحساب.';

  @override
  String get authTooManyAttempts =>
      'محاولات كثيرة جداً. انتظر قليلاً ثم حاول مرة أخرى.';

  @override
  String get authNetworkError =>
      'خطأ في الشبكة. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get authEmailSigninDisabled =>
      'الدخول بالإيميل مقفول في البرنامج ده. كلّم اللي ركّب البرنامج.';

  @override
  String get authSigninFailedGeneric =>
      'فشل تسجيل الدخول. تحقق من البريد الإلكتروني وكلمة المرور ثم حاول مرة أخرى.';

  @override
  String authSigninFailedCode(String code) {
    return 'فشل تسجيل الدخول ($code).';
  }

  @override
  String authFailed(String error) {
    return 'فشلت المصادقة: $error';
  }

  @override
  String get navDashboard => 'الرئيسية';

  @override
  String get navEmployees => 'الموظفون';

  @override
  String get navAreas => 'المناطق';

  @override
  String get navShifts => 'الورديات';

  @override
  String get navStaffing => 'احتياجات الموظفين';

  @override
  String get navSchedules => 'الجداول';

  @override
  String get navAiAssistant => 'المساعد الذكي';

  @override
  String get navLeaves => 'الإجازات';

  @override
  String get navSwaps => 'تبديل الورديات';

  @override
  String get navAttendance => 'الحضور';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get navMySchedule => 'جدولي';

  @override
  String get navAvailability => 'التوفر';

  @override
  String get navNotifications => 'الإشعارات';

  @override
  String get adminDashboardTitle => 'لوحة تحكم المسؤول';

  @override
  String get keyMetrics => 'المؤشرات الرئيسية';

  @override
  String get quickActions => 'إجراءات سريعة';

  @override
  String get activeEmployees => 'الموظفون النشطون';

  @override
  String get scheduledToday => 'المجدولون اليوم';

  @override
  String get requiredToday => 'المطلوب اليوم';

  @override
  String get coverage => 'نسبة التغطية';

  @override
  String get understaffedAreas => 'مناطق ناقصة الموظفين';

  @override
  String get overstaffedAreas => 'مناطق فائضة الموظفين';

  @override
  String get scheduleConflicts => 'تعارضات الجدول';

  @override
  String get pendingRequests => 'طلبات معلقة';

  @override
  String get totalWeeklyHours => 'إجمالي الساعات الأسبوعية';

  @override
  String get overtime => 'الساعات الإضافية';

  @override
  String get lateToday => 'تأخير اليوم';

  @override
  String get absences => 'الغيابات';

  @override
  String todaysCoverage(String date) {
    return 'تغطية اليوم — $date';
  }

  @override
  String get noRequirementsToday => 'لا توجد احتياجات موظفين محددة لليوم.';

  @override
  String get colArea => 'المنطقة';

  @override
  String get colRequired => 'المطلوب';

  @override
  String get colScheduled => 'المجدول';

  @override
  String get colStatus => 'الحالة';

  @override
  String get statusCovered => 'مغطاة';

  @override
  String get statusOverstaffed => 'فائضة';

  @override
  String get statusUnderstaffed => 'ناقصة';

  @override
  String weeklyWorkload(String date) {
    return 'حجم العمل الأسبوعي ($date)';
  }

  @override
  String teamAverage(String hours) {
    return 'متوسط الفريق: $hours س';
  }

  @override
  String get redRowsNote =>
      'الصفوف الحمراء بها حمل أعلى بكثير من متوسط الفريق (أكثر من 30% فوق المتوسط) أو ساعات إضافية أو حمل متواصل مفرط.';

  @override
  String get noScheduleDataWeek => 'لا توجد بيانات جدول لهذا الأسبوع.';

  @override
  String get colHours => 'ساعات';

  @override
  String get colDays => 'أيام';

  @override
  String get colNights => 'ليالٍ';

  @override
  String get colWeekend => 'عطلة';

  @override
  String get colLong => 'طويلة';

  @override
  String get colOvertime => 'إضافي';

  @override
  String get myDashboardTitle => 'لوحتي';

  @override
  String get welcomeBack => 'مرحباً بعودتك!';

  @override
  String get noPublishedWeek => 'لم يتم نشر جدول لهذا الأسبوع بعد.';

  @override
  String get mySchedule => 'جدولي';

  @override
  String get setAvailability => 'تحديد التوفر';

  @override
  String get leaveDayOff => 'إجازة / يوم راحة';

  @override
  String get swapShift => 'تبديل وردية';

  @override
  String get myAttendance => 'حضوري';

  @override
  String get employeesTitle => 'الموظفون';

  @override
  String get searchEmployeesHint => 'ابحث عن الموظفين...';

  @override
  String get hideInactive => 'إخفاء غير النشطين';

  @override
  String get showInactive => 'إظهار غير النشطين';

  @override
  String get addEmployee => 'إضافة موظف';

  @override
  String get noEmployeesFound => 'لا يوجد موظفون';

  @override
  String get colCode => 'الكود';

  @override
  String get colName => 'الاسم';

  @override
  String get colEmail => 'البريد الإلكتروني';

  @override
  String get colMaxHours => 'أقصى ساعات';

  @override
  String get colAllowedAreas => 'المناطق المسموحة';

  @override
  String get colActions => 'إجراءات';

  @override
  String get allAreas => 'كل المناطق';

  @override
  String get active => 'نشط';

  @override
  String get inactive => 'غير نشط';

  @override
  String get deactivate => 'إيقاف';

  @override
  String get activate => 'تنشيط';

  @override
  String get editEmployee => 'تعديل الموظف';

  @override
  String get firstName => 'الاسم الأول *';

  @override
  String get lastName => 'اسم العائلة *';

  @override
  String get employeeCode => 'كود الموظف';

  @override
  String get phone => 'الهاتف';

  @override
  String get maxWeeklyHours => 'أقصى ساعات أسبوعية';

  @override
  String get hireDate => 'تاريخ التعيين';

  @override
  String get allowedAreas => 'المناطق المسموحة';

  @override
  String get allowedAreasHint => 'اتركها جميعاً بدون تحديد للسماح بكل المناطق.';

  @override
  String get notes => 'ملاحظات';

  @override
  String get shiftTemplatesTitle => 'قوالب الورديات';

  @override
  String get noTemplatesYet =>
      'لا توجد قوالب ورديات بعد.\nالقوالب اختصارات — الجداول تخزن دائماً أوقات البداية والنهاية الفعلية.';

  @override
  String get colStart => 'البداية';

  @override
  String get colEnd => 'النهاية';

  @override
  String get colDuration => 'المدة';

  @override
  String get colOvernight => 'ليلية';

  @override
  String get colActive => 'نشط';

  @override
  String get plusOneDay => '(+يوم)';

  @override
  String get deleteTemplateTitle => 'حذف القالب؟';

  @override
  String deleteTemplateBody(String name) {
    return 'سيتم إزالة \"$name\". الجداول الحالية لن تتأثر.';
  }

  @override
  String get addShiftTemplate => 'إضافة قالب وردية';

  @override
  String get editShiftTemplate => 'تعديل قالب الوردية';

  @override
  String get templateName => 'اسم القالب *';

  @override
  String get startTime => 'وقت البداية';

  @override
  String get endTime => 'وقت النهاية';

  @override
  String get durationHours => 'المدة (ساعات)';

  @override
  String endsAt(String time) {
    return 'تنتهي في $time';
  }

  @override
  String get nextDay => '(اليوم التالي)';

  @override
  String get overnightShift => 'وردية ليلية';

  @override
  String get color => 'اللون';

  @override
  String get staffingTitle => 'احتياجات الموظفين';

  @override
  String get addRequirement => 'إضافة احتياج';

  @override
  String get noRequirements =>
      'لا توجد احتياجات محددة. أضف احتياجات التغطية لكل منطقة ويوم ونطاق زمني.';

  @override
  String get colDay => 'اليوم';

  @override
  String get colTimeWindow => 'النطاق الزمني';

  @override
  String get duplicate => 'نسخ';

  @override
  String get deleteRequirementTitle => 'حذف الاحتياج؟';

  @override
  String get deleteRequirementBody => 'سيتم إزالة احتياج الموظفين هذا.';

  @override
  String get editRequirement => 'تعديل الاحتياج';

  @override
  String get dayOfWeek => 'يوم الأسبوع';

  @override
  String get windowStart => 'بداية النطاق';

  @override
  String get windowEnd => 'نهاية النطاق';

  @override
  String get midnightNote =>
      'إذا كانت النهاية قبل البداية أو مساوية لها، يمتد النطاق عبر منتصف الليل (مثال: 22:00 → 06:00).';

  @override
  String get requiredEmployees => 'عدد الموظفين المطلوب';

  @override
  String requiredCountLabel(String count) {
    return 'المطلوب: $count';
  }

  @override
  String get aiAssistantTitle => 'المساعد الذكي للجدولة';

  @override
  String get suggestion1 => 'أحمد إجازة يوم التلات';

  @override
  String get suggestion2 => 'انقل محمد للعيادات يوم الأربع';

  @override
  String get suggestion3 => 'عاوز 2 زيادة من 8 الصبح لـ 3 العصر يوم الخميس';

  @override
  String get suggestion4 => 'ما تحطش مينا بالليل الأسبوع ده';

  @override
  String get suggestion5 => 'ابني الجدول من الصفر';

  @override
  String get assistantHint =>
      'اكتب زي ما بتتكلم: «أحمد إجازة بكره» أو «مين شغال الخميس؟»';

  @override
  String get assistantEmptyState =>
      'قولّي عاوز تغيّر إيه في الجدول، أو اسألني عنه.\nأنا بفهم العامي. مفيش حاجة بتتغيّر غير لما توافق.';

  @override
  String get loadWeekFirst => 'حمّل أسبوعاً في الجدول أولاً.';

  @override
  String get iUnderstood => 'فهمت:';

  @override
  String get validationLabel => 'التحقق';

  @override
  String get noBlockingConflicts => 'لا توجد تعارضات مانعة';

  @override
  String issuesFound(String count) {
    return '$count مشكلة/مشاكل';
  }

  @override
  String coveragePercent(String percent) {
    return 'التغطية $percent%';
  }

  @override
  String get preview => 'معاينة';

  @override
  String get discard => 'تجاهل';

  @override
  String get discardedMsg => 'تم التجاهل — لم يتم تطبيق أي تغييرات.';

  @override
  String get proposedChanges => 'التغييرات المقترحة';

  @override
  String get coverageAfterChange => 'التغطية بعد التغيير';

  @override
  String get valid => 'صالح';

  @override
  String get needsReview => 'يحتاج مراجعة';

  @override
  String addedCount(String count) {
    return 'مضاف ($count)';
  }

  @override
  String removedCount(String count) {
    return 'محذوف ($count)';
  }

  @override
  String modifiedCount(String count) {
    return 'معدّل ($count)';
  }

  @override
  String get validationFindings => 'نتائج التحقق';

  @override
  String get noConflicts => 'لا توجد تعارضات.';

  @override
  String get approveApplyDraft => 'موافقة وتطبيق كمسودة';

  @override
  String get appliedToDraft =>
      'تم تطبيق التغييرات على المسودة. راجعها في الجدول واحفظ/انشر عندما تكون جاهزاً.';

  @override
  String get areasTitle => 'إدارة المناطق';

  @override
  String get noAreasYet => 'لا توجد مناطق محددة بعد';

  @override
  String get addFirstArea => 'أضف أول منطقة استقبال';

  @override
  String get noDescription => 'لا يوجد وصف';

  @override
  String get addArea => 'إضافة منطقة';

  @override
  String get editArea => 'تعديل المنطقة';

  @override
  String get name => 'الاسم';

  @override
  String get description => 'الوصف';

  @override
  String get iconOptional => 'الأيقونة (اختياري)';

  @override
  String get deleteAreaTitle => 'حذف المنطقة';

  @override
  String deleteAreaConfirm(String name) {
    return 'هل أنت متأكد أنك تريد حذف \"$name\"؟';
  }

  @override
  String get schedulingRulesTitle => 'قواعد الجدولة';

  @override
  String get settingsSaved => 'تم حفظ الإعدادات';

  @override
  String get sectionHoursLimits => 'الساعات والحدود';

  @override
  String get maxWeeklyHoursDefault => 'أقصى ساعات أسبوعية (افتراضي)';

  @override
  String get maxOvertimePerWeek => 'أقصى ساعات إضافية أسبوعياً';

  @override
  String get minRestHours => 'أقل ساعات راحة بين الورديات';

  @override
  String get maxConsecutiveDays => 'أقصى أيام عمل متتالية';

  @override
  String get sectionPractices => 'ممارسات الجدولة المسموحة';

  @override
  String get allowOverride => 'السماح بالتجاوز';

  @override
  String get allowOverrideDesc =>
      'يجوز للمسؤول الاحتفاظ بتعيينات تخالف التحذيرات';

  @override
  String get allowLongShifts => 'السماح بالورديات الطويلة (≥ 12 ساعة)';

  @override
  String get allowSplitShifts => 'السماح بالورديات المجزأة';

  @override
  String get allowCustomSchedules => 'السماح بالجداول المخصصة';

  @override
  String get allowCustomSchedulesDesc =>
      'أوقات بداية/نهاية مخصصة خارج قوالب الورديات';

  @override
  String get sectionGeneral => 'عام';

  @override
  String get workingHoursStart => 'بداية ساعات العمل';

  @override
  String get workingHoursEnd => 'نهاية ساعات العمل';

  @override
  String get timezone => 'المنطقة الزمنية';

  @override
  String get weekStartsOn => 'يبدأ الأسبوع في';

  @override
  String get monday => 'الاثنين';

  @override
  String get sunday => 'الأحد';

  @override
  String get enableAttendanceTracking => 'تفعيل تتبع الحضور';

  @override
  String get languageSection => 'اللغة';

  @override
  String get language => 'اللغة';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'English';

  @override
  String get weeklyScheduleTitle => 'الجدول الأسبوعي';

  @override
  String get addShift => 'إضافة وردية';

  @override
  String get unsavedChanges => 'تغييرات غير محفوظة';

  @override
  String get employee => 'الموظف';

  @override
  String get copyDayTooltip => 'انسخ هذا اليوم إلى يوم آخر';

  @override
  String get longShift => 'وردية طويلة';

  @override
  String get splitShift => 'تقسيم الوردية';

  @override
  String get draftGeneratedValid => 'تم إنشاء المسودة — تم التحقق بدون تعارضات';

  @override
  String get draftGeneratedReview =>
      'تم إنشاء المسودة — راجع التقرير للمتطلبات غير المستوفاة';

  @override
  String get concurrentModification =>
      'مسؤول آخر عدّل هذا الجدول. أعد تحميل الأسبوع للحصول على تغييراته.';

  @override
  String get generate => 'إنشاء';

  @override
  String get copyPrevWeek => 'نسخ الأسبوع السابق';

  @override
  String get bulkAssign => 'تعيين جماعي';

  @override
  String get saveDraft => 'حفظ المسودة';

  @override
  String get draftSaved => 'تم حفظ المسودة';

  @override
  String get validate => 'تحقق';

  @override
  String get noConflictsFound => 'لا توجد تعارضات';

  @override
  String conflictCount(String count) {
    return 'تم اكتشاف $count تعارض/تعارضات';
  }

  @override
  String get unpublish => 'إلغاء النشر';

  @override
  String get publish => 'نشر';

  @override
  String get newVersion => 'إصدار جديد';

  @override
  String get templates => 'قوالب';

  @override
  String get splitTheShiftAt => 'قسّم الوردية عند:';

  @override
  String get splitTime => 'وقت التقسيم';

  @override
  String get split => 'تقسيم';

  @override
  String get copyDay => 'نسخ اليوم';

  @override
  String get copyAllShiftsFrom => 'انسخ كل ورديات هذا اليوم إلى:';

  @override
  String get copy => 'نسخ';

  @override
  String get statusDraft => 'مسودة';

  @override
  String get statusPublished => 'منشور';

  @override
  String get statusArchived => 'مؤرشف';

  @override
  String get statusOverridden => 'متجاوز';

  @override
  String get nightShift => 'وردية ليلية';

  @override
  String get morningShift => 'وردية صباحية';

  @override
  String get eveningShift => 'وردية مسائية';

  @override
  String get lateShift => 'وردية متأخرة';

  @override
  String get noPublishedWeekYet => 'لا يوجد جدول منشور لهذا الأسبوع بعد.';

  @override
  String get noShiftsWeek => 'لا ورديات مسندة هذا الأسبوع.';

  @override
  String get colShift => 'الوردية';

  @override
  String get colDate => 'التاريخ';

  @override
  String get dayMon => 'الاثنين';

  @override
  String get dayTue => 'الثلاثاء';

  @override
  String get dayWed => 'الأربعاء';

  @override
  String get dayThu => 'الخميس';

  @override
  String get dayFri => 'الجمعة';

  @override
  String get daySat => 'السبت';

  @override
  String get daySun => 'الأحد';

  @override
  String get dayShortMon => 'اثنين';

  @override
  String get dayShortTue => 'ثلاثاء';

  @override
  String get dayShortWed => 'أربعاء';

  @override
  String get dayShortThu => 'خميس';

  @override
  String get dayShortFri => 'جمعة';

  @override
  String get dayShortSat => 'سبت';

  @override
  String get dayShortSun => 'أحد';

  @override
  String get leaveTitle => 'الإجازة وراحة اليوم';

  @override
  String get newRequest => 'طلب جديد';

  @override
  String get requestDayOff => 'طلب يوم راحة';

  @override
  String get noRequestsYet => 'لا توجد طلبات بعد.';

  @override
  String get vacation => 'إجازة سنوية';

  @override
  String get sickLeave => 'إجازة مرضية';

  @override
  String get personal => 'إجازة شخصية';

  @override
  String get leaveTypeOther => 'إجازة';

  @override
  String get statusPending => 'معلق';

  @override
  String get statusApproved => 'مقبول';

  @override
  String get statusRejected => 'مرفوض';

  @override
  String get statusCancelled => 'ملغي';

  @override
  String get requestDayOffTitle => 'طلب يوم راحة';

  @override
  String get requestLeaveTitle => 'طلب إجازة';

  @override
  String get type => 'النوع';

  @override
  String get dayOffNote =>
      'سيتم اعتبار يومك المطلوب غير متاح حتى يوافق المسؤول.';

  @override
  String get day => 'اليوم';

  @override
  String get from => 'من';

  @override
  String get to => 'إلى';

  @override
  String get notesOptional => 'ملاحظات (اختياري)';

  @override
  String get leaveRequestsTitle => 'طلبات الإجازة';

  @override
  String get noLeaveRequests => 'لا توجد طلبات إجازة.';

  @override
  String employeeIdLabel(String id) {
    return 'الموظف $id';
  }

  @override
  String get noNotes => 'لا ملاحظات';

  @override
  String get approve => 'قبول';

  @override
  String get reject => 'رفض';

  @override
  String get leaveApprovedTitle => 'تم قبول الإجازة';

  @override
  String get leaveRejectedTitle => 'تم رفض الإجازة';

  @override
  String leaveApprovedBody(String type, String date) {
    return 'تم قبول طلب $type الخاص بك بدءاً من $date.';
  }

  @override
  String leaveRejectedBody(String type, String date) {
    return 'تم رفض طلب $type الخاص بك بدءاً من $date.';
  }

  @override
  String get requestSwap => 'طلب تبديل';

  @override
  String get noUpcomingShiftsSwap => 'لا توجد ورديات قادمة لتبديلها.';

  @override
  String get noSwapRequestsYet => 'لا توجد طلبات تبديل بعد.';

  @override
  String shiftOn(String datetime) {
    return 'وردية يوم $datetime';
  }

  @override
  String requestedOn(String date) {
    return 'تم الطلب في $date';
  }

  @override
  String get requestShiftSwap => 'طلب تبديل وردية';

  @override
  String get selectYourShift => 'اختر وردیتك:';

  @override
  String get reasonColleague => 'السبب / الزميل المفضل (اختياري)';

  @override
  String get swapApprovalNote => 'لا يسري التبديل إلا بعد موافقة المسؤول.';

  @override
  String get swapRequestsTitle => 'طلبات التبديل';

  @override
  String get noSwapRequests => 'لا توجد طلبات تبديل.';

  @override
  String employeeShiftLabel(String id, String datetime) {
    return 'الموظف $id • وردية $datetime';
  }

  @override
  String get swapApprovedTitle => 'تم قبول التبديل';

  @override
  String get swapRejectedTitle => 'تم رفض التبديل';

  @override
  String swapApprovedBody(String date) {
    return 'تم قبول تبديل وردیتك في $date.';
  }

  @override
  String swapRejectedBody(String date) {
    return 'تم رفض طلب تبديل ورديتك يوم $date.';
  }

  @override
  String get myAvailabilityTitle => 'توفري';

  @override
  String get addLabel => 'إضافة';

  @override
  String get noAvailabilityEntries =>
      'لا توجد إدخالات توفر. أضف أوقات عدم التوفر أو التوفر.';

  @override
  String get available => 'متاح';

  @override
  String get unavailable => 'غير متاح';

  @override
  String get recurringLabel => '(متكرر)';

  @override
  String get setAvailabilityTitle => 'تحديد التوفر';

  @override
  String get date => 'التاريخ';

  @override
  String get repeatWeeklyOn => 'تكرار أسبوعياً في:';

  @override
  String get myAttendanceTitle => 'حضوري';

  @override
  String workingSince(String time) {
    return 'يعمل منذ $time';
  }

  @override
  String lateMinutesLabel(String minutes) {
    return '($minutes د تأخير)';
  }

  @override
  String plannedEnd(String time) {
    return 'النهاية المخططة $time';
  }

  @override
  String get checkOut => 'تسجيل الخروج';

  @override
  String get noAttendanceRecords =>
      'لا توجد سجلات حضور.\nيتم إنشاء السجلات تلقائياً من الجداول المنشورة.';

  @override
  String lateChip(String minutes) {
    return 'تأخير $minutes د';
  }

  @override
  String earlyLeaveChip(String minutes) {
    return 'انصراف مبكر $minutes د';
  }

  @override
  String overtimeChip(String minutes) {
    return 'وقت إضافي +$minutes د';
  }

  @override
  String get checkIn => 'تسجيل الحضور';

  @override
  String get planned => 'مخطط';

  @override
  String get actual => 'فعلي';

  @override
  String noteLabel(String notes) {
    return 'ملاحظة: $notes';
  }

  @override
  String get statusPresent => 'حاضر';

  @override
  String get statusLate => 'متأخر';

  @override
  String get statusEarlyLeave => 'انصراف مبكر';

  @override
  String get statusAbsent => 'غائب';

  @override
  String get statusScheduled => 'مجدول';

  @override
  String get summaryEarly => 'مبكر';

  @override
  String get attendanceTitle => 'الحضور';

  @override
  String get syncFromSchedule => 'مزامنة من الجدول المنشور';

  @override
  String get noRecordsWeek => 'لا توجد سجلات حضور هذا الأسبوع.';

  @override
  String get colPlanned => 'مخطط';

  @override
  String get colActual => 'فعلي';

  @override
  String get colEarly => 'مبكر';

  @override
  String get markAbsent => 'تعيين كغائب';

  @override
  String get addNote => 'إضافة ملاحظة';

  @override
  String get markedAbsentNote => 'تم التعيين كغائب بواسطة المسؤول';

  @override
  String get noNotificationsYet => 'لا توجد إشعارات بعد.';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get noConflictsDetected => 'لا توجد تعارضات';

  @override
  String get conflictsDetected => 'تعارضات مكتشفة';

  @override
  String get overridden => 'متجاوز';

  @override
  String employeeColon(String name) {
    return 'الموظف: $name';
  }

  @override
  String areaColon(String name) {
    return 'المنطقة: $name';
  }

  @override
  String get draftGeneratedTitle => 'تم إنشاء المسودة — مسودة فقط';

  @override
  String get couldNotSatisfy => 'لم يتمكن من تلبية';

  @override
  String get noBlockingIssues => 'لا مشاكل مانعة؛ راجع التحذيرات أدناه.';

  @override
  String missingCount(String count) {
    return 'ينقص $count';
  }

  @override
  String get warnings => 'تحذيرات';

  @override
  String get perEmployeeStats => 'إحصائيات كل موظف';

  @override
  String get colShifts => 'ورديات';

  @override
  String get reviewDraft => 'مراجعة المسودة';

  @override
  String get missingLabel => 'الناقص';

  @override
  String get extraLabel => 'الزائد';

  @override
  String get bulkAssignTitle => 'تعيين جماعي للموظفين';

  @override
  String get selectEmployees => 'اختر الموظفين:';

  @override
  String get assign => 'تعيين';

  @override
  String get scheduleTemplate => 'قالب الجدول';

  @override
  String get saveTemplate => 'حفظ قالب';

  @override
  String get applyTemplate => 'تطبيق قالب';

  @override
  String get applyTemplateQuestion =>
      'تطبيق القالب المحفوظ حالياً على هذا الأسبوع؟ (من القوالب المحفوظة)';

  @override
  String get apply => 'تطبيق';

  @override
  String get editShift => 'تعديل الوردية';

  @override
  String get inactiveArea => '(غير نشطة)';

  @override
  String get overnightNote =>
      'إذا كان وقت النهاية قبل وقت البداية، تُعامل الوردية كليلية (اليوم التالي).';

  @override
  String get today => 'اليوم';

  @override
  String get currentArea => 'المنطقة الحالية';

  @override
  String timeRemaining(String time) {
    return 'الوقت المتبقي: $time';
  }

  @override
  String get noPublishedShiftNow => 'لا توجد وردية منشورة الآن.';

  @override
  String get notWorkingNow => 'لا تعمل في هذه اللحظة.';

  @override
  String get noUpcomingPublishedShifts => 'لا ورديات منشورة قادمة';

  @override
  String get scheduleWillAppear => 'سيظهر جدولك هنا بمجرد نشر المسؤول له.';

  @override
  String nextShiftLabel(String day, String time) {
    return 'التالي: $day • $time';
  }

  @override
  String get workingNow => 'يعمل الآن';

  @override
  String get notStartedYet => 'لم تبدأ بعد';

  @override
  String get finishedForToday => 'انتهى لليوم';

  @override
  String get dayOff => 'يوم راحة';

  @override
  String get noUpcomingShifts => 'لا ورديات قادمة';

  @override
  String hoursShort(String hours) {
    return '$hours س';
  }

  @override
  String get accountSection => 'الحساب';

  @override
  String get generateAccount => 'إنشاء حساب دخول';

  @override
  String get generateAccountDesc =>
      'هيقدر يدخل البرنامج بالإيميل وكلمة المرور دي.';

  @override
  String get temporaryPassword => 'كلمة مرور مؤقتة';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get generatePassword => 'توليد';

  @override
  String get passwordMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get passwordMinLength => '6 أحرف على الأقل';

  @override
  String get passwordNeverStored =>
      'كلمة المرور مش بتتحفظ في أي مكان تقدر تشوفه. اديها للموظف دلوقتي، ويقدر يغيّرها بعدين.';

  @override
  String get colAccount => 'الحساب';

  @override
  String get colShiftsWeek => 'الورديات';

  @override
  String get accountLinked => 'مرتبط';

  @override
  String get accountNotLinked => 'بدون حساب';

  @override
  String get viewDetails => 'التفاصيل';

  @override
  String get resetPassword => 'إعادة تعيين كلمة المرور';

  @override
  String resetPasswordSent(String email) {
    return 'تم إرسال بريد إعادة تعيين كلمة المرور إلى $email';
  }

  @override
  String get deleteEmployeeTitle => 'حذف الموظف؟';

  @override
  String deleteEmployeeBody(String name) {
    return 'سيتم حذف $name نهائياً مع ملف الدخول الخاص به. يُفضَّل استخدام الإيقاف بدلاً من الحذف للاحتفاظ بالسجل.';
  }

  @override
  String get employeeSaved => 'تم حفظ الموظف';

  @override
  String accountCreatedFor(String email) {
    return 'تم إنشاء حساب دخول لـ $email';
  }

  @override
  String accountReused(String email) {
    return 'تم ربط الحساب الموجود لـ $email';
  }

  @override
  String get authErrEmailInUse => 'هذا البريد الإلكتروني له حساب بالفعل.';

  @override
  String get authErrWeakPassword => 'كلمة المرور ضعيفة جداً.';

  @override
  String get accountUnknownError => 'تعذر إنشاء حساب الدخول. حاول مرة أخرى.';

  @override
  String shiftsThisWeek(String count) {
    return '$count هذا الأسبوع';
  }

  @override
  String get everyDay => 'كل الأيام';

  @override
  String get roleLabel => 'الدور';

  @override
  String get roleEmployee => 'موظف';

  @override
  String get roleAdmin => 'مسؤول';

  @override
  String get roleAdminHint =>
      'المسؤول: كل شيء. المشرف: يبني الجداول وينشرها ويقرر الطلبات والحضور، ولا يغيّر المناطق أو الورديات أو الاحتياج أو الموظفين أو الإعدادات. الموظف: يرى جدوله فقط.';

  @override
  String get roleNeedsAccount => 'اربط حساب دخول لتعيين دور.';

  @override
  String get builderTitle => 'منشئ الجدول الذكي';

  @override
  String get smartBuilderNav => 'المنشئ';

  @override
  String get employeePool => 'الموظفون';

  @override
  String get autoFill => 'تعبئة تلقائية';

  @override
  String get autoFillDone =>
      'أنشأت التعبئة التلقائية مسودة — راجعها قبل النشر.';

  @override
  String get suggestEmployees => 'موظفون مقترحون لهذا الورد';

  @override
  String get noSuggestions => 'لا يوجد موظفون مؤهلون لهذا الورد.';

  @override
  String get chooseTemplate => 'اختر قالباً محفوظاً';

  @override
  String get noSavedTemplates =>
      'لا توجد قوالب محفوظة. احفظ قالباً من القائمة أولاً.';

  @override
  String requiredAssignedLabel(String required, String assigned) {
    return 'مطلوب $required / معين $assigned';
  }

  @override
  String get templateSaved => 'تم حفظ القالب';

  @override
  String get filterAllStatuses => 'كل الحالات';

  @override
  String get filterByArea => 'كل المناطق';

  @override
  String get employeeDetailsTitle => 'تفاصيل الموظف';

  @override
  String get sectionProfile => 'الملف الشخصي';

  @override
  String get sectionPermissions => 'صلاحيات العمل';

  @override
  String get sectionStats => 'إحصائيات الجدول';

  @override
  String get allowedLabel => 'مسموح';

  @override
  String get notAllowedLabel => 'غير مسموح';

  @override
  String get hoursThisWeek => 'ساعات هذا الأسبوع';

  @override
  String get hoursThisMonth => 'ساعات هذا الشهر';

  @override
  String get totalShifts => 'إجمالي الورديات';

  @override
  String get nightShiftsCount => 'ورديات ليلية';

  @override
  String get weekendShiftsCount => 'ورديات العطلة';

  @override
  String get upcomingShifts => 'ورديات قادمة';

  @override
  String get accountStatusLabel => 'حالة الحساب';

  @override
  String get myProfile => 'ملفي الشخصي';

  @override
  String get sectionAccountInfo => 'بيانات الحساب';

  @override
  String get permissionsNote => 'تتم إدارة صلاحيات العمل من قبل المسؤول.';

  @override
  String get notSet => 'غير محدد';

  @override
  String get areaNotAllowedSuffix => 'غير مسموحة لهذا الموظف';

  @override
  String areaNotAllowedWarning(String name) {
    return 'المنطقة $name ليست ضمن المناطق المسموحة لهذا الموظف. سيكتشفها محرك التحقق ويمكنك تجاوز ذلك صراحة.';
  }

  @override
  String get leaveRequested => 'تم طلب إجازة';

  @override
  String alreadyAssigned(String shift, String area) {
    return 'مُعين بالفعل إلى $shift — $area';
  }

  @override
  String get selectEmployee => 'اختر موظف...';

  @override
  String get removeEmployee => 'إزالة';

  @override
  String get suitableEmployees => 'موظفون مناسبون';

  @override
  String get unsuitableEmployees => 'موظفون غير مناسبون';

  @override
  String get reasonOverloaded => 'حمول زائد';

  @override
  String get reasonNotAllowed => 'غير مسموح في المنطقة';

  @override
  String get reasonConflict => 'تعارض وردية';

  @override
  String get reasonLeave => 'في إجازة';

  @override
  String get reasonUnavailable => 'غير متاح';

  @override
  String get weeklyHours => 'ساعات أسبوعية';

  @override
  String get allowedInArea => 'مسموح في المنطقة';

  @override
  String get notAllowedInArea => 'غير مسموح في المنطقة';

  @override
  String get availabilityStatus => 'حالة التوفر';

  @override
  String get leaveStatus => 'حالة الإجازة';

  @override
  String get preferredAreas => 'المناطق المفضلة (حسب الأولوية)';

  @override
  String get preferredAreasHint =>
      'اسحب لإعادة الترتيب. المحرك يعيّن أعلى منطقة في القائمة أولاً عندما يكون الموظف مؤهلاً ولن يترك منطقة أخرى بدون تغطية.';

  @override
  String get preferredAreasEmpty =>
      'لا يوجد ترتيب تفضيل بعد — يعامل المحرك كل المناطق المسموحة بالتساوي.';

  @override
  String get addPreferredArea => 'إضافة منطقة لقائمة التفضيل';

  @override
  String get more => 'المزيد';

  @override
  String get cannotRemoveOwnAdminRole =>
      'لا يمكنك إزالة صلاحية المدير من حسابك.';

  @override
  String get firebaseOfflineBanner =>
      'مش متوصل بالسيرفر. البرنامج شغال من غير نت.';

  @override
  String get navHelp => 'مركز الشرح';

  @override
  String get groupOverview => 'نظرة عامة';

  @override
  String get groupScheduling => 'الجدولة';

  @override
  String get groupTeam => 'الفريق';

  @override
  String get groupRequests => 'الطلبات';

  @override
  String get groupSetup => 'إعداد النظام';

  @override
  String get groupMySchedule => 'عملي';

  @override
  String get groupMyRequests => 'طلباتي';

  @override
  String get groupMyAccount => 'حسابي';

  @override
  String get boardTabDay => 'اليوم';

  @override
  String get boardTabWeek => 'الأسبوع';

  @override
  String get boardThisWeek => 'هذا الأسبوع';

  @override
  String get boardAddPerson => 'إضافة موظف';

  @override
  String get boardNobodyYet => 'لا أحد مجدول في هذه المنطقة في هذا اليوم.';

  @override
  String get boardCoverageNone => 'لا احتياج';

  @override
  String get boardCoverageOk => 'مكتمل';

  @override
  String boardCoverageMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ينقص $count موظفاً',
      few: 'ينقص $count موظفين',
      two: 'ينقص موظفان',
      one: 'ينقص موظف واحد',
    );
    return '$_temp0';
  }

  @override
  String boardCoverageExtra(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'زيادة $count موظفاً',
      few: 'زيادة $count موظفين',
      two: 'زيادة موظفين',
      one: 'زيادة موظف',
    );
    return '$_temp0';
  }

  @override
  String get boardMoreActions => 'المزيد';

  @override
  String get boardAreaView => 'العرض حسب المنطقة والوردية';

  @override
  String get boardSetupMissingTitle => 'أكمل الإعداد أولاً';

  @override
  String get boardSetupMissingBody =>
      'الجدول يحتاج مناطق وقوالب ورديات واحتياجات وموظفين.';

  @override
  String get boardSetupAction => 'افتح قائمة البدء';

  @override
  String get boardEmptyTitle => 'هذا الأسبوع فارغ';

  @override
  String get boardEmptyBody =>
      'اضغط «توليد تلقائي» ويملأ النظام الأسبوع حسب الاحتياج.';

  @override
  String boardIssuesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تنبيهاً يحتاج مراجعة',
      few: '$count تنبيهات تحتاج مراجعة',
      two: 'تنبيهان يحتاجان مراجعة',
      one: 'تنبيه واحد يحتاج مراجعة',
    );
    return '$_temp0';
  }

  @override
  String get boardIssuesBody =>
      'افتح قائمة التنبيهات بالأسفل وأصلح الحمراء أولاً ثم احفظ.';

  @override
  String get boardReadyTitle => 'الجدول جاهز';

  @override
  String get boardReadyBody =>
      'لا توجد تنبيهات. احفظ المسودة ثم انشرها ليراها الموظفون.';

  @override
  String get boardPublishedTitle => 'الجدول منشور';

  @override
  String get boardPublishedBody =>
      'الموظفون يرون هذا الأسبوع. ألغِ النشر لتعدّل بحرية.';

  @override
  String get boardWeekHint => 'اضغط على أي خانة لفتح اليوم.';

  @override
  String get boardShiftDeleted => 'تم حذف الوردية';

  @override
  String get boardUndo => 'تراجع';

  @override
  String boardHours(String hours) {
    return '$hours س';
  }

  @override
  String get boardDayEmpty => 'فارغ';

  @override
  String get boardDayOk => 'مكتمل';

  @override
  String get boardDayShort => 'ناقص';

  @override
  String get boardDayIssues => 'به تنبيهات';

  @override
  String get boardGenerateConfirmTitle => 'استبدال المسودة الحالية؟';

  @override
  String get boardGenerateConfirmBody =>
      'التوليد التلقائي يعيد بناء هذا الأسبوع. لا يُحفظ شيء حتى تضغط «حفظ».';

  @override
  String get boardUnsavedBar => 'لديك تغييرات غير محفوظة';

  @override
  String get boardAlertsSection => 'التنبيهات';

  @override
  String get boardNoShiftDay => 'لا توجد ورديات في هذا اليوم بعد.';

  @override
  String get checklistTitle => 'ابدأ من هنا';

  @override
  String get checklistSubtitle =>
      'نفّذ الخطوات بالترتيب. الخطوة المميّزة هي التالية.';

  @override
  String checklistProgress(int done, int total) {
    return 'تم $done من $total';
  }

  @override
  String get ckAreas => 'أضف مناطق الاستقبال';

  @override
  String get ckAreasHint => 'أماكن العمل، مثل شباك الطوارئ.';

  @override
  String get ckShifts => 'عرّف قوالب الورديات';

  @override
  String get ckShiftsHint => 'فترات عمل مثل صباحي 08:00–16:00.';

  @override
  String get ckStaffing => 'حدّد الاحتياج من الموظفين';

  @override
  String get ckStaffingHint => 'كم موظفاً تحتاج كل منطقة، لكل وردية ويوم.';

  @override
  String get ckEmployees => 'أضف الموظفين';

  @override
  String get ckEmployeesHint => 'كل من سيدخل الجدول؛ ولكلٍّ حساب دخول.';

  @override
  String get ckGenerate => 'ابنِ جدول هذا الأسبوع';

  @override
  String get ckGenerateHint => 'اضغط «البناء الذكي» ثم عاين الخطة وطبّقها.';

  @override
  String get ckPublish => 'انشر الجدول';

  @override
  String get ckPublishHint => 'ليرى الموظفون ورديّاتهم.';

  @override
  String get ckOpen => 'افتح';

  @override
  String get attnTitle => 'محتاج انتباهك';

  @override
  String get attnAllGood => 'لا يوجد ما يحتاج انتباهك الآن.';

  @override
  String get attnReview => 'مراجعة';

  @override
  String attnPendingLeaves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طلب إجازة ينتظر ردّك',
      few: '$count طلبات إجازة تنتظر ردّك',
      two: 'طلبا إجازة ينتظران ردّك',
      one: 'طلب إجازة واحد ينتظر ردّك',
    );
    return '$_temp0';
  }

  @override
  String attnPendingSwaps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طلب تبديل ينتظر ردّك',
      few: '$count طلبات تبديل تنتظر ردّك',
      two: 'طلبا تبديل ينتظران ردّك',
      one: 'طلب تبديل واحد ينتظر ردّك',
    );
    return '$_temp0';
  }

  @override
  String attnScheduleErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count خطأً في جدول هذا الأسبوع',
      few: '$count أخطاء في جدول هذا الأسبوع',
      two: 'خطآن في جدول هذا الأسبوع',
      one: 'خطأ واحد في جدول هذا الأسبوع',
    );
    return '$_temp0';
  }

  @override
  String attnShortToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منطقة ناقصة اليوم',
      few: '$count مناطق ناقصة اليوم',
      two: 'منطقتان ناقصتان اليوم',
      one: 'منطقة واحدة ناقصة اليوم',
    );
    return '$_temp0';
  }

  @override
  String get moreNumbers => 'المزيد من الأرقام';

  @override
  String get loginHelp => 'ليس لديك حساب؟ مديرك هو من ينشئه لك.';

  @override
  String get emptyAttendanceHint =>
      'تظهر السجلات عندما يسجّل الموظفون حضورهم في ورديات منشورة.';

  @override
  String get emptyEmployeesHint => 'اضغط «إضافة موظف» لإنشاء أول موظف.';

  @override
  String get emptyLeavesHint => 'ستظهر هنا طلبات الإجازة من الموظفين.';

  @override
  String get emptyMyLeavesHint => 'اضغط «طلب إجازة» لتطلب إجازة.';

  @override
  String get emptyRequirementsHint =>
      'أخبر النظام بعدد الموظفين الذي تحتاجه كل منطقة؛ التوليد التلقائي يعتمد عليه.';

  @override
  String get emptySwapsHint => 'ستظهر هنا طلبات التبديل من الموظفين.';

  @override
  String get emptyMySwapsHint => 'اضغط «طلب تبديل» لتبادل وردية مع زميل.';

  @override
  String get sbTitle => 'البناء الذكي';

  @override
  String sbStepOf(int n) {
    return 'الخطوة $n من 2';
  }

  @override
  String get sbChooseTitle => 'كيف نبني جدول هذا الأسبوع؟';

  @override
  String get sbModeFill => 'احتفظ بورديّاتي واملأ النواقص';

  @override
  String get sbModeFillDesc =>
      'الورديات الموجودة على اللوحة تبقى كما هي. النظام يضيف أشخاصاً فقط حيث التغطية ناقصة.';

  @override
  String get sbModeRebuild => 'أعد بناء الأسبوع كاملاً';

  @override
  String get sbModeRebuildDesc =>
      'ينشئ خطة جديدة من احتياج الموظفين. تبقى الورديات المقفلة فقط.';

  @override
  String get sbChecksTitle => 'ما سيلتزم به النظام';

  @override
  String sbCheckAreas(int count) {
    return 'المناطق: $count';
  }

  @override
  String sbCheckNeeds(int count) {
    return 'قواعد الاحتياج: $count';
  }

  @override
  String sbCheckPeople(int count) {
    return 'الموظفون المتاحون: $count';
  }

  @override
  String sbCheckLeaves(int count) {
    return 'فترات الإجازة: $count';
  }

  @override
  String sbCheckBlocks(int count) {
    return 'أوقات عدم التوفر: $count';
  }

  @override
  String get sbRulesNote =>
      'يُلتزم دائماً بـ: حدّ الساعات الأسبوعي، الراحة بين الورديات، الأيام المتتالية، الإجازات المعتمدة، أوقات التوفر وصلاحيات المناطق. وتُوزَّع الساعات والليالي والعطلات بعدالة.';

  @override
  String get sbPeopleTitle => 'من يحصل على ورديات هذا الأسبوع';

  @override
  String get sbPeopleHint => 'ألغِ تحديد من لا يجب أن يحصل على ورديات جديدة.';

  @override
  String sbPeopleCount(int included, int total) {
    return 'تم تضمين $included من $total';
  }

  @override
  String get sbPreview => 'معاينة الخطة';

  @override
  String get sbBack => 'رجوع';

  @override
  String get sbApply => 'طبّق على المسودة';

  @override
  String get sbReviewTitle => 'راجع قبل التطبيق';

  @override
  String get sbResultFull => 'كل الفترات المطلوبة مغطّاة.';

  @override
  String sbResultPartial(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فترة تعذّرت تغطيتها',
      few: '$count فترات تعذّرت تغطيتها',
      two: 'فترتان تعذّرت تغطيتهما',
      one: 'فترة واحدة تعذّرت تغطيتها',
    );
    return '$_temp0';
  }

  @override
  String sbCoverage(String percent) {
    return 'التغطية $percent%';
  }

  @override
  String sbAdded(int count) {
    return 'ورديات جديدة: $count';
  }

  @override
  String sbConflictsN(int count) {
    return 'تعارضات: $count';
  }

  @override
  String get sbFairness => 'الساعات لكل شخص';

  @override
  String get sbFairnessHint =>
      'كل شريط يعرض الساعات مقابل الحدّ الأسبوعي لصاحبه.';

  @override
  String get sbUnfilledTitle => 'تعذّرت تغطيتها';

  @override
  String get sbUnfilledHint =>
      'لا يوجد من يصلح لها. راجع الإجازات والتوفر وصلاحيات المناطق، أو أضف شخصاً يدوياً.';

  @override
  String get sbApplied => 'طُبّقت الخطة على المسودة. احفظها لتثبيتها.';

  @override
  String get sbGapsTitle => 'املأ النواقص';

  @override
  String sbGapsBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نقصاً يحتاج أشخاصاً',
      few: '$count نواقص تحتاج أشخاصاً',
      two: 'نقصان يحتاجان شخصين',
      one: 'نقص واحد يحتاج شخصاً',
    );
    return '$_temp0';
  }

  @override
  String get sbGapsBannerBody =>
      'افتح القائمة: كل نقص يعرض أفضل المتاحين. ضغطة واحدة تُسند الوردية.';

  @override
  String get sbGapsAction => 'عالج النواقص';

  @override
  String get sbGapsEmpty => 'لا نواقص. كل الفترات المطلوبة مغطّاة.';

  @override
  String sbGapMissing(int count) {
    return 'ينقص $count';
  }

  @override
  String sbGapTitle(String area, String time) {
    return '$area · $time';
  }

  @override
  String get sbNoCandidates =>
      'لا أحد متاح لهذه الفترة وفق قواعدك. أضف وردية يدوياً من عرض اليوم، أو راجع التوفر.';

  @override
  String get sbTapToAssign => 'اضغط على اسم لإسناد الوردية';

  @override
  String sbHoursAfter(String hours, String limit) {
    return '$hours من $limit ساعة';
  }

  @override
  String get sbPreferred => 'يفضّل هذه المنطقة';

  @override
  String get sbAutoFillAll => 'املأ الكل تلقائياً';

  @override
  String get sbAssigned => 'تم الإسناد';

  @override
  String get whatsappCountryCode => 'كود الدولة لواتساب';

  @override
  String get whatsappCountryCodeHint =>
      'يُستخدم للأرقام المحلية مثل 0100… (مصر = 20)';

  @override
  String get boardTabStudio => 'سحب وإفلات';

  @override
  String get studioIntro =>
      'اسحب موظفاً وأفلته على وردية. على الموبايل اضغط مطولاً أولاً. اضغط على أي وردية لمزيد من الخيارات.';

  @override
  String get studioTrayTitle => 'الموظفون: اسحب إلى وردية';

  @override
  String studioDropAssign(String name) {
    return 'أفلت لإسناد $name';
  }

  @override
  String studioDropMove(String name) {
    return 'أفلت لنقل $name إلى هنا';
  }

  @override
  String studioDropSwap(String name) {
    return 'أفلت للتبديل مع $name';
  }

  @override
  String get studioDropRemove => 'أفلت هنا لحذف الوردية';

  @override
  String get studioSeatEmpty => 'مقعد فارغ: أفلت موظفاً أو اضغط للاختيار';

  @override
  String studioSeatsOf(int filled, int required) {
    return '$filled من $required';
  }

  @override
  String get studioOtherShifts => 'ورديات أخرى';

  @override
  String get studioNoBlocks =>
      'لا توجد قاعدة احتياج لهذه المنطقة في هذا اليوم. يمكنك إضافة موظفين يدوياً.';

  @override
  String get studioOnLeave => 'في إجازة';

  @override
  String get studioFree => 'متاح اليوم';

  @override
  String studioWorkingAt(String time) {
    return 'يعمل $time';
  }

  @override
  String studioMoved(String name) {
    return 'نُقلت وردية $name';
  }

  @override
  String studioMovedToDay(String name, String day) {
    return 'نُقلت وردية $name إلى $day';
  }

  @override
  String studioSwapped(String a, String b) {
    return 'تم التبديل بين $a و$b';
  }

  @override
  String get blkInactive => 'غير نشط';

  @override
  String get blkArea => 'غير مصرّح له بهذه المنطقة';

  @override
  String get blkOverlap => 'يعمل بالفعل في هذا الوقت';

  @override
  String get blkRest => 'مش واخد راحة كفاية بين الورديات';

  @override
  String get blkWeeklyHours => 'سيتجاوز حدّ الساعات الأسبوعي';

  @override
  String get blkAvailability => 'غير متاح في هذا الوقت';

  @override
  String get blkLeave => 'في إجازة معتمدة';

  @override
  String get blkConsecutive => 'أيام عمل متتالية أكثر من اللازم';

  @override
  String get reportTitle => 'جداول الموظفين';

  @override
  String reportWeek(String from, String to) {
    return 'أسبوع $from إلى $to';
  }

  @override
  String get reportSearch => 'ابحث بالاسم';

  @override
  String reportHours(String hours) {
    return '$hours ساعة';
  }

  @override
  String reportDaysN(int count) {
    return 'الأيام: $count';
  }

  @override
  String reportNightsN(int count) {
    return 'الليالي: $count';
  }

  @override
  String reportWeekendN(int count) {
    return 'العطلة: $count';
  }

  @override
  String get reportNoShifts => 'لا ورديات هذا الأسبوع';

  @override
  String get reportOff => 'إجازة';

  @override
  String get reportCopy => 'نسخ';

  @override
  String get reportCopied => 'تم النسخ';

  @override
  String get reportSendWhatsApp => 'إرسال على واتساب';

  @override
  String get reportEmpty => 'لا يوجد جدول لعرض تقريره بعد. ابنِ الأسبوع أولاً.';

  @override
  String get waTitle => 'إرسال الجداول على واتساب';

  @override
  String get waIntro =>
      'كل موظف يصله جدوله هو فقط في محادثته. يفتح واتساب والرسالة مكتوبة جاهزة، وتضغط أنت «إرسال».';

  @override
  String get waNoteLabel => 'ملاحظة للجميع (اختياري)';

  @override
  String get waNoteHint => 'مثال: الرجاء الحضور قبل الموعد بعشر دقائق';

  @override
  String get waSend => 'إرسال';

  @override
  String get waResend => 'فتح مرة أخرى';

  @override
  String get waSent => 'فُتحت المحادثة';

  @override
  String get waChanged => 'تغيّرت ورديّاته بعد الإرسال';

  @override
  String get waNoPhone => 'لا يوجد رقم هاتف';

  @override
  String get waBadPhone => 'رقم الهاتف غير صالح';

  @override
  String get waNoShiftsNothing => 'لا ورديات، لا شيء للإرسال';

  @override
  String get waNext => 'الشخص التالي';

  @override
  String waProgress(int sent, int total) {
    return 'فُتحت محادثة $sent من $total';
  }

  @override
  String get waAllDone => 'وصل الجدول لكل الموظفين.';

  @override
  String get waPreview => 'معاينة الرسالة';

  @override
  String get waCouldNotOpen => 'تعذّر فتح واتساب';

  @override
  String get waAfterPublishTitle => 'تم نشر الجدول';

  @override
  String get waAfterPublishBody =>
      'كل الموظفين هيوصلهم الجدول في البرنامج وكإشعار. تبعته على واتساب كمان؟';

  @override
  String get waAfterPublishYes => 'لكل موظف على الخاص';

  @override
  String get waAfterPublishLater => 'لاحقاً';

  @override
  String waMsgGreeting(String name) {
    return 'أهلاً $name،';
  }

  @override
  String waMsgIntro(String from, String to) {
    return 'جدولك من $from إلى $to:';
  }

  @override
  String waMsgLine(String day, String time, String area) {
    return '• $day: $time، $area';
  }

  @override
  String get waMsgNextDay => 'اليوم التالي';

  @override
  String waMsgTotal(String hours) {
    return 'الإجمالي: $hours ساعة';
  }

  @override
  String get waMsgClosing => 'لو عندك أي استفسار كلّم المدير. شكراً لك.';

  @override
  String get fxSaving => 'جارٍ الحفظ…';

  @override
  String get fxSaveFailed => 'تعذّر الحفظ. تحقق من الاتصال وحاول مرة أخرى.';

  @override
  String fxNameTaken(String name) {
    return 'يوجد بالفعل عنصر باسم «$name».';
  }

  @override
  String get fxDeactivateInstead => 'عطّله بدلاً من الحذف';

  @override
  String fxDeleted(String name) {
    return 'تم حذف «$name»';
  }

  @override
  String get fxMoreActions => 'المزيد من الإجراءات';

  @override
  String get fxAreaReorderHint =>
      'اسحب المقبض لتغيير الترتيب المستخدم في كل شاشات الجدول.';

  @override
  String fxAreaUsedTitle(String name) {
    return '«$name» مستخدمة';
  }

  @override
  String fxAreaUsedBody(int rules, int people, int shifts) {
    return 'مستخدمة في $rules قاعدة احتياج و$people موظف و$shifts وردية مجدولة. حذفها سيكسر هذه البيانات. يمكنك تعطيلها بدلاً من ذلك: تبقى في السجل ولا تظهر للاختيار.';
  }

  @override
  String get fxEndTime => 'وقت النهاية';

  @override
  String fxHoursShort(String hours) {
    return '$hours ساعة';
  }

  @override
  String get fxShiftSameTime => 'لا يمكن أن يكون وقت البداية والنهاية واحداً.';

  @override
  String get fxQuickStart => 'بداية سريعة';

  @override
  String get fxPresetMorning => 'صباحي';

  @override
  String get fxPresetEvening => 'مسائي';

  @override
  String get fxPresetNight => 'ليلي';

  @override
  String fxTemplateUsedTitle(String name) {
    return '«$name» مستخدمة';
  }

  @override
  String fxTemplateUsedBody(int rules, int shifts) {
    return 'مستخدمة في $rules قاعدة احتياج و$shifts وردية مجدولة. حذفها سيكسر هذه البيانات. يمكنك تعطيلها بدلاً من ذلك.';
  }

  @override
  String get fxPhoneInvalid => 'اكتب رقم موبايل صحيحاً، مثل 01001234567.';

  @override
  String get fxPhoneHint => 'يُستخدم لإرسال الجدول على واتساب.';

  @override
  String get fxHoursInvalid => 'اكتب عدد ساعات بين 1 و80.';

  @override
  String fxEmailTaken(String name) {
    return 'هذا البريد يخص الموظف $name.';
  }

  @override
  String fxCodeTaken(String name) {
    return 'هذا الكود يخص الموظف $name.';
  }

  @override
  String fxEmployeeShiftsWarn(int count) {
    return 'لديه $count وردية مجدولة، والحذف يزيلها من الجداول.';
  }

  @override
  String get fxClearFilters => 'مسح التصفية';

  @override
  String get fxRoleNotSaved => 'تم حفظ الموظف لكن تعذّر تغيير الدور.';

  @override
  String get suTitle => 'الإعداد الموجَّه';

  @override
  String get suStart => 'الإعداد الموجَّه';

  @override
  String suStepOf(int n, int total) {
    return 'الخطوة $n من $total';
  }

  @override
  String get suStepAreas => 'المناطق';

  @override
  String get suStepShifts => 'الورديات';

  @override
  String get suStepHeadcount => 'الاحتياج';

  @override
  String get suStepEmployees => 'الفريق';

  @override
  String get suStepDone => 'تم';

  @override
  String get suAreasHint =>
      'اختر الأماكن التي تحتاج موظفين. اضغط للاختيار أو أضف أماكنك بالأسفل.';

  @override
  String get suShiftsHint =>
      'اختر الورديات التي تعمل بها. يمكنك تغيير الأوقات لاحقاً.';

  @override
  String get suHeadcountHint =>
      'كم شخصاً تحتاج كل منطقة في كل وردية، كل يوم؟ اكتب 0 لعدم الحاجة. يمكن إضافة قواعد ليوم محدد لاحقاً.';

  @override
  String get suEmployeesHint =>
      'الصق فريقك من Excel أو Sheets: الاسم، الهاتف، البريد، الساعات الأسبوعية (شخص في كل سطر). يمكنك التخطي وإضافة الأشخاص لاحقاً.';

  @override
  String get suAddOwnHint => 'أضف خاصتك (افصل بفاصلة)';

  @override
  String get suAddOwnAction => 'إضافة';

  @override
  String get suAlreadyThere => 'موجودة بالفعل في النظام';

  @override
  String get suNext => 'حفظ ومتابعة';

  @override
  String get suBack => 'رجوع';

  @override
  String get suSkip => 'تخطٍّ';

  @override
  String get suFinish => 'إنهاء';

  @override
  String get suNeedAreas => 'أضف منطقة واحدة على الأقل أولاً.';

  @override
  String get suNeedShifts => 'أضف وردية واحدة على الأقل أولاً.';

  @override
  String get suPasteHint => 'منى علي، 01001234567، mona@example.com، 40';

  @override
  String get suPreview => 'معاينة';

  @override
  String suImportN(int count) {
    return 'استيراد $count شخص';
  }

  @override
  String suImported(int count) {
    return 'تمت إضافة $count شخص';
  }

  @override
  String suCreated(int count) {
    return 'تم إنشاء $count';
  }

  @override
  String get suNothingNew => 'لا يوجد جديد لإضافته';

  @override
  String suRowLine(int n) {
    return 'السطر $n';
  }

  @override
  String get suErrMissingName => 'الاسم ناقص';

  @override
  String get suErrBadEmail => 'البريد غير صحيح';

  @override
  String get suErrBadHours => 'الساعات يجب أن تكون بين 1 و80';

  @override
  String get suErrDuplicate => 'موجود بالفعل أو مكرر';

  @override
  String get suWarnPhone => 'الهاتف غير صحيح: سيُترك فارغاً';

  @override
  String get suDoneTitle => 'الإعداد جاهز';

  @override
  String get suDoneBody =>
      'الخطوة التالية: ابنِ أول جدول أسبوعي. المنشئ الذكي يملؤه من القواعد التي حددتها للتو.';

  @override
  String get suGoBuilder => 'ابنِ الجدول';

  @override
  String get suGoDashboard => 'العودة للوحة التحكم';

  @override
  String get suPeople => 'أشخاص';

  @override
  String get suEveryDay => 'كل يوم';

  @override
  String get rdTitle => 'سلامة الإعداد';

  @override
  String rdBroken(int count) {
    return '$count قاعدة احتياج تشير إلى منطقة أو وردية محذوفة ويتم تجاهلها.';
  }

  @override
  String rdBare(int count) {
    return '$count منطقة نشطة بلا قاعدة احتياج، فلن يُجدوَل فيها أحد.';
  }

  @override
  String rdCapacity(int demand, int capacity) {
    return 'القواعد تحتاج حوالي $demand ساعة أسبوعياً بينما يستطيع فريقك $capacity. ستبقى بعض الورديات ناقصة.';
  }

  @override
  String rdNoPhone(int count) {
    return '$count موظف نشط بلا رقم هاتف، فلن يصلهم جدولهم على واتساب.';
  }

  @override
  String get rdFix => 'إصلاح';

  @override
  String get stNeedAreasShifts =>
      'قبل إضافة قواعد الاحتياج تحتاج منطقة واحدة ووردية واحدة على الأقل.';

  @override
  String get stNeedAreasAction => 'إضافة مناطق';

  @override
  String get stNeedShiftsAction => 'إضافة ورديات';

  @override
  String get stDays => 'الأيام';

  @override
  String get stPickDay => 'اختر يوماً واحداً على الأقل.';

  @override
  String get stCountLabel => 'العدد المطلوب';

  @override
  String get stCountInvalid => 'اكتب رقماً من 1 إلى 50.';

  @override
  String get stBrokenRule =>
      'المنطقة أو الوردية محذوفة. عدّل القاعدة أو احذفها.';

  @override
  String stSavedMany(int count) {
    return 'تم حفظ $count قاعدة';
  }

  @override
  String get stSameExists =>
      'توجد قاعدة لنفس المنطقة والوردية واليوم: سيتم تحديث العدد فقط.';

  @override
  String get stRuleDeleted => 'تم حذف القاعدة';

  @override
  String get stUndo => 'تراجع';

  @override
  String get plHint =>
      'اضغط الخانات لتحديدها ثم اختر عدد الأشخاص. اضغط اسم اليوم أو الوردية لتحديد الصف أو العمود كاملاً.';

  @override
  String plSelected(int count) {
    return '$count محددة';
  }

  @override
  String get plSetTo => 'العدد المطلوب';

  @override
  String get plMixed => 'مختلط';

  @override
  String get plClearSelection => 'إلغاء التحديد';

  @override
  String get plSelectAll => 'تحديد الكل';

  @override
  String get plSaveChanges => 'حفظ التغييرات';

  @override
  String get plDiscard => 'تجاهل';

  @override
  String plUnsaved(int count) {
    return '$count تغييرات غير محفوظة';
  }

  @override
  String get plSaved => 'تم حفظ الاحتياج';

  @override
  String get plDemand => 'الاحتياج الأسبوعي';

  @override
  String get plCapacity => 'طاقة الفريق';

  @override
  String plHours(String hours) {
    return '$hours ساعة';
  }

  @override
  String plSlots(int count) {
    return '$count وردية-شخص أسبوعياً';
  }

  @override
  String get plCapOk => 'فريقك يستطيع تغطية هذه الخطة';

  @override
  String plCapShort(String hours) {
    return 'ينقص $hours ساعة أسبوعياً. وظّف أو زد الساعات أو خفّض الأعداد.';
  }

  @override
  String get plCapNoTeam => 'أضف موظفين لترى هل يغطي الفريق هذه الخطة';

  @override
  String plCellLabel(String area, String shift, String day, int count) {
    return '$area، $shift، $day: $count أشخاص';
  }

  @override
  String get plSuggest => 'املأ الخانات الفارغة من حزمة المستشفى';

  @override
  String get plSuggestNone => 'لا يوجد اقتراح لهذه المنطقة';

  @override
  String plSuggested(int count) {
    return 'تم ملء $count خانة';
  }

  @override
  String get plCopyFrom => 'نسخ من منطقة أخرى';

  @override
  String get plCopyTitle => 'نسخ الاحتياج من';

  @override
  String get plCopied => 'تم النسخ. راجع ثم احفظ.';

  @override
  String get plTotal => 'المجموع';

  @override
  String get plBrokenTitle => 'قواعد تحتاج تنظيفاً';

  @override
  String plAreaTotal(String name, int count) {
    return '$name · $count';
  }

  @override
  String get plNoAreaPick => 'اختر منطقة بالأعلى';

  @override
  String get plSaveFailed => 'تعذّر حفظ كل التغييرات. حاول مرة أخرى.';

  @override
  String get ptTitle => 'أنماط';

  @override
  String get ptCopyDay => 'نسخ يوم إلى أيام أخرى';

  @override
  String get ptFrom => 'انسخ من';

  @override
  String get ptTo => 'الصق في';

  @override
  String get ptAllOthers => 'كل الأيام الأخرى';

  @override
  String get ptAdjust => 'رفع أو خفض أيام كاملة';

  @override
  String get ptApply => 'تطبيق';

  @override
  String get ptRaise => 'زِد 1';

  @override
  String get ptLower => 'انقص 1';

  @override
  String get ptApplyHint =>
      'يُطبَّق على كل ورديات هذه المنطقة. لا يُحفظ شيء حتى تضغط «حفظ التغييرات».';

  @override
  String pfSummary(String first) {
    return 'قبل التوليد: $first';
  }

  @override
  String pfMore(int count) {
    return '$count فحوصات أخرى في لوحة التحكم.';
  }

  @override
  String get auTitle => 'سجل التغييرات';

  @override
  String get navAudit => 'سجل التغييرات';

  @override
  String get auEmpty => 'لا توجد تغييرات مسجلة بعد';

  @override
  String get auSaved => 'حفظ';

  @override
  String get auDeleted => 'حذف';

  @override
  String get auPublished => 'نشر';

  @override
  String get auUnpublished => 'إلغاء النشر';

  @override
  String get auEmployee => 'موظف';

  @override
  String get auArea => 'منطقة';

  @override
  String get auShift => 'وردية';

  @override
  String get auStaffing => 'احتياج';

  @override
  String get auSchedule => 'جدول';

  @override
  String get inTitle => 'العدالة وتوزيع العمل';

  @override
  String get navInsights => 'العدالة';

  @override
  String inWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'آخر $count أسابيع',
      one: 'هذا الأسبوع',
    );
    return '$_temp0';
  }

  @override
  String get inWeekend => 'أيام نهاية الأسبوع';

  @override
  String get inEmpty => 'لا توجد ورديات في هذه الفترة بعد';

  @override
  String get inName => 'الاسم';

  @override
  String get inHours => 'الساعات';

  @override
  String get inShifts => 'الورديات';

  @override
  String get inNights => 'الليالي';

  @override
  String get inWeekends => 'العطلات';

  @override
  String get inOvertime => 'الإضافي';

  @override
  String inScore(String label, int score) {
    return 'عدالة $label: $score%';
  }

  @override
  String get inScoreHint => '100% تعني أن الجميع يحمل نصيباً متساوياً.';

  @override
  String get inCopy => 'نسخ إلى Excel';

  @override
  String get inCopied => 'تم النسخ. الصقه في Excel أو Google Sheets.';

  @override
  String get inCopyShifts => 'نسخ قائمة الورديات';

  @override
  String get inDate => 'التاريخ';

  @override
  String get inStart => 'البداية';

  @override
  String get inEnd => 'النهاية';

  @override
  String get inArea => 'المنطقة';

  @override
  String get inCoverage => 'التغطية أسبوعياً';

  @override
  String get inCoverageHint => 'مقارنةً بالاحتياج الحالي.';

  @override
  String inWeekOf(String date) {
    return 'أسبوع $date';
  }

  @override
  String get spTitle => 'الأنماط المحفوظة';

  @override
  String get spHint =>
      'احفظ أسبوع هذه المنطقة باسم (مثل «رمضان» أو «العيد»)، ثم طبّقه على أي منطقة بضغطة. التطبيق يغيّر الجدول فقط؛ اضغط حفظ لتثبيته.';

  @override
  String get spName => 'اسم النمط';

  @override
  String get spSave => 'حفظ هذا الأسبوع';

  @override
  String get spReplaces => 'سيتم استبدال النمط الذي يحمل هذا الاسم.';

  @override
  String get spEmpty => 'لا توجد أنماط محفوظة بعد.';

  @override
  String spSaved(String name) {
    return 'تم حفظ النمط «$name»';
  }

  @override
  String spApplied(String name) {
    return 'تم تطبيق النمط «$name». راجعه ثم اضغط حفظ.';
  }

  @override
  String spDelete(String name) {
    return 'حذف $name';
  }

  @override
  String spSlots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count موظف أسبوعياً',
      one: 'موظف واحد أسبوعياً',
    );
    return '$_temp0';
  }

  @override
  String get ntPublished => 'جدولك صدر';

  @override
  String get ntChanged => 'جدولك تغيّر';

  @override
  String ntWeekShifts(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count وردية',
      few: '$count ورديات',
      two: 'ورديتان',
      one: 'وردية واحدة',
    );
    return 'أسبوع $date: $_temp0';
  }

  @override
  String ntWeekNone(String date) {
    return 'أسبوع $date: لا توجد لك ورديات';
  }

  @override
  String get ntLeaveApproved => 'تمت الموافقة على إجازتك';

  @override
  String get ntLeaveRejected => 'لم تتم الموافقة على إجازتك';

  @override
  String get ntSwapApproved => 'تمت الموافقة على التبديل';

  @override
  String get ntSwapRejected => 'لم تتم الموافقة على التبديل';

  @override
  String get ntUnread => 'جديد';

  @override
  String get prMenu => 'طباعة أو حفظ PDF';

  @override
  String get prNothing => 'لا توجد ورديات في هذا الأسبوع للطباعة بعد.';

  @override
  String prTitle(String week) {
    return 'الجدول، أسبوع $week';
  }

  @override
  String prTitleDraft(String week) {
    return 'الجدول (مسودة)، أسبوع $week';
  }

  @override
  String get prOff => 'راحة';

  @override
  String prPrinted(String when) {
    return 'طُبع في $when';
  }

  @override
  String get prFailed => 'تعذّر تجهيز ملف PDF. حاول مرة أخرى.';

  @override
  String get roleSupervisor => 'مشرف';

  @override
  String get bkTitle => 'النسخ الاحتياطي';

  @override
  String get bkHint =>
      'نزّل كل بيانات الجدولة (المناطق، الورديات، الاحتياج، الموظفين، الجداول، الطلبات، الحضور) في ملف واحد واحتفظ به في مكان آمن. حسابات الدخول غير مشمولة.';

  @override
  String get bkDownload => 'تنزيل نسخة احتياطية';

  @override
  String bkDone(String where) {
    return 'تم حفظ النسخة: $where';
  }

  @override
  String get bkFailed => 'تعذّر عمل النسخة الاحتياطية. حاول مرة أخرى.';

  @override
  String get auTabChanges => 'التغييرات';

  @override
  String get auTabErrors => 'أخطاء البرنامج';

  @override
  String get auErrorsEmpty => 'لا توجد أخطاء مسجلة';

  @override
  String get auErrorsHint =>
      'أخطاء حدثت على شاشة أحد المستخدمين. أرسلها لمن يصون البرنامج.';

  @override
  String get imMenu => 'صورة الجدول للواتساب';

  @override
  String get imTitle => 'صورة الجدول';

  @override
  String get imMaking => 'جارٍ تجهيز الصورة…';

  @override
  String get imHint =>
      'شاركها في جروب الموظفين على واتساب، أو احفظها وأرفقها في الجروب.';

  @override
  String get imShare => 'مشاركة';

  @override
  String get imSave => 'حفظ الصورة';

  @override
  String imSaved(String where) {
    return 'تم الحفظ: $where';
  }

  @override
  String get imFailed => 'تعذّر تجهيز الصورة. حاول مرة أخرى.';

  @override
  String get imPrivateTitle => 'رسالة خاصة لكل موظف';

  @override
  String get puTitle => 'استقبل الإشعارات على الجهاز ده';

  @override
  String get puWhy =>
      'جدولك الجديد، والرد على طلباتك، وتذكير قبل كل بصمة حضور وانصراف، حتى والبرنامج مقفول.';

  @override
  String get puTurnOn => 'تشغيل';

  @override
  String get puOn => 'الإشعارات شغالة على الجهاز ده.';

  @override
  String get puOnDone => 'تم تشغيل الإشعارات.';

  @override
  String get puBlocked =>
      'الإشعارات مقفولة للموقع ده. اسمح بيها من إعدادات الموقع في المتصفح، وبعدين افتح البرنامج تاني.';

  @override
  String get puFailed => 'تعذّر تشغيل الإشعارات.';

  @override
  String get puIphone =>
      'على الآيفون: من سفاري اضغط «مشاركة» ثم «إضافة إلى الشاشة الرئيسية»، وافتح البرنامج من الأيقونة دي. بعدها شغّل الإشعارات من هنا.';

  @override
  String get puUnsupported =>
      'المتصفح ده مش بيدعم الإشعارات. استخدم كروم أو إيدج أو سفاري، أو ثبّت البرنامج من قائمة المتصفح.';

  @override
  String get rmSection => 'تذكير البصمة';

  @override
  String get rmHint =>
      'بيتبعت لوحده كإشعار على الموبايل قبل بداية ونهاية كل وردية، لكل اللي في الجدول المنشور وشغّل الإشعارات.';

  @override
  String get rmEnabled => 'إرسال التذكير';

  @override
  String get rmBeforeStart => 'قبل بداية الوردية بكام دقيقة';

  @override
  String get rmBeforeEnd => 'قبل نهاية الوردية بكام دقيقة';

  @override
  String rmLastRun(String when) {
    return 'آخر تشغيل للمُرسِل: $when';
  }

  @override
  String get rmNeverRan =>
      'المُرسِل لسه ما اشتغلش. بيبدأ بعد إضافة مفتاح GitHub (شوف docs/NOTIFICATIONS_SETUP.md).';

  @override
  String get rmSaved => 'تم حفظ إعدادات التذكير.';

  @override
  String get waAfterPublishGroup => 'صورة للجروب';

  @override
  String get puTest => 'إشعار تجربة';

  @override
  String get puTestTitle => 'الإشعارات شغالة ✅';

  @override
  String get puTestBody => 'كده هيوصلك تذكير البصمة.';

  @override
  String get puTestSent =>
      'ظهرلك إشعار؟ كمان 5–10 دقائق هيوصلك إشعار تاني من السيرفر، وده معناه إن تذكير البصمة هيوصلك.';

  @override
  String get puServerTitle => 'تجربة من السيرفر ✅';

  @override
  String get puServerBody => 'تذكير البصمة هيوصل للجهاز ده.';

  @override
  String get wsSection => 'نظام شغله';

  @override
  String get wsSectionHint => 'الجدول التلقائي بيمشي على الإعدادات دي.';

  @override
  String get wsAuto => 'يتوزع تلقائي في الجدول';

  @override
  String get wsAutoOff =>
      'مش بيتحط تلقائي (زي مدير الاستقبال). تقدر تحطه بإيدك عند الحاجة.';

  @override
  String get wsHomeMorning => 'مكانه الثابت الصبح';

  @override
  String get wsHomeEvening => 'مكانه الثابت بليل';

  @override
  String get wsHomeNight => 'مكانه الثابت في النايت';

  @override
  String get wsNoHome => 'مفيش، أي مكان';

  @override
  String get wsUsualShifts => 'الورديات اللي بيشتغلها';

  @override
  String get wsUsualShiftsHint =>
      'لو مختارتش حاجة، بياخد وردية الفترة العادية.';

  @override
  String get periodMorning => 'الصبح';

  @override
  String get periodEvening => 'بليل';

  @override
  String get periodNight => 'النايت';

  @override
  String get rpButton => 'جهّز نظام الاستقبال';

  @override
  String get rpTitle => 'تجهيز نظام الاستقبال';

  @override
  String get rpIntro =>
      'هيضيف الورديات اللي ناقصة، ويحط الأعداد دي لكل يوم في الأسبوع. الأماكن التانية مش هتتغير.';

  @override
  String get rpShifts => 'ورديات هتتضاف';

  @override
  String get rpNoShifts => 'كل الورديات موجودة.';

  @override
  String get rpPlaces => 'العدد: الصبح / بليل / النايت';

  @override
  String rpRow(String place, int morning, int evening, int night) {
    return '$place: $morning / $evening / $night';
  }

  @override
  String rpMissing(String names) {
    return 'مش لاقي الأماكن دي، ضيفها من «الأماكن» وارجع: $names';
  }

  @override
  String get rpNote =>
      'المراجعة بليل وأي حاجة بتتغير، عدّلها بعد كده في الجدول لكل يوم.';

  @override
  String get rpApply => 'طبّق';

  @override
  String get rpDone => 'اتجهز نظام الاستقبال';

  @override
  String get rpFailed => 'محصلش حفظ. جرّب تاني.';

  @override
  String get wgHint =>
      'اسحب أي وردية لخانة تانية عشان تنقلها، ولو الخانة فيها وردية هيتبدّلوا. اضغط على خانة فاضية عشان تضيف وردية.';

  @override
  String get wgManual => 'يدوي';

  @override
  String wgExtraHours(String hours) {
    return '+$hours س زيادة';
  }

  @override
  String get wgCoverage => 'التغطية: موجود / مطلوب';

  @override
  String get wgMoved => 'اتنقلت الوردية';

  @override
  String get wgSwapped => 'اتبدّلت الورديتين';

  @override
  String get wgForce => 'نفّذ برضه';

  @override
  String get wgScrollHint => 'حرّك الأيام يمين وشمال، والأسماء ثابتة.';

  @override
  String boardIssuesSplit(int errors, int notes) {
    return '$errors لازم تتصلح • $notes ملاحظة';
  }

  @override
  String get boardIssuesShow => 'اعرض التنبيهات';

  @override
  String get ntMarkAll => 'اعتبرها كلها مقروءة';

  @override
  String get ntMarkedAll => 'اتعلّمت كل الإشعارات كمقروءة.';

  @override
  String cfOverlap(String day) {
    return 'عنده ورديتين في نفس الوقت يوم $day';
  }

  @override
  String cfOverHours(String hours, String limit) {
    return '$hours ساعة في الأسبوع، أكتر من الحد ($limit)';
  }

  @override
  String cfOvertime(String hours, String limit) {
    return 'ساعات إضافية: $hours ساعة، والحد العادي $limit';
  }

  @override
  String get cfUnavailable => 'قال إنه مش متاح في الوقت ده';

  @override
  String get cfOnLeave => 'عنده إجازة متوافق عليها في الوقت ده';

  @override
  String cfStreak(int days, int limit) {
    return 'شغال $days أيام ورا بعض، والحد $limit';
  }

  @override
  String cfInactiveArea(String area) {
    return 'مكان «$area» متوقف';
  }

  @override
  String cfNotAllowed(String area) {
    return 'مش مسموح له يشتغل في «$area»';
  }

  @override
  String cfShortage(String area, String day, int have, int need) {
    return '«$area» ناقص يوم $day: $have من $need';
  }

  @override
  String get puAskTitle => 'تشغّل الإشعارات؟';

  @override
  String get puAskLater => 'مش دلوقتي';

  @override
  String get puAskAllow => 'اسمح بالإشعارات';

  @override
  String get puAskHint =>
      'هنسألك مرة واحدة بس. تقدر تشغّلها بعدين من صفحة الإشعارات.';

  @override
  String cfDayOff(String day) {
    return 'شغال يوم إجازته ($day)';
  }

  @override
  String get daysOffLabel => 'أيام الإجازة الأسبوعية';

  @override
  String get daysOffHelp =>
      'الجدول الآلي مش هيحطه في الأيام دي. لو حطيته بإيدك، هيظهر في التقرير.';

  @override
  String get reportDayOffTitle => 'شغالين يوم إجازتهم';

  @override
  String get reportDayOffNone => 'مفيش حد شغال يوم إجازته الأسبوع ده.';

  @override
  String get clearWeek => 'امسح الجدول';

  @override
  String get clearWeekTitle => 'تمسح كل الأسماء من الأسبوع ده؟';

  @override
  String clearWeekBody(int count) {
    return 'هيتشال $count وردية وتبدأ من الصفر. المسح مش هيتحفظ غير لما تدوس «حفظ المسودة».';
  }

  @override
  String get clearWeekConfirm => 'امسح الكل';

  @override
  String get clearWeekDone => 'الجدول اتمسح.';

  @override
  String get undo => 'تراجع';

  @override
  String get photoChange => 'تغيير الصورة';

  @override
  String get photoRemove => 'شيل الصورة';

  @override
  String get photoFailed => 'الصورة ما اتحفظتش. جرّب صورة تانية.';

  @override
  String get suggestion6 => 'فين النقص؟';

  @override
  String get suggestion7 => 'مين شغال بكره؟';

  @override
  String get suggestion8 => 'املا النواقص';

  @override
  String get publishChanges => 'نشر التعديلات';

  @override
  String get saveEdits => 'حفظ من غير نشر';

  @override
  String get editsSaved =>
      'اتحفظت التعديلات. الموظفين لسه شايفين الجدول المنشور لحد ما تضغط «نشر التعديلات».';

  @override
  String get statusPublishedEdited => 'منشور · فيه تعديلات لسه ماتنشرتش';

  @override
  String get boardEditsTitle => 'تعديلاتك لسه ماوصلتش للموظفين';

  @override
  String get boardEditsBody =>
      'الموظفين لسه شايفين النسخة القديمة. اضغط «نشر التعديلات» عشان الجدول الجديد يوصلهم ويجيلهم إشعار.';

  @override
  String get publishedUpToDate => 'منشور';

  @override
  String get unpublishConfirmTitle => 'إلغاء نشر الأسبوع ده؟';

  @override
  String get unpublishConfirmBody =>
      'الموظفين مش هيشوفوا جدول الأسبوع ده لحد ما تنشره تاني.';

  @override
  String get errOffline => 'مفيش اتصال بالإنترنت. اتأكد من النت وجرّب تاني.';

  @override
  String get errPermission => 'مش مسموح لك تعمل ده. ادخل تاني أو كلّم المدير.';

  @override
  String get errConflict =>
      'الحاجة دي اتعدلت من مكان تاني. حمّل آخر نسخة وجرّب تاني.';

  @override
  String get errNotFound => 'الحاجة دي مبقتش موجودة.';

  @override
  String get errUnknown => 'حصلت مشكلة. جرّب تاني، ولو فضلت تحصل بلّغ المدير.';

  @override
  String get conflictTitle => 'الجدول اتعدل من مكان تاني';

  @override
  String get conflictBody =>
      'حد حفظ الأسبوع ده (من تاب أو جهاز تاني أو مدير تاني) بعد ما فتحته. تعديلاتك لسه موجودة. حمّل آخر نسخة وهنطبّق تعديلاتك عليها، وبعدها راجع واضغط حفظ أو نشر تاني.';

  @override
  String get conflictReload => 'حمّل آخر نسخة وطبّق تعديلاتي';

  @override
  String get notNow => 'مش دلوقتي';

  @override
  String conflictReapplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'اتطبّق $count تعديل',
      many: 'اتطبّق $count تعديل',
      few: 'اتطبّق $count تعديلات',
      two: 'اتطبّق تعديلين',
      one: 'اتطبّق تعديل واحد',
      zero: 'مفيش تعديلات محتاجة تتطبّق',
    );
    return 'اتحمّلت آخر نسخة و$_temp0. راجع واضغط حفظ أو نشر تاني.';
  }

  @override
  String durHours(int hours) {
    return '$hours س';
  }

  @override
  String durMinutes(int minutes) {
    return '$minutes د';
  }

  @override
  String durHoursMinutes(int hours, int minutes) {
    return '$hours س $minutes د';
  }

  @override
  String durHoursText(String hours) {
    return '$hours س';
  }

  @override
  String get myCantCome => 'مش هتقدر تيجي؟';

  @override
  String get myCantComeBody =>
      'ورديتك متأكدة خلاص ومش محتاج تعمل حاجة. لو مش هتقدر تيجي، اطلب من المدير:';

  @override
  String get myAskDayOff => 'اطلب إجازة';

  @override
  String get myAskSwap => 'اطلب تبديل مع زميل';

  @override
  String cfTooLong(String hours, String limit) {
    return 'شغال $hours س ورا بعض (ورديتين لازقين)، والحد $limit س';
  }

  @override
  String cfShortRest(String hours, String limit) {
    return 'راحة $hours س بس بين ورديتين، ولازم $limit س على الأقل';
  }

  @override
  String get blkDailyHours => 'هيشتغل ورديتين ورا بعض';

  @override
  String get ntShiftAssigned => 'اتضافتلك وردية جديدة';

  @override
  String get decisionApprove => 'موافقة';

  @override
  String get decisionReject => 'رفض';

  @override
  String get decisionNotesLabel => 'ملاحظة للموظف (اختياري)';

  @override
  String get leaveApproveTitle => 'توافق على الإجازة دي؟';

  @override
  String get leaveRejectTitle => 'ترفض الإجازة دي؟';

  @override
  String leaveNoShifts(String name) {
    return '$name ملوش ورديات في فترة الإجازة دي.';
  }

  @override
  String leaveShiftsIntro(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$name عنده $count وردية في فترة الإجازة. اختار مين يغطي كل واحدة، أو سيبها فاضية تملاها بعدين.',
      few:
          '$name عنده $count ورديات في فترة الإجازة. اختار مين يغطي كل واحدة، أو سيبها فاضية تملاها بعدين.',
      two:
          '$name عنده ورديتين في فترة الإجازة. اختار مين يغطي كل واحدة، أو سيبها فاضية تملاها بعدين.',
      one:
          '$name عنده وردية واحدة في فترة الإجازة. اختار مين يغطيها، أو سيبها فاضية تملاها بعدين.',
    );
    return '$_temp0';
  }

  @override
  String get leaveGapOption => 'سيبها فاضية';

  @override
  String get leaveNoOneFree => 'مفيش حد فاضي للوردية دي، هتفضل فاضية.';

  @override
  String leaveApprovedDone(int moved, int gaps) {
    return 'تمت الموافقة على الإجازة. اتسلّم لزملاء: $moved. فاضي في الجدول: $gaps.';
  }

  @override
  String get requestRejectedDone => 'الطلب اترفض، واتبعت إشعار للموظف.';

  @override
  String get swapApproveTitle => 'توافق على التبديل ده؟';

  @override
  String get swapRejectTitle => 'ترفض التبديل ده؟';

  @override
  String get swapWhoTakes => 'مين ياخد الوردية دي؟';

  @override
  String swapRequestedBusy(String name, String reason) {
    return '$name اللي الموظف طلبه مش هينفع ياخدها: $reason';
  }

  @override
  String get swapNoOneFree =>
      'مفيش حد ينفع ياخد الوردية دي من غير ما يكسر قاعدة. تقدر ترفض الطلب أو تعدّل الجدول بإيدك.';

  @override
  String get swapShiftGone =>
      'الوردية دي مبقتش موجودة في الجدول، فمينفعش تتبدّل.';

  @override
  String swapApprovedDone(String name) {
    return 'تمام. الوردية بقت مع $name، واتبعت إشعار للاتنين.';
  }

  @override
  String swapAskedFor(String name) {
    return 'طالب: $name';
  }

  @override
  String get swapPickColleague => 'زميل معيّن (اختياري)';

  @override
  String get swapAnyColleague => 'أي حد فاضي، والمدير يختار';

  @override
  String get swapColleagueHint => 'بيظهر بس الزملاء الفاضيين في الوقت ده.';

  @override
  String managerNote(String note) {
    return 'ملاحظة المدير: $note';
  }

  @override
  String get leaveShiftsUnknown =>
      'معرفناش نشوف ورديات الموظف. الموافقة مش هتغيّر الجدول.';

  @override
  String publishProblemsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فيه $count مشكلة لازم تتصلح',
      few: 'فيه $count مشاكل لازم تتصلح',
      two: 'فيه مشكلتين لازم يتصلحوا',
      one: 'فيه مشكلة لازم تتصلح',
    );
    return '$_temp0';
  }

  @override
  String publishProblemsMore(int count) {
    return '…و$count كمان.';
  }

  @override
  String get publishProblemsAsk =>
      'الموظفين هيوصلهم الجدول بالشكل ده. تنشر برضه؟';

  @override
  String get publishProblemsBlocked =>
      'النشر مقفول لحد ما دول يتصلحوا (من «قواعد الجدولة»).';

  @override
  String get publishProblemsFix => 'ارجع أصلّحهم';

  @override
  String get publishAnyway => 'انشر برضه';

  @override
  String get sectionDailyRules => 'ساعات اليوم والراحة';

  @override
  String get baseDailyHoursLabel =>
      'اليوم العادي (ساعات)، واللي فوقه يتحسب زيادة';

  @override
  String get maxDailyHoursLabel => 'أقصى ساعات شغل متواصل (ورديتين ورا بعض)';

  @override
  String get minRestHoursLabel => 'أقل راحة بين ورديتين (ساعات)';

  @override
  String get allowDoubleShiftsLabel => 'اسمح بالوردية المزدوجة';

  @override
  String get allowDoubleShiftsDesc =>
      'لو مفعّلة، الحدّين اللي فوق مش هيتطبقوا.';

  @override
  String get blockPublishLabel => 'امنع النشر طول ما فيه مشاكل لازم تتصلح';

  @override
  String get blockPublishDesc =>
      'لو مقفولة، النشر هيعرض المشاكل ويطلب منك تأكيد.';

  @override
  String get shiftTemplate => 'الوردية';

  @override
  String get customTimeOption => 'وقت تاني';

  @override
  String shiftsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count وردية',
      few: '$count ورديات',
      two: 'ورديتين',
      one: 'وردية واحدة',
      zero: 'مفيش ورديات',
    );
    return '$_temp0';
  }

  @override
  String get puHowButton => 'إزاي أفتحها';

  @override
  String get puHowTitle => 'إزاي ترجّع الإشعارات';

  @override
  String get puHowSteps =>
      '1. دوس على علامة القفل (أو الإعدادات) جنب عنوان الموقع.\n2. افتح «الإشعارات» واختار «سماح».\n3. ارجع هنا ودوس «فتحتها».\n\nلو فاتح البرنامج من أيقونة على شاشة الموبايل: افتح إعدادات الموبايل، وبعدين «الإشعارات»، ودوّر على البرنامج واسمح له.';

  @override
  String get puCheckAgain => 'فتحتها';

  @override
  String get lateCheckInTitle => 'إنت متأخر';

  @override
  String lateCheckInBody(String late) {
    return 'ورديتك بدأت من $late. لو بصمت دلوقتي هيتسجل التأخير والمدير هيشوفه. لو فيه سبب قوله للمدير.';
  }

  @override
  String get checkInNow => 'ابصم دلوقتي';

  @override
  String rmStale(String when) {
    return 'مفيش إشعارات اتبعتت من $when. الموظفين مش هيوصلهم تذكير البصمة ولا تنبيه الجدول لحد ما المُرسِل يشتغل تاني: من GitHub افتح Actions ← Reminders ← Run workflow.';
  }

  @override
  String get rmStaleTitle => 'الإشعارات واقفة';

  @override
  String get rmOpenSettings => 'إعدادات الإشعارات';

  @override
  String get navWhoIsIn => 'مين في المستشفى';

  @override
  String get prNote =>
      'بنحدد مكانك لما تفتح البرنامج بس، عشان نعرف إنت في المستشفى ولا لا.';

  @override
  String get prNoteOk => 'تمام';

  @override
  String get prInside => 'جوه';

  @override
  String get prOutside => 'بره';

  @override
  String get prNotToday => 'مفتحش البرنامج النهارده';

  @override
  String get prLocationOff => 'الموقع مقفول';

  @override
  String prEntered(String time) {
    return 'دخل $time';
  }

  @override
  String prLeft(String time) {
    return 'خرج $time';
  }

  @override
  String get prUpdatedNow => 'اتحدّث دلوقتي';

  @override
  String prUpdatedAgo(String ago) {
    return 'آخر تحديث من $ago';
  }

  @override
  String prUpdatedOn(String when) {
    return 'آخر تحديث $when';
  }

  @override
  String prInsideNow(int count) {
    return 'في المستشفى دلوقتي: $count';
  }

  @override
  String get prHonest =>
      'كل حالة من آخر مرة الموظف فتح البرنامج أو داس حضور/انصراف.';

  @override
  String get prCardHint => 'من آخر مرة كل موظف فتح البرنامج';

  @override
  String get prSearch => 'دوّر بالاسم';

  @override
  String get prFilterAll => 'الكل';

  @override
  String get prNoOne => 'مفيش حد هنا';

  @override
  String get prTodayTitle => 'النهارده';

  @override
  String get prOpenMap => 'افتح على الخريطة';

  @override
  String get prByOpen => 'فتح البرنامج';

  @override
  String get prByCheckIn => 'حضور';

  @override
  String get prByCheckOut => 'انصراف';

  @override
  String get prPlaceTitle => 'مكان المستشفى';

  @override
  String get prPlaceHint =>
      'بنستخدمه عشان نعرف مين في المستشفى. مكان الموظف بيتقرا بس لما يفتح البرنامج أو يدوس حضور/انصراف.';

  @override
  String get prPlaceNotSet => 'مكان المستشفى لسه متحددش.';

  @override
  String get prOpenSettings => 'حدده من الإعدادات';

  @override
  String get prUseHere => 'استخدم موقعي الحالي';

  @override
  String prHereDone(int meters) {
    return 'اتاخد موقعك (بدقة حوالي $meters م). دوس حفظ.';
  }

  @override
  String get prHereFailed =>
      'مقدرناش نجيب موقعك. اسمح بالموقع في المتصفح، أو اكتب الأرقام.';

  @override
  String get prLat => 'خط العرض';

  @override
  String get prLng => 'خط الطول';

  @override
  String get prRadius => 'المسافة اللي تتحسب جوه (بالمتر)';

  @override
  String get prBadPoint => 'راجع أرقام خط العرض وخط الطول.';

  @override
  String get prSaved => 'اتحفظ مكان المستشفى';
}
