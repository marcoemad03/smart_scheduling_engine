import 'package:reception_workforce_scheduler/core/utils/text_utils.dart';
import 'package:reception_workforce_scheduler/core/utils/validators.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/entities/employee.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/whatsapp_link.dart';

enum ImportError { missingName, badEmail, badHours, duplicate }

enum ImportWarning { badPhone }

/// One line pasted by the manager, parsed and checked.
class ImportRow {
  final int line;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final double hours;
  final List<ImportError> errors;
  final List<ImportWarning> warnings;

  const ImportRow({
    required this.line,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.hours,
    this.errors = const [],
    this.warnings = const [],
  });

  bool get ok => errors.isEmpty;
  String get fullName => '$firstName $lastName'.trim();
}

const kMaxImportRows = 300;

const _nameWords = ['name', 'الاسم', 'اسم', 'الموظف'];
const _phoneWords = [
  'phone',
  'mobile',
  'tel',
  'whatsapp',
  'الموبايل',
  'الهاتف',
  'التليفون',
  'رقم',
  'واتساب'
];
const _emailWords = ['email', 'mail', 'البريد', 'الايميل', 'الإيميل'];
const _hoursWords = ['hours', 'ساعات', 'الساعات'];

String _detectDelimiter(String line) {
  final counts = {
    '\t': '\t'.allMatches(line).length,
    ',': ','.allMatches(line).length,
    ';': ';'.allMatches(line).length,
    '|': '|'.allMatches(line).length,
    '،': '،'.allMatches(line).length,
  };
  final best = counts.entries.reduce((a, b) => b.value > a.value ? b : a);
  return best.value == 0 ? '\u0000' : best.key;
}

int _indexOfHeader(List<String> cells, List<String> words) {
  for (var i = 0; i < cells.length; i++) {
    final c = cells[i].trim().toLowerCase();
    if (words.any((w) => c.contains(w))) return i;
  }
  return -1;
}

/// Parses pasted rows (copied from Excel/Sheets or typed). Accepts tab, comma,
/// semicolon or pipe separated text, with or without a header row. Without a
/// header the columns are: name, phone, email, weekly hours. [existing] is
/// used to flag people who are already in the system.
List<ImportRow> parseEmployeeImport(
  String text, {
  required List<Employee> existing,
  String countryCode = '20',
  double defaultHours = 48,
}) {
  final lines = text
      .split(RegExp(r'\r?\n'))
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty)
      .toList();
  if (lines.isEmpty) return const [];

  final delim = _detectDelimiter(lines.first);
  List<String> cells(String l) =>
      delim == '\u0000' ? [l] : l.split(delim).map((c) => c.trim()).toList();

  var nameCol = 0, phoneCol = 1, emailCol = 2, hoursCol = 3;
  var start = 0;
  final head = cells(lines.first);
  final hn = _indexOfHeader(head, _nameWords);
  final hp = _indexOfHeader(head, _phoneWords);
  final he = _indexOfHeader(head, _emailWords);
  final hh = _indexOfHeader(head, _hoursWords);
  if (hn >= 0 || hp >= 0 || he >= 0 || hh >= 0) {
    start = 1;
    nameCol = hn;
    phoneCol = hp;
    emailCol = he;
    hoursCol = hh;
    if (nameCol < 0) nameCol = 0;
  }

  String at(List<String> c, int i) => i >= 0 && i < c.length ? c[i] : '';

  final seen = <String>{};
  for (final e in existing) {
    if (e.email.trim().isNotEmpty) {
      seen.add('e:${e.email.trim().toLowerCase()}');
    }
    seen.add('n:${normalizeName(e.fullName)}');
  }

  final rows = <ImportRow>[];
  for (var i = start; i < lines.length && rows.length < kMaxImportRows; i++) {
    final c = cells(lines[i]);
    final fullName = at(c, nameCol).replaceAll(RegExp(r'\s+'), ' ').trim();
    final parts = fullName.split(' ');
    final first = parts.isEmpty ? '' : parts.first;
    final last = parts.length > 1 ? parts.sublist(1).join(' ') : '';
    final email = at(c, emailCol).trim();
    final phone = at(c, phoneCol).trim();
    final hoursRaw = toAsciiDigits(at(c, hoursCol).trim());

    final errors = <ImportError>[];
    final warnings = <ImportWarning>[];
    if (first.isEmpty) errors.add(ImportError.missingName);
    if (email.isNotEmpty && !Validators.isValidEmail(email)) {
      errors.add(ImportError.badEmail);
    }
    var hours = defaultHours;
    if (hoursRaw.isNotEmpty) {
      final h = double.tryParse(hoursRaw);
      if (h == null || h < 1 || h > 80) {
        errors.add(ImportError.badHours);
      } else {
        hours = h;
      }
    }
    if (phone.isNotEmpty &&
        normalizeWhatsAppNumber(phone, countryCode: countryCode) == null) {
      warnings.add(ImportWarning.badPhone);
    }

    if (errors.isEmpty) {
      final key = email.isNotEmpty
          ? 'e:${email.toLowerCase()}'
          : 'n:${normalizeName(fullName)}';
      if (seen.contains(key) || seen.contains('n:${normalizeName(fullName)}')) {
        errors.add(ImportError.duplicate);
      } else {
        seen.add(key);
        seen.add('n:${normalizeName(fullName)}');
      }
    }

    rows.add(ImportRow(
      line: i + 1,
      firstName: first,
      lastName: last,
      email: email,
      phone: warnings.contains(ImportWarning.badPhone) ? '' : phone,
      hours: hours,
      errors: errors,
      warnings: warnings,
    ));
  }
  return rows;
}
