import 'package:flutter/material.dart';

/// A short piece of documentation in both app languages. Help text is content
/// (like a manual), so it lives here instead of in the ARB files.
@immutable
class LText {
  final String ar;
  final String en;
  const LText(this.ar, this.en);

  String of(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'ar' ? ar : en;
}

enum HelpAudience { admin, employee }

/// One page of the app, explained.
@immutable
class HelpTopic {
  final String id;

  /// Route this topic documents. A route matches when it equals [route] or
  /// starts with "[route]/" (the dashboards match exactly).
  final String route;
  final HelpAudience audience;
  final IconData icon;
  final LText title;

  /// What the page is for, in one or two sentences.
  final LText purpose;

  /// Numbered steps: how to use it.
  final List<LText> steps;

  /// Things people usually get wrong or miss.
  final List<LText> tips;

  const HelpTopic({
    required this.id,
    required this.route,
    required this.audience,
    required this.icon,
    required this.title,
    required this.purpose,
    this.steps = const [],
    this.tips = const [],
  });
}

@immutable
class GlossaryEntry {
  final LText term;
  final LText meaning;
  const GlossaryEntry(this.term, this.meaning);
}

/// The recommended order of work for a manager.
const List<LText> kAdminQuickStart = [
  LText('أضف مناطق الاستقبال (مثل: الطوارئ، العيادات).',
      'Add your reception areas (e.g. Emergency, Clinics).'),
  LText('عرّف الورديات (مثل: صباحي 08:00–16:00، مسائي، ليلي).',
      'Define shift templates (e.g. Morning 08:00–16:00, Evening, Night).'),
  LText('حدّد الاحتياج: كم موظف مطلوب في كل منطقة ووردية ولأي يوم.',
      'Set staffing needs: how many people each area and shift needs, per day.'),
  LText('أضف الموظفين (كل موظف يأخذ حساب دخول).',
      'Add employees (each one gets a login).'),
  LText(
      'افتح «الجدول» واضغط «البناء الذكي»، عاين الخطة ثم طبّقها، وعالج النواقص إن وُجدت.',
      'Open "Schedule", press "Smart build", preview the plan, apply it, then fix any gaps.'),
  LText('اضغط «نشر» ليظهر الجدول للموظفين.',
      'Press "Publish" so employees can see the schedule.'),
];

const List<GlossaryEntry> kGlossary = [
  GlossaryEntry(
    LText('منطقة', 'Area'),
    LText('مكان عمل داخل الاستقبال، مثل «شباك الطوارئ». كل وردية تتبع منطقة.',
        'A workplace inside reception, like "Emergency window". Every shift belongs to an area.'),
  ),
  GlossaryEntry(
    LText('قالب وردية', 'Shift template'),
    LText(
        'فترة عمل جاهزة بوقت بداية ومدة، مثل «صباحي 08:00–16:00». تُستخدم لتعريف الاحتياج.',
        'A ready-made work block with a start time and length, e.g. "Morning 08:00–16:00". Used to define needs.'),
  ),
  GlossaryEntry(
    LText('الاحتياج', 'Staffing need'),
    LText(
        'عدد الموظفين المطلوب في منطقة ووردية ويوم معيّن. هو ما يقيس عليه النظام النقص والزيادة.',
        'How many people an area needs in a shift on a given day. The system measures shortage and surplus against it.'),
  ),
  GlossaryEntry(
    LText('التغطية', 'Coverage'),
    LText('نسبة تحقيق الاحتياج: عدد الموجودين فعلاً مقارنةً بالمطلوبين.',
        'How much of the need is met: people actually scheduled vs required.'),
  ),
  GlossaryEntry(
    LText('مسودة / منشور', 'Draft / Published'),
    LText(
        'المسودة يراها المدير فقط ويمكن تعديلها بحرية. المنشور يظهر للموظفين.',
        'A draft is visible only to managers and freely editable. Published is what employees see.'),
  ),
  GlossaryEntry(
    LText('تنبيه (تعارض)', 'Alert (conflict)'),
    LText(
        'مشكلة في الجدول: موظف في مكانين معاً، راحة أقل من الحد، إجازة، تجاوز ساعات… الأحمر خطأ والبرتقالي تحذير.',
        'A problem in the schedule: someone in two places, too little rest, leave, too many hours… Red is an error, orange a warning.'),
  ),
  GlossaryEntry(
    LText('ساعات إضافية', 'Overtime'),
    LText('الساعات الزائدة عن الحد الأسبوعي المحدد في الإعدادات.',
        'Hours above the weekly limit set in Settings.'),
  ),
  GlossaryEntry(
    LText('وردية ليلية', 'Overnight shift'),
    LText(
        'وردية تعبر منتصف الليل (مثل 22:00 → 06:00). تُحسب على اليوم الذي بدأت فيه.',
        'A shift that crosses midnight (e.g. 22:00 → 06:00). It counts on the day it started.'),
  ),
];

const List<HelpTopic> kHelpTopics = [
  // ───────────────────────── Admin ─────────────────────────
  HelpTopic(
    id: 'admin-dashboard',
    route: '/admin',
    audience: HelpAudience.admin,
    icon: Icons.dashboard_outlined,
    title: LText('لوحة المتابعة', 'Dashboard'),
    purpose: LText(
        'صورة سريعة عن اليوم والأسبوع: من يعمل، هل النقص مغطّى، وما الذي ينتظر قرارك.',
        'A quick picture of today and this week: who is working, whether needs are covered, and what awaits your decision.'),
    steps: [
      LText(
          'ابدأ من قائمة «ابدأ من هنا» إن كانت ظاهرة؛ تختفي بعد إكمال الإعداد.',
          'Start with the "Get started" checklist if it shows; it disappears once setup is done.'),
      LText('اقرأ بطاقات اليوم: المجدولون مقابل المطلوبين ونسبة التغطية.',
          'Read today\'s cards: scheduled vs required and the coverage %.'),
      LText('اضغط على أي اختصار للانتقال مباشرة للعمل.',
          'Tap any shortcut to jump straight to the work.'),
    ],
    tips: [
      LText(
          'الصف الأحمر في جدول عبء العمل يعني موظفاً تجاوز المتوسط بشكل واضح.',
          'A red row in the workload table means someone is well above the team average.'),
    ],
  ),
  HelpTopic(
    id: 'admin-schedule',
    route: '/admin/schedules',
    audience: HelpAudience.admin,
    icon: Icons.calendar_month_outlined,
    title: LText('الجدول', 'Schedule'),
    purpose: LText(
        'المكان الذي تبني فيه جدول الأسبوع: تولّده تلقائياً ثم تراجعه وتنشره.',
        'Where you build the week: smart-build it, fix the gaps, then review and publish.'),
    steps: [
      LText('اختر الأسبوع بالأسهم في الأعلى.',
          'Pick the week with the arrows at the top.'),
      LText(
          'اضغط «البناء الذكي»: اختر «املأ النواقص» أو «أعد البناء»، وحدّد من يدخل الجدول، ثم عاين الخطة وطبّقها.',
          'Press "Smart build": choose "fill the gaps" or "rebuild", pick who is included, preview the plan and apply it.'),
      LText(
          'إن بقيت نواقص اضغط «عالج النواقص»: لكل نقص أفضل المتاحين، وضغطة على الاسم تُسند الوردية.',
          'If gaps remain press "Fix gaps": each gap lists the best available people, and one tap assigns.'),
      LText('اختر يوماً من الشريط؛ ستجد كل منطقة وموظفيها وحالة تغطيتها.',
          'Pick a day from the strip; each area is shown with its staff and coverage.'),
      LText(
          'اضغط «إضافة موظف» في أي منطقة، أو اضغط على اسم لتعديله أو نقله أو حذفه.',
          'Press "Add person" in an area, or tap a name to edit, move or delete.'),
      LText(
          'أو افتح تبويب «سحب وإفلات»: اسحب موظفاً من الشريط السفلي وأفلته على وردية. على الموبايل اضغط مطولاً أولاً.',
          'Or open the "Drag & drop" tab: drag a person from the bottom strip onto a shift. On a phone, press and hold first.'),
      LText('راجع التنبيهات (حمراء/برتقالية) ثم اضغط «حفظ» ثم «نشر».',
          'Review the alerts (red/orange), then "Save" and "Publish".'),
    ],
    tips: [
      LText(
          'الخطة تُعاين أولاً ولا تُطبّق إلا بموافقتك، وبعد التطبيق يمكنك «تراجع».',
          'The plan is only a preview until you apply it, and you can Undo afterwards.'),
      LText('تبويب «الأسبوع» يعرض كل الموظفين مقابل الأيام في نظرة واحدة.',
          'The "Week" tab shows all staff against all days at a glance.'),
      LText(
          'بعد النشر يسألك التطبيق إن كنت تريد إرسال كل موظف ورديّاته على واتساب؛ وتجد «جداول الموظفين» في «المزيد» لتقرير باسم كل موظف.',
          'After publishing, the app offers to send each person their shifts on WhatsApp; "Staff schedules" in "More" gives a report per person.'),
      LText('النشر لا يمنع التعديل: اضغط «إلغاء النشر» لتعود مسودة.',
          'Publishing is not final: use "Unpublish" to go back to a draft.'),
      LText('«نسخة جديدة» تحفظ الحالية في السجل قبل أن تعدّل.',
          '"New version" archives the current one before you change it.'),
    ],
  ),
  HelpTopic(
    id: 'admin-builder',
    route: '/admin/builder',
    audience: HelpAudience.admin,
    icon: Icons.grid_view_outlined,
    title: LText('العرض حسب المنطقة والوردية', 'Area & shift view'),
    purpose: LText(
        'طريقة بديلة لبناء الجدول: تبدأ من كل وردية مطلوبة وتختار لها الموظفين المناسبين.',
        'An alternative way to build: start from each required shift and pick suitable people.'),
    steps: [
      LText('اختر الخانة (منطقة + وردية + يوم).',
          'Pick a slot (area + shift + day).'),
      LText('اختر من قائمة «المناسبين»؛ غير المناسبين يظهر سبب استبعادهم.',
          'Choose from the "suitable" list; unsuitable people show why.'),
    ],
  ),
  HelpTopic(
    id: 'admin-assistant',
    route: '/admin/assistant',
    audience: HelpAudience.admin,
    icon: Icons.smart_toy_outlined,
    title: LText('المساعد الذكي', 'Smart assistant'),
    purpose: LText(
        'اكتب طلبك بالإنجليزية البسيطة ويقترح النظام تعديلاً تراجعه قبل تطبيقه.',
        'Type a request in plain English and the system proposes a change you review before applying.'),
    steps: [
      LText('اكتب أمراً مثل: «assign Sara to Emergency Monday morning».',
          'Type a command like: "assign Sara to Emergency Monday morning".'),
      LText('اضغط «معاينة» لترى ما سيتغير.',
          'Press "Preview" to see what will change.'),
      LText('اضغط «تطبيق» أو تجاهل الاقتراح.',
          'Press "Apply" or ignore the proposal.'),
    ],
    tips: [
      LText('المساعد يفهم الأوامر الإنجليزية فقط حالياً.',
          'The assistant currently understands English commands only.'),
    ],
  ),
  HelpTopic(
    id: 'admin-employees',
    route: '/admin/employees',
    audience: HelpAudience.admin,
    icon: Icons.people_outline,
    title: LText('الموظفون', 'Employees'),
    purpose: LText('قائمة الفريق: إضافة موظف، تعديل بياناته، وتحديد دوره.',
        'The team list: add people, edit their details and set their role.'),
    steps: [
      LText('اضغط «إضافة موظف»، واكتب الاسم والبريد وكلمة مرور مؤقتة.',
          'Press "Add employee", then enter name, email and a temporary password.'),
      LText('اختر الدور: موظف أو مدير.', 'Choose the role: employee or admin.'),
      LText('اختر المناطق المفضلة ليأخذها المولّد بالحسبان.',
          'Set preferred areas so the generator takes them into account.'),
      LText('اضغط على موظف لعرض تفاصيله وجدوله.',
          'Tap a person to see their details and schedule.'),
    ],
    tips: [
      LText('أيقونة المفتاح ترسل رابط إعادة تعيين كلمة المرور على بريده.',
          'The key icon emails a password-reset link.'),
      LText('الموظف غير النشط لا يدخل في الجداول الجديدة.',
          'An inactive employee is left out of new schedules.'),
    ],
  ),
  HelpTopic(
    id: 'admin-attendance',
    route: '/admin/attendance',
    audience: HelpAudience.admin,
    icon: Icons.check_circle_outline,
    title: LText('الحضور', 'Attendance'),
    purpose: LText('تابع من حضر ومن تأخر ومن غاب مقارنةً بالجدول المنشور.',
        'See who arrived, who was late and who was absent, against the published schedule.'),
    steps: [
      LText('اختر اليوم.', 'Pick the day.'),
      LText('راجع الحالة بجانب كل موظف: حاضر، متأخر، غائب.',
          'Check the status next to each person: present, late, absent.'),
    ],
  ),
  HelpTopic(
    id: 'admin-leaves',
    route: '/admin/leaves',
    audience: HelpAudience.admin,
    icon: Icons.event_available_outlined,
    title: LText('طلبات الإجازة', 'Leave requests'),
    purpose: LText(
        'اقبل أو ارفض طلبات الإجازة. الإجازة المقبولة يتجنبها المولّد.',
        'Approve or reject leave requests. Approved leave is avoided by the generator.'),
    steps: [
      LText('افتح الطلب المعلّق.', 'Open a pending request.'),
      LText('اضغط «قبول» أو «رفض»؛ يصل إشعار للموظف تلقائياً.',
          'Press "Approve" or "Reject"; the employee is notified automatically.'),
    ],
    tips: [
      LText(
          'بعد قبول إجازة تحقق من الجدول إن كان الموظف مجدولاً في تلك الأيام.',
          'After approving leave, check whether the person is already scheduled on those days.'),
    ],
  ),
  HelpTopic(
    id: 'admin-swaps',
    route: '/admin/swaps',
    audience: HelpAudience.admin,
    icon: Icons.swap_horiz_outlined,
    title: LText('طلبات التبديل', 'Swap requests'),
    purpose: LText('موظف يطلب تبديل ورديته مع زميل. أنت تقرر.',
        'An employee asks to swap a shift with a colleague. You decide.'),
    steps: [
      LText(
          'راجع الطلب والوردية المعنية.', 'Review the request and the shift.'),
      LText('اضغط «قبول» أو «رفض».', 'Press "Approve" or "Reject".'),
    ],
    tips: [
      LText('قبول الطلب يسجّل القرار فقط؛ عدّل الجدول يدوياً لتنفيذ التبديل.',
          'Approving records the decision only; edit the schedule yourself to carry out the swap.'),
    ],
  ),
  HelpTopic(
    id: 'admin-areas',
    route: '/admin/areas',
    audience: HelpAudience.admin,
    icon: Icons.room_outlined,
    title: LText('المناطق', 'Areas'),
    purpose: LText('أماكن العمل في الاستقبال. أول خطوة في الإعداد.',
        'The workplaces in reception. The first setup step.'),
    steps: [
      LText('اضغط «إضافة» واكتب اسم المنطقة.',
          'Press "Add" and type the area name.'),
      LText('عطّل المنطقة التي لم تعد تعمل بدل حذفها لتبقى سجلاتها.',
          'Deactivate an area instead of deleting it so its history remains.'),
    ],
  ),
  HelpTopic(
    id: 'admin-shifts',
    route: '/admin/shifts',
    audience: HelpAudience.admin,
    icon: Icons.schedule_outlined,
    title: LText('قوالب الورديات', 'Shift templates'),
    purpose: LText('فترات العمل الجاهزة التي تُبنى عليها الاحتياجات والجداول.',
        'The ready-made work blocks that needs and schedules are built from.'),
    steps: [
      LText('اضغط «إضافة قالب».', 'Press "Add template".'),
      LText(
          'اكتب الاسم ووقت البداية والمدة. الوردية العابرة لمنتصف الليل تُعلَّم ليلية.',
          'Enter name, start time and length. A shift crossing midnight is marked overnight.'),
    ],
  ),
  HelpTopic(
    id: 'admin-staffing',
    route: '/admin/staffing',
    audience: HelpAudience.admin,
    icon: Icons.badge_outlined,
    title: LText('الاحتياج من الموظفين', 'Staffing needs'),
    purpose: LText(
        'كم موظفاً تحتاج كل منطقة في كل وردية وكل يوم. أساس التوليد التلقائي وحساب النقص.',
        'How many people each area needs per shift and day. The basis for auto-generation and shortage checks.'),
    steps: [
      LText('اختر المنطقة.', 'Pick the area.'),
      LText('اختر الوردية والعدد المطلوب، ولأي أيام.',
          'Choose the shift, the required count and the days.'),
    ],
    tips: [
      LText('«كل يوم» يطبّق الاحتياج على الأسبوع كله.',
          '"Every day" applies the need to the whole week.'),
    ],
  ),
  HelpTopic(
    id: 'admin-settings',
    route: '/admin/settings',
    audience: HelpAudience.admin,
    icon: Icons.settings_outlined,
    title: LText('الإعدادات', 'Settings'),
    purpose: LText('قواعد العمل التي يلتزم بها المولّد وكاشف التعارضات.',
        'The work rules the generator and conflict checker follow.'),
    steps: [
      LText('حدّد الحد الأسبوعي للساعات وأقل راحة بين ورديتين.',
          'Set the weekly hours limit and the minimum rest between shifts.'),
      LText('حدّد أقصى أيام عمل متتالية وسماح الساعات الإضافية.',
          'Set the maximum consecutive working days and the overtime allowance.'),
    ],
    tips: [
      LText(
          'بعض الخيارات (ساعات العمل، الورديات الطويلة والمقسّمة) تُحفظ لكنها غير مُطبّقة على المولّد بعد.',
          'Some options (working hours, long and split shifts) are saved but not yet enforced by the generator.'),
    ],
  ),

  // ───────────────────────── Employee ─────────────────────────
  HelpTopic(
    id: 'employee-home',
    route: '/employee',
    audience: HelpAudience.employee,
    icon: Icons.home_outlined,
    title: LText('الرئيسية', 'Home'),
    purpose: LText('وردية اليوم والوردية القادمة وما تبقّى من وقتك.',
        'Today\'s shift, the next one and how much time is left.'),
    steps: [
      LText('اقرأ بطاقة اليوم: المنطقة ووقت البداية والنهاية.',
          'Read today\'s card: area, start and end time.'),
      LText('لتسجيل الحضور والانصراف افتح «سجل حضوري».',
          'To check in or out, open "My attendance".'),
    ],
    tips: [
      LText('إن كانت البطاقة فارغة فلا توجد وردية منشورة لك الآن.',
          'An empty card means no published shift for you right now.'),
    ],
  ),
  HelpTopic(
    id: 'employee-schedule',
    route: '/employee/schedule',
    audience: HelpAudience.employee,
    icon: Icons.calendar_month_outlined,
    title: LText('جدولي', 'My schedule'),
    purpose: LText('ورديات الأسبوع كما نشرها المدير.',
        'Your shifts for the week, as published by your manager.'),
    steps: [
      LText(
          'تنقّل بين الأسابيع بالأسهم.', 'Move between weeks with the arrows.'),
      LText('لتبديل وردية مع زميل افتح «تبديل الورديات».',
          'To swap a shift with a colleague, open "Shift swaps".'),
    ],
    tips: [
      LText('إن لم تجد جدولاً فالمدير لم ينشره بعد.',
          'No schedule means your manager has not published it yet.'),
    ],
  ),
  HelpTopic(
    id: 'employee-availability',
    route: '/employee/availability',
    audience: HelpAudience.employee,
    icon: Icons.event_busy_outlined,
    title: LText('توفّري', 'My availability'),
    purpose: LText(
        'أخبر النظام بالأوقات التي لا تستطيع العمل فيها حتى لا تُجدول فيها.',
        'Tell the system when you cannot work so you are not scheduled then.'),
    steps: [
      LText('اضغط «إضافة» واختر اليوم والوقت.',
          'Press "Add" and pick the day and time.'),
      LText('فعّل «متكرر» إن كان يتكرر كل أسبوع.',
          'Turn on "Recurring" if it repeats weekly.'),
    ],
  ),
  HelpTopic(
    id: 'employee-leaves',
    route: '/employee/leaves',
    audience: HelpAudience.employee,
    icon: Icons.beach_access_outlined,
    title: LText('إجازاتي', 'My leave'),
    purpose: LText(
        'اطلب إجازة وتابع حالتها.', 'Request leave and follow its status.'),
    steps: [
      LText('اضغط «طلب إجازة» واختر النوع والتواريخ.',
          'Press "Request leave" and choose the type and dates.'),
      LText('ستصلك إشعارات عند القبول أو الرفض.',
          'You will be notified when it is approved or rejected.'),
    ],
  ),
  HelpTopic(
    id: 'employee-swaps',
    route: '/employee/swaps',
    audience: HelpAudience.employee,
    icon: Icons.swap_horiz_outlined,
    title: LText('تبديل الورديات', 'Shift swaps'),
    purpose: LText('اطلب تبديل وردية مع زميل بموافقة المدير.',
        'Ask to swap a shift with a colleague, with manager approval.'),
    steps: [
      LText('اختر الوردية والزميل ثم أرسل الطلب.',
          'Pick the shift and colleague, then send the request.'),
    ],
  ),
  HelpTopic(
    id: 'employee-attendance',
    route: '/employee/attendance',
    audience: HelpAudience.employee,
    icon: Icons.fact_check_outlined,
    title: LText('سجل حضوري', 'My attendance'),
    purpose: LText(
        'ورديات الأسبوع مع أزرار تسجيل الحضور والانصراف وسجلك السابق.',
        'Your shifts with the check-in / check-out buttons, plus your history.'),
    steps: [
      LText('عند بدء ورديتك اضغط «تسجيل حضور» على بطاقتها.',
          'When your shift starts, press "Check in" on its card.'),
      LText('عند انتهائها اضغط «انصراف».', 'When it ends, press "Check out".'),
    ],
  ),
  HelpTopic(
    id: 'employee-notifications',
    route: '/employee/notifications',
    audience: HelpAudience.employee,
    icon: Icons.notifications_outlined,
    title: LText('الإشعارات', 'Notifications'),
    purpose: LText('تنبيهات نشر الجدول وقرارات الإجازة والتبديل.',
        'Alerts about published schedules and leave or swap decisions.'),
  ),
  HelpTopic(
    id: 'employee-profile',
    route: '/employee/profile',
    audience: HelpAudience.employee,
    icon: Icons.person_outline,
    title: LText('ملفي', 'My profile'),
    purpose: LText(
        'بياناتك وإعداداتك الشخصية.', 'Your details and personal settings.'),
  ),
];

/// The topic that documents [path], or null. Longest matching route wins; the
/// two dashboards (/admin and /employee) only match exactly.
HelpTopic? helpTopicForPath(String path) {
  HelpTopic? best;
  for (final t in kHelpTopics) {
    final isRoot = t.route == '/admin' || t.route == '/employee';
    final matches =
        path == t.route || (!isRoot && path.startsWith('${t.route}/'));
    if (matches && (best == null || t.route.length > best.route.length)) {
      best = t;
    }
  }
  return best;
}
