import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:arucad_campus_prototype/core/l10n/app_strings.dart';
import 'package:arucad_campus_prototype/features/legal/legal_document_screen.dart';

/// The documents behind the consent checkbox have to reach the reader in
/// their own language.
///
/// The privacy policy was once a single Turkish asset loaded regardless of
/// the chosen language, so a student reading the app in English or Russian
/// was shown a document they could not read — including the part telling
/// them their posts are reviewed and may be referred for disciplinary
/// proceedings. A notice nobody can read has not been given.
///
/// The checkbox now names two documents, so both are covered here.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const privacy = 'assets/legal/privacy.md';
  const guidelines = 'assets/legal/community-guidelines.md';

  Future<String> load(String asset, AppLanguage language) =>
      LegalDocumentScreen.loadFor(asset, language);

  // ---- the right file in the right language ---------------------------

  test('the privacy policy loads in each language', () async {
    expect(await load(privacy, AppLanguage.tr), contains('Gizlilik Politikası'));
    expect(await load(privacy, AppLanguage.en), contains('Privacy Policy'));
    expect(await load(privacy, AppLanguage.ru),
        contains('Политика конфиденциальности'));
  });

  test('the community guidelines load in each language', () async {
    expect(await load(guidelines, AppLanguage.tr), contains('Topluluk Kuralları'));
    expect(
        await load(guidelines, AppLanguage.en), contains('Community Guidelines'));
    expect(await load(guidelines, AppLanguage.ru), contains('Правила сообщества'));
  });

  // ---- the substance, not just the heading ----------------------------

  /// Three things the moderation section has to say in every language:
  /// content may be checked automatically, serious cases may go to the
  /// university, and a person may be involved in the decision. A heading
  /// alone is not the notice.
  test('every privacy translation carries the same moderation terms',
      () async {
    const required = {
      AppLanguage.tr: [
        'otomatik güvenlik sistemleri',
        'üniversite birimlerine',
        'insan incelemesi',
      ],
      AppLanguage.en: [
        'automated safety systems',
        'university authorities',
        'human review',
      ],
      AppLanguage.ru: [
        'автоматизированными системами безопасности',
        'органам университета',
        'участием человека',
      ],
    };

    for (final entry in required.entries) {
      final text = await load(privacy, entry.key);
      for (final phrase in entry.value) {
        expect(text, contains(phrase),
            reason: 'The ${entry.key.name} privacy policy is missing: $phrase');
      }
    }
  });

  /// The guidelines are what enforcement is actually measured against, so
  /// the list of things that can happen to an account has to be in every
  /// language, not only the one the author wrote first.
  test('every guidelines translation lists the enforcement actions',
      () async {
    const required = {
      AppLanguage.tr: ['Uyarı vermek', 'kalıcı olarak kapatmak', 'İtiraz'],
      AppLanguage.en: ['Issue a warning', 'permanently disable', 'Appeals'],
      AppLanguage.ru: ['предупреждение', 'навсегда закрыть', 'Обжалование'],
    };

    for (final entry in required.entries) {
      final text = await load(guidelines, entry.key);
      for (final phrase in entry.value) {
        expect(text, contains(phrase),
            reason: 'The ${entry.key.name} guidelines are missing: $phrase');
      }
    }
  });

  // ---- fallback and staleness ------------------------------------------

  test('safety and terms load in each language', () async {
    const headings = {
      'assets/legal/safety.md': {
        AppLanguage.tr: 'Güvenlik ve İçerik Bildirimi',
        AppLanguage.en: 'Safety and Reporting',
        AppLanguage.ru: 'Безопасность и жалобы',
      },
      'assets/legal/terms.md': {
        AppLanguage.tr: 'Kullanım Şartları',
        AppLanguage.en: 'Terms of Use',
        AppLanguage.ru: 'Условия использования',
      },
    };
    for (final doc in headings.entries) {
      for (final entry in doc.value.entries) {
        expect(await load(doc.key, entry.key), startsWith('# ${entry.value}'));
      }
    }
  });

  /// A document with no translation must show the governing Turkish text
  /// rather than an empty screen.
  test('an untranslated document falls back to Turkish', () async {
    final bundle = _FakeBundle({'assets/legal/doc.md': '# Belge'});

    expect(
      await LegalDocumentScreen.loadFor('assets/legal/doc.md', AppLanguage.ru,
          bundle: bundle),
      '# Belge',
    );
  });

  /// On the web a missing translation came back as the app's index.html
  /// with a 200, and the Safety and Terms screens showed raw HTML.
  test('an HTML page in place of a translation falls back to Turkish',
      () async {
    final bundle = _FakeBundle({
      'assets/legal/doc.md': '# Belge',
      'assets/legal/doc.en.md':
          '<!DOCTYPE html>\n<html><head><base href="/"></head></html>',
    });

    expect(
      await LegalDocumentScreen.loadFor('assets/legal/doc.md', AppLanguage.en,
          bundle: bundle),
      '# Belge',
    );
  });

  /// Video was removed on 14 September 2026, so no document may describe
  /// moderating it.
  test('no translation still describes video moderation', () async {
    for (final asset in [privacy, guidelines]) {
      for (final language in AppLanguage.values) {
        final text = await load(asset, language);

        expect(text, isNot(contains('video moderasyonu ARUCAD')));
        expect(text, isNot(contains('Text, image and video moderation')));
      }
    }
  });

  /// These are drafts until legal review signs them off, and the bracketed
  /// fields are the ones the institution still has to fill in. Both facts
  /// should be visible to whoever opens the file, in every language.
  test('every document is still marked as awaiting legal review', () async {
    const marker = {
      AppLanguage.tr: 'Taslak',
      AppLanguage.en: 'Draft',
      AppLanguage.ru: 'Черновик',
    };

    for (final asset in [privacy, guidelines]) {
      for (final entry in marker.entries) {
        expect(await load(asset, entry.key), contains(entry.value),
            reason: '$asset in ${entry.key.name} lost its draft marker.');
      }
    }
  });
}

/// Serves fixed strings; anything else is missing, as on a device.
class _FakeBundle extends CachingAssetBundle {
  _FakeBundle(this.files);

  final Map<String, String> files;

  @override
  Future<ByteData> load(String key) async {
    final text = files[key];
    if (text == null) throw FlutterError('Unable to load asset: $key');
    return ByteData.sublistView(utf8.encode(text));
  }
}
