import 'package:flutter/material.dart';

import 'package:arucad_campus_prototype/core/config/content_categories.dart';
import 'package:arucad_campus_prototype/core/l10n/app_strings.dart';
import 'package:arucad_campus_prototype/core/models/campus_models.dart';
import 'package:arucad_campus_prototype/core/models/staff_application.dart';
import 'package:arucad_campus_prototype/core/services/contracts.dart';
import 'package:arucad_campus_prototype/core/theme/arucad_theme.dart';
import 'package:arucad_campus_prototype/features/widgets/arucad_reference_components.dart';
import 'package:arucad_campus_prototype/features/widgets/campus_back_button.dart';

/// Real "Kendi Aktiviteni Oluştur" submission form — a student proposes an
/// activity at one of the app's real, admin-defined places with a department
/// head reviewer; it's saved as `pending_review` and stays invisible until
/// an admin (or the assigned head's queue) approves it.
class CreateOwnActivityScreen extends StatefulWidget {
  final CampusRepository repository;
  const CreateOwnActivityScreen({super.key, required this.repository});

  @override
  State<CreateOwnActivityScreen> createState() => _CreateOwnActivityScreenState();
}

class _CreateOwnActivityScreenState extends State<CreateOwnActivityScreen> {
  static const _defaultCategory = 'Öğrenci Etkinliği';

  late Future<_CreateFormData> _formFuture;
  final _titleC = TextEditingController();
  final _descriptionC = TextEditingController();
  String _category = _defaultCategory;
  String? _placeId;
  String? _staffId;
  DateTime? _eventDate;
  TimeOfDay? _time;
  List<PlaceBooking> _booked = const [];
  bool _loadingAvailability = false;
  bool _submitting = false;
  String? _error;

  /// The backend's conflict check and the event list read "HH:mm".
  String get _timeText => _time == null
      ? ''
      : '${_time!.hour.toString().padLeft(2, '0')}:'
          '${_time!.minute.toString().padLeft(2, '0')}';

  Future<void> _refreshAvailability() async {
    if (_placeId == null || _eventDate == null) {
      setState(() => _booked = const []);
      return;
    }
    setState(() => _loadingAvailability = true);
    try {
      final booked = await widget.repository.getPlaceAvailability(_placeId!, _eventDate!);
      if (!mounted) return;
      setState(() {
        _booked = booked;
        _loadingAvailability = false;
      });
    } catch (_) {
      // Availability is advisory; the server re-checks conflicts on submit.
      if (!mounted) return;
      setState(() => _loadingAvailability = false);
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _eventDate ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked == null) return;
    setState(() => _eventDate = picked);
    await _refreshAvailability();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 18, minute: 0),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked == null) return;
    setState(() => _time = picked);
  }

  @override
  void initState() {
    super.initState();
    _formFuture = _loadForm();
  }

  Future<_CreateFormData> _loadForm() async {
    final results = await Future.wait([
      widget.repository.getPlaces(),
      widget.repository.getStaff(departmentHeadOnly: true),
    ]);
    return _CreateFormData(
      places: results[0] as List<CampusPlace>,
      heads: results[1] as List<StaffProfile>,
    );
  }

  @override
  void dispose() {
    _titleC.dispose();
    _descriptionC.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final strings = AppLocale.of(context);
    if (_titleC.text.trim().isEmpty || _placeId == null || _staffId == null) {
      setState(() => _error = strings.t('ca_required'));
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await widget.repository.createOwnActivity(
        title: _titleC.text.trim(),
        placeId: _placeId!,
        responsibleStaffId: _staffId!,
        time: _timeText,
        eventDate: _eventDate,
        category: _category,
        description: _descriptionC.text.trim(),
      );
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop(true);
      messenger
          .showSnackBar(SnackBar(content: Text(strings.t('ca_submitted'))));
    } on PlaceConflictException catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = e.reason;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = strings.t('ca_failed');
      });
    }
  }

  String _staffLabel(StaffProfile s) => [
        s.name,
        if (s.department != null && s.department!.isNotEmpty) s.department!,
      ].join(' · ');

  @override
  Widget build(BuildContext context) {
    final strings = AppLocale.of(context);
    return Scaffold(
      appBar: AppBar(
          title: Text(strings.t('ca_title_screen')),
          leading: const CampusBackButton()),
      body: FutureBuilder<_CreateFormData>(
        future: _formFuture,
        builder: (context, snap) {
          if (snap.hasError) {
            return _LoadError(
              message: strings.t('ca_form_failed'),
              retryLabel: strings.t('common_retry'),
              onRetry: () => setState(() => _formFuture = _loadForm()),
            );
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return _form(context, strings, snap.data!);
        },
      ),
    );
  }

  Widget _form(BuildContext context, AppStrings strings, _CreateFormData data) {
    final places = data.places;
    final heads = data.heads;
    final date = _eventDate;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        _IntroBanner(text: strings.t('ca_intro')),
        const SizedBox(height: ArucadSpacing.md),
        _FormSection(
          icon: Icons.edit_note_rounded,
          title: strings.t('ca_section_details'),
          children: [
            TextField(
              controller: _titleC,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: strings.t('ca_title'),
                prefixIcon: const Icon(Icons.title_rounded),
              ),
            ),
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: _category,
              decoration: InputDecoration(
                labelText: strings.t('ca_category'),
                prefixIcon: const Icon(Icons.category_outlined),
              ),
              items: [
                for (final c in ContentCategories.activity)
                  DropdownMenuItem(
                      value: c,
                      child: Text(localizedActivityCategory(strings, c))),
              ],
              onChanged: (v) => setState(() => _category = v ?? _category),
            ),
            TextField(
              controller: _descriptionC,
              minLines: 3,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: strings.t('ca_description'),
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: ArucadSpacing.md),
        _FormSection(
          icon: Icons.place_outlined,
          title: strings.t('ca_section_place_time'),
          children: [
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: _placeId,
              decoration: InputDecoration(
                labelText: strings.t('ca_place'),
                prefixIcon: const Icon(Icons.location_on_outlined),
              ),
              items: [
                for (final p in places)
                  DropdownMenuItem(value: p.id, child: Text(p.name)),
              ],
              selectedItemBuilder: (context) => [
                for (final p in places)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(p.name,
                        overflow: TextOverflow.ellipsis, maxLines: 1),
                  ),
              ],
              onChanged: (v) {
                setState(() => _placeId = v);
                _refreshAvailability();
              },
            ),
            _PickerField(
              icon: Icons.calendar_today_outlined,
              label: strings.t('ca_date'),
              value: date == null
                  ? strings.t('ca_date_pick')
                  : '${date.day.toString().padLeft(2, '0')}.'
                      '${date.month.toString().padLeft(2, '0')}.${date.year}',
              placeholder: date == null,
              onTap: _pickDate,
            ),
            _PickerField(
              icon: Icons.schedule_rounded,
              label: strings.t('ca_time_pick'),
              value: _time == null ? '--:--' : _timeText,
              placeholder: _time == null,
              onTap: _pickTime,
              onClear:
                  _time == null ? null : () => setState(() => _time = null),
              clearTooltip: strings.t('ca_time_clear'),
            ),
            if (_loadingAvailability)
              const LinearProgressIndicator()
            else if (_booked.isNotEmpty)
              _Notice(
                color: ArucadColors.warning,
                icon: Icons.event_busy_outlined,
                title: strings.t('ca_place_busy'),
                lines: [for (final b in _booked) '${b.time} — ${b.title}'],
              ),
          ],
        ),
        const SizedBox(height: ArucadSpacing.md),
        _FormSection(
          icon: Icons.verified_user_outlined,
          title: strings.t('ca_section_approval'),
          children: [
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: _staffId,
              decoration: InputDecoration(
                labelText: strings.t('ca_head'),
                prefixIcon: const Icon(Icons.person_outline_rounded),
              ),
              items: [
                for (final s in heads)
                  DropdownMenuItem(value: s.id, child: Text(_staffLabel(s))),
              ],
              selectedItemBuilder: (context) => [
                for (final s in heads)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(_staffLabel(s),
                        overflow: TextOverflow.ellipsis, maxLines: 1),
                  ),
              ],
              onChanged: (v) => setState(() => _staffId = v),
            ),
            if (heads.isEmpty)
              _Notice(
                color: ArucadColors.danger,
                icon: Icons.info_outline_rounded,
                title: strings.t('ca_no_head'),
              ),
          ],
        ),
        if (_error != null) ...[
          const SizedBox(height: ArucadSpacing.md),
          _Notice(
            color: ArucadColors.danger,
            icon: Icons.error_outline_rounded,
            title: _error!,
          ),
        ],
        const SizedBox(height: ArucadSpacing.lg),
        SizedBox(
          height: 52,
          child: ArucadPrimaryButton(
            label: strings.t(_submitting ? 'ca_submitting' : 'ca_submit'),
            icon: Icons.send_rounded,
            onPressed: (_submitting || heads.isEmpty) ? null : _submit,
          ),
        ),
      ],
    );
  }
}

class _CreateFormData {
  final List<CampusPlace> places;
  final List<StaffProfile> heads;
  const _CreateFormData({required this.places, required this.heads});
}

class _IntroBanner extends StatelessWidget {
  final String text;
  const _IntroBanner({required this.text});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(ArucadSpacing.md),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [ArucadColors.primary, Color(0xFF2B3BD1)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(ArucadRadius.feature),
        ),
        child: Row(children: [
          const ArucadIconBadge(
            icon: Icons.celebration_outlined,
            color: ArucadColors.yellow,
            size: 44,
          ),
          const SizedBox(width: ArucadSpacing.smd),
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    height: 1.35)),
          ),
        ]),
      );
}

/// A white card with an icon heading, so each group of fields reads as one
/// step instead of a flat column of inputs on the grey canvas.
class _FormSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<Widget> children;
  const _FormSection(
      {required this.icon, required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(ArucadSpacing.md),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(ArucadRadius.feature),
        boxShadow: ArucadShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: ArucadColors.primary.withValues(alpha: .1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 19, color: ArucadColors.primary),
            ),
            const SizedBox(width: ArucadSpacing.sm),
            Expanded(
              child: Text(title,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w900)),
            ),
          ]),
          for (final child in children) ...[
            const SizedBox(height: ArucadSpacing.smd),
            child,
          ],
        ],
      ),
    );
  }
}

/// A tappable field that opens a picker, styled like the text fields.
class _PickerField extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool placeholder;
  final VoidCallback onTap;
  final VoidCallback? onClear;
  final String? clearTooltip;
  const _PickerField({
    required this.icon,
    required this.label,
    required this.value,
    required this.placeholder,
    required this.onTap,
    this.onClear,
    this.clearTooltip,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(ArucadRadius.compact),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          suffixIcon: onClear == null
              ? const Icon(Icons.arrow_drop_down_rounded)
              : IconButton(
                  tooltip: clearTooltip,
                  icon: const Icon(Icons.close_rounded),
                  onPressed: onClear,
                ),
        ),
        child: Text(
          value,
          style: TextStyle(
            color: placeholder ? scheme.onSurfaceVariant : scheme.onSurface,
            fontWeight: placeholder ? FontWeight.w500 : FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String title;
  final List<String> lines;
  const _Notice({
    required this.color,
    required this.icon,
    required this.title,
    this.lines = const [],
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(ArucadSpacing.smd),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .1),
          borderRadius: BorderRadius.circular(ArucadRadius.compact),
          border: Border.all(color: color.withValues(alpha: .35)),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: ArucadSpacing.xsm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 13)),
                for (final line in lines) ...[
                  const SizedBox(height: 2),
                  Text(line,
                      style: const TextStyle(
                          color: ArucadColors.muted, fontSize: 12.5)),
                ],
              ],
            ),
          ),
        ]),
      );
}

class _LoadError extends StatelessWidget {
  final String message;
  final String retryLabel;
  final VoidCallback onRetry;
  const _LoadError(
      {required this.message, required this.retryLabel, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.cloud_off_rounded,
                size: 44, color: ArucadColors.muted),
            const SizedBox(height: ArucadSpacing.smd),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: ArucadSpacing.md),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(retryLabel),
            ),
          ]),
        ),
      );
}
