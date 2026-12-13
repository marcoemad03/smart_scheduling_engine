import 'package:reception_workforce_scheduler/core/utils/date_time_utils.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/entities/employee.dart';
import 'package:reception_workforce_scheduler/features/areas/domain/entities/reception_area.dart';

/// Structured scheduling commands produced by the assistant's interpreter.
/// The interpreter never touches Firestore - it only emits these commands,
/// which are executed by the scheduling engine and validated afterwards.
sealed class SchedulingCommand {
  const SchedulingCommand();

  /// One line saying what the command will do, in Arabic or English.
  String describe({bool arabic = false});

  String get description => describe();
}

/// "Make Ahmed off on Tuesday." / «خلي أحمد إجازة يوم التلات»
class SetDayOffCommand extends SchedulingCommand {
  final String employeeId;
  final String employeeName;
  final DateTime date;
  const SetDayOffCommand({
    required this.employeeId,
    required this.employeeName,
    required this.date,
  });

  @override
  String describe({bool arabic = false}) => arabic
      ? 'شيل كل ورديات $employeeName يوم ${dayLabel(date, true)}'
      : 'Remove all shifts for $employeeName on ${dayLabel(date, false)}';
}

/// «شيل أحمد من الأسبوع كله»
class RemoveFromWeekCommand extends SchedulingCommand {
  final String employeeId;
  final String employeeName;
  const RemoveFromWeekCommand(
      {required this.employeeId, required this.employeeName});

  @override
  String describe({bool arabic = false}) => arabic
      ? 'شيل $employeeName من الأسبوع كله'
      : 'Remove $employeeName from the whole week';
}

/// "Move Mohamed from Window to Clinics on Wednesday."
class MoveAssignmentAreaCommand extends SchedulingCommand {
  final String employeeId;
  final String employeeName;
  final DateTime date;
  final String newAreaId;
  final String newAreaName;
  final String? fromAreaId;

  const MoveAssignmentAreaCommand({
    required this.employeeId,
    required this.employeeName,
    required this.date,
    required this.newAreaId,
    required this.newAreaName,
    this.fromAreaId,
  });

  @override
  String describe({bool arabic = false}) => arabic
      ? 'انقل $employeeName لـ$newAreaName يوم ${dayLabel(date, true)}'
      : 'Move $employeeName to $newAreaName on ${dayLabel(date, false)}';
}

/// "I need two additional employees from 8 AM to 3 PM on Friday."
class AddCoverageCommand extends SchedulingCommand {
  final DateTime date;
  final int startMinute;
  final int endMinute;
  final String areaId;
  final String areaName;
  final int count;

  const AddCoverageCommand({
    required this.date,
    required this.startMinute,
    required this.endMinute,
    required this.areaId,
    required this.areaName,
    required this.count,
  });

  @override
  String describe({bool arabic = false}) => arabic
      ? 'ضيف $count في $areaName يوم ${dayLabel(date, true)} '
          'من ${clock(startMinute)} لـ ${clock(endMinute)}'
      : 'Add $count in $areaName on ${dayLabel(date, false)} '
          '${clock(startMinute)}–${clock(endMinute)}';
}

/// "Do not assign Mina to night shifts this week."
class RestrictNightShiftsCommand extends SchedulingCommand {
  final String employeeId;
  final String employeeName;

  const RestrictNightShiftsCommand({
    required this.employeeId,
    required this.employeeName,
  });

  @override
  String describe({bool arabic = false}) => arabic
      ? 'شيل $employeeName من ورديات الليل الأسبوع ده'
      : 'Remove night shifts for $employeeName this week';
}

/// «بدّل أحمد ومحمد يوم الخميس» - each takes the other's shifts.
/// [date] null means the whole week.
class SwapEmployeesCommand extends SchedulingCommand {
  final String firstId;
  final String firstName;
  final String secondId;
  final String secondName;
  final DateTime? date;

  const SwapEmployeesCommand({
    required this.firstId,
    required this.firstName,
    required this.secondId,
    required this.secondName,
    this.date,
  });

  @override
  String describe({bool arabic = false}) {
    final when = date == null
        ? (arabic ? 'الأسبوع كله' : 'for the whole week')
        : (arabic
            ? 'يوم ${dayLabel(date!, true)}'
            : 'on ${dayLabel(date!, false)}');
    return arabic
        ? 'بدّل ورديات $firstName و$secondName $when'
        : 'Swap the shifts of $firstName and $secondName $when';
  }
}

/// «فضّي يوم الاتنين» / «امسح الأسبوع». [date] null means the whole week.
class ClearShiftsCommand extends SchedulingCommand {
  final DateTime? date;
  const ClearShiftsCommand({this.date});

  @override
  String describe({bool arabic = false}) => date == null
      ? (arabic ? 'امسح كل ورديات الأسبوع' : 'Remove every shift this week')
      : (arabic
          ? 'امسح كل ورديات يوم ${dayLabel(date!, true)}'
          : 'Remove every shift on ${dayLabel(date!, false)}');
}

/// «املا النواقص» - keep every shift and only add people where short.
class FillGapsCommand extends SchedulingCommand {
  const FillGapsCommand();

  @override
  String describe({bool arabic = false}) => arabic
      ? 'سيب الورديات زي ما هي وكمّل الناقص بس'
      : 'Keep every shift and add people only where coverage is short';
}

/// "Generate the best schedule for next week." / «ابني الجدول»
class GenerateBestScheduleCommand extends SchedulingCommand {
  final DateTime weekStart;

  const GenerateBestScheduleCommand({required this.weekStart});

  @override
  String describe({bool arabic = false}) => arabic
      ? 'ابني الأسبوع من الصفر حسب الاحتياج (الورديات الحالية هتتشال)'
      : 'Rebuild the week from zero (current shifts are replaced)';
}

/// Questions the assistant answers from the open week without changing it.
sealed class AssistantQuestion {
  const AssistantQuestion();
}

/// «مين شغال يوم الخميس؟»
class WhoWorksQuestion extends AssistantQuestion {
  final DateTime date;
  const WhoWorksQuestion(this.date);
}

/// «أحمد شغال كام ساعة؟» - [employeeId] null means everybody.
class HoursQuestion extends AssistantQuestion {
  final String? employeeId;
  const HoursQuestion([this.employeeId]);
}

/// «فين النقص؟»
class GapsQuestion extends AssistantQuestion {
  const GapsQuestion();
}

String dayLabel(DateTime d, bool arabic) => arabic
    ? '${arabicDayNames[d.weekday - 1]} ${d.day}/${d.month}'
    : '${const [
        'Mon',
        'Tue',
        'Wed',
        'Thu',
        'Fri',
        'Sat',
        'Sun'
      ][d.weekday - 1]} ${d.day}/${d.month}';

const arabicDayNames = [
  'الاتنين',
  'التلات',
  'الأربع',
  'الخميس',
  'الجمعة',
  'السبت',
  'الحد',
];

String clock(int minute) {
  final m = minute % 1440;
  return '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
}

/// True when [text] has Arabic letters, so replies follow the asker.
bool isArabicText(String text) => RegExp(r'[؀-ۿ]').hasMatch(text);

class InterpreterResult {
  final List<SchedulingCommand> commands;
  final List<String> notes;
  final AssistantQuestion? question;

  /// Whether to answer in Arabic (the request was written in Arabic).
  final bool arabic;

  const InterpreterResult({
    required this.commands,
    required this.notes,
    this.question,
    this.arabic = false,
  });
}

/// Pluggable interpreter contract. A future LLM-backed adapter can implement
/// this and return the SAME structured commands; nothing else changes.
abstract class CommandInterpreter {
  InterpreterResult interpret({
    required String request,
    required List<Employee> employees,
    required List<ReceptionArea> areas,
    required DateTime weekStart,
    DateTime? today,
  });
}

/// Offline, deterministic understanding of English and Arabic (including
/// Egyptian colloquial) requests, using keyword rules over known names.
class RuleBasedCommandInterpreter implements CommandInterpreter {
  const RuleBasedCommandInterpreter();

  // Day words, after [normalize]. Bare forms that are also numbers
  // (اتنين = two, اربع = four) only count with «ال» or after «يوم».
  static const _dayWords = {
    'monday': 1,
    'mon': 1,
    'tuesday': 2,
    'tue': 2,
    'tues': 2,
    'wednesday': 3,
    'wed': 3,
    'thursday': 4,
    'thu': 4,
    'thur': 4,
    'thurs': 4,
    'friday': 5,
    'fri': 5,
    'saturday': 6,
    'sat': 6,
    'sunday': 7,
    'sun': 7,
    'الاثنين': 1,
    'الاتنين': 1,
    'الثلاثاء': 2,
    'الثلاثا': 2,
    'التلات': 2,
    'التلاتاء': 2,
    'التلاتا': 2,
    'الاربعاء': 3,
    'الاربع': 3,
    'الاربعا': 3,
    'الخميس': 4,
    'الجمعه': 5,
    'السبت': 6,
    'الاحد': 7,
    'الحد': 7,
  };
  static const _bareDayWords = {
    'اثنين': 1,
    'اتنين': 1,
    'ثلاثاء': 2,
    'تلات': 2,
    'اربعاء': 3,
    'اربع': 3,
    'خميس': 4,
    'جمعه': 5,
    'سبت': 6,
    'احد': 7,
    'حد': 7,
  };

  static const _numberWords = {
    'one': 1,
    'two': 2,
    'three': 3,
    'four': 4,
    'five': 5,
    'six': 6,
    'seven': 7,
    'eight': 8,
    'nine': 9,
    'ten': 10,
    'واحد': 1,
    'واحده': 1,
    'اتنين': 2,
    'اثنين': 2,
    'تنين': 2,
    'شخصين': 2,
    'نفرين': 2,
    'تلاته': 3,
    'ثلاثه': 3,
    'اربعه': 4,
    'خمسه': 5,
    'سته': 6,
    'سبعه': 7,
  };

  /// Lower-case, unify Arabic letter forms, drop diacritics and tatweel,
  /// and turn Arabic-Indic digits into ASCII.
  static String normalize(String input) {
    final sb = StringBuffer();
    for (final r in input.toLowerCase().runes) {
      if (r >= 0x0660 && r <= 0x0669) {
        sb.writeCharCode(0x30 + r - 0x0660);
      } else if (r >= 0x06F0 && r <= 0x06F9) {
        sb.writeCharCode(0x30 + r - 0x06F0);
      } else if (r == 0x0623 || r == 0x0625 || r == 0x0622 || r == 0x0671) {
        sb.write('ا');
      } else if (r == 0x0629) {
        sb.write('ه');
      } else if (r == 0x0649) {
        sb.write('ي');
      } else if (r == 0x0624) {
        sb.write('و');
      } else if (r == 0x0626) {
        sb.write('ي');
      } else if ((r >= 0x064B && r <= 0x065F) || r == 0x0640 || r == 0x0670) {
        continue; // diacritics, tatweel
      } else if (r == 0x061F || r == 0x060C || r == 0x061B) {
        sb.write(' ');
      } else {
        sb.writeCharCode(r);
      }
    }
    return sb.toString();
  }

  static List<String> _tokenize(String normalized) => normalized
      .split(RegExp(r'[^\p{L}\p{N}:]+', unicode: true))
      .where((t) => t.isNotEmpty)
      .toList();

  /// Forms a word may stand for once Arabic one-letter prefixes are removed:
  /// «وأحمد» → أحمد, «للعيادات» → العيادات, عيادات.
  static Set<String> _forms(String token) {
    final out = <String>{token};
    void add(String t) {
      if (t.length < 2) return;
      out.add(t);
      if (t.startsWith('ال') && t.length > 3) out.add(t.substring(2));
    }

    add(token);
    if (token.startsWith('لل') && token.length > 3) {
      add('ال${token.substring(2)}');
    }
    for (final p in ['و', 'ل', 'ب', 'ف', 'ك']) {
      if (token.startsWith(p) && token.length > 3) {
        final rest = token.substring(1);
        add(rest);
        if (rest.startsWith('ل') && !rest.startsWith('ال') && rest.length > 3) {
          add(rest.substring(1));
        }
        if (rest.startsWith('لل') && rest.length > 3) {
          add('ال${rest.substring(2)}');
        }
      }
    }
    return out;
  }

  static bool _hasAny(String text, List<String> words) =>
      words.any((w) => text.contains(w));

  static bool _hasWord(List<Set<String>> forms, List<String> words) =>
      forms.any((f) => words.any(f.contains));

  @override
  InterpreterResult interpret({
    required String request,
    required List<Employee> employees,
    required List<ReceptionArea> areas,
    required DateTime weekStart,
    DateTime? today,
  }) {
    final ar = isArabicText(request);
    final text = ' ${normalize(request)} ';
    final tokens = _tokenize(text);
    final forms = tokens.map(_forms).toList();
    final start = _startOfDay(weekStart);
    final people = _findEmployees(tokens, forms, employees);
    final emp = people.isEmpty ? null : people.first;
    final day = _findDay(tokens, forms, start, today);
    final date = day == null ? null : start.add(Duration(days: day));
    final wholeWeek = _hasAny(text, [
      'week',
      'الاسبوع',
      'اسبوع',
      'الجدول كله',
      'كل الايام',
      'الايام كلها',
    ]);

    InterpreterResult done(SchedulingCommand c) =>
        InterpreterResult(commands: [c], notes: const [], arabic: ar);
    InterpreterResult ask(AssistantQuestion q) => InterpreterResult(
        commands: const [], notes: const [], question: q, arabic: ar);
    InterpreterResult note(String arText, String enText) => InterpreterResult(
        commands: const [], notes: [ar ? arText : enText], arabic: ar);

    final isQuestion = text.contains('?') ||
        request.contains('؟') ||
        _hasWord(forms, [
          'مين',
          'فين',
          'ايه',
          'كام',
          'who',
          'what',
          'how',
          'where',
          'هل',
          'ازاي'
        ]);

    // ---- Questions (nothing changes) ----
    if (_hasWord(forms, ['مين', 'who']) &&
        _hasAny(text, [
          'شغال',
          'بيشتغل',
          'موجود',
          'جاي',
          'نازل',
          'ورديه',
          'شيفت',
          'work',
          'on shift',
          'scheduled',
          'in '
        ])) {
      final when = date ?? (today != null ? _startOfDay(today) : null) ?? start;
      return ask(WhoWorksQuestion(when));
    }
    if (_hasAny(text,
        ['كام ساعه', 'ساعات', 'عدد الساعات', 'hours', 'how many hours'])) {
      return ask(HoursQuestion(emp?.id));
    }
    final gapWords = [
      'ناقص',
      'النقص',
      'نقص',
      'نواقص',
      'النواقص',
      'العجز',
      'عجز',
      'التغطيه',
      'تغطيه',
      'gap',
      'short',
      'missing',
      'coverage'
    ];
    final fillVerbs = [
      'املا',
      'املي',
      'كمل',
      'كملي',
      'غطي',
      'سد',
      'سدد',
      'fill',
      'cover the',
      'complete'
    ];
    if (_hasAny(text, gapWords) &&
        !_hasWord(forms, fillVerbs) &&
        !_hasAny(text, fillVerbs) &&
        isQuestion) {
      return ask(const GapsQuestion());
    }

    // ---- Build the week ----
    if (_hasAny(text, [
          'generate',
          'best schedule',
          'build the',
          'rebuild',
          'ابني',
          'ابنيلي',
          'اعمل جدول',
          'اعملي جدول',
          'اعمل الجدول',
          'جهز الجدول',
          'جهزلي',
          'ولد',
          'وزع الناس',
          'وزعهم',
          'رتب الجدول',
          'رتب الاسبوع',
          'من الصفر',
          'جدول جديد'
        ]) &&
        emp == null) {
      return done(GenerateBestScheduleCommand(weekStart: start));
    }

    // ---- Fill shortages ----
    if (_hasAny(text, fillVerbs) && _hasAny(text, gapWords) ||
        _hasAny(text, [
          'fill gaps',
          'fill the gaps',
          'املا الناقص',
          'كمل الناقص',
          'غطي الناقص',
          'سد النقص',
          'سد العجز'
        ])) {
      return done(const FillGapsCommand());
    }

    // ---- Swap two people ----
    final swapWords = [
      'swap',
      'switch',
      'exchange',
      'بدل',
      'بادل',
      'تبديل',
      'تبادل',
      'بدلهم',
      'بدلي',
      'اعكس'
    ];
    if (_hasWord(forms, swapWords) || _hasAny(text, ['مكان بعض'])) {
      if (people.length < 2) {
        return note(
            'عشان أبدّل محتاج اسمين. مثال: «بدّل أحمد ومحمد يوم الخميس».',
            'To swap I need two names, e.g. "Swap Ahmed and Mohamed on Thursday".');
      }
      return done(SwapEmployeesCommand(
        firstId: people[0].id,
        firstName: people[0].fullName,
        secondId: people[1].id,
        secondName: people[1].fullName,
        date: wholeWeek ? null : date,
      ));
    }

    // ---- Clear a day / the week (no name given) ----
    final clearWords = [
      'امسح',
      'فضي',
      'فضيلي',
      'نضف',
      'clear',
      'empty',
      'wipe',
      'شيل الكل',
      'شيل كل',
      'remove all',
      'remove everyone'
    ];
    if (emp == null && _hasAny(text, clearWords)) {
      if (date != null && !wholeWeek) {
        return done(ClearShiftsCommand(date: date));
      }
      return done(const ClearShiftsCommand());
    }

    // ---- No night shifts for someone ----
    final nightWords = [
      'night',
      'ليل',
      'الليل',
      'بالليل',
      'ليلي',
      'الليلي',
      'سهر',
      'السهر',
      'سهره',
      'نايت',
      'overnight'
    ];
    final noWords = [
      'not',
      "don't",
      'dont',
      'do not',
      'never',
      'no ',
      'مش',
      ' ما ',
      'متحطش',
      'ماتحطش',
      'بلاش',
      ' لا ',
      'ممنوع',
      'من غير',
      'بدون',
      'شيل',
      'ابعد',
      'مينفعش'
    ];
    if (_hasWord(forms, nightWords) && _hasAny(text, noWords)) {
      if (emp == null) {
        return note('مش لاقي الموظف ده. اكتب اسمه زي ما هو في قائمة الموظفين.',
            'Could not find that employee.');
      }
      return done(RestrictNightShiftsCommand(
          employeeId: emp.id, employeeName: emp.fullName));
    }

    // ---- Day off / remove someone ----
    final offWords = [
      ' off ',
      'day off',
      'leave',
      'اجازه',
      'الاجازه',
      'اوف',
      'راحه',
      'مش جاي',
      'مش هيجي',
      'مش هييجي',
      'مش هينزل',
      'غايب',
      'غياب',
      'ريحه',
      'ريحيه',
      'اديله',
      'اديها'
    ];
    final removeWords = [
      'شيل',
      'شيله',
      'شيلها',
      'امسح',
      'remove',
      'take',
      'drop'
    ];
    final moveWords = [
      'move',
      'transfer',
      'انقل',
      'نقل',
      'حول',
      'حوله',
      'ودي',
      'وديه',
      'وديها',
      'حط',
      'حطه',
      'حطها',
      'خليه في',
      'خليها في'
    ];
    final wantsOff = _hasAny(text, offWords) ||
        (text.startsWith(' make ') && !text.contains('move')) ||
        (_hasWord(forms, removeWords) && emp != null);
    if (wantsOff && !_hasWord(forms, moveWords) && !text.contains('move')) {
      if (emp == null) {
        return note('مش لاقي الموظف ده. اكتب اسمه زي ما هو في قائمة الموظفين.',
            'Could not find that employee.');
      }
      if (date != null && !wholeWeek) {
        return done(SetDayOffCommand(
            employeeId: emp.id, employeeName: emp.fullName, date: date));
      }
      if (wholeWeek) {
        return done(RemoveFromWeekCommand(
            employeeId: emp.id, employeeName: emp.fullName));
      }
      return note(
          'أنهي يوم؟ قول مثلاً «${emp.firstName} إجازة يوم الاتنين» أو «بكره».',
          'Which day? e.g. "Make ${emp.firstName} off on Monday".');
    }

    // ---- Move to another area ----
    if (_hasWord(forms, moveWords) || text.contains('move')) {
      final (from, to) = _findAreas(tokens, forms, areas);
      if (emp != null && to != null && date != null) {
        return done(MoveAssignmentAreaCommand(
          employeeId: emp.id,
          employeeName: emp.fullName,
          date: date,
          newAreaId: to.areaId,
          newAreaName: to.name,
          fromAreaId: from?.areaId,
        ));
      }
      final missing = [
        if (emp == null) ar ? 'اسم الموظف' : 'the name',
        if (to == null) ar ? 'المكان الجديد' : 'the new area',
        if (date == null) ar ? 'اليوم' : 'the day',
      ];
      return note(
          'عشان أنقل حد ناقصني: ${missing.join('، ')}. مثال: «انقل أحمد للعيادات يوم الأربع».',
          'To move someone I still need ${missing.join(', ')}. '
              'e.g. "Move Mohamed to Clinics on Wednesday".');
    }

    // ---- Extra people for a time window ----
    final window = _findTimeWindow(text);
    if (_hasAny(text, [
          'additional',
          'extra',
          'more people',
          'زياده',
          'زيادة',
          'كمان',
          'ضيف',
          'زود',
          'زودلي',
          'محتاج',
          'عاوز',
          'عايز',
          'need'
        ]) ||
        window != null) {
      final (_, to) = _findAreas(tokens, forms, areas);
      final area = to ?? (areas.isNotEmpty ? areas.first : null);
      if (window != null && date != null && area != null) {
        return done(AddCoverageCommand(
          date: date,
          startMinute: window.$1,
          endMinute: window.$2,
          areaId: area.areaId,
          areaName: area.name,
          count: _findCount(text, tokens),
        ));
      }
      if (window != null || date != null) {
        return note(
            'محتاج اليوم والوقت. مثال: «عاوز 2 زيادة من 8 الصبح لـ 3 العصر يوم الخميس».',
            'I need the day and the time range, e.g. "I need two extra '
                'people from 8 AM to 3 PM on Thursday".');
      }
    }

    return note(
        'مش فاهم قصدك. جرّب مثلاً:\n'
            '• «أحمد إجازة يوم الاتنين»\n'
            '• «انقل محمد للعيادات يوم الأربع»\n'
            '• «بدّل أحمد ومحمد يوم الخميس»\n'
            '• «عاوز 2 زيادة من 8 الصبح لـ 3 العصر يوم السبت»\n'
            '• «ما تحطش مينا بالليل»\n'
            '• «املا النواقص» أو «ابني الجدول من الصفر»\n'
            '• «فضّي يوم الحد»\n'
            '• «مين شغال بكره؟» أو «أحمد شغال كام ساعة؟» أو «فين النقص؟»',
        'Sorry, I could not interpret that. Try e.g. "Make Ahmed off on '
            'Tuesday", "Move Mohamed to Clinics on Wednesday", "Swap Ahmed '
            'and Mina on Thursday", "I need two additional employees from '
            '8 AM to 3 PM on Friday", "Do not assign Mina to night shifts '
            'this week", "Fill the gaps", "Clear Sunday", "Who works '
            'tomorrow?", "How many hours does Ahmed work?" or "Generate the '
            'best schedule".');
  }

  /// Employees named in the text, in the order they appear.
  List<Employee> _findEmployees(
      List<String> tokens, List<Set<String>> forms, List<Employee> employees) {
    final found = <(int, int, Employee)>[]; // position, strength, employee
    for (final e in employees) {
      final first = normalize(e.firstName.trim());
      final last = normalize(e.lastName.trim());
      final full = normalize(e.fullName.trim());
      int? pos;
      var strength = 0;
      // Whole multi-word name first («محمد علي»).
      final fullParts = _tokenize(full);
      if (fullParts.length > 1) {
        for (var i = 0; i + fullParts.length <= tokens.length; i++) {
          var ok = true;
          for (var j = 0; j < fullParts.length; j++) {
            if (!forms[i + j].contains(fullParts[j])) {
              ok = false;
              break;
            }
          }
          if (ok) {
            pos = i;
            strength = 3;
            break;
          }
        }
      }
      if (pos == null) {
        for (var i = 0; i < tokens.length; i++) {
          if (first.length >= 2 && forms[i].contains(first)) {
            pos = i;
            strength = 2;
            break;
          }
          if (last.length >= 3 && forms[i].contains(last)) {
            pos = i;
            strength = 1;
            break;
          }
        }
      }
      if (pos != null) found.add((pos, strength, e));
    }
    // Same spot claimed by several people (two «أحمد»): keep the strongest.
    final bySpot = <int, (int, int, Employee)>{};
    for (final f in found) {
      final cur = bySpot[f.$1];
      if (cur == null || f.$2 > cur.$2) bySpot[f.$1] = f;
    }
    final list = bySpot.values.toList()..sort((a, b) => a.$1.compareTo(b.$1));
    return [for (final f in list) f.$3];
  }

  /// (from, to) areas named in the text. A name after «من»/from is the
  /// source; one after «لـ / إلى / على / في»/to, or written «للعيادات», is the
  /// target. A single unmarked area is the target.
  (ReceptionArea?, ReceptionArea?) _findAreas(
      List<String> tokens, List<Set<String>> forms, List<ReceptionArea> areas) {
    ReceptionArea? from;
    ReceptionArea? to;
    final unmarked = <ReceptionArea>[];
    for (final a in areas) {
      final parts = _tokenize(normalize(a.name));
      if (parts.isEmpty) continue;
      final head = parts.first;
      final headBare =
          head.startsWith('ال') && head.length > 3 ? head.substring(2) : head;
      for (var i = 0; i < tokens.length; i++) {
        if (!(forms[i].contains(head) || forms[i].contains(headBare))) {
          continue;
        }
        final tok = tokens[i];
        final prev = i > 0 ? tokens[i - 1] : '';
        if (['from', 'من'].contains(prev)) {
          from ??= a;
        } else if (['to', 'into', 'الي', 'ل', 'علي', 'في', 'in']
                .contains(prev) ||
            (tok.startsWith('ل') && !tok.startsWith('ال')) ||
            tok.startsWith('لل')) {
          to ??= a;
        } else {
          unmarked.add(a);
        }
        break;
      }
    }
    if (to == null && unmarked.isNotEmpty) {
      to = unmarked.length > 1 && from == null ? unmarked[1] : unmarked.first;
      if (from == null && unmarked.length > 1) from = unmarked.first;
    }
    return (from, to);
  }

  /// Day offset inside the week (0 = Saturday), or null.
  int? _findDay(List<String> tokens, List<Set<String>> forms, DateTime start,
      DateTime? today) {
    for (var i = 0; i < tokens.length; i++) {
      for (final f in forms[i]) {
        final w = _dayWords[f];
        if (w != null) return DateTimeUtils.dayIndex(w);
      }
      final prev = i > 0 ? tokens[i - 1] : '';
      if (prev == 'يوم') {
        final w = _bareDayWords[tokens[i]];
        if (w != null) return DateTimeUtils.dayIndex(w);
      }
    }
    if (today != null) {
      int? rel;
      if (tokens.any((t) =>
          ['النهارده', 'انهارده', 'النهاردا', 'اليوم', 'today'].contains(t))) {
        rel = 0;
      } else if (tokens
          .any((t) => ['بكره', 'بكرا', 'غدا', 'tomorrow'].contains(t))) {
        rel = 1;
      } else if (tokens.any((t) => ['امبارح', 'yesterday'].contains(t))) {
        rel = -1;
      } else if (tokens.any((t) => ['بعد'].contains(t)) &&
          tokens.any((t) => ['بكره', 'بكرا'].contains(t))) {
        rel = 2;
      }
      if (rel != null) {
        final d = _startOfDay(today).add(Duration(days: rel));
        final offset = d.difference(start).inDays;
        if (offset >= 0 && offset < 7) return offset;
      }
    }
    return null;
  }

  int _findCount(String text, List<String> tokens) {
    final digit = RegExp(
            r'(\d+)\s*(?:additional|extra|more|employees|employee|people|persons|زياده|كمان|موظف|موظفين|اشخاص|افراد|نفر|انفار)')
        .firstMatch(text);
    if (digit != null) return int.tryParse(digit.group(1)!) ?? 1;
    final lead = RegExp(r'(?:need|محتاج|عاوز|عايز|ضيف|زود|زودلي)\s+(\d+)\b')
        .firstMatch(text);
    if (lead != null) return int.tryParse(lead.group(1)!) ?? 1;
    for (var i = 0; i < tokens.length; i++) {
      final n = _numberWords[tokens[i]];
      if (n == null) continue;
      // «الاتنين» is Monday; a bare «اتنين» right after «يوم» is too.
      if (i > 0 && tokens[i - 1] == 'يوم') continue;
      return n;
    }
    return 1;
  }

  static const _am = r'am|a\.m\.|ص|صباحا|الصبح|صبحا|الفجر|بدري';
  static const _pm =
      r'pm|p\.m\.|م|مساء|مساءا|المسا|بليل|بالليل|الضهر|الظهر|ضهرا|ظهرا|العصر|عصرا|المغرب|العشا';

  (int, int)? _findTimeWindow(String text) {
    final t = text.replaceAll(RegExp(r'(?:الساعه|ساعه)\s*'), '');
    final match = RegExp(
      '(?:from|من)\\s*(\\d{1,2})(?::(\\d{2}))?\\s*($_am|$_pm)?\\s*'
      '(?:to|till|until|-|الي|لحد|ل)\\s*(\\d{1,2})(?::(\\d{2}))?\\s*($_am|$_pm)?(?![\\p{L}])',
      unicode: true,
    ).firstMatch(t);
    if (match == null) return null;
    final start = _toMinutes(match.group(1)!, match.group(2), match.group(3));
    var end = _toMinutes(match.group(4)!, match.group(5), match.group(6));
    if (match.group(6) == null && end < start && end + 720 > start) {
      end += 720; // «من 8 لـ 3» means until 3 in the afternoon
    }
    if (end <= start) end += 1440; // crosses midnight
    return (start, end);
  }

  int _toMinutes(String hourStr, String? minStr, String? marker) {
    var hour = int.parse(hourStr) % 24;
    final minute = int.tryParse(minStr ?? '') ?? 0;
    if (marker != null) {
      final pm = RegExp('^(?:$_pm)\$').hasMatch(marker);
      final night = ['بليل', 'بالليل', 'العشا'].contains(marker);
      if (night && hour == 12) {
        hour = 0;
      } else if (night && hour < 6) {
        // 2 بالليل = 02:00
      } else if (pm && hour < 12) {
        hour += 12;
      } else if (!pm && hour == 12) {
        hour = 0;
      }
    }
    return hour * 60 + minute;
  }

  DateTime _startOfDay(DateTime d) => DateTime(d.year, d.month, d.day);
}
