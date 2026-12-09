import 'package:arucad_campus_prototype/core/l10n/app_strings.dart';

/// Category taxonomy for browsable content (Events, Clubs, Services,
/// Places) — deliberately separate from [CampusTaxonomy]'s academic
/// faculty/department structure (a place or service isn't organized by
/// academic department, it's organized by campus function). Built as the
/// real union of category values already live in the database, not
/// invented. Mirrors backend/app/Support/ContentCategories.php exactly —
/// keep both in parity.
class ContentCategories {
  /// Events + Clubs: what kind of activity it is.
  static const List<String> activity = [
    'Etkinlik',
    'Akademik',
    'Bandabuliya',
    'Öğrenci Etkinliği',
    'Yaratıcı',
    'Film',
    'Digital',
    'Art',
    'Performance',
    'Community',
    'Design',
    'Sports',
    'Culture',
  ];

  /// Services + Places: what campus function it serves.
  static const List<String> campusFunction = [
    'İdari',
    'Career',
    'Akademik',
    'Wellbeing',
    'International',
    'Konaklama',
    'Teknik',
    'Erişilebilirlik',
    'Yardım',
    'Güvenlik',
    'Spor',
    'Sağlık',
    'Entrance',
    'Administration',
    'Academic',
    'Admin+Academic',
    'Education',
    'Studio',
    'Library',
    'Support',
    'Marketing',
    'Art',
    'Social',
    'Workshop',
    'Workshop/Gallery',
    'Gallery',
    'Accommodation',
    'Campus',
  ];
}

/// The string-table key for an activity (event/club) category, whichever
/// spelling the record uses: the campus catalogue stores Turkish
/// ("Topluluk", "Sahne"), [ContentCategories.activity] partly English
/// ("Community", "Performance"). Null for a proper name (Bandabuliya) or a
/// value outside the taxonomy, which is then shown as stored.
String? activityCategoryKey(String raw) => switch (raw.trim().toLowerCase()) {
      'etkinlik' || 'event' => 'act_cat_event',
      'akademik' || 'academic' => 'act_cat_academic',
      'öğrenci etkinliği' || 'student event' => 'act_cat_student_event',
      'yaratıcı' || 'creative' => 'act_cat_creative',
      'film' => 'act_cat_film',
      'dijital' || 'digital' => 'act_cat_digital',
      'sanat' || 'art' => 'act_cat_art',
      'sahne' || 'performance' => 'act_cat_performance',
      'topluluk' || 'community' => 'act_cat_community',
      'tasarım' || 'design' => 'act_cat_design',
      'spor' || 'sports' || 'sport' => 'act_cat_sports',
      'kültür' || 'culture' => 'act_cat_culture',
      'kulüp' || 'club' => 'act_cat_club',
      _ => null,
    };

/// An activity category in the student's language; the stored value is
/// never changed, so filters and the API keep matching it.
String localizedActivityCategory(AppStrings strings, String raw) {
  final key = activityCategoryKey(raw);
  return key == null ? raw : strings.t(key);
}
