import '../l10n/app_strings.dart';
import 'campus_life_config.dart';

/// Display-time translation of the built-in campus services.
///
/// The catalog in [campusServices] is Turkish source text, and an admin can
/// edit any of it. So a field is translated only while it still equals the
/// catalog's own text; anything an admin rewrote (or any service that is not
/// in the catalog) is shown exactly as stored. Turkish is returned untouched.
///
/// Filtering, search and ids keep using the stored values; only what is
/// painted on screen goes through here.
CampusService localizeCampusService(CampusService service, AppStrings strings) {
  if (strings.language == AppLanguage.tr) return service;
  final base = catalogCampusService(service.id);
  if (base == null) return service;

  final key = 'svc_${base.id.replaceAll('-', '_')}';

  String pick(String current, String original, String translationKey) {
    if (current != original) return current;
    final value = strings.t(translationKey);
    return value == translationKey ? current : value;
  }

  String? pickNullable(
          String? current, String? original, String translationKey) =>
      current == null ? null : pick(current, original ?? '', translationKey);

  final sameTopics = service.topics.length == base.topics.length &&
      [
        for (var i = 0; i < base.topics.length; i++)
          service.topics[i] == base.topics[i]
      ].every((same) => same);

  return CampusService(
    id: service.id,
    title: pick(service.title, base.title, '${key}_title'),
    category: localizeServiceCategory(service.category, strings),
    description: pick(service.description, base.description, '${key}_desc'),
    contact: service.contact,
    building: service.building,
    floor: service.floor,
    room: service.room,
    contactPerson: pickNullable(
      service.contactPerson,
      base.contactPerson,
      base.contactPerson == 'Öğrenci İşleri'
          ? 'svc_person_student_affairs'
          : '${key}_person',
    ),
    topics: sameTopics
        ? [
            for (var i = 0; i < base.topics.length; i++)
              pick(service.topics[i], base.topics[i], '${key}_topic$i'),
          ]
        : service.topics,
    hours: pickNullable(service.hours, base.hours, _hoursKey(service.hours)),
    body: service.body,
  );
}

/// Stored category label -> translated label; unknown (admin-made) labels
/// are returned as they are.
String localizeServiceCategory(String category, AppStrings strings) {
  if (strings.language == AppLanguage.tr) return category;
  final key = _categoryKeys[category.trim()];
  if (key == null) return category;
  final value = strings.t(key);
  return value == key ? category : value;
}

const _categoryKeys = {
  'İdari': 'svc_cat_admin',
  'Akademik': 'svc_cat_academic',
  'Wellbeing': 'svc_cat_wellbeing',
  'Kariyer': 'svc_cat_career',
  'International': 'svc_cat_international',
  'Konaklama': 'svc_cat_accommodation',
  'Teknik': 'svc_cat_technical',
  'Erişilebilirlik': 'svc_cat_accessibility',
  'Yardım': 'svc_cat_help',
};

String _hoursKey(String? hours) => switch (hours) {
      'Randevu ile' => 'svc_hours_appointment',
      _ => 'svc_hours_weekdays',
    };

/// Club description for display; same rule as [localizeCampusService]: only
/// text that still equals the built-in catalog is translated.
String localizeClubDescription(CampusClub club, AppStrings strings) {
  if (strings.language == AppLanguage.tr) return club.description;
  CampusClub? base;
  for (final candidate in campusClubs) {
    if (candidate.id == club.id) base = candidate;
  }
  if (base == null || club.description != base.description) {
    return club.description;
  }
  final key =
      'club_desc_${base.id.replaceFirst('club-', '').replaceAll('-', '_')}';
  final value = strings.t(key);
  return value == key ? club.description : value;
}

CampusSport _catalogSport(CampusSport sport) =>
    campusSports.firstWhere((s) => s.id == sport.id, orElse: () => sport);

String localizeSportName(CampusSport sport, AppStrings strings) {
  if (strings.language == AppLanguage.tr) return sport.name;
  final base = _catalogSport(sport);
  if (sport.name != base.name) return sport.name;
  final key =
      'sport_${base.id.replaceFirst('sport-', '').replaceAll('-', '_')}_name';
  final value = strings.t(key);
  return value == key ? sport.name : value;
}

/// Facility labels are shared across sports, so they are keyed by text.
String localizeSportFacility(String facility, AppStrings strings) {
  if (strings.language == AppLanguage.tr) return facility;
  const keys = {
    'Spor Salonu': 'sport_fac_gym',
    'Açık Saha': 'sport_fac_outdoor',
    'Tenis Kortu': 'sport_fac_tennis_court',
    'Kampüs Dışı Etkinlik': 'sport_fac_offcampus',
    'Sosyal Alan': 'sport_fac_social',
  };
  final key = keys[facility.trim()];
  if (key == null) return facility;
  final value = strings.t(key);
  return value == key ? facility : value;
}
