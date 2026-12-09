import 'package:flutter_test/flutter_test.dart';

import 'package:arucad_campus_prototype/core/config/content_categories.dart';
import 'package:arucad_campus_prototype/core/l10n/app_strings.dart';

void main() {
  const en = AppStrings(AppLanguage.en);
  const ru = AppStrings(AppLanguage.ru);
  const tr = AppStrings(AppLanguage.tr);

  test('the catalogue\'s Turkish and the taxonomy\'s English agree', () {
    expect(localizedActivityCategory(en, 'Topluluk'), 'Community');
    expect(localizedActivityCategory(en, 'Community'), 'Community');
    expect(localizedActivityCategory(tr, 'Performance'), 'Sahne');
    expect(localizedActivityCategory(ru, 'Spor'), 'Спорт');
  });

  test('every activity category in the taxonomy has a label', () {
    for (final raw in ContentCategories.activity) {
      if (raw == 'Bandabuliya') continue; // a place name, not translated
      expect(activityCategoryKey(raw), isNotNull, reason: raw);
    }
  });

  test('a value outside the taxonomy is shown as stored', () {
    expect(localizedActivityCategory(en, 'Bandabuliya'), 'Bandabuliya');
    expect(localizedActivityCategory(en, 'Özel'), 'Özel');
  });

  test('community clubs are recognised by either spelling', () {
    expect(activityCategoryKey('Topluluk'), 'act_cat_community');
    expect(activityCategoryKey(' community '), 'act_cat_community');
    expect(activityCategoryKey('Sanat'), isNot('act_cat_community'));
  });
}
