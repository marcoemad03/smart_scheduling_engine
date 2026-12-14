import 'package:reception_workforce_scheduler/features/staffing/presentation/pages/staffing_requirements_page.dart'
    show localizedDayName;
import 'package:reception_workforce_scheduler/core/utils/date_time_utils.dart';
import 'package:reception_workforce_scheduler/core/widgets/top_toast.dart';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:reception_workforce_scheduler/core/session_providers.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/core/utils/validators.dart';
import 'package:reception_workforce_scheduler/core/widgets/form_sheet.dart';
import 'package:reception_workforce_scheduler/features/areas/domain/entities/reception_area.dart';
import 'package:reception_workforce_scheduler/features/employees/data/employees_repository.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/entities/employee.dart';
import 'package:reception_workforce_scheduler/features/employees/domain/services/employee_account_service.dart';
import 'package:reception_workforce_scheduler/features/employees/presentation/widgets/preferred_areas_editor.dart';
import 'package:reception_workforce_scheduler/features/schedules/domain/services/whatsapp_link.dart';
import 'package:reception_workforce_scheduler/features/settings/data/system_settings_repository.dart';
import 'package:reception_workforce_scheduler/features/shifts/data/shift_templates_repository.dart';
import 'package:reception_workforce_scheduler/features/shifts/domain/work_periods.dart';
import 'package:reception_workforce_scheduler/l10n/app_localizations.dart';

/// Localizes account-provisioning errors for display.
String localizeAccountError(AppLocalizations l10n, Object error) {
  if (error is AccountProvisionException) {
    switch (error.code) {
      case 'email-already-in-use':
        return l10n.authErrEmailInUse;
      case 'weak-password':
        return l10n.authErrWeakPassword;
      case 'invalid-email':
        return l10n.authInvalidEmail;
      case 'network-request-failed':
        return l10n.authNetworkError;
      default:
        return l10n.accountUnknownError;
    }
  }
  return l10n.accountUnknownError;
}

/// Opens the add/edit employee form (dialog on wide screens, sheet on phones).
Future<void> showEmployeeForm(BuildContext context, {Employee? employee}) =>
    showFormSheet<void>(context,
        maxWidth: 620, builder: (_) => EmployeeForm(employee: employee));

class EmployeeForm extends ConsumerStatefulWidget {
  final Employee? employee;
  const EmployeeForm({super.key, this.employee});

  @override
  ConsumerState<EmployeeForm> createState() => _EmployeeFormState();
}

class _EmployeeFormState extends ConsumerState<EmployeeForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _first;
  late final TextEditingController _last;
  late final TextEditingController _code;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late final TextEditingController _hours;
  late final TextEditingController _notes;
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  late DateTime _hireDate;
  late bool _active;
  late Set<String> _allowed;
  late List<String> _preferred;
  late bool _autoSchedule;
  late Map<String, String> _homeAreas;
  late Set<String> _usualShifts;
  late Set<int> _daysOff;
  late bool _createAccount;
  bool _showPassword = false;
  String _initialRole = 'employee';
  String _role = 'employee';

  /// True once the admin picks a role; until then an existing account's
  /// role is left alone.
  bool _roleTouched = false;
  List<ReceptionArea> _areas = const [];
  bool _saving = false;
  String? _error;

  Employee? get _e => widget.employee;
  bool get _isCreate => _e == null;
  bool get _hasAccount => _e?.hasAccount ?? false;

  @override
  void initState() {
    super.initState();
    final e = _e;
    _first = TextEditingController(text: e?.firstName ?? '');
    _last = TextEditingController(text: e?.lastName ?? '');
    _code = TextEditingController(text: e?.employeeCode ?? '');
    _email = TextEditingController(text: e?.email ?? '');
    _phone = TextEditingController(text: e?.phone ?? '');
    _hours = TextEditingController(
        text: (e?.maxWeeklyHours ?? 48).toStringAsFixed(0));
    _notes = TextEditingController(text: e?.notes ?? '');
    _hireDate = e?.hireDate ?? DateTime.now();
    _active = e?.isActive ?? true;
    _allowed = {...?e?.allowedAreaIds};
    _preferred = [...?e?.preferredAreaIds];
    _autoSchedule = e?.autoSchedule ?? true;
    _daysOff = {
      ...(e?.daysOff ?? const [DateTime.friday])
    };
    _homeAreas = {...?e?.homeAreas};
    _usualShifts = {...?e?.usualShiftIds};
    _createAccount = _isCreate;
    _load();
  }

  Future<void> _load() async {
    final vm = ref.read(employeesViewModelProvider.notifier);
    try {
      final areas = await vm.loadAreas();
      String? code;
      if (_isCreate) code = await vm.nextEmployeeCode();
      String? role;
      if (_hasAccount) {
        role = await ref
            .read(employeeAccountServiceProvider)
            .fetchUserRole(_e!.authUid);
      }
      if (!mounted) return;
      setState(() {
        _areas = areas;
        if (code != null && _code.text.isEmpty) _code.text = code;
        if (role != null) {
          _initialRole = role;
          _role = role;
        }
      });
    } catch (_) {
      // The form still works without suggestions; saving reports real errors.
    }
  }

  @override
  void dispose() {
    for (final c in [
      _first,
      _last,
      _code,
      _email,
      _phone,
      _hours,
      _notes,
      _password,
      _confirm
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String get _countryCode {
    try {
      return ref
              .read(systemSettingsViewModelProvider)
              .valueOrNull
              ?.whatsappCountryCode ??
          '20';
    } catch (_) {
      return '20';
    }
  }

  List<Employee> get _others =>
      (ref.read(employeesViewModelProvider).valueOrNull ?? const [])
          .where((x) => x.id != _e?.id)
          .toList();

  String? _vRequired(String? v, AppLocalizations l10n) =>
      (v ?? '').trim().isEmpty ? l10n.required : null;

  String? _vEmail(String? v, AppLocalizations l10n) {
    final email = (v ?? '').trim();
    if (email.isEmpty) return l10n.required;
    if (!Validators.isValidEmail(email)) return l10n.invalidEmail;
    final clash = _others
        .where((x) => x.email.trim().toLowerCase() == email.toLowerCase())
        .firstOrNull;
    return clash == null ? null : l10n.fxEmailTaken(clash.fullName);
  }

  String? _vCode(String? v, AppLocalizations l10n) {
    final code = (v ?? '').trim();
    if (code.isEmpty) return null;
    final clash = _others
        .where((x) => x.employeeCode.trim().toLowerCase() == code.toLowerCase())
        .firstOrNull;
    return clash == null ? null : l10n.fxCodeTaken(clash.fullName);
  }

  String? _vPhone(String? v, AppLocalizations l10n) {
    final raw = (v ?? '').trim();
    if (raw.isEmpty) return null;
    return normalizeWhatsAppNumber(raw, countryCode: _countryCode) == null
        ? l10n.fxPhoneInvalid
        : null;
  }

  String? _vHours(String? v, AppLocalizations l10n) {
    final h = double.tryParse(toAsciiDigits((v ?? '').trim()));
    return (h == null || h < 1 || h > 80) ? l10n.fxHoursInvalid : null;
  }

  String _generatePassword() {
    const chars = 'abcdefghjkmnpqrstuvwxyzABCDEFGHJKMNPQRSTUVWXYZ23456789';
    final rnd = Random.secure();
    return List.generate(12, (_) => chars[rnd.nextInt(chars.length)]).join();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context)!;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final vm = ref.read(employeesViewModelProvider.notifier);
    final accounts = ref.read(employeeAccountServiceProvider);
    final employee = _e;
    final employeeId = employee?.id ?? const Uuid().v4();

    final myUid = ref.read(currentUidProvider);
    if (employee != null &&
        employee.authUid.isNotEmpty &&
        employee.authUid == myUid &&
        _role != 'admin') {
      setState(() => _error = l10n.cannotRemoveOwnAdminRole);
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      var authUid = employee?.authUid ?? '';
      if (!_hasAccount && _createAccount) {
        final email = _email.text.trim();
        try {
          final existed = await accounts.findUidByEmail(email) != null;
          authUid = await accounts.createOrReuseAccount(
              email: email, password: _password.text);
          await accounts.ensureUserProfile(
            uid: authUid,
            email: email,
            displayName: '${_first.text.trim()} ${_last.text.trim()}'.trim(),
            linkedEmployeeId: employeeId,
          );
          if (existed) {
            _initialRole =
                await accounts.fetchUserRole(authUid) ?? _initialRole;
          }
          messenger.showTop(SnackBar(
              content: Text(existed
                  ? l10n.accountReused(email)
                  : l10n.accountCreatedFor(email))));
        } catch (err) {
          setState(() {
            _saving = false;
            _error = localizeAccountError(l10n, err);
          });
          return;
        }
      }

      await vm.save(Employee(
        id: employeeId,
        firstName: _first.text.trim(),
        lastName: _last.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        hireDate: _hireDate,
        maxWeeklyHours: double.parse(toAsciiDigits(_hours.text.trim())),
        allowedAreaIds: _allowed.toList(),
        preferredAreaIds: _preferred,
        isActive: _active,
        autoSchedule: _autoSchedule,
        homeAreas: {
          for (final e in _homeAreas.entries)
            if (e.value.isNotEmpty) e.key: e.value,
        },
        usualShiftIds: _usualShifts.toList(),
        daysOff: _daysOff.toList()..sort(),
        employeeCode: _code.text.trim(),
        notes: _notes.text.trim(),
        authUid: authUid,
        createdAt: employee?.createdAt ?? DateTime.now(),
      ));

      if (authUid.isNotEmpty) {
        try {
          await accounts.linkEmployeeToUser(authUid, employeeId);
        } catch (_) {
          // Repaired by syncAccountLinks on the next admin start.
        }
        if (_role != _initialRole && (_hasAccount || _roleTouched)) {
          try {
            await accounts.updateUserRole(authUid, _role);
          } catch (_) {
            messenger.showTop(SnackBar(content: Text(l10n.fxRoleNotSaved)));
          }
        }
      }
      messenger.showTop(SnackBar(content: Text(l10n.employeeSaved)));
      if (mounted) navigator.pop();
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = l10n.fxSaveFailed;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final activeAreas = _areas.where((a) => a.isActive).toList();
    final templates =
        (ref.watch(shiftTemplatesProvider).valueOrNull ?? const [])
            .where((t) => t.isActive || _usualShifts.contains(t.templateId))
            .toList();

    String periodLabel(WorkPeriod p) => switch (p) {
          WorkPeriod.morning => l10n.wsHomeMorning,
          WorkPeriod.evening => l10n.wsHomeEvening,
          WorkPeriod.night => l10n.wsHomeNight,
        };

    String hm(int m) {
      final x = m % 1440;
      return '${(x ~/ 60).toString().padLeft(2, '0')}:${(x % 60).toString().padLeft(2, '0')}';
    }

    Widget heading(String text, {String? hint}) => Padding(
          padding:
              const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(text,
                  style:
                      theme.textTheme.titleSmall?.copyWith(color: c.primary)),
              if (hint != null)
                Text(hint,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: c.onSurfaceVariant)),
            ],
          ),
        );

    Widget pair(Widget a, Widget b) => LayoutBuilder(
          builder: (context, box) => box.maxWidth < 420
              ? Column(children: [a, const SizedBox(height: AppSpacing.lg), b])
              : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: a),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: b),
                ]),
        );

    return FormSheetContent(
      title: _isCreate ? l10n.addEmployee : l10n.editEmployee,
      icon: Icons.person_outline,
      actions: FormActions(
        saving: _saving,
        error: _error,
        onSave: _save,
        onCancel: () => Navigator.pop(context),
      ),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            heading(l10n.sectionProfile),
            pair(
              TextFormField(
                controller: _first,
                autofocus: _isCreate,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.givenName],
                decoration: InputDecoration(labelText: l10n.firstName),
                validator: (v) => _vRequired(v, l10n),
              ),
              TextFormField(
                controller: _last,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.familyName],
                decoration: InputDecoration(labelText: l10n.lastName),
                validator: (v) => _vRequired(v, l10n),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _code,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: l10n.employeeCode),
              validator: (v) => _vCode(v, l10n),
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              decoration: InputDecoration(labelText: l10n.email),
              validator: (v) => _vEmail(v, l10n),
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.telephoneNumber],
              decoration: InputDecoration(
                  labelText: l10n.phone, helperText: l10n.fxPhoneHint),
              validator: (v) => _vPhone(v, l10n),
            ),
            const SizedBox(height: AppSpacing.lg),
            pair(
              TextFormField(
                controller: _hours,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(labelText: l10n.maxWeeklyHours),
                validator: (v) => _vHours(v, l10n),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(AppRadius.md),
                onTap: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: _hireDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );
                  if (d != null) setState(() => _hireDate = d);
                },
                child: InputDecorator(
                  decoration: InputDecoration(
                      labelText: l10n.hireDate,
                      suffixIcon: const Icon(Icons.calendar_today_outlined)),
                  child: Text(DateFormat.yMMMd(
                          Localizations.localeOf(context).languageCode)
                      .format(_hireDate)),
                ),
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_active ? l10n.active : l10n.inactive),
              value: _active,
              onChanged: (v) => setState(() => _active = v),
            ),
            heading(l10n.allowedAreas, hint: l10n.allowedAreasHint),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final a in activeAreas)
                  FilterChip(
                    label: Text(a.name),
                    selected: _allowed.contains(a.areaId),
                    onSelected: (sel) => setState(() => sel
                        ? _allowed.add(a.areaId)
                        : _allowed.remove(a.areaId)),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            // Edits stay in this form until Save; nothing is written earlier.
            PreferredAreasEditor(
              areas: _areas,
              preferredAreaIds: _preferred,
              onChanged: (ids) => setState(() => _preferred = ids),
            ),
            heading(l10n.wsSection, hint: l10n.wsSectionHint),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.wsAuto),
              subtitle: _autoSchedule ? null : Text(l10n.wsAutoOff),
              value: _autoSchedule,
              onChanged: (v) => setState(() => _autoSchedule = v),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.daysOffLabel,
                style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            Text(l10n.daysOffHelp,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant)),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final d in DateTimeUtils.daysOfWeek())
                  FilterChip(
                    label: Text(localizedDayName(l10n, d)),
                    selected: _daysOff.contains(d),
                    onSelected: (v) => setState(
                        () => v ? _daysOff.add(d) : _daysOff.remove(d)),
                  ),
              ],
            ),
            for (final p in WorkPeriod.values) ...[
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                key: ValueKey<Object?>((
                  p,
                  activeAreas.any((a) => a.areaId == _homeAreas[p.name])
                      ? _homeAreas[p.name]
                      : ''
                )),
                initialValue:
                    activeAreas.any((a) => a.areaId == _homeAreas[p.name])
                        ? _homeAreas[p.name]
                        : '',
                isExpanded: true,
                decoration: InputDecoration(labelText: periodLabel(p)),
                items: [
                  DropdownMenuItem(value: '', child: Text(l10n.wsNoHome)),
                  for (final a in activeAreas)
                    DropdownMenuItem(value: a.areaId, child: Text(a.name)),
                ],
                onChanged: (v) => setState(() => _homeAreas[p.name] = v ?? ''),
              ),
            ],
            heading(l10n.wsUsualShifts, hint: l10n.wsUsualShiftsHint),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final t in templates)
                  FilterChip(
                    label: Text(
                        '${t.name}  ${hm(t.startMinute)}–${hm(t.startMinute + t.durationMinutes)}'),
                    selected: _usualShifts.contains(t.templateId),
                    onSelected: (sel) => setState(() => sel
                        ? _usualShifts.add(t.templateId)
                        : _usualShifts.remove(t.templateId)),
                  ),
              ],
            ),
            heading(l10n.accountSection),
            if (_hasAccount)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.verified_user_outlined, color: c.primary),
                title: Text(l10n.accountLinked),
                subtitle: Text(_email.text),
              )
            else ...[
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.generateAccount),
                subtitle: Text(l10n.generateAccountDesc),
                value: _createAccount,
                onChanged: (v) => setState(() => _createAccount = v),
              ),
              if (_createAccount) ...[
                TextFormField(
                  controller: _password,
                  obscureText: !_showPassword,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.newPassword],
                  decoration: InputDecoration(
                    labelText: l10n.temporaryPassword,
                    suffixIcon: Row(mainAxisSize: MainAxisSize.min, children: [
                      IconButton(
                        tooltip: l10n.generatePassword,
                        icon: const Icon(Icons.casino_outlined),
                        onPressed: () => setState(() {
                          _password.text = _generatePassword();
                          _confirm.text = _password.text;
                          _showPassword = true;
                        }),
                      ),
                      IconButton(
                        icon: Icon(_showPassword
                            ? Icons.visibility_off
                            : Icons.visibility),
                        onPressed: () =>
                            setState(() => _showPassword = !_showPassword),
                      ),
                    ]),
                  ),
                  validator: (v) {
                    if (!_createAccount) return null;
                    if ((v ?? '').isEmpty) return l10n.required;
                    if (v!.length < 6) return l10n.passwordMinLength;
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                TextFormField(
                  controller: _confirm,
                  obscureText: !_showPassword,
                  decoration: InputDecoration(labelText: l10n.confirmPassword),
                  validator: (v) => _createAccount && v != _password.text
                      ? l10n.passwordMismatch
                      : null,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(l10n.passwordNeverStored,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: c.onSurfaceVariant)),
              ],
            ],
            if (_hasAccount || _createAccount) ...[
              const SizedBox(height: AppSpacing.lg),
              DropdownButtonFormField<String>(
                key: ValueKey<Object?>(_role),
                initialValue: _role,
                decoration: InputDecoration(
                    labelText: l10n.roleLabel, helperText: l10n.roleAdminHint),
                items: [
                  DropdownMenuItem(
                      value: 'employee', child: Text(l10n.roleEmployee)),
                  DropdownMenuItem(
                      value: 'supervisor', child: Text(l10n.roleSupervisor)),
                  DropdownMenuItem(value: 'admin', child: Text(l10n.roleAdmin)),
                ],
                onChanged: (v) => setState(() {
                  _role = v ?? 'employee';
                  _roleTouched = true;
                }),
              ),
            ] else
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Text(l10n.roleNeedsAccount,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: c.onSurfaceVariant)),
              ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _notes,
              maxLines: 3,
              decoration: InputDecoration(
                  labelText: l10n.notes, alignLabelWithHint: true),
            ),
          ],
        ),
      ),
    );
  }
}
