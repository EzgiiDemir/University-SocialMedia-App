import 'package:flutter/material.dart';

import 'package:arucad_campus_prototype/core/models/achievement_career.dart';
import 'package:arucad_campus_prototype/core/network/api_client.dart';
import 'package:arucad_campus_prototype/core/services/contracts.dart';
import 'package:arucad_campus_prototype/core/theme/arucad_theme.dart';
import 'package:arucad_campus_prototype/features/widgets/campus_back_button.dart';
import 'package:arucad_campus_prototype/core/l10n/app_strings.dart';

class ConsultationDetailScreen extends StatefulWidget {
  final CampusRepository repository;
  final String consultationId;
  final ConsultationOffering? initial;

  const ConsultationDetailScreen({
    super.key,
    required this.repository,
    required this.consultationId,
    this.initial,
  });

  @override
  State<ConsultationDetailScreen> createState() =>
      _ConsultationDetailScreenState();
}

class _ConsultationDetailScreenState extends State<ConsultationDetailScreen> {
  ConsultationOffering? _item;
  bool _loading = true;
  bool _applying = false;
  String? _error;
  String? _success;
  final _notesC = TextEditingController();

  @override
  void initState() {
    super.initState();
    _item = widget.initial;
    _load();
  }

  @override
  void dispose() {
    _notesC.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final item = await widget.repository.getConsultation(widget.consultationId);
      if (!mounted) return;
      setState(() {
        _item = item;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _apply() async {
    setState(() {
      _applying = true;
      _success = null;
    });
    try {
      await widget.repository.applyToConsultation(
        widget.consultationId,
        notes: _notesC.text.trim().isEmpty ? null : _notesC.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _applying = false;
        _success = AppLocale.of(context).t('detail_applied');
      });
    } on ApiClientException catch (e) {
      if (!mounted) return;
      setState(() => _applying = false);
      final msg = e.code == 'APPLICATION_EXISTS'
          ? AppLocale.of(context).t('cs_already_applied')
          : e.message;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _item;
    return Scaffold(
      appBar: AppBar(
        title: Text(c?.title ?? AppLocale.of(context).t('cs_title')),
        leading: const CampusBackButton(),
      ),
      body: _loading && c == null
          ? const Center(child: CircularProgressIndicator())
          : _error != null && c == null
              ? Center(child: Text(_error!))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
                  children: [
                    Text(c!.title,
                        style: const TextStyle(
                            fontWeight: FontWeight.w900, fontSize: 22)),
                    const SizedBox(height: 16),
                    _block(AppLocale.of(context).t('cs_purpose'), c.purpose),
                    _block(AppLocale.of(context).t('cs_audience'), c.audience),
                    _block(AppLocale.of(context).t('cs_content'), c.content),
                    _block(AppLocale.of(context).t('cs_outcomes'), c.outcomes),
                    _block(AppLocale.of(context).t('cs_duration'), c.duration),
                    _block(AppLocale.of(context).t('cs_format'), c.format),
                    _block(AppLocale.of(context).t('cs_requirements'), c.requirements),
                    _block(AppLocale.of(context).t('cs_counselor'), c.counselorName),
                    TextField(
                      controller: _notesC,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: AppLocale.of(context).t('consult_note'),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    FilledButton(
                      onPressed: _applying ? null : _apply,
                      child: Text(AppLocale.of(context)
                          .t(_applying ? 'common_sending' : 'cs_apply')),
                    ),
                    if (_success != null) ...[
                      const SizedBox(height: 10),
                      Text(_success!,
                          style: const TextStyle(color: ArucadColors.success)),
                    ],
                  ],
                ),
    );
  }

  Widget _block(String title, String? body) {
    if (body == null || body.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(body, style: const TextStyle(height: 1.4)),
        ],
      ),
    );
  }
}
