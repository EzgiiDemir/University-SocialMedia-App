import 'package:flutter_test/flutter_test.dart';

import 'package:arucad_campus_prototype/core/config/campus_life_config.dart';
import 'package:arucad_campus_prototype/core/config/campus_service_l10n.dart';
import 'package:arucad_campus_prototype/core/l10n/app_strings.dart';

void main() {
  const en = AppStrings(AppLanguage.en);
  const ru = AppStrings(AppLanguage.ru);
  const tr = AppStrings(AppLanguage.tr);

  test('every built-in service is fully translated into English and Russian',
      () {
    for (final service in campusServices) {
      for (final strings in [en, ru]) {
        final shown = localizeCampusService(service, strings);
        expect(shown.title, isNot(service.title),
            reason: '${service.id} title');
        expect(shown.description, isNot(service.description),
            reason: '${service.id} description');
        if (service.hours != null) {
          expect(shown.hours, isNot(service.hours),
              reason: '${service.id} hours');
        }
        // These two category labels are already English in the catalog.
        final alreadyEnglish = strings == en &&
            (service.category == 'Wellbeing' ||
                service.category == 'International');
        if (!alreadyEnglish) {
          expect(shown.category, isNot(service.category),
              reason: '${service.id} category');
        }
        for (var i = 0; i < service.topics.length; i++) {
          expect(shown.topics[i], isNot(service.topics[i]),
              reason: '${service.id} topic $i');
        }
      }
    }
  });

  test('Turkish and admin-edited text are never overwritten', () {
    final student = campusServices.first;
    expect(localizeCampusService(student, tr).title, student.title);

    final edited = CampusService(
      id: student.id,
      title: 'Öğrenci İşleri Özel',
      category: 'Özel Kategori',
      description: student.description,
      contact: student.contact,
    );
    final shown = localizeCampusService(edited, en);
    expect(shown.title, 'Öğrenci İşleri Özel');
    expect(shown.category, 'Özel Kategori');
    expect(shown.description, isNot(student.description));
  });

  test('the screenshot case reads in English', () {
    final titles = [
      for (final id in ['student-affairs', 'library', 'it', 'pdr'])
        localizeCampusService(catalogCampusService(id)!, en).title,
    ];
    expect(titles, [
      'Student Affairs',
      'Library',
      'IT Services',
      'Psychological Counselling Centre (PDR)',
    ]);
  });
}
