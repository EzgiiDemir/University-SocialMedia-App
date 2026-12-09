import 'dart:convert';

import 'package:flutter/widgets.dart';

import 'package:arucad_campus_prototype/core/models/campus_models.dart';

enum AppLanguage { tr, en, ru }

AppLanguage languageFromCode(String code) => switch (code) {
      'EN' => AppLanguage.en,
      'RU' => AppLanguage.ru,
      _ => AppLanguage.tr,
    };

/// Small, hand-maintained translation table for the app's chrome — nav
/// labels, screen titles, section headers, buttons, common empty states.
/// It deliberately does NOT cover generated/seeded content (mock reviews,
/// Galatea's answers, event descriptions): translating fabricated demo data
/// three ways would be busywork, not real localization. Real backend content
/// would carry its own locale field.
class AppStrings {
  final AppLanguage language;
  const AppStrings(this.language);

  static const Map<String, Map<AppLanguage, String>> _table = {
    // Nav
    'nav_home': {
      AppLanguage.tr: 'Ana Sayfa',
      AppLanguage.en: 'Home',
      AppLanguage.ru: 'Главная'
    },
    'nav_explore': {
      AppLanguage.tr: 'Keşfet',
      AppLanguage.en: 'Discover',
      AppLanguage.ru: 'Обзор'
    },
    'nav_social': {
      AppLanguage.tr: 'Sosyal',
      AppLanguage.en: 'Social',
      AppLanguage.ru: 'Соцсеть'
    },
    // The Social tab's own Profile destination, and the fallback label for
    // the account tab in the main shell.
    //
    // All three languages said "Settings" — a key named `nav_profile`
    // labelled Ayarlar / Settings / Настройки. It opens a profile, not the
    // Settings screen, which has its own key (`settings_title`) and keeps
    // its own wording.
    'nav_profile': {
      AppLanguage.tr: 'Profil',
      AppLanguage.en: 'Profile',
      AppLanguage.ru: 'Профиль'
    },
    'nav_ask': {
      AppLanguage.tr: 'AICAD',
      AppLanguage.en: 'AICAD',
      AppLanguage.ru: 'AICAD'
    },
    // Shorter form of nav_ask for the bottom nav on narrow phones, where the
    // full label would wrap and force the bar taller than the other items.
    'nav_ask_short': {
      AppLanguage.tr: 'AICAD',
      AppLanguage.en: 'AICAD',
      AppLanguage.ru: 'AICAD'
    },

    // Home — timeline
    'home_nearby': {
      AppLanguage.tr: 'Yakınında',
      AppLanguage.en: 'Near You',
      AppLanguage.ru: 'Рядом с тобой'
    },
    'home_nearby_empty': {
      AppLanguage.tr: 'Şu an yakınında planlı bir şey yok',
      AppLanguage.en: 'Nothing nearby right now',
      AppLanguage.ru: 'Сейчас рядом ничего нет'
    },
    'common_close': {
      AppLanguage.tr: 'Kapat',
      AppLanguage.en: 'Close',
      AppLanguage.ru: 'Закрыть'
    },
    'common_delete': {
      AppLanguage.tr: 'Sil',
      AppLanguage.en: 'Delete',
      AppLanguage.ru: 'Удалить'
    },
    'common_save': {
      AppLanguage.tr: 'Kaydet',
      AppLanguage.en: 'Save',
      AppLanguage.ru: 'Сохранить'
    },
    'common_back': {
      AppLanguage.tr: 'Geri',
      AppLanguage.en: 'Back',
      AppLanguage.ru: 'Назад'
    },
    'common_message': {
      AppLanguage.tr: 'Mesaj',
      AppLanguage.en: 'Message',
      AppLanguage.ru: 'Сообщение'
    },
    'common_got_it': {
      AppLanguage.tr: 'Anladım',
      AppLanguage.en: 'Got it',
      AppLanguage.ru: 'Понятно'
    },
    'common_open': {
      AppLanguage.tr: 'Aç',
      AppLanguage.en: 'Open',
      AppLanguage.ru: 'Открыть'
    },
    'common_details': {
      AppLanguage.tr: 'Detaylar',
      AppLanguage.en: 'Details',
      AppLanguage.ru: 'Подробнее'
    },
    'common_directions': {
      AppLanguage.tr: 'Yol Tarifi',
      AppLanguage.en: 'Directions',
      AppLanguage.ru: 'Маршрут'
    },
    'common_filter': {
      AppLanguage.tr: 'Filtrele',
      AppLanguage.en: 'Filter',
      AppLanguage.ru: 'Фильтр'
    },
    'common_tour_360': {
      AppLanguage.tr: '360° Tur',
      AppLanguage.en: '360° Tour',
      AppLanguage.ru: 'Тур 360°'
    },
    'list_all_shown': {
      AppLanguage.tr: 'Tümü listelendi · {total}',
      AppLanguage.en: 'All shown · {total}',
      AppLanguage.ru: 'Показаны все · {total}'
    },
    'list_show_more': {
      AppLanguage.tr: 'Daha fazla göster ({count})',
      AppLanguage.en: 'Show more ({count})',
      AppLanguage.ru: 'Показать ещё ({count})'
    },
    'place_has_event': {
      AppLanguage.tr: 'Etkinlik var',
      AppLanguage.en: 'Event on',
      AppLanguage.ru: 'Есть мероприятие'
    },
    'link_open_failed': {
      AppLanguage.tr: 'Bağlantı açılamadı.',
      AppLanguage.en: 'Could not open the link.',
      AppLanguage.ru: 'Не удалось открыть ссылку.'
    },
    'media_crop': {
      AppLanguage.tr: 'Kırp / konumlandır',
      AppLanguage.en: 'Crop / reposition',
      AppLanguage.ru: 'Обрезать / переместить'
    },
    'social_type_official': {
      AppLanguage.tr: 'Resmî',
      AppLanguage.en: 'Official',
      AppLanguage.ru: 'Официальные'
    },
    'social_type_campus': {
      AppLanguage.tr: 'Kampüs',
      AppLanguage.en: 'Campus',
      AppLanguage.ru: 'Кампус'
    },
    'social_type_courses': {
      AppLanguage.tr: 'Dersler',
      AppLanguage.en: 'Courses',
      AppLanguage.ru: 'Курсы'
    },
    'social_type_events': {
      AppLanguage.tr: 'Etkinlikler',
      AppLanguage.en: 'Events',
      AppLanguage.ru: 'Мероприятия'
    },
    'social_content_type': {
      AppLanguage.tr: 'İçerik türü',
      AppLanguage.en: 'Content type',
      AppLanguage.ru: 'Тип контента'
    },
    'social_trends': {
      AppLanguage.tr: 'Trendler',
      AppLanguage.en: 'Trends',
      AppLanguage.ru: 'Тренды'
    },
    'social_load_failed': {
      AppLanguage.tr: 'Sosyal akış yüklenemedi.',
      AppLanguage.en: 'Could not load the feed.',
      AppLanguage.ru: 'Не удалось загрузить ленту.'
    },
    'social_tag_no_place': {
      AppLanguage.tr: '"{tag}" için eşleşen mekân bulunamadı.',
      AppLanguage.en: 'No place matches "{tag}".',
      AppLanguage.ru: 'Нет места, соответствующего «{tag}».'
    },
    'social_follow_failed': {
      AppLanguage.tr: 'Takip işlemi tamamlanamadı.',
      AppLanguage.en: 'Could not update the follow.',
      AppLanguage.ru: 'Не удалось изменить подписку.'
    },
    'social_block_failed': {
      AppLanguage.tr: 'Engelleme işlemi tamamlanamadı.',
      AppLanguage.en: 'Could not update the block.',
      AppLanguage.ru: 'Не удалось изменить блокировку.'
    },
    'social_blocked_toggled': {
      AppLanguage.tr: '{name} engellendi / engel kaldırıldı',
      AppLanguage.en: '{name} blocked / unblocked',
      AppLanguage.ru: '{name}: блокировка изменена'
    },
    'post_save_failed': {
      AppLanguage.tr: 'Kaydetme işlemi tamamlanamadı.',
      AppLanguage.en: 'Could not save the post.',
      AppLanguage.ru: 'Не удалось сохранить публикацию.'
    },
    'post_like_failed': {
      AppLanguage.tr: 'Beğeni kaydedilemedi.',
      AppLanguage.en: 'Could not save the like.',
      AppLanguage.ru: 'Не удалось сохранить отметку «Нравится».'
    },
    'post_comment_failed': {
      AppLanguage.tr: 'Yorum kaydedilemedi.',
      AppLanguage.en: 'Could not post the comment.',
      AppLanguage.ru: 'Не удалось отправить комментарий.'
    },
    'post_update_failed': {
      AppLanguage.tr: 'Gönderi güncellenemedi.',
      AppLanguage.en: 'Could not update the post.',
      AppLanguage.ru: 'Не удалось обновить публикацию.'
    },
    'post_delete_failed': {
      AppLanguage.tr: 'Gönderi silinemedi.',
      AppLanguage.en: 'Could not delete the post.',
      AppLanguage.ru: 'Не удалось удалить публикацию.'
    },
    'post_pin_failed': {
      AppLanguage.tr: 'Sabitleme yapılamadı.',
      AppLanguage.en: 'Could not pin the post.',
      AppLanguage.ru: 'Не удалось закрепить публикацию.'
    },
    'post_place_failed': {
      AppLanguage.tr: 'Mekân açılamadı.',
      AppLanguage.en: 'Could not open the place.',
      AppLanguage.ru: 'Не удалось открыть место.'
    },
    'story_view_failed': {
      AppLanguage.tr: 'Hikâye görüntülenmesi kaydedilemedi.',
      AppLanguage.en: 'Could not record the story view.',
      AppLanguage.ru: 'Не удалось сохранить просмотр истории.'
    },
    'story_share_failed': {
      AppLanguage.tr: 'Hikâye paylaşılamadı.',
      AppLanguage.en: 'Could not share the story.',
      AppLanguage.ru: 'Не удалось опубликовать историю.'
    },
    'story_delete_failed': {
      AppLanguage.tr: 'Hikâye silinemedi.',
      AppLanguage.en: 'Could not delete the story.',
      AppLanguage.ru: 'Не удалось удалить историю.'
    },
    'story_delete_confirm': {
      AppLanguage.tr: 'Hikâye silinsin mi?',
      AppLanguage.en: 'Delete this story?',
      AppLanguage.ru: 'Удалить историю?'
    },
    'story_viewers': {
      AppLanguage.tr: 'Görenler ({count})',
      AppLanguage.en: 'Viewers ({count})',
      AppLanguage.ru: 'Просмотры ({count})'
    },
    'story_with': {
      AppLanguage.tr: 'ile · {names}',
      AppLanguage.en: 'with · {names}',
      AppLanguage.ru: 'с · {names}'
    },
    'story_tag_search': {
      AppLanguage.tr: 'Kişi ara…',
      AppLanguage.en: 'Search people…',
      AppLanguage.ru: 'Поиск людей…'
    },
    'story_tag_empty': {
      AppLanguage.tr: 'Etiketlenecek kişi bulunamadı.',
      AppLanguage.en: 'No one found to tag.',
      AppLanguage.ru: 'Некого отметить.'
    },
    'story_tool_palette': {
      AppLanguage.tr: 'Palet',
      AppLanguage.en: 'Palette',
      AppLanguage.ru: 'Палитра'
    },
    'story_tool_gradient': {
      AppLanguage.tr: 'Gradyan',
      AppLanguage.en: 'Gradient',
      AppLanguage.ru: 'Градиент'
    },
    'story_tool_text': {
      AppLanguage.tr: 'Yazı',
      AppLanguage.en: 'Text',
      AppLanguage.ru: 'Текст'
    },
    'story_tool_font': {
      AppLanguage.tr: 'Yazı tipi',
      AppLanguage.en: 'Font',
      AppLanguage.ru: 'Шрифт'
    },
    'story_tool_people': {
      AppLanguage.tr: 'Kişi',
      AppLanguage.en: 'People',
      AppLanguage.ru: 'Люди'
    },
    'report_failed': {
      AppLanguage.tr: 'Şikâyet gönderilemedi.',
      AppLanguage.en: 'Could not send the report.',
      AppLanguage.ru: 'Не удалось отправить жалобу.'
    },
    'chat_setting_failed': {
      AppLanguage.tr: 'Mesaj ayarı kaydedilemedi.',
      AppLanguage.en: 'Could not save the message setting.',
      AppLanguage.ru: 'Не удалось сохранить настройку сообщений.'
    },
    'chat_create_group': {
      AppLanguage.tr: 'Grup kur',
      AppLanguage.en: 'Create group',
      AppLanguage.ru: 'Создать группу'
    },
    'chat_group_created': {
      AppLanguage.tr: '"{name}" grubu oluşturuldu',
      AppLanguage.en: 'Group "{name}" created',
      AppLanguage.ru: 'Группа «{name}» создана'
    },
    'chat_search_hint': {
      AppLanguage.tr: 'Mesajlarda ara...',
      AppLanguage.en: 'Search messages...',
      AppLanguage.ru: 'Поиск по сообщениям...'
    },
    'chat_unread': {
      AppLanguage.tr: 'Okunmamış',
      AppLanguage.en: 'Unread',
      AppLanguage.ru: 'Непрочитанные'
    },
    'chat_groups': {
      AppLanguage.tr: 'Gruplar',
      AppLanguage.en: 'Groups',
      AppLanguage.ru: 'Группы'
    },
    'chat_options': {
      AppLanguage.tr: 'Sohbet seçenekleri',
      AppLanguage.en: 'Chat options',
      AppLanguage.ru: 'Параметры чата'
    },
    'chat_mute': {
      AppLanguage.tr: 'Sessize al',
      AppLanguage.en: 'Mute',
      AppLanguage.ru: 'Отключить звук'
    },
    'chat_unmute': {
      AppLanguage.tr: 'Sessizi kaldır',
      AppLanguage.en: 'Unmute',
      AppLanguage.ru: 'Включить звук'
    },
    'chat_archive': {
      AppLanguage.tr: 'Arşivle',
      AppLanguage.en: 'Archive',
      AppLanguage.ru: 'Архивировать'
    },
    'chat_unarchive': {
      AppLanguage.tr: 'Arşivden çıkar',
      AppLanguage.en: 'Unarchive',
      AppLanguage.ru: 'Вернуть из архива'
    },
    'chat_muted': {
      AppLanguage.tr: 'Sessize alındı',
      AppLanguage.en: 'Muted',
      AppLanguage.ru: 'Звук отключён'
    },
    'chat_unmuted': {
      AppLanguage.tr: 'Sessiz kaldırıldı',
      AppLanguage.en: 'Unmuted',
      AppLanguage.ru: 'Звук включён'
    },
    'chat_archived': {
      AppLanguage.tr: 'Arşive alındı',
      AppLanguage.en: 'Archived',
      AppLanguage.ru: 'Перемещено в архив'
    },
    'chat_unarchived': {
      AppLanguage.tr: 'Arşivden çıkarıldı',
      AppLanguage.en: 'Moved out of the archive',
      AppLanguage.ru: 'Возвращено из архива'
    },
    'chat_restricted': {
      AppLanguage.tr: 'Kısıtlandı',
      AppLanguage.en: 'Restricted',
      AppLanguage.ru: 'Ограничено'
    },
    'chat_unrestricted': {
      AppLanguage.tr: 'Kısıtlama kaldırıldı',
      AppLanguage.en: 'Restriction removed',
      AppLanguage.ru: 'Ограничение снято'
    },
    'chat_inbox': {
      AppLanguage.tr: 'Gelen kutusu',
      AppLanguage.en: 'Inbox',
      AppLanguage.ru: 'Входящие'
    },
    'chat_archive_title': {
      AppLanguage.tr: 'Arşiv',
      AppLanguage.en: 'Archive',
      AppLanguage.ru: 'Архив'
    },
    'chat_archive_empty': {
      AppLanguage.tr: 'Arşiv boş',
      AppLanguage.en: 'The archive is empty',
      AppLanguage.ru: 'Архив пуст'
    },
    'chat_members': {
      AppLanguage.tr: '{count} üye',
      AppLanguage.en: '{count} members',
      AppLanguage.ru: 'Участников: {count}'
    },
    'chat_open': {
      AppLanguage.tr: 'Sohbeti aç',
      AppLanguage.en: 'Open the chat',
      AppLanguage.ru: 'Открыть чат'
    },
    'notif_accept_failed': {
      AppLanguage.tr: 'Takip isteği kabul edilemedi.',
      AppLanguage.en: 'Could not accept the follow request.',
      AppLanguage.ru: 'Не удалось принять запрос на подписку.'
    },
    'notif_decline_failed': {
      AppLanguage.tr: 'Takip isteği reddedilemedi.',
      AppLanguage.en: 'Could not decline the follow request.',
      AppLanguage.ru: 'Не удалось отклонить запрос на подписку.'
    },
    'notif_search_hint': {
      AppLanguage.tr: 'Bildirim ara',
      AppLanguage.en: 'Search notifications',
      AppLanguage.ru: 'Поиск уведомлений'
    },
    'notif_follow_requests': {
      AppLanguage.tr: 'Takip istekleri',
      AppLanguage.en: 'Follow requests',
      AppLanguage.ru: 'Запросы на подписку'
    },
    'notif_sent_request': {
      AppLanguage.tr: 'Takip isteği gönderdi',
      AppLanguage.en: 'sent you a follow request',
      AppLanguage.ru: 'отправил(а) запрос на подписку'
    },
    'notif_decline': {
      AppLanguage.tr: 'Reddet',
      AppLanguage.en: 'Decline',
      AppLanguage.ru: 'Отклонить'
    },
    'notif_accept': {
      AppLanguage.tr: 'Onayla',
      AppLanguage.en: 'Accept',
      AppLanguage.ru: 'Принять'
    },
    'people_filter_people': {
      AppLanguage.tr: 'Kişiler',
      AppLanguage.en: 'People',
      AppLanguage.ru: 'Люди'
    },
    'people_hashtags': {
      AppLanguage.tr: 'Hashtagler',
      AppLanguage.en: 'Hashtags',
      AppLanguage.ru: 'Хэштеги'
    },
    'profile_photo_failed': {
      AppLanguage.tr: 'Profil fotoğrafı kaydedilemedi. Lütfen tekrar dene.',
      AppLanguage.en: 'Could not save the profile photo. Please try again.',
      AppLanguage.ru: 'Не удалось сохранить фото профиля. Попробуйте ещё раз.'
    },
    'settings_save_failed': {
      AppLanguage.tr: 'Ayar kaydedilemedi. Lütfen tekrar dene.',
      AppLanguage.en: 'Could not save the setting. Please try again.',
      AppLanguage.ru: 'Не удалось сохранить настройку. Попробуйте ещё раз.'
    },
    'sp_projects': {
      AppLanguage.tr: 'Projeler',
      AppLanguage.en: 'Projects',
      AppLanguage.ru: 'Проекты'
    },
    'sp_no_archived_posts': {
      AppLanguage.tr: 'Henüz arşivlenmiş gönderi yok.',
      AppLanguage.en: 'No archived posts yet.',
      AppLanguage.ru: 'Архивных публикаций пока нет.'
    },
    'sp_no_posts': {
      AppLanguage.tr: 'Henüz gönderi yok.',
      AppLanguage.en: 'No posts yet.',
      AppLanguage.ru: 'Публикаций пока нет.'
    },
    'sd_no_coords_main': {
      AppLanguage.tr: 'Bu birim için kesin bina koordinatı yok; ana kampüse yönlendiriliyor.',
      AppLanguage.en: 'This unit has no exact building location; directing you to the main campus.',
      AppLanguage.ru: 'Для этого подразделения нет точного расположения; маршрут ведёт к главному кампусу.'
    },
    'sd_no_tour': {
      AppLanguage.tr: 'Bu birim için 360° tur bağlantısı henüz yok.',
      AppLanguage.en: 'There is no 360° tour for this unit yet.',
      AppLanguage.ru: 'Для этого подразделения пока нет тура 360°.'
    },
    'sd_help_with': {
      AppLanguage.tr: 'Ne için yardımcı olabiliriz?',
      AppLanguage.en: 'What can we help with?',
      AppLanguage.ru: 'Чем мы можем помочь?'
    },
    'sd_info': {
      AppLanguage.tr: 'Bilgiler',
      AppLanguage.en: 'Information',
      AppLanguage.ru: 'Информация'
    },
    'sd_hours': {
      AppLanguage.tr: 'Çalışma Saatleri',
      AppLanguage.en: 'Opening hours',
      AppLanguage.ru: 'Часы работы'
    },
    'sd_location': {
      AppLanguage.tr: 'Konum',
      AppLanguage.en: 'Location',
      AppLanguage.ru: 'Расположение'
    },
    'sd_contact_person': {
      AppLanguage.tr: 'Yetkili',
      AppLanguage.en: 'Contact person',
      AppLanguage.ru: 'Ответственное лицо'
    },
    'sd_email': {
      AppLanguage.tr: 'E-posta',
      AppLanguage.en: 'Email',
      AppLanguage.ru: 'Эл. почта'
    },
    'sd_not_entered': {
      AppLanguage.tr: 'Henüz girilmedi',
      AppLanguage.en: 'Not added yet',
      AppLanguage.ru: 'Пока не указано'
    },
    'sd_related': {
      AppLanguage.tr: 'İlgili Kişiler / Odalar',
      AppLanguage.en: 'Related people / rooms',
      AppLanguage.ru: 'Связанные люди и аудитории'
    },
    'sd_book': {
      AppLanguage.tr: 'Randevu Al',
      AppLanguage.en: 'Book an appointment',
      AppLanguage.ru: 'Записаться на приём'
    },
    'sd_contact': {
      AppLanguage.tr: 'İletişime Geç',
      AppLanguage.en: 'Contact',
      AppLanguage.ru: 'Связаться'
    },
    'sd_go_unit': {
      AppLanguage.tr: 'Birime Git',
      AppLanguage.en: 'Go to the unit',
      AppLanguage.ru: 'Перейти к подразделению'
    },
    'sd_go_unit_in': {
      AppLanguage.tr: 'Birime Git ({building})',
      AppLanguage.en: 'Go to the unit ({building})',
      AppLanguage.ru: 'Перейти к подразделению ({building})'
    },
    'sd_go_campus': {
      AppLanguage.tr: 'Kampüse Git',
      AppLanguage.en: 'Go to campus',
      AppLanguage.ru: 'На кампус'
    },
    'bd_title': {
      AppLanguage.tr: 'Binalar ve 360° Tur',
      AppLanguage.en: 'Buildings and 360° Tour',
      AppLanguage.ru: 'Здания и тур 360°'
    },
    'bd_hint_find': {
      AppLanguage.tr: 'Bir bina bul. Turu aç veya kat ve odaları incele.',
      AppLanguage.en: 'Find a building. Open its tour or browse floors and rooms.',
      AppLanguage.ru: 'Найдите здание. Откройте тур или посмотрите этажи и аудитории.'
    },
    'bd_hint_floor': {
      AppLanguage.tr: 'Odaları görmek için bir kat seç.',
      AppLanguage.en: 'Choose a floor to see its rooms.',
      AppLanguage.ru: 'Выберите этаж, чтобы увидеть аудитории.'
    },
    'bd_hint_room': {
      AppLanguage.tr: 'Odaya yol tarifi al veya varsa 360° turunu aç.',
      AppLanguage.en: 'Get directions to a room or open its 360° tour if there is one.',
      AppLanguage.ru: 'Постройте маршрут до аудитории или откройте её тур 360°, если он есть.'
    },
    'bd_no_coords': {
      AppLanguage.tr: 'Bu bina için doğrulanmış harita koordinatı bulunamadı.',
      AppLanguage.en: 'No verified map location for this building.',
      AppLanguage.ru: 'Для этого здания нет проверенного расположения на карте.'
    },
    'bd_room_no_coords': {
      AppLanguage.tr: 'Bu oda için koordinat yok — kampüs haritasını aç.',
      AppLanguage.en: 'This room has no location — open the campus map.',
      AppLanguage.ru: 'У этой аудитории нет расположения — откройте карту кампуса.'
    },
    'bd_campus_map': {
      AppLanguage.tr: 'Kampüs Haritası',
      AppLanguage.en: 'Campus Map',
      AppLanguage.ru: 'Карта кампуса'
    },
    'bd_campus_map_sub': {
      AppLanguage.tr: 'Binanın kampüsteki konumunu gör',
      AppLanguage.en: 'See where the building is on campus',
      AppLanguage.ru: 'Где здание на территории кампуса'
    },
    'bd_search_hint': {
      AppLanguage.tr: 'Bina, oda, birim veya personel ara',
      AppLanguage.en: 'Search buildings, rooms, units or staff',
      AppLanguage.ru: 'Поиск зданий, аудиторий, подразделений и сотрудников'
    },
    'bd_room_results': {
      AppLanguage.tr: 'Oda ve birim sonuçları',
      AppLanguage.en: 'Rooms and units',
      AppLanguage.ru: 'Аудитории и подразделения'
    },
    'bd_room_360': {
      AppLanguage.tr: 'Bu odayı 360° aç',
      AppLanguage.en: 'Open this room in 360°',
      AppLanguage.ru: 'Открыть эту аудиторию в 360°'
    },
    'bd_buildings': {
      AppLanguage.tr: 'Binalar',
      AppLanguage.en: 'Buildings',
      AppLanguage.ru: 'Здания'
    },
    'bd_floors_failed': {
      AppLanguage.tr: 'Katlar yüklenemedi.',
      AppLanguage.en: 'Could not load the floors.',
      AppLanguage.ru: 'Не удалось загрузить этажи.'
    },
    'bd_no_rooms': {
      AppLanguage.tr: 'Bu katta oda kaydı yok.',
      AppLanguage.en: 'No rooms are listed on this floor.',
      AppLanguage.ru: 'На этом этаже нет аудиторий.'
    },
    'bd_building_failed': {
      AppLanguage.tr: 'Bina bilgileri yüklenemedi.',
      AppLanguage.en: 'Could not load the building.',
      AppLanguage.ru: 'Не удалось загрузить здание.'
    },
    'bd_directory_failed': {
      AppLanguage.tr: 'Bina dizini yüklenemedi.',
      AppLanguage.en: 'Could not load the building directory.',
      AppLanguage.ru: 'Не удалось загрузить справочник зданий.'
    },
    'bd_not_found': {
      AppLanguage.tr: 'Bina bulunamadı.',
      AppLanguage.en: 'Building not found.',
      AppLanguage.ru: 'Здание не найдено.'
    },
    'bd_open_tour': {
      AppLanguage.tr: '360° Turu aç',
      AppLanguage.en: 'Open the 360° tour',
      AppLanguage.ru: 'Открыть тур 360°'
    },
    'bd_floors_rooms': {
      AppLanguage.tr: 'Katlar ve odalar',
      AppLanguage.en: 'Floors and rooms',
      AppLanguage.ru: 'Этажи и аудитории'
    },
    'career_kind_internship': {
      AppLanguage.tr: 'Staj',
      AppLanguage.en: 'Internship',
      AppLanguage.ru: 'Стажировка'
    },
    'career_kind_job': {
      AppLanguage.tr: 'İş',
      AppLanguage.en: 'Job',
      AppLanguage.ru: 'Работа'
    },
    'career_kind_event': {
      AppLanguage.tr: 'Etkinlik',
      AppLanguage.en: 'Event',
      AppLanguage.ru: 'Мероприятие'
    },
    'career_kind_resource': {
      AppLanguage.tr: 'Kaynak',
      AppLanguage.en: 'Resource',
      AppLanguage.ru: 'Материал'
    },
    'career_my_profile': {
      AppLanguage.tr: 'Kariyer Profilim',
      AppLanguage.en: 'My Career Profile',
      AppLanguage.ru: 'Мой карьерный профиль'
    },
    'career_profession': {
      AppLanguage.tr: 'Meslek',
      AppLanguage.en: 'Profession',
      AppLanguage.ru: 'Профессия'
    },
    'career_cv_named': {
      AppLanguage.tr: 'CV: {name}',
      AppLanguage.en: 'CV: {name}',
      AppLanguage.ru: 'Резюме: {name}'
    },
    'career_cv_uploaded': {
      AppLanguage.tr: 'yüklendi',
      AppLanguage.en: 'uploaded',
      AppLanguage.ru: 'загружено'
    },
    'career_no_cv': {
      AppLanguage.tr: 'Henüz CV yok',
      AppLanguage.en: 'No CV yet',
      AppLanguage.ru: 'Резюме пока нет'
    },
    'career_cv_change': {
      AppLanguage.tr: 'CV değiştir',
      AppLanguage.en: 'Replace CV',
      AppLanguage.ru: 'Заменить резюме'
    },
    'career_cv_upload': {
      AppLanguage.tr: 'CV Yükle',
      AppLanguage.en: 'Upload CV',
      AppLanguage.ru: 'Загрузить резюме'
    },
    'career_cv_open_failed': {
      AppLanguage.tr: 'CV açılamadı.',
      AppLanguage.en: 'Could not open the CV.',
      AppLanguage.ru: 'Не удалось открыть резюме.'
    },
    'career_cv_delete': {
      AppLanguage.tr: 'CV sil',
      AppLanguage.en: 'Delete CV',
      AppLanguage.ru: 'Удалить резюме'
    },
    'career_office': {
      AppLanguage.tr: 'Kariyer Ofisi',
      AppLanguage.en: 'Career Office',
      AppLanguage.ru: 'Карьерный центр'
    },
    'career_office_default': {
      AppLanguage.tr: 'İş/staj fırsatları, kariyer etkinlikleri ve bireysel danışmanlık.',
      AppLanguage.en: 'Job and internship opportunities, career events and one-to-one advice.',
      AppLanguage.ru: 'Вакансии и стажировки, карьерные мероприятия и индивидуальные консультации.'
    },
    'career_seeking_internship': {
      AppLanguage.tr: 'Staj arıyor',
      AppLanguage.en: 'Looking for an internship',
      AppLanguage.ru: 'Ищет стажировку'
    },
    'career_seeking_job': {
      AppLanguage.tr: 'İş arıyor',
      AppLanguage.en: 'Looking for a job',
      AppLanguage.ru: 'Ищет работу'
    },
    'career_cv_ready': {
      AppLanguage.tr: 'CV yüklendi',
      AppLanguage.en: 'CV uploaded',
      AppLanguage.ru: 'Резюме загружено'
    },
    'career_profile_empty': {
      AppLanguage.tr: 'Meslek, uzmanlık ve CV ekle',
      AppLanguage.en: 'Add your profession, expertise and CV',
      AppLanguage.ru: 'Добавьте профессию, специализацию и резюме'
    },
    'consult_note': {
      AppLanguage.tr: 'Not (isteğe bağlı)',
      AppLanguage.en: 'Note (optional)',
      AppLanguage.ru: 'Заметка (необязательно)'
    },
    'pages_title': {
      AppLanguage.tr: 'Sayfalar',
      AppLanguage.en: 'Pages',
      AppLanguage.ru: 'Страницы'
    },
    'pages_empty': {
      AppLanguage.tr: 'Henüz yayınlanmış bir sayfa yok.',
      AppLanguage.en: 'No pages have been published yet.',
      AppLanguage.ru: 'Опубликованных страниц пока нет.'
    },
    'pages_no_content': {
      AppLanguage.tr: 'Bu sayfanın içeriği henüz girilmedi.',
      AppLanguage.en: 'This page has no content yet.',
      AppLanguage.ru: 'Содержимое этой страницы пока не добавлено.'
    },
    'pd_cover_denied': {
      AppLanguage.tr: 'Kapak fotoğrafını yüklemek için yetkin yok.',
      AppLanguage.en: 'You do not have permission to upload the cover photo.',
      AppLanguage.ru: 'У вас нет прав на загрузку обложки.'
    },
    'pd_cover_failed': {
      AppLanguage.tr: 'Kapak fotoğrafı yüklenemedi.',
      AppLanguage.en: 'Could not upload the cover photo.',
      AppLanguage.ru: 'Не удалось загрузить обложку.'
    },
    'pd_checkin_off_campus': {
      AppLanguage.tr: 'Check-in yalnızca ARUCAD kampüs sınırları içinde yapılabilir.',
      AppLanguage.en: 'Check-in is only possible inside the ARUCAD campus.',
      AppLanguage.ru: 'Отметиться можно только на территории кампуса ARUCAD.'
    },
    'pd_checkin_too_far': {
      AppLanguage.tr: 'Bu mekâna çok uzaksın — check-in yapılamadı.',
      AppLanguage.en: 'You are too far from this place — check-in failed.',
      AppLanguage.ru: 'Вы слишком далеко от этого места — отметиться не удалось.'
    },
    'pd_checkin_too_far_km': {
      AppLanguage.tr: 'Bu mekâna ~{km} km uzaksın — yakında olmalısın.',
      AppLanguage.en: 'You are ~{km} km from this place — you need to be nearby.',
      AppLanguage.ru: 'Вы в ~{km} км от этого места — нужно быть рядом.'
    },
    'pd_checkin_too_far_m': {
      AppLanguage.tr: 'Bu mekâna ~{m} m uzaksın (izin verilen yarıçap aşıldı).',
      AppLanguage.en: 'You are ~{m} m from this place (outside the allowed radius).',
      AppLanguage.ru: 'Вы в ~{m} м от этого места (вне допустимого радиуса).'
    },
    'pd_checkin_already': {
      AppLanguage.tr: 'Bu mekânda yakın zamanda check-in yaptın.',
      AppLanguage.en: 'You checked in here recently.',
      AppLanguage.ru: 'Вы недавно уже отмечались здесь.'
    },
    'pd_checkin_no_location': {
      AppLanguage.tr: 'Bu mekânın koordinatı yok — check-in kapalı.',
      AppLanguage.en: 'This place has no location — check-in is unavailable.',
      AppLanguage.ru: 'У этого места нет координат — отметка недоступна.'
    },
    'pd_checkin_success': {
      AppLanguage.tr: 'Check-in başarılı',
      AppLanguage.en: 'Checked in',
      AppLanguage.ru: 'Вы отметились'
    },
    'pd_checkin_done_shared': {
      AppLanguage.tr: '{place} için check-in yapıldı · sosyal akışa eklendi · +10 XP',
      AppLanguage.en: 'Checked in at {place} · added to the feed · +10 XP',
      AppLanguage.ru: 'Отметка в «{place}» · добавлено в ленту · +10 XP'
    },
    'pd_checkin_done_private': {
      AppLanguage.tr: '{place} için check-in yapıldı · gizli (+10 XP)',
      AppLanguage.en: 'Checked in at {place} · private (+10 XP)',
      AppLanguage.ru: 'Отметка в «{place}» · скрыто (+10 XP)'
    },
    'pd_checkin_private': {
      AppLanguage.tr: 'Paylaşmadan XP kazan',
      AppLanguage.en: 'Earn XP without sharing',
      AppLanguage.ru: 'Получить XP без публикации'
    },
    'pd_share_feed_xp': {
      AppLanguage.tr: 'Akışta paylaşılır · +10 XP',
      AppLanguage.en: 'Posted to the feed · +10 XP',
      AppLanguage.ru: 'Публикуется в ленте · +10 XP'
    },
    'pd_rate': {
      AppLanguage.tr: 'Puanla',
      AppLanguage.en: 'Rate',
      AppLanguage.ru: 'Оценить'
    },
    'pd_rate_title': {
      AppLanguage.tr: '{place} için puan ver',
      AppLanguage.en: 'Rate {place}',
      AppLanguage.ru: 'Оцените «{place}»'
    },
    'pd_review_hint': {
      AppLanguage.tr: 'Yorumunu yaz (isteğe bağlı)',
      AppLanguage.en: 'Write a review (optional)',
      AppLanguage.ru: 'Напишите отзыв (необязательно)'
    },
    'pd_add_photo': {
      AppLanguage.tr: 'Ekle',
      AppLanguage.en: 'Add',
      AppLanguage.ru: 'Добавить'
    },
    'pd_report_wrong_info': {
      AppLanguage.tr: 'Yanlış/eksik bilgi',
      AppLanguage.en: 'Wrong or missing information',
      AppLanguage.ru: 'Неверная или неполная информация'
    },
    'pd_report_inappropriate': {
      AppLanguage.tr: 'Uygunsuz içerik',
      AppLanguage.en: 'Inappropriate content',
      AppLanguage.ru: 'Неприемлемый контент'
    },
    'pd_report_accessibility': {
      AppLanguage.tr: 'Erişilebilirlik sorunu',
      AppLanguage.en: 'Accessibility problem',
      AppLanguage.ru: 'Проблема доступности'
    },
    'pd_report_other': {
      AppLanguage.tr: 'Diğer',
      AppLanguage.en: 'Other',
      AppLanguage.ru: 'Другое'
    },
    'apps_cancel_title': {
      AppLanguage.tr: 'Başvurunu iptal et',
      AppLanguage.en: 'Cancel your application',
      AppLanguage.ru: 'Отменить заявку'
    },
    'apps_cancel_body': {
      AppLanguage.tr: '“{label}” başvurun iptal edilsin mi? Bu işlem geri alınamaz, ancak sonra tekrar başvurabilirsin.',
      AppLanguage.en: 'Cancel your application for “{label}”? This cannot be undone, but you can apply again later.',
      AppLanguage.ru: 'Отменить заявку «{label}»? Это действие нельзя отменить, но позже можно подать заявку снова.'
    },
    'apps_keep': {
      AppLanguage.tr: 'Vazgeç',
      AppLanguage.en: 'Keep it',
      AppLanguage.ru: 'Оставить'
    },
    'apps_cancel_confirm': {
      AppLanguage.tr: 'İptal et',
      AppLanguage.en: 'Cancel application',
      AppLanguage.ru: 'Отменить заявку'
    },
    'apps_cancel': {
      AppLanguage.tr: 'İptal',
      AppLanguage.en: 'Cancel',
      AppLanguage.ru: 'Отменить'
    },
    'apps_responsible': {
      AppLanguage.tr: 'Sorumlu: {name}',
      AppLanguage.en: 'Responsible: {name}',
      AppLanguage.ru: 'Ответственный: {name}'
    },
    'apps_detail_form_sent': {
      AppLanguage.tr: 'Detaylı başvuru formu e-posta adresine gönderildi. Başvurunun ilerlemesi için formu doldurman gerekiyor.',
      AppLanguage.en: 'The detailed application form was sent to your email. Fill it in so your application can move forward.',
      AppLanguage.ru: 'Подробная форма заявки отправлена на вашу почту. Заполните её, чтобы заявка продвинулась.'
    },
    'profile_level': {
      AppLanguage.tr: 'Seviye {level}',
      AppLanguage.en: 'Level {level}',
      AppLanguage.ru: 'Уровень {level}'
    },
    'quests_level': {
      AppLanguage.tr: 'SEVİYE {level}',
      AppLanguage.en: 'LEVEL {level}',
      AppLanguage.ru: 'УРОВЕНЬ {level}'
    },
    'profile_stat_places': {
      AppLanguage.tr: 'Mekânlar',
      AppLanguage.en: 'Places',
      AppLanguage.ru: 'Места'
    },
    'profile_stat_events': {
      AppLanguage.tr: 'Etkinlikler',
      AppLanguage.en: 'Events',
      AppLanguage.ru: 'Мероприятия'
    },
    'profile_stat_memories': {
      AppLanguage.tr: 'Anılar',
      AppLanguage.en: 'Memories',
      AppLanguage.ru: 'Воспоминания'
    },
    'quests_year_goal': {
      AppLanguage.tr: 'Hedef: {xp} XP · her yıl başında sıfırlanır, geçmiş istatistiklerin kalır',
      AppLanguage.en: 'Goal: {xp} XP · resets every year; your past stats stay',
      AppLanguage.ru: 'Цель: {xp} XP · обнуляется каждый год, прошлая статистика сохраняется'
    },
    'quests_progress': {
      AppLanguage.tr: '{done}/{target} tamamlandı',
      AppLanguage.en: '{done}/{target} done',
      AppLanguage.ru: 'Выполнено {done}/{target}'
    },
    'quests_unvisited': {
      AppLanguage.tr: '{place} — henüz gitmedin',
      AppLanguage.en: '{place} — not visited yet',
      AppLanguage.ru: '{place} — вы ещё не были здесь'
    },
    'quests_join_event': {
      AppLanguage.tr: '{event} var, katılmak ister misin?',
      AppLanguage.en: '{event} is on — want to join?',
      AppLanguage.ru: '{event} — хотите присоединиться?'
    },
    'quests_journey_sub': {
      AppLanguage.tr: 'Skor XP\'yi ölçer; bu ise bu yıl kampüsü nasıl kullandığını gösterir.',
      AppLanguage.en: 'Your score measures XP; this shows how you used the campus this year.',
      AppLanguage.ru: 'Счёт показывает XP, а это — как вы пользовались кампусом в этом году.'
    },
    'apply_sent_email': {
      AppLanguage.tr: 'Başvurunuz ilgili departman başkanına iletildi. Katılımınızı tamamlamak için e-posta adresinize gönderilen katılım formunu doldurmanız gerekiyor.',
      AppLanguage.en: 'Your application was sent to the department head. To complete it, fill in the form sent to your email.',
      AppLanguage.ru: 'Заявка отправлена заведующему кафедрой. Чтобы завершить её, заполните форму, отправленную на вашу почту.'
    },
    'apply_err_target_missing': {
      AppLanguage.tr: 'Bu kayıt henüz sistemde yok. Keşfet’i yenileyip tekrar dene.',
      AppLanguage.en: 'This item is not in the system yet. Refresh Discover and try again.',
      AppLanguage.ru: 'Этой записи пока нет в системе. Обновите раздел «Обзор» и попробуйте снова.'
    },
    'apply_err_already_applied': {
      AppLanguage.tr: 'Bu hedef için açık bir başvurunuz var.',
      AppLanguage.en: 'You already have an open application for this.',
      AppLanguage.ru: 'У вас уже есть открытая заявка.'
    },
    'apply_err_already_approved': {
      AppLanguage.tr: 'Bu hedef için zaten onaylandınız.',
      AppLanguage.en: 'You are already approved for this.',
      AppLanguage.ru: 'Вы уже одобрены.'
    },
    'apply_err_already_member': {
      AppLanguage.tr: 'Bu kulübün üyesisiniz.',
      AppLanguage.en: 'You are already a member of this club.',
      AppLanguage.ru: 'Вы уже состоите в этом клубе.'
    },
    'apply_title_received': {
      AppLanguage.tr: 'Başvurunuz Alındı ✓',
      AppLanguage.en: 'Application received ✓',
      AppLanguage.ru: 'Заявка получена ✓'
    },
    'apply_title_member': {
      AppLanguage.tr: 'Zaten Katılımcısınız',
      AppLanguage.en: 'You are already in',
      AppLanguage.ru: 'Вы уже участвуете'
    },
    'apply_msg_approved': {
      AppLanguage.tr: '"{label}" için başvurunuz daha önce onaylandı.',
      AppLanguage.en: 'Your application for "{label}" was already approved.',
      AppLanguage.ru: 'Ваша заявка на «{label}» уже одобрена.'
    },
    'apply_title_revision': {
      AppLanguage.tr: 'Revizyon Bekleniyor',
      AppLanguage.en: 'Revision requested',
      AppLanguage.ru: 'Требуются исправления'
    },
    'apply_msg_revision': {
      AppLanguage.tr: 'Başvurunuzda revizyon isteniyor — e-postanıza gönderilen formu güncelleyip tekrar gönderin.',
      AppLanguage.en: 'Your application needs changes — update the form sent to your email and send it again.',
      AppLanguage.ru: 'В заявку нужно внести исправления — обновите форму из письма и отправьте её снова.'
    },
    'apply_title_review': {
      AppLanguage.tr: 'Başvurunuz İnceleniyor',
      AppLanguage.en: 'Application under review',
      AppLanguage.ru: 'Заявка на рассмотрении'
    },
    'apply_msg_review': {
      AppLanguage.tr: '"{label}" için başvurunuz {reviewer} tarafından inceleniyor. Karar uygulama bildirimi ve e-posta ile gelecek.',
      AppLanguage.en: 'Your application for "{label}" is being reviewed by {reviewer}. You will get the decision as a notification and by email.',
      AppLanguage.ru: 'Заявку на «{label}» рассматривает {reviewer}. Решение придёт уведомлением и по почте.'
    },
    'apply_reviewer_default': {
      AppLanguage.tr: 'ilgili birim',
      AppLanguage.en: 'the responsible unit',
      AppLanguage.ru: 'ответственное подразделение'
    },
    'apply_title_failed': {
      AppLanguage.tr: 'Başvuru Gönderilemedi',
      AppLanguage.en: 'Application not sent',
      AppLanguage.ru: 'Заявка не отправлена'
    },
    'apply_msg_failed': {
      AppLanguage.tr: 'Bir şeyler ters gitti. Lütfen tekrar dene.',
      AppLanguage.en: 'Something went wrong. Please try again.',
      AppLanguage.ru: 'Что-то пошло не так. Попробуйте ещё раз.'
    },
    'detail_load_failed': {
      AppLanguage.tr: 'Bilgiler yüklenemedi. Lütfen tekrar dene.',
      AppLanguage.en: 'Could not load the details. Please try again.',
      AppLanguage.ru: 'Не удалось загрузить данные. Попробуйте ещё раз.'
    },
    'detail_applied': {
      AppLanguage.tr: 'Başvurun alındı.',
      AppLanguage.en: 'Your application was received.',
      AppLanguage.ru: 'Ваша заявка получена.'
    },
    'common_sending': {
      AppLanguage.tr: 'Gönderiliyor…',
      AppLanguage.en: 'Sending…',
      AppLanguage.ru: 'Отправка…'
    },
    'co_title': {
      AppLanguage.tr: 'İlan',
      AppLanguage.en: 'Listing',
      AppLanguage.ru: 'Объявление'
    },
    'co_already_applied': {
      AppLanguage.tr: 'Bu ilana zaten başvurdunuz.',
      AppLanguage.en: 'You have already applied to this listing.',
      AppLanguage.ru: 'Вы уже откликнулись на это объявление.'
    },
    'co_cv_required': {
      AppLanguage.tr: 'Önce CV yükleyin.',
      AppLanguage.en: 'Upload a CV first.',
      AppLanguage.ru: 'Сначала загрузите резюме.'
    },
    'co_description': {
      AppLanguage.tr: 'İş tanımı',
      AppLanguage.en: 'Job description',
      AppLanguage.ru: 'Описание работы'
    },
    'co_purpose': {
      AppLanguage.tr: 'Pozisyon amacı',
      AppLanguage.en: 'Purpose of the role',
      AppLanguage.ru: 'Цель должности'
    },
    'co_skills': {
      AppLanguage.tr: 'Aranan yetkinlikler',
      AppLanguage.en: 'Skills sought',
      AppLanguage.ru: 'Требуемые навыки'
    },
    'co_experience': {
      AppLanguage.tr: 'Aranan deneyim',
      AppLanguage.en: 'Experience sought',
      AppLanguage.ru: 'Требуемый опыт'
    },
    'co_education': {
      AppLanguage.tr: 'Eğitim şartları',
      AppLanguage.en: 'Education requirements',
      AppLanguage.ru: 'Требования к образованию'
    },
    'co_extra': {
      AppLanguage.tr: 'Ek bilgiler',
      AppLanguage.en: 'Additional information',
      AppLanguage.ru: 'Дополнительная информация'
    },
    'co_deadline': {
      AppLanguage.tr: 'Son başvuru',
      AppLanguage.en: 'Application deadline',
      AppLanguage.ru: 'Срок подачи'
    },
    'co_posted': {
      AppLanguage.tr: 'Yayın tarihi',
      AppLanguage.en: 'Posted on',
      AppLanguage.ru: 'Дата публикации'
    },
    'co_cv_saved': {
      AppLanguage.tr: 'Kayıtlı CV: {name}',
      AppLanguage.en: 'Saved CV: {name}',
      AppLanguage.ru: 'Сохранённое резюме: {name}'
    },
    'co_cv_needed': {
      AppLanguage.tr: 'Başvurmak için bir CV yükleyin.',
      AppLanguage.en: 'Upload a CV to apply.',
      AppLanguage.ru: 'Загрузите резюме, чтобы откликнуться.'
    },
    'co_send_apply': {
      AppLanguage.tr: 'CV’ni Gönder ve Başvur',
      AppLanguage.en: 'Send your CV and apply',
      AppLanguage.ru: 'Отправить резюме и откликнуться'
    },
    'cs_title': {
      AppLanguage.tr: 'Danışmanlık',
      AppLanguage.en: 'Consultation',
      AppLanguage.ru: 'Консультация'
    },
    'cs_already_applied': {
      AppLanguage.tr: 'Bu danışmanlığa zaten başvurdunuz.',
      AppLanguage.en: 'You have already applied for this consultation.',
      AppLanguage.ru: 'Вы уже записались на эту консультацию.'
    },
    'cs_purpose': {
      AppLanguage.tr: 'Amaç',
      AppLanguage.en: 'Purpose',
      AppLanguage.ru: 'Цель'
    },
    'cs_audience': {
      AppLanguage.tr: 'Kimler için uygun',
      AppLanguage.en: 'Who it is for',
      AppLanguage.ru: 'Для кого'
    },
    'cs_content': {
      AppLanguage.tr: 'İçerik',
      AppLanguage.en: 'Content',
      AppLanguage.ru: 'Содержание'
    },
    'cs_outcomes': {
      AppLanguage.tr: 'Neler kazandırır',
      AppLanguage.en: 'What you gain',
      AppLanguage.ru: 'Что даёт'
    },
    'cs_duration': {
      AppLanguage.tr: 'Süre',
      AppLanguage.en: 'Duration',
      AppLanguage.ru: 'Продолжительность'
    },
    'cs_format': {
      AppLanguage.tr: 'Uygulanma şekli',
      AppLanguage.en: 'Format',
      AppLanguage.ru: 'Формат'
    },
    'cs_requirements': {
      AppLanguage.tr: 'Gerekli koşullar',
      AppLanguage.en: 'Requirements',
      AppLanguage.ru: 'Условия'
    },
    'cs_counselor': {
      AppLanguage.tr: 'Danışman',
      AppLanguage.en: 'Counselor',
      AppLanguage.ru: 'Консультант'
    },
    'cs_apply': {
      AppLanguage.tr: 'Başvur',
      AppLanguage.en: 'Apply',
      AppLanguage.ru: 'Записаться'
    },
    'tour_open_new_tab': {
      AppLanguage.tr: '360° turu yeni sekmede açıp gezebilirsin. Bu sayfaya dönerek devam edebilirsin.',
      AppLanguage.en: 'Open the 360° tour in a new tab to explore it, then come back here.',
      AppLanguage.ru: 'Откройте тур 360° в новой вкладке, а затем вернитесь сюда.'
    },
    'tour_open_browser_hint': {
      AppLanguage.tr: '360° turu tarayıcıda açıp gezebilirsin.',
      AppLanguage.en: 'Open the 360° tour in your browser to explore it.',
      AppLanguage.ru: 'Откройте тур 360° в браузере.'
    },
    'tour_load_failed': {
      AppLanguage.tr: '360° tur yüklenemedi.',
      AppLanguage.en: 'Could not load the 360° tour.',
      AppLanguage.ru: 'Не удалось загрузить тур 360°.'
    },
    'tour_open_browser': {
      AppLanguage.tr: 'Turu tarayıcıda aç',
      AppLanguage.en: 'Open the tour in the browser',
      AppLanguage.ru: 'Открыть тур в браузере'
    },
    'tour_open_failed': {
      AppLanguage.tr: 'Tur açılamadı. Lütfen tekrar deneyin.',
      AppLanguage.en: 'Could not open the tour. Please try again.',
      AppLanguage.ru: 'Не удалось открыть тур. Попробуйте ещё раз.'
    },
    'food_empty': {
      AppLanguage.tr: 'Henüz yemek noktası yok',
      AppLanguage.en: 'No food venues yet',
      AppLanguage.ru: 'Пока нет мест питания'
    },
    'food_today': {
      AppLanguage.tr: 'Bugün',
      AppLanguage.en: 'Today',
      AppLanguage.ru: 'Сегодня'
    },
    'food_no_menu_day': {
      AppLanguage.tr: '{day} için menü henüz girilmedi.',
      AppLanguage.en: 'No menu has been added for {day} yet.',
      AppLanguage.ru: 'Меню на {day} пока не добавлено.'
    },
    'food_no_menu_detail': {
      AppLanguage.tr: 'Menü detayı girilmedi',
      AppLanguage.en: 'No menu details',
      AppLanguage.ru: 'Нет подробностей меню'
    },
    'food_monthly_menu': {
      AppLanguage.tr: 'Aylık Menüyü Aç / İndir',
      AppLanguage.en: 'Open / download the monthly menu',
      AppLanguage.ru: 'Открыть / скачать меню на месяц'
    },
    'places_buildings_tour': {
      AppLanguage.tr: 'Binalar & 360° Tur',
      AppLanguage.en: 'Buildings & 360° Tour',
      AppLanguage.ru: 'Здания и тур 360°'
    },
    'places_buildings_tour_sub': {
      AppLanguage.tr: 'Bina, kat ve odalara göz at',
      AppLanguage.en: 'Browse buildings, floors and rooms',
      AppLanguage.ru: 'Здания, этажи и аудитории'
    },
    'cal_weekdays_short': {
      AppLanguage.tr: 'Pzt,Sal,Çar,Per,Cum,Cmt,Paz',
      AppLanguage.en: 'Mon,Tue,Wed,Thu,Fri,Sat,Sun',
      AppLanguage.ru: 'Пн,Вт,Ср,Чт,Пт,Сб,Вс'
    },
    'survey_title': {
      AppLanguage.tr: 'Hızlı Anket',
      AppLanguage.en: 'Quick Poll',
      AppLanguage.ru: 'Быстрый опрос'
    },
    'survey_vote': {
      AppLanguage.tr: 'Oyla',
      AppLanguage.en: 'Vote',
      AppLanguage.ru: 'Голосовать'
    },
    'survey_vote_failed': {
      AppLanguage.tr: 'Oy gönderilemedi. Seçimini koruduk, tekrar deneyebilirsin.',
      AppLanguage.en: 'Could not send your vote. We kept your choice — you can try again.',
      AppLanguage.ru: 'Не удалось отправить голос. Ваш выбор сохранён — попробуйте ещё раз.'
    },
    'survey_saved_hidden': {
      AppLanguage.tr: 'Oyun kaydedildi. Sonuçlar bu anket için gösterilmiyor.',
      AppLanguage.en: 'Your vote was saved. Results are not shown for this poll.',
      AppLanguage.ru: 'Ваш голос сохранён. Результаты этого опроса не показываются.'
    },
    'shuttle_title': {
      AppLanguage.tr: 'Servis Güzergâhları',
      AppLanguage.en: 'Shuttle Routes',
      AppLanguage.ru: 'Маршруты шаттлов'
    },
    'shuttle_load_failed': {
      AppLanguage.tr: 'Servis güzergâhları yüklenemedi.',
      AppLanguage.en: 'Could not load shuttle routes.',
      AppLanguage.ru: 'Не удалось загрузить маршруты шаттлов.'
    },
    'shuttle_empty': {
      AppLanguage.tr: 'Henüz servis hattı eklenmedi.',
      AppLanguage.en: 'No shuttle lines have been added yet.',
      AppLanguage.ru: 'Маршруты шаттлов пока не добавлены.'
    },
    'map_listing_failed': {
      AppLanguage.tr: 'İlan paylaşılamadı. Tekrar dene.',
      AppLanguage.en: 'Could not share the listing. Please try again.',
      AppLanguage.ru: 'Не удалось опубликовать объявление. Попробуйте ещё раз.'
    },
    'map_active_participants': {
      AppLanguage.tr: '{count} aktif katılımcı',
      AppLanguage.en: '{count} active participants',
      AppLanguage.ru: 'Активных участников: {count}'
    },
    'map_route_entrance': {
      AppLanguage.tr: 'Bina girişine rota',
      AppLanguage.en: 'Route to the building entrance',
      AppLanguage.ru: 'Маршрут ко входу в здание'
    },
    'map_room_360': {
      AppLanguage.tr: 'Odayı 360° aç',
      AppLanguage.en: 'Open the room in 360°',
      AppLanguage.ru: 'Открыть аудиторию в 360°'
    },
    'map_my_location': {
      AppLanguage.tr: 'Canlı konumum',
      AppLanguage.en: 'My live location',
      AppLanguage.ru: 'Моё местоположение'
    },
    'map_user_location': {
      AppLanguage.tr: '{name} canlı konumu',
      AppLanguage.en: 'Live location of {name}',
      AppLanguage.ru: 'Местоположение: {name}'
    },
    'ns_congrats': {
      AppLanguage.tr: 'Tebrikler!',
      AppLanguage.en: 'Congratulations!',
      AppLanguage.ru: 'Поздравляем!'
    },
    'ns_done_body': {
      AppLanguage.tr: 'ARUCAD\'a gerçekten hoş geldin — ilk 30 gün rehberini tamamladın. Artık kampüsü kendi başına keşfetmeye hazırsın.',
      AppLanguage.en: 'Welcome to ARUCAD — you have finished the first 30 days guide. You are ready to explore campus on your own.',
      AppLanguage.ru: 'Добро пожаловать в ARUCAD — вы прошли гид по первым 30 дням. Теперь вы готовы исследовать кампус самостоятельно.'
    },
    'ns_thanks': {
      AppLanguage.tr: 'Teşekkürler!',
      AppLanguage.en: 'Thank you!',
      AppLanguage.ru: 'Спасибо!'
    },
    'ns_welcome': {
      AppLanguage.tr: 'Kampüse Hoş Geldin',
      AppLanguage.en: 'Welcome to Campus',
      AppLanguage.ru: 'Добро пожаловать в кампус'
    },
    'ns_first_30': {
      AppLanguage.tr: 'İlk 30 Gün',
      AppLanguage.en: 'Your First 30 Days',
      AppLanguage.ru: 'Первые 30 дней'
    },
    'ns_progress': {
      AppLanguage.tr: '{done} / {total} tamamlandı',
      AppLanguage.en: '{done} / {total} done',
      AppLanguage.ru: 'Выполнено {done} / {total}'
    },
    'ns_details': {
      AppLanguage.tr: 'Detay / Keşfet',
      AppLanguage.en: 'Details / Explore',
      AppLanguage.ru: 'Подробнее'
    },
    'guide_open_full': {
      AppLanguage.tr: 'Tam sohbete git',
      AppLanguage.en: 'Open the full chat',
      AppLanguage.ru: 'Открыть полный чат'
    },
    'guide_pre_apply': {
      AppLanguage.tr: 'Ön Başvuru',
      AppLanguage.en: 'Pre-apply',
      AppLanguage.ru: 'Предварительная заявка'
    },
    'guide_open_club': {
      AppLanguage.tr: 'Kulübü Aç',
      AppLanguage.en: 'Open club',
      AppLanguage.ru: 'Открыть клуб'
    },
    'guide_pre_apply_join': {
      AppLanguage.tr: 'Ön Başvuru / Katıl',
      AppLanguage.en: 'Pre-apply / Join',
      AppLanguage.ru: 'Заявка / Вступить'
    },
    'guide_continue_chat': {
      AppLanguage.tr: 'Sohbete devam et',
      AppLanguage.en: 'Continue the chat',
      AppLanguage.ru: 'Продолжить чат'
    },
    'ask_delete_failed': {
      AppLanguage.tr: 'Sohbet silinemedi. Tekrar deneyin.',
      AppLanguage.en: 'Could not delete the chat. Please try again.',
      AppLanguage.ru: 'Не удалось удалить чат. Попробуйте ещё раз.'
    },
    'sport_apply_about': {
      AppLanguage.tr: 'Bu spora katılmak için ön başvuru doldurulur; ilgili spor sorumlusu inceler. Onay sonrası detay formu e-posta ile gelir.',
      AppLanguage.en: 'To join this sport, fill in a pre-application; the sport coordinator reviews it. After approval, the detailed form arrives by email.',
      AppLanguage.ru: 'Чтобы присоединиться, заполните предварительную заявку; её рассмотрит ответственный за спорт. После одобрения подробная форма придёт по почте.'
    },
    'photo_camera': {
      AppLanguage.tr: 'Kameradan çek',
      AppLanguage.en: 'Take a photo',
      AppLanguage.ru: 'Сделать фото'
    },
    'photo_camera_insecure': {
      AppLanguage.tr: 'Kamera yalnızca güvenli (https) bağlantıda kullanılabilir',
      AppLanguage.en: 'The camera only works on a secure (https) connection',
      AppLanguage.ru: 'Камера работает только при защищённом (https) соединении'
    },
    'photo_gallery': {
      AppLanguage.tr: 'Galeriden fotoğraf',
      AppLanguage.en: 'Photo from gallery',
      AppLanguage.ru: 'Фото из галереи'
    },
    'photo_camera_needed': {
      AppLanguage.tr: 'Kamera izni veya cihaz kamerası gerekli. Telefonda dene; tarayıcıda genelde galeri çalışır.',
      AppLanguage.en: 'Camera permission or a device camera is needed. Try on your phone; in a browser the gallery usually works.',
      AppLanguage.ru: 'Нужны разрешение на камеру или сама камера. Попробуйте на телефоне; в браузере обычно работает галерея.'
    },
    'photo_failed': {
      AppLanguage.tr: 'Fotoğraf alınamadı. Lütfen tekrar dene.',
      AppLanguage.en: 'Could not get the photo. Please try again.',
      AppLanguage.ru: 'Не удалось получить фото. Попробуйте ещё раз.'
    },
    'camera_insecure': {
      AppLanguage.tr: 'Tarayıcı, güvenli olmayan bir bağlantıda kameraya izin vermiyor. Şimdilik galeriden fotoğraf seçebilirsin.',
      AppLanguage.en: 'The browser does not allow the camera on an insecure connection. You can pick a photo from the gallery instead.',
      AppLanguage.ru: 'Браузер не разрешает камеру при незащищённом соединении. Выберите фото из галереи.'
    },
    'camera_denied': {
      AppLanguage.tr: 'Kamera izni verilmedi. Tarayıcının adres çubuğundaki kamera simgesinden izin verip tekrar dene.',
      AppLanguage.en: 'Camera permission was not given. Allow it from the camera icon in the address bar and try again.',
      AppLanguage.ru: 'Доступ к камере не разрешён. Разрешите его через значок камеры в адресной строке и попробуйте снова.'
    },
    'camera_not_found': {
      AppLanguage.tr: 'Bu cihazda kamera bulunamadı.',
      AppLanguage.en: 'No camera was found on this device.',
      AppLanguage.ru: 'На этом устройстве не найдена камера.'
    },
    'camera_busy': {
      AppLanguage.tr: 'Kamera başka bir uygulama tarafından kullanılıyor olabilir. Diğer uygulamaları kapatıp tekrar dene.',
      AppLanguage.en: 'Another app may be using the camera. Close other apps and try again.',
      AppLanguage.ru: 'Камера может быть занята другим приложением. Закройте другие приложения и попробуйте снова.'
    },
    'camera_failed': {
      AppLanguage.tr: 'Kamera açılamadı.',
      AppLanguage.en: 'Could not open the camera.',
      AppLanguage.ru: 'Не удалось открыть камеру.'
    },
    'camera_capture': {
      AppLanguage.tr: 'Fotoğrafı çek',
      AppLanguage.en: 'Take the photo',
      AppLanguage.ru: 'Сделать снимок'
    },
    'weather_clear': {
      AppLanguage.tr: 'Açık',
      AppLanguage.en: 'Clear',
      AppLanguage.ru: 'Ясно'
    },
    'weather_partly_cloudy': {
      AppLanguage.tr: 'Parçalı bulutlu',
      AppLanguage.en: 'Partly cloudy',
      AppLanguage.ru: 'Переменная облачность'
    },
    'weather_cloudy': {
      AppLanguage.tr: 'Bulutlu',
      AppLanguage.en: 'Cloudy',
      AppLanguage.ru: 'Облачно'
    },
    'weather_fog': {
      AppLanguage.tr: 'Sisli',
      AppLanguage.en: 'Foggy',
      AppLanguage.ru: 'Туман'
    },
    'weather_drizzle': {
      AppLanguage.tr: 'Çiseleyen yağmur',
      AppLanguage.en: 'Drizzle',
      AppLanguage.ru: 'Морось'
    },
    'weather_rain': {
      AppLanguage.tr: 'Yağmurlu',
      AppLanguage.en: 'Rainy',
      AppLanguage.ru: 'Дождь'
    },
    'weather_snow': {
      AppLanguage.tr: 'Karlı',
      AppLanguage.en: 'Snowy',
      AppLanguage.ru: 'Снег'
    },
    'weather_showers': {
      AppLanguage.tr: 'Sağanak yağış',
      AppLanguage.en: 'Showers',
      AppLanguage.ru: 'Ливень'
    },
    'weather_snow_showers': {
      AppLanguage.tr: 'Kar sağanağı',
      AppLanguage.en: 'Snow showers',
      AppLanguage.ru: 'Снегопад'
    },
    'weather_storm': {
      AppLanguage.tr: 'Gök gürültülü fırtına',
      AppLanguage.en: 'Thunderstorm',
      AppLanguage.ru: 'Гроза'
    },
    'weather_place': {
      AppLanguage.tr: 'Girne',
      AppLanguage.en: 'Kyrenia',
      AppLanguage.ru: 'Кирения'
    },
    'email_status_sent': {
      AppLanguage.tr: 'E-posta gönderildi',
      AppLanguage.en: 'Email sent',
      AppLanguage.ru: 'Письмо отправлено'
    },
    'email_status_failed': {
      AppLanguage.tr: 'E-posta gönderilemedi',
      AppLanguage.en: 'Email could not be sent',
      AppLanguage.ru: 'Не удалось отправить письмо'
    },
    'email_status_none': {
      AppLanguage.tr: 'E-posta kaydı yok',
      AppLanguage.en: 'No email record',
      AppLanguage.ru: 'Нет записи о письме'
    },
    'mod_title_suspended': {
      AppLanguage.tr: 'Hesabın askıya alındı',
      AppLanguage.en: 'Your account is suspended',
      AppLanguage.ru: 'Ваша учётная запись приостановлена'
    },
    'mod_title_held': {
      AppLanguage.tr: 'İncelemeye alındı',
      AppLanguage.en: 'Sent for review',
      AppLanguage.ru: 'Отправлено на проверку'
    },
    'mod_title_blocked': {
      AppLanguage.tr: 'Bu içerik paylaşılamadı',
      AppLanguage.en: 'This content could not be shared',
      AppLanguage.ru: 'Этот контент нельзя опубликовать'
    },
    'mod_image_rules': {
      AppLanguage.tr: 'Çıplaklık, cinsel içerik, şiddet, kan, nefret söylemi ve taciz içeren görseller ARUVERSE’te paylaşılamaz. Paylaşmadan önce içeriğini kontrol et.',
      AppLanguage.en: 'Images with nudity, sexual content, violence, gore, hate speech or harassment cannot be shared on ARUVERSE. Check your content before sharing.',
      AppLanguage.ru: 'Изображения с наготой, сексуальным контентом, насилием, кровью, языком вражды или травлей нельзя публиковать в ARUVERSE. Проверьте контент перед публикацией.'
    },
    'map_route_note': {
      AppLanguage.tr: 'Harita rotası doğrulanmış bina girişine gider. 360° düğmesi seçtiğiniz oda veya hizmet noktasını açar.',
      AppLanguage.en: 'The map route goes to the verified building entrance. The 360° button opens the room or service point you chose.',
      AppLanguage.ru: 'Маршрут ведёт к проверенному входу в здание. Кнопка 360° открывает выбранную аудиторию или пункт обслуживания.'
    },
    'food_no_menu_today': {
      AppLanguage.tr: 'Bugün için menü henüz girilmedi.',
      AppLanguage.en: 'No menu has been added for today yet.',
      AppLanguage.ru: 'Меню на сегодня пока не добавлено.'
    },
    'density_unknown': {
      AppLanguage.tr: 'Bilinmiyor',
      AppLanguage.en: 'Unknown',
      AppLanguage.ru: 'Неизвестно'
    },
    'place_active_count': {
      AppLanguage.tr: '{count} aktif',
      AppLanguage.en: '{count} active',
      AppLanguage.ru: 'Активных: {count}'
    },
    'place_photos_count': {
      AppLanguage.tr: '{count} foto',
      AppLanguage.en: '{count} photos',
      AppLanguage.ru: 'Фото: {count}'
    },
    'place_no_photos': {
      AppLanguage.tr: 'Foto yok',
      AppLanguage.en: 'No photos',
      AppLanguage.ru: 'Нет фото'
    },
    'place_checkins_count': {
      AppLanguage.tr: '{count} check-in',
      AppLanguage.en: '{count} check-ins',
      AppLanguage.ru: 'Отметок: {count}'
    },
    'chat_story_reply_in': {
      AppLanguage.tr: 'Hikâyene yanıt verdi',
      AppLanguage.en: 'Replied to your story',
      AppLanguage.ru: 'Ответ на вашу историю'
    },
    'chat_story_reply_out': {
      AppLanguage.tr: 'Hikâyesine yanıt verdin',
      AppLanguage.en: 'You replied to their story',
      AppLanguage.ru: 'Вы ответили на историю'
    },
    'chat_story_expired': {
      AppLanguage.tr: 'Hikâye artık mevcut değil',
      AppLanguage.en: 'Story no longer available',
      AppLanguage.ru: 'История больше недоступна'
    },
    'story_reply_hint': {
      AppLanguage.tr: 'Mesaj gönder',
      AppLanguage.en: 'Send message',
      AppLanguage.ru: 'Отправить сообщение'
    },
    'story_reply_sent': {
      AppLanguage.tr: 'Gönderildi',
      AppLanguage.en: 'Sent',
      AppLanguage.ru: 'Отправлено'
    },
    'story_reply_failed': {
      AppLanguage.tr: 'Gönderilemedi. Lütfen tekrar dene.',
      AppLanguage.en: 'Could not send. Please try again.',
      AppLanguage.ru: 'Не удалось отправить. Попробуйте ещё раз.'
    },
    'story_react': {
      AppLanguage.tr: 'Tepki gönder',
      AppLanguage.en: 'Send a reaction',
      AppLanguage.ru: 'Отправить реакцию'
    },
    'story_more': {
      AppLanguage.tr: 'Daha fazla',
      AppLanguage.en: 'More',
      AppLanguage.ru: 'Ещё'
    },
    'story_report': {
      AppLanguage.tr: 'Hikâyeyi şikâyet et',
      AppLanguage.en: 'Report story',
      AppLanguage.ru: 'Пожаловаться на историю'
    },
    // Place categories (normalizeCategory), shown in the student's language.
    'place_cat_entrance': {
      AppLanguage.tr: 'Giriş',
      AppLanguage.en: 'Entrance',
      AppLanguage.ru: 'Вход'
    },
    'place_cat_workshop': {
      AppLanguage.tr: 'Atölye',
      AppLanguage.en: 'Workshop',
      AppLanguage.ru: 'Мастерская'
    },
    'place_cat_gallery': {
      AppLanguage.tr: 'Galeri',
      AppLanguage.en: 'Gallery',
      AppLanguage.ru: 'Галерея'
    },
    'place_cat_library': {
      AppLanguage.tr: 'Kütüphane',
      AppLanguage.en: 'Library',
      AppLanguage.ru: 'Библиотека'
    },
    'place_cat_social': {
      AppLanguage.tr: 'Sosyal Alan',
      AppLanguage.en: 'Social space',
      AppLanguage.ru: 'Общая зона'
    },
    'place_cat_accommodation': {
      AppLanguage.tr: 'Konaklama',
      AppLanguage.en: 'Accommodation',
      AppLanguage.ru: 'Проживание'
    },
    'place_cat_admin': {
      AppLanguage.tr: 'İdari',
      AppLanguage.en: 'Administrative',
      AppLanguage.ru: 'Администрация'
    },
    'place_cat_academic': {
      AppLanguage.tr: 'Akademik',
      AppLanguage.en: 'Academic',
      AppLanguage.ru: 'Учебный корпус'
    },
    'place_cat_studio': {
      AppLanguage.tr: 'Stüdyo',
      AppLanguage.en: 'Studio',
      AppLanguage.ru: 'Студия'
    },
    'place_cat_stage': {
      AppLanguage.tr: 'Sahne',
      AppLanguage.en: 'Stage',
      AppLanguage.ru: 'Сцена'
    },
    'place_cat_campus': {
      AppLanguage.tr: 'Kampüs',
      AppLanguage.en: 'Campus',
      AppLanguage.ru: 'Кампус'
    },
    'home_campus_pulse': {
      AppLanguage.tr: 'Kampüs Nabzı',
      AppLanguage.en: 'Campus Pulse',
      AppLanguage.ru: 'Пульс кампуса'
    },
    'home_open_map': {
      AppLanguage.tr: 'Haritayı Aç',
      AppLanguage.en: 'Open Map',
      AppLanguage.ru: 'Открыть карту'
    },
    'home_today_events': {
      AppLanguage.tr: 'Yaklaşan Etkinlikler',
      AppLanguage.en: 'Upcoming Events',
      AppLanguage.ru: 'Ближайшие события'
    },
    'home_all': {
      AppLanguage.tr: 'Tümü',
      AppLanguage.en: 'All',
      AppLanguage.ru: 'Все'
    },
    'home_no_events': {
      AppLanguage.tr: 'Yaklaşan etkinlik yok',
      AppLanguage.en: 'No upcoming events',
      AppLanguage.ru: 'Нет ближайших событий'
    },
    'home_recommend_unvisited': {
      AppLanguage.tr: 'Henüz Gitmediğin Yer',
      AppLanguage.en: 'A Place You Have Not Visited',
      AppLanguage.ru: 'Место, где вы ещё не были'
    },
    'home_recommend_unvisited_empty': {
      AppLanguage.tr: 'Yeni yerleri Keşfet bölümünden incele',
      AppLanguage.en: 'Browse more places in Explore',
      AppLanguage.ru: 'Найдите новые места в разделе «Обзор»'
    },
    'home_for_you': {
      AppLanguage.tr: 'Senin İçin Önerilenler',
      AppLanguage.en: 'Recommended for You',
      AppLanguage.ru: 'Рекомендуем для вас'
    },
    'home_score': {
      AppLanguage.tr: 'Aktivite',
      AppLanguage.en: 'Activity',
      AppLanguage.ru: 'Активность'
    },
    'home_go_there': {
      AppLanguage.tr: 'Oraya Git',
      AppLanguage.en: 'Go There',
      AppLanguage.ru: 'Перейти'
    },
    'home_search_hint': {
      AppLanguage.tr: 'Yer veya etkinlik ara',
      AppLanguage.en: 'Search places or events',
      AppLanguage.ru: 'Поиск мест и событий'
    },

    // Discover / Help
    'discover_creative': {
      AppLanguage.tr: 'Etkinlikler',
      AppLanguage.en: 'Events',
      AppLanguage.ru: 'События'
    },
    'discover_bandabuliya': {
      AppLanguage.tr: 'Bandabuliya Programı',
      AppLanguage.en: 'Bandabuliya Program',
      AppLanguage.ru: 'Программа Bandabuliya'
    },
    'discover_clubs': {
      AppLanguage.tr: 'Kulüpler',
      AppLanguage.en: 'Clubs',
      AppLanguage.ru: 'Клубы'
    },
    'discover_sports': {
      AppLanguage.tr: 'Spor',
      AppLanguage.en: 'Sports',
      AppLanguage.ru: 'Спорт'
    },
    'discover_places': {
      AppLanguage.tr: 'Yerler',
      AppLanguage.en: 'Places',
      AppLanguage.ru: 'Места'
    },
    'discover_services': {
      AppLanguage.tr: 'Kampüs Hizmetleri',
      AppLanguage.en: 'Campus Services',
      AppLanguage.ru: 'Услуги кампуса'
    },
    'discover_career': {
      AppLanguage.tr: 'Kariyer',
      AppLanguage.en: 'Career',
      AppLanguage.ru: 'Карьера'
    },
    'discover_food': {
      AppLanguage.tr: 'Yemek',
      AppLanguage.en: 'Food',
      AppLanguage.ru: 'Еда'
    },
    'discover_calendar': {
      AppLanguage.tr: 'Takvim',
      AppLanguage.en: 'Calendar',
      AppLanguage.ru: 'Календарь'
    },
    'discover_communities': {
      AppLanguage.tr: 'Topluluklar',
      AppLanguage.en: 'Communities',
      AppLanguage.ru: 'Сообщества'
    },
    'explore_hub_upcoming': {
      AppLanguage.tr: 'Yaklaşan',
      AppLanguage.en: 'Upcoming',
      AppLanguage.ru: 'Скоро'
    },
    'explore_hub_upcoming_empty': {
      AppLanguage.tr: 'Yaklaşan randevu, başvuru veya etkinlik yok',
      AppLanguage.en: 'No upcoming appointments, applications, or events',
      AppLanguage.ru: 'Нет ближайших встреч, заявок или событий'
    },
    'explore_hub_see_calendar': {
      AppLanguage.tr: 'Takvimi aç',
      AppLanguage.en: 'Open calendar',
      AppLanguage.ru: 'Открыть календарь'
    },
    'explore_cal_filter_all': {
      AppLanguage.tr: 'Hepsi',
      AppLanguage.en: 'All',
      AppLanguage.ru: 'Все'
    },
    'explore_cal_filter_appointment': {
      AppLanguage.tr: 'Randevu',
      AppLanguage.en: 'Appointments',
      AppLanguage.ru: 'Встречи'
    },
    'explore_cal_filter_application': {
      AppLanguage.tr: 'Başvuru',
      AppLanguage.en: 'Applications',
      AppLanguage.ru: 'Заявки'
    },
    'explore_cal_filter_event': {
      AppLanguage.tr: 'Etkinlik',
      AppLanguage.en: 'Events',
      AppLanguage.ru: 'События'
    },
    'explore_cal_empty_day': {
      AppLanguage.tr: 'Bu günde kayıt yok',
      AppLanguage.en: 'Nothing on this day',
      AppLanguage.ru: 'В этот день записей нет'
    },
    'explore_cal_empty': {
      AppLanguage.tr: 'Yaklaşan randevu, başvuru veya etkinlik yok',
      AppLanguage.en: 'No upcoming appointments, applications, or events',
      AppLanguage.ru: 'Нет ближайших встреч, заявок или событий'
    },
    'explore_cal_selected': {
      AppLanguage.tr: 'Seçili gün',
      AppLanguage.en: 'Selected day',
      AppLanguage.ru: 'Выбранный день'
    },
    'explore_events_search': {
      AppLanguage.tr: 'Etkinlik ara',
      AppLanguage.en: 'Search events',
      AppLanguage.ru: 'Поиск событий'
    },
    'explore_events_filter': {
      AppLanguage.tr: 'Filtrele',
      AppLanguage.en: 'Filter',
      AppLanguage.ru: 'Фильтр'
    },
    'explore_events_empty': {
      AppLanguage.tr: 'Etkinlik bulunamadı',
      AppLanguage.en: 'No events found',
      AppLanguage.ru: 'События не найдены'
    },
    'explore_sports_search': {
      AppLanguage.tr: 'Spor ara',
      AppLanguage.en: 'Search sports',
      AppLanguage.ru: 'Поиск спорта'
    },
    'explore_sports_filter': {
      AppLanguage.tr: 'Filtrele',
      AppLanguage.en: 'Filter',
      AppLanguage.ru: 'Фильтр'
    },
    'explore_sports_empty': {
      AppLanguage.tr: 'Spor bulunamadı',
      AppLanguage.en: 'No sports found',
      AppLanguage.ru: 'Спорт не найден'
    },
    'explore_sports_join': {
      AppLanguage.tr: 'Katıl',
      AppLanguage.en: 'Join',
      AppLanguage.ru: 'Участвовать'
    },
    'explore_clubs_search': {
      AppLanguage.tr: 'Kulüp ara',
      AppLanguage.en: 'Search clubs',
      AppLanguage.ru: 'Поиск клубов'
    },
    'explore_clubs_filter': {
      AppLanguage.tr: 'Filtrele',
      AppLanguage.en: 'Filter',
      AppLanguage.ru: 'Фильтр'
    },
    'explore_clubs_empty': {
      AppLanguage.tr: 'Kulüp bulunamadı',
      AppLanguage.en: 'No clubs found',
      AppLanguage.ru: 'Клубы не найдены'
    },
    'explore_places_search': {
      AppLanguage.tr: 'Yer ara',
      AppLanguage.en: 'Search places',
      AppLanguage.ru: 'Поиск мест'
    },
    'explore_places_filter': {
      AppLanguage.tr: 'Filtrele',
      AppLanguage.en: 'Filter',
      AppLanguage.ru: 'Фильтр'
    },
    'explore_places_empty': {
      AppLanguage.tr: 'Yer bulunamadı',
      AppLanguage.en: 'No places found',
      AppLanguage.ru: 'Места не найдены'
    },
    'explore_cat_calendar_sub': {
      AppLanguage.tr: 'Randevu, başvuru, etkinlik',
      AppLanguage.en: 'Appointments, applications, events',
      AppLanguage.ru: 'Встречи, заявки, события'
    },
    'explore_cat_events_sub': {
      AppLanguage.tr: 'Kampüs etkinlikleri',
      AppLanguage.en: 'Campus events',
      AppLanguage.ru: 'События кампуса'
    },
    'explore_cat_sports_sub': {
      AppLanguage.tr: 'Takımlar ve tesisler',
      AppLanguage.en: 'Teams and facilities',
      AppLanguage.ru: 'Команды и объекты'
    },
    'explore_cat_clubs_sub': {
      AppLanguage.tr: 'Öğrenci kulüpleri',
      AppLanguage.en: 'Student clubs',
      AppLanguage.ru: 'Студенческие клубы'
    },
    'explore_cat_food_sub': {
      AppLanguage.tr: 'Menü ve saatler',
      AppLanguage.en: 'Menus and hours',
      AppLanguage.ru: 'Меню и часы'
    },
    'explore_cat_places_sub': {
      AppLanguage.tr: 'Kampüs noktaları',
      AppLanguage.en: 'Campus spots',
      AppLanguage.ru: 'Точки кампуса'
    },
    'explore_map_banner_kicker': {
      AppLanguage.tr: 'KAMPÜS REHBERİ',
      AppLanguage.en: 'CAMPUS GUIDE',
      AppLanguage.ru: 'ГИД ПО КАМПУСУ'
    },
    'explore_map_banner_title': {
      AppLanguage.tr: 'Kampüsü Daha Yakından Keşfet',
      AppLanguage.en: 'Explore the Campus Up Close',
      AppLanguage.ru: 'Изучите кампус подробнее'
    },
    'explore_map_banner_subtitle': {
      AppLanguage.tr: 'Harita ile önemli noktaları ve hizmetleri incele.',
      AppLanguage.en: 'Browse key spots and services on the map.',
      AppLanguage.ru: 'Изучайте важные точки и услуги на карте.'
    },
    'explore_recommend_today_events': {
      AppLanguage.tr: 'Bugünkü Etkinlikler',
      AppLanguage.en: "Today's Events",
      AppLanguage.ru: 'События сегодня'
    },
    'explore_recommend_today_events_suffix': {
      AppLanguage.tr: 'etkinlik bugün',
      AppLanguage.en: 'events today',
      AppLanguage.ru: 'событий сегодня'
    },
    'explore_recommend_today_events_empty': {
      AppLanguage.tr: 'Bugün planlanan etkinlik yok',
      AppLanguage.en: 'No events planned today',
      AppLanguage.ru: 'На сегодня событий нет'
    },
    'explore_recommend_popular_places': {
      AppLanguage.tr: 'En Popüler Yerler',
      AppLanguage.en: 'Most Popular Places',
      AppLanguage.ru: 'Самые популярные места'
    },
    'explore_recommend_popular_suffix': {
      AppLanguage.tr: 'kişi check-in yaptı',
      AppLanguage.en: 'recent check-ins',
      AppLanguage.ru: 'отметок'
    },
    'explore_recommend_popular_places_empty': {
      AppLanguage.tr: 'Henüz check-in yok — ilk sen ol',
      AppLanguage.en: 'No check-ins yet — be the first',
      AppLanguage.ru: 'Пока нет отметок — будьте первым'
    },
    'explore_search_hint': {
      AppLanguage.tr: 'Yer, etkinlik, kulüp veya spor ara…',
      AppLanguage.en: 'Search places, events, clubs or sports…',
      AppLanguage.ru: 'Поиск мест, событий, клубов или спорта…'
    },
    'catalog_filter_all': {
      AppLanguage.tr: 'Tümü',
      AppLanguage.en: 'All',
      AppLanguage.ru: 'Все'
    },
    'profile_gallery': {
      AppLanguage.tr: 'Galerim',
      AppLanguage.en: 'My Gallery',
      AppLanguage.ru: 'Моя галерея'
    },
    'profile_gallery_empty': {
      AppLanguage.tr: 'Henüz fotoğraf yok. İlk anını yükle.',
      AppLanguage.en: 'No photos yet. Upload your first memory.',
      AppLanguage.ru: 'Пока нет фото. Загрузите первое.'
    },
    'profile_gallery_add': {
      AppLanguage.tr: 'Fotoğraf ekle',
      AppLanguage.en: 'Add photo',
      AppLanguage.ru: 'Добавить фото'
    },
    'achievements_title': {
      AppLanguage.tr: 'Başarımlar',
      AppLanguage.en: 'Achievements',
      AppLanguage.ru: 'Достижения'
    },
    'achievements_locked': {
      AppLanguage.tr: 'Kilitli',
      AppLanguage.en: 'Locked',
      AppLanguage.ru: 'Закрыто'
    },
    'career_opportunities': {
      AppLanguage.tr: 'Fırsatlar',
      AppLanguage.en: 'Opportunities',
      AppLanguage.ru: 'Возможности'
    },
    'career_profile': {
      AppLanguage.tr: 'Kariyer Profilim',
      AppLanguage.en: 'My Career Profile',
      AppLanguage.ru: 'Мой карьерный профиль'
    },
    'career_empty_ops': {
      AppLanguage.tr: 'Şu an yayınlanmış fırsat yok.',
      AppLanguage.en: 'No published opportunities right now.',
      AppLanguage.ru: 'Пока нет опубликованных возможностей.'
    },
    'help_title': {
      AppLanguage.tr: 'Yardım',
      AppLanguage.en: 'Help',
      AppLanguage.ru: 'Помощь'
    },

    // Explore
    'explore_title': {
      AppLanguage.tr: 'Kampüsü Keşfet',
      AppLanguage.en: 'Explore Campus',
      AppLanguage.ru: 'Исследуй кампус'
    },
    'explore_places_suffix': {
      AppLanguage.tr: 'yer',
      AppLanguage.en: 'places',
      AppLanguage.ru: 'мест'
    },
    'explore_busiest': {
      AppLanguage.tr: 'Şu an en yoğun',
      AppLanguage.en: 'Busiest right now',
      AppLanguage.ru: 'Сейчас многолюдно'
    },
    'explore_campuses': {
      AppLanguage.tr: 'Kampüsler',
      AppLanguage.en: 'Campuses',
      AppLanguage.ru: 'Кампусы'
    },
    'explore_load_more': {
      AppLanguage.tr: 'Daha fazla göster',
      AppLanguage.en: 'Show more',
      AppLanguage.ru: 'Показать ещё'
    },
    'explore_all_listed': {
      AppLanguage.tr: 'Tüm',
      AppLanguage.en: 'All',
      AppLanguage.ru: 'Все'
    },
    'explore_listed_suffix': {
      AppLanguage.tr: 'yer listelendi',
      AppLanguage.en: 'places listed',
      AppLanguage.ru: 'мест показано'
    },
    'explore_empty_category': {
      AppLanguage.tr: 'Bu kategoride yer yok',
      AppLanguage.en: 'No places in this category',
      AppLanguage.ru: 'В этой категории нет мест'
    },
    'explore_tour': {
      AppLanguage.tr: '360° Tur',
      AppLanguage.en: '360° Tour',
      AppLanguage.ru: '360° тур'
    },
    'explore_points_suffix': {
      AppLanguage.tr: 'nokta',
      AppLanguage.en: 'points',
      AppLanguage.ru: 'точек'
    },
    'action_clear': {
      AppLanguage.tr: 'Temizle',
      AppLanguage.en: 'Clear',
      AppLanguage.ru: 'Очистить'
    },
    'popular_places_title': {
      AppLanguage.tr: 'En Popüler Yerler',
      AppLanguage.en: 'Most Popular Places',
      AppLanguage.ru: 'Самые популярные места'
    },
    'popular_places_subtitle': {
      AppLanguage.tr: 'Tüm zamanlarda en çok check-in yapılan yerler',
      AppLanguage.en: 'Most checked-in places of all time',
      AppLanguage.ru: 'Места с наибольшим числом отметок за всё время'
    },
    'popular_places_search_hint': {
      AppLanguage.tr: 'Yer veya kategori ara',
      AppLanguage.en: 'Search a place or category',
      AppLanguage.ru: 'Поиск места или категории'
    },
    'popular_places_filter': {
      AppLanguage.tr: 'Kategori filtresi',
      AppLanguage.en: 'Category filter',
      AppLanguage.ru: 'Фильтр по категории'
    },
    'popular_places_empty': {
      AppLanguage.tr:
          'Henüz check-in yok. Bir yere gidip check-in yapan ilk kişi sen ol.',
      AppLanguage.en: 'No check-ins yet. Be the first to check in somewhere.',
      AppLanguage.ru: 'Отметок пока нет. Станьте первым, кто отметится.'
    },
    'popular_places_item': {
      AppLanguage.tr: 'yer',
      AppLanguage.en: 'place',
      AppLanguage.ru: 'место'
    },
    'popular_places_checkin': {
      AppLanguage.tr: 'check-in',
      AppLanguage.en: 'check-in',
      AppLanguage.ru: 'отметка'
    },
    'pagination_previous': {
      AppLanguage.tr: 'Önceki sayfa',
      AppLanguage.en: 'Previous page',
      AppLanguage.ru: 'Предыдущая страница'
    },
    'pagination_next': {
      AppLanguage.tr: 'Sonraki sayfa',
      AppLanguage.en: 'Next page',
      AppLanguage.ru: 'Следующая страница'
    },
    'sp_archives_tab': {
      AppLanguage.tr: 'Arşiv',
      AppLanguage.en: 'Archived',
      AppLanguage.ru: 'Архив'
    },
    'sp_saved_tab': {
      AppLanguage.tr: 'Kaydedilenler',
      AppLanguage.en: 'Saved',
      AppLanguage.ru: 'Сохранённые'
    },
    'sp_locations_tab': {
      AppLanguage.tr: 'Konumlar',
      AppLanguage.en: 'Locations',
      AppLanguage.ru: 'Места'
    },
    // Was the tooltip on the profile app bar's gear. That bar is gone and
    // the gear now sits beside the follower counts with its own tooltip
    // (`sp_open_settings`). Kept because the completeness test reads this
    // table and an orphaned row is cheaper than a broken build for anyone
    // still referencing it.
    'sp_profile_options': {
      AppLanguage.tr: 'Ayarlar',
      AppLanguage.en: 'Settings',
      AppLanguage.ru: 'Настройки'
    },
    'mod_state_pending': {
      AppLanguage.tr: 'Kontrol ediliyor',
      AppLanguage.en: 'Being checked',
      AppLanguage.ru: 'Проверяется'
    },
    'mod_state_review': {
      AppLanguage.tr: 'İnceleniyor',
      AppLanguage.en: 'Under review',
      AppLanguage.ru: 'На рассмотрении'
    },
    'mod_state_published': {
      AppLanguage.tr: 'Yayında',
      AppLanguage.en: 'Published',
      AppLanguage.ru: 'Опубликовано'
    },
    'mod_state_blocked': {
      AppLanguage.tr: 'Paylaşılmadı',
      AppLanguage.en: 'Not shared',
      AppLanguage.ru: 'Не опубликовано'
    },
    'mod_state_error': {
      AppLanguage.tr: 'Beklemede',
      AppLanguage.en: 'On hold',
      AppLanguage.ru: 'Ожидает'
    },
    'mod_state_removed': {
      AppLanguage.tr: 'Kaldırıldı',
      AppLanguage.en: 'Removed',
      AppLanguage.ru: 'Удалено'
    },
    'mod_explain_pending': {
      AppLanguage.tr:
          'Gönderin kontrol ediliyor. Bu genellikle birkaç saniye sürer.',
      AppLanguage.en:
          'Your post is being checked. This usually takes a few seconds.',
      AppLanguage.ru:
          'Ваша публикация проверяется. Обычно это занимает несколько секунд.'
    },
    'mod_explain_review': {
      AppLanguage.tr:
          'Gönderin bir ekip üyesi tarafından inceleniyor. Sonuçlandığında haber vereceğiz.',
      AppLanguage.en:
          'A team member is reviewing your post. We will let you know when it is decided.',
      AppLanguage.ru:
          'Вашу публикацию проверяет модератор. Мы сообщим о решении.'
    },
    'mod_explain_published': {
      AppLanguage.tr: 'Gönderin yayında.',
      AppLanguage.en: 'Your post is live.',
      AppLanguage.ru: 'Ваша публикация опубликована.'
    },
    'mod_explain_blocked': {
      AppLanguage.tr:
          'Bu içerik topluluk kurallarına aykırı olduğu için paylaşılmadı. Hatalı olduğunu düşünüyorsan itiraz edebilirsin.',
      AppLanguage.en:
          'This content was not shared because it goes against the community rules. You can appeal if you think this is wrong.',
      AppLanguage.ru:
          'Этот контент не опубликован, так как нарушает правила сообщества. Вы можете подать апелляцию.'
    },
    'mod_explain_error': {
      AppLanguage.tr:
          'Kontrol şu anda tamamlanamadı, bu senin hatan değil. Gönderin güvende ve kontrol tekrar denenecek.',
      AppLanguage.en:
          'The check could not be completed right now — this is not your fault. Your post is safe and the check will be retried.',
      AppLanguage.ru:
          'Проверку сейчас завершить не удалось — это не ваша вина. Публикация сохранена, проверка повторится.'
    },
    'mod_explain_removed': {
      AppLanguage.tr: 'Bu içerik inceleme sonrası kaldırıldı.',
      AppLanguage.en: 'This content was removed after review.',
      AppLanguage.ru: 'Этот контент удалён после проверки.'
    },
    'report_title': {
      AppLanguage.tr: 'Şikâyet et',
      AppLanguage.en: 'Report',
      AppLanguage.ru: 'Пожаловаться'
    },
    'report_description_label': {
      AppLanguage.tr: 'Ek açıklama (isteğe bağlı)',
      AppLanguage.en: 'More detail (optional)',
      AppLanguage.ru: 'Подробнее (необязательно)'
    },
    'report_description_hint': {
      AppLanguage.tr: 'Ne olduğunu kısaca anlatabilirsin.',
      AppLanguage.en: 'You can briefly describe what happened.',
      AppLanguage.ru: 'Кратко опишите, что произошло.'
    },
    'report_sent': {
      AppLanguage.tr: 'Şikâyetin iletildi. Ekibimiz inceleyecek.',
      AppLanguage.en: 'Your report has been sent. Our team will review it.',
      AppLanguage.ru: 'Жалоба отправлена. Мы её рассмотрим.'
    },
    'report_sent_welfare': {
      AppLanguage.tr:
          'Teşekkürler. Bu durumu önemsiyoruz ve en kısa sürede bakacağız. Acil bir tehlike varsa lütfen üniversite danışmanlık merkezine ulaş.',
      AppLanguage.en:
          'Thank you. We take this seriously and will look at it as soon as possible. If someone is in immediate danger, please contact the university counselling service.',
      AppLanguage.ru:
          'Спасибо. Мы отнесёмся к этому серьёзно и рассмотрим как можно скорее. Если есть непосредственная опасность, обратитесь в консультационный центр университета.'
    },
    'report_error_generic': {
      AppLanguage.tr: 'Şikâyet gönderilemedi. Lütfen tekrar dene.',
      AppLanguage.en: 'The report could not be sent. Please try again.',
      AppLanguage.ru: 'Не удалось отправить жалобу. Попробуйте ещё раз.'
    },
    'report_error_description_blocked': {
      AppLanguage.tr:
          'Açıklaman topluluk kurallarına aykırı. Lütfen düzenleyip tekrar gönder.',
      AppLanguage.en:
          'Your description goes against the community rules. Please edit it and send again.',
      AppLanguage.ru:
          'Ваше описание нарушает правила сообщества. Измените его и отправьте снова.'
    },
    'report_error_rate_limited': {
      AppLanguage.tr:
          'Çok fazla şikâyet gönderdin. Lütfen biraz sonra tekrar dene.',
      AppLanguage.en: 'You have sent too many reports. Please try again later.',
      AppLanguage.ru: 'Вы отправили слишком много жалоб. Попробуйте позже.'
    },
    'report_reason_harassment': {
      AppLanguage.tr: 'Taciz',
      AppLanguage.en: 'Harassment',
      AppLanguage.ru: 'Домогательства'
    },
    'report_reason_harassment_hint': {
      AppLanguage.tr: 'Birine sürekli rahatsızlık veriyor',
      AppLanguage.en: 'Repeatedly bothering someone',
      AppLanguage.ru: 'Постоянно беспокоит кого-то'
    },
    'report_reason_bullying': {
      AppLanguage.tr: 'Zorbalık',
      AppLanguage.en: 'Bullying',
      AppLanguage.ru: 'Травля'
    },
    'report_reason_bullying_hint': {
      AppLanguage.tr: 'Birini hedef alıp küçük düşürüyor',
      AppLanguage.en: 'Targeting and humiliating someone',
      AppLanguage.ru: 'Преследует и унижает кого-то'
    },
    'report_reason_hate': {
      AppLanguage.tr: 'Nefret söylemi',
      AppLanguage.en: 'Hate speech',
      AppLanguage.ru: 'Разжигание ненависти'
    },
    'report_reason_hate_hint': {
      AppLanguage.tr: 'Irk, din, cinsiyet veya kimlik üzerinden saldırı',
      AppLanguage.en: 'Attacks based on race, religion, gender or identity',
      AppLanguage.ru: 'Нападки по признаку расы, религии, пола или идентичности'
    },
    'report_reason_threat': {
      AppLanguage.tr: 'Tehdit',
      AppLanguage.en: 'Threat',
      AppLanguage.ru: 'Угроза'
    },
    'report_reason_threat_hint': {
      AppLanguage.tr: 'Birine zarar vermekle tehdit ediyor',
      AppLanguage.en: 'Threatening to harm someone',
      AppLanguage.ru: 'Угрожает причинить вред'
    },
    'report_reason_sexual_content': {
      AppLanguage.tr: 'Cinsel içerik',
      AppLanguage.en: 'Sexual content',
      AppLanguage.ru: 'Сексуальный контент'
    },
    'report_reason_sexual_content_hint': {
      AppLanguage.tr: 'Müstehcen görsel veya metin',
      AppLanguage.en: 'Explicit images or text',
      AppLanguage.ru: 'Откровенные изображения или текст'
    },
    'report_reason_violence': {
      AppLanguage.tr: 'Şiddet',
      AppLanguage.en: 'Violence',
      AppLanguage.ru: 'Насилие'
    },
    'report_reason_violence_hint': {
      AppLanguage.tr: 'Şiddet içeren veya şiddeti öven içerik',
      AppLanguage.en: 'Violent content, or content praising violence',
      AppLanguage.ru: 'Насильственный контент или его восхваление'
    },
    'report_reason_personal_information': {
      AppLanguage.tr: 'Kişisel bilgi',
      AppLanguage.en: 'Personal information',
      AppLanguage.ru: 'Личные данные'
    },
    'report_reason_personal_information_hint': {
      AppLanguage.tr: 'Telefon, adres veya özel bilgi paylaşımı',
      AppLanguage.en: 'Sharing a phone number, address or private detail',
      AppLanguage.ru: 'Публикация телефона, адреса или личных данных'
    },
    'report_reason_impersonation': {
      AppLanguage.tr: 'Sahte hesap',
      AppLanguage.en: 'Impersonation',
      AppLanguage.ru: 'Выдача себя за другого'
    },
    'report_reason_impersonation_hint': {
      AppLanguage.tr: 'Başkasıymış gibi davranıyor',
      AppLanguage.en: 'Pretending to be someone else',
      AppLanguage.ru: 'Выдаёт себя за другого человека'
    },
    'report_reason_scam': {
      AppLanguage.tr: 'Dolandırıcılık',
      AppLanguage.en: 'Scam',
      AppLanguage.ru: 'Мошенничество'
    },
    'report_reason_scam_hint': {
      AppLanguage.tr: 'Para veya şifre istiyor',
      AppLanguage.en: 'Asking for money or a password',
      AppLanguage.ru: 'Просит деньги или пароль'
    },
    'report_reason_spam': {
      AppLanguage.tr: 'Spam',
      AppLanguage.en: 'Spam',
      AppLanguage.ru: 'Спам'
    },
    'report_reason_spam_hint': {
      AppLanguage.tr: 'Tekrar eden veya alakasız içerik',
      AppLanguage.en: 'Repeated or irrelevant content',
      AppLanguage.ru: 'Повторяющийся или нерелевантный контент'
    },
    'report_reason_drugs': {
      AppLanguage.tr: 'Uyuşturucu',
      AppLanguage.en: 'Drugs',
      AppLanguage.ru: 'Наркотики'
    },
    'report_reason_drugs_hint': {
      AppLanguage.tr: 'Satış veya kullanıma teşvik',
      AppLanguage.en: 'Selling or encouraging use',
      AppLanguage.ru: 'Продажа или побуждение к употреблению'
    },
    'report_reason_self_harm': {
      AppLanguage.tr: 'Kendine zarar',
      AppLanguage.en: 'Self-harm',
      AppLanguage.ru: 'Самоповреждение'
    },
    'report_reason_self_harm_hint': {
      AppLanguage.tr: 'Biri için endişeleniyorum',
      AppLanguage.en: 'I am worried about someone',
      AppLanguage.ru: 'Я беспокоюсь о ком-то'
    },
    'report_reason_other': {
      AppLanguage.tr: 'Diğer',
      AppLanguage.en: 'Other',
      AppLanguage.ru: 'Другое'
    },
    'report_reason_other_hint': {
      AppLanguage.tr: 'Yukarıdakilerden hiçbiri',
      AppLanguage.en: 'None of the above',
      AppLanguage.ru: 'Ничего из перечисленного'
    },
    'appeal_title': {
      AppLanguage.tr: 'Karara itiraz et',
      AppLanguage.en: 'Appeal this decision',
      AppLanguage.ru: 'Обжаловать решение'
    },
    'appeal_reason_label': {
      AppLanguage.tr: 'Neden itiraz ediyorsun?',
      AppLanguage.en: 'Why are you appealing?',
      AppLanguage.ru: 'Почему вы обжалуете?'
    },
    'appeal_reason_hint': {
      AppLanguage.tr: 'Kararın neden yanlış olduğunu açıkla.',
      AppLanguage.en: 'Explain why you think the decision was wrong.',
      AppLanguage.ru: 'Объясните, почему решение неверно.'
    },
    'appeal_submit': {
      AppLanguage.tr: 'İtirazı gönder',
      AppLanguage.en: 'Send appeal',
      AppLanguage.ru: 'Отправить'
    },
    'appeal_sent': {
      AppLanguage.tr: 'İtirazın alındı. Bir ekip üyesi inceleyecek.',
      AppLanguage.en:
          'Your appeal has been received. A team member will review it.',
      AppLanguage.ru: 'Ваша апелляция получена. Её рассмотрит сотрудник.'
    },
    'appeal_reason_required': {
      AppLanguage.tr: 'Lütfen bir açıklama yaz.',
      AppLanguage.en: 'Please write an explanation.',
      AppLanguage.ru: 'Пожалуйста, напишите объяснение.'
    },
    'appeal_error_generic': {
      AppLanguage.tr: 'İtiraz gönderilemedi. Lütfen tekrar dene.',
      AppLanguage.en: 'The appeal could not be sent. Please try again.',
      AppLanguage.ru: 'Не удалось отправить апелляцию. Попробуйте ещё раз.'
    },
    'appeal_already_submitted': {
      AppLanguage.tr: 'Bu karar için zaten bir itirazın var.',
      AppLanguage.en: 'You have already appealed this decision.',
      AppLanguage.ru: 'Вы уже обжаловали это решение.'
    },
    'appeals_title': {
      AppLanguage.tr: 'İtirazlarım',
      AppLanguage.en: 'My appeals',
      AppLanguage.ru: 'Мои апелляции'
    },
    'appeals_empty': {
      AppLanguage.tr: 'Henüz bir itirazın yok.',
      AppLanguage.en: 'You have no appeals yet.',
      AppLanguage.ru: 'У вас пока нет апелляций.'
    },
    'appeal_status_open': {
      AppLanguage.tr: 'İnceleniyor',
      AppLanguage.en: 'Under review',
      AppLanguage.ru: 'На рассмотрении'
    },
    'appeal_status_reviewing': {
      AppLanguage.tr: 'İnceleniyor',
      AppLanguage.en: 'Under review',
      AppLanguage.ru: 'На рассмотрении'
    },
    'appeal_status_upheld': {
      AppLanguage.tr: 'Karar korundu',
      AppLanguage.en: 'Decision upheld',
      AppLanguage.ru: 'Решение оставлено в силе'
    },
    'appeal_status_overturned': {
      AppLanguage.tr: 'Karar geri alındı',
      AppLanguage.en: 'Decision reversed',
      AppLanguage.ru: 'Решение отменено'
    },
    'category_all': {
      AppLanguage.tr: 'Tümü',
      AppLanguage.en: 'All',
      AppLanguage.ru: 'Все'
    },

    // Social
    'social_title': {
      AppLanguage.tr: 'Kampüs Akışı',
      AppLanguage.en: 'Campus Feed',
      AppLanguage.ru: 'Лента кампуса'
    },
    'social_tagline': {
      AppLanguage.tr: 'Kampüs anlarını paylaş, birlikte keşfet.',
      AppLanguage.en: 'Share campus moments, explore together.',
      AppLanguage.ru: 'Делись моментами кампуса вместе с другими.'
    },
    'social_share': {
      AppLanguage.tr: 'Paylaş',
      AppLanguage.en: 'Share',
      AppLanguage.ru: 'Опубликовать'
    },
    'social_empty': {
      AppLanguage.tr: 'Henüz paylaşım yok · ilk gönderiyi sen paylaş',
      AppLanguage.en: 'No posts yet · be the first to share',
      AppLanguage.ru: 'Пока нет постов · опубликуй первым'
    },
    'social_load_more': {
      AppLanguage.tr: 'Daha fazla göster',
      AppLanguage.en: 'Show more',
      AppLanguage.ru: 'Показать ещё'
    },
    'social_new_story': {
      AppLanguage.tr: 'Hikaye ekle',
      AppLanguage.en: 'Add story',
      AppLanguage.ru: 'Добавить историю'
    },
    'social_new_post': {
      AppLanguage.tr: 'Yeni gönderi',
      AppLanguage.en: 'New post',
      AppLanguage.ru: 'Новый пост'
    },
    'social_visibility': {
      AppLanguage.tr: 'Kimler görsün?',
      AppLanguage.en: 'Who can see this?',
      AppLanguage.ru: 'Кто увидит?'
    },
    'social_visibility_everyone': {
      AppLanguage.tr: 'Herkes',
      AppLanguage.en: 'Everyone',
      AppLanguage.ru: 'Все'
    },
    'social_visibility_friends': {
      AppLanguage.tr: 'Arkadaşlarım',
      AppLanguage.en: 'Friends',
      AppLanguage.ru: 'Друзья'
    },
    'social_visibility_only_me': {
      AppLanguage.tr: 'Sadece ben',
      AppLanguage.en: 'Only me',
      AppLanguage.ru: 'Только я'
    },
    'social_people_nearby': {
      AppLanguage.tr: 'Yakındaki İnsanlar',
      AppLanguage.en: 'People Nearby',
      AppLanguage.ru: 'Люди рядом'
    },
    'social_report_post': {
      AppLanguage.tr: 'Şikayet Et',
      AppLanguage.en: 'Report',
      AppLanguage.ru: 'Пожаловаться'
    },
    'social_feed_tab': {
      AppLanguage.tr: 'Akış',
      AppLanguage.en: 'Feed',
      AppLanguage.ru: 'Лента'
    },
    'social_messages': {
      AppLanguage.tr: 'Mesajlar',
      AppLanguage.en: 'Messages',
      AppLanguage.ru: 'Сообщения'
    },
    'social_search': {
      AppLanguage.tr: 'Arama',
      AppLanguage.en: 'Search',
      AppLanguage.ru: 'Поиск'
    },
    'social_follow': {
      AppLanguage.tr: 'Takip Et',
      AppLanguage.en: 'Follow',
      AppLanguage.ru: 'Подписаться'
    },
    'social_following': {
      AppLanguage.tr: 'Takipte',
      AppLanguage.en: 'Following',
      AppLanguage.ru: 'Подписан'
    },
    'social_block': {
      AppLanguage.tr: 'Engelle',
      AppLanguage.en: 'Block',
      AppLanguage.ru: 'Заблокировать'
    },

    // Profile
    'profile_my_posts': {
      AppLanguage.tr: 'Gönderilerim',
      AppLanguage.en: 'My Posts',
      AppLanguage.ru: 'Мои публикации'
    },
    'profile_following_count': {
      AppLanguage.tr: 'Takip Ettiklerim',
      AppLanguage.en: 'Following',
      AppLanguage.ru: 'Подписки'
    },
    'profile_activity': {
      AppLanguage.tr: 'Aktivite Geçmişi',
      AppLanguage.en: 'Activity History',
      AppLanguage.ru: 'История активности'
    },
    'profile_activity_empty': {
      AppLanguage.tr:
          'Henüz işlem yok. Check-in yap, etkinliğe katıl, yorum yaz ya da bir gönderiyi beğen — burada görünecek.',
      AppLanguage.en:
          "No activity yet. Check in, join an event, comment, or like a post — it'll show up here.",
      AppLanguage.ru:
          'Пока нет активности. Отметься, присоединись к событию, оставь комментарий или лайк — это появится здесь.'
    },
    'profile_settings': {
      AppLanguage.tr: 'Ayarlar',
      AppLanguage.en: 'Settings',
      AppLanguage.ru: 'Настройки'
    },
    'profile_show_on_campus': {
      AppLanguage.tr: 'Kampüste beni göster',
      AppLanguage.en: 'Show me on campus',
      AppLanguage.ru: 'Показывать меня в кампусе'
    },
    'profile_show_on_campus_sub': {
      AppLanguage.tr: 'Varsayılan kapalı · arkadaş/etkinlik bağlamı için',
      AppLanguage.en: 'Off by default · for friends/event context',
      AppLanguage.ru: 'По умолчанию выкл. · для друзей/событий'
    },
    'profile_personalized': {
      AppLanguage.tr: 'Kişiselleştirilmiş öneriler',
      AppLanguage.en: 'Personalized recommendations',
      AppLanguage.ru: 'Персональные рекомендации'
    },
    'profile_personalized_sub': {
      AppLanguage.tr: 'İlgi alanı ve aktiviteye göre öneri',
      AppLanguage.en: 'Based on your interests and activity',
      AppLanguage.ru: 'На основе интересов и активности'
    },
    'profile_checkin_visibility': {
      AppLanguage.tr: "Check-in'lerimi akışta göster",
      AppLanguage.en: 'Show my check-ins in the feed',
      AppLanguage.ru: 'Показывать мои отметки в ленте'
    },
    'profile_checkin_visibility_sub': {
      AppLanguage.tr:
          'Kapalıysa check-in yine XP kazandırır ama sosyal akışa düşmez',
      AppLanguage.en:
          "When off, check-ins still earn XP but won't post to the feed",
      AppLanguage.ru:
          'Если выключено, отметки всё ещё дают XP, но не публикуются в ленте'
    },
    'profile_language': {
      AppLanguage.tr: 'Dil',
      AppLanguage.en: 'Language',
      AppLanguage.ru: 'Язык'
    },
    'profile_change_photo': {
      AppLanguage.tr: 'Fotoğrafı değiştir',
      AppLanguage.en: 'Change photo',
      AppLanguage.ru: 'Изменить фото'
    },
    'settings_section_info': {
      AppLanguage.tr: 'Kullanıcı Bilgileri',
      AppLanguage.en: 'User Info',
      AppLanguage.ru: 'Данные пользователя'
    },
    'settings_section_activity': {
      AppLanguage.tr: 'Kullanıcı Aktivitesi',
      AppLanguage.en: 'User Activity',
      AppLanguage.ru: 'Активность пользователя'
    },
    'settings_section_system': {
      AppLanguage.tr: 'Sistem Ayarları',
      AppLanguage.en: 'System Settings',
      AppLanguage.ru: 'Системные настройки'
    },

    // Quests / Leaderboard
    'quests_title': {
      AppLanguage.tr: 'Kampüs Sosyal Aktifliği',
      AppLanguage.en: 'Campus Social Activity',
      AppLanguage.ru: 'Социальная активность кампуса'
    },
    'quests_tagline': {
      AppLanguage.tr: 'Keşfet · katıl · check-in yap · XP kazan.',
      AppLanguage.en: 'Explore · join · check in · earn XP.',
      AppLanguage.ru: 'Исследуй · присоединяйся · отмечайся · получай XP.'
    },
    'quests_year_score': {
      AppLanguage.tr: 'YIL AKTİVİTESİ',
      AppLanguage.en: 'YEAR ACTIVITY',
      AppLanguage.ru: 'АКТИВНОСТЬ ГОДА'
    },
    'quests_leaderboard': {
      AppLanguage.tr: 'Liderlik Tablosu',
      AppLanguage.en: 'Leaderboard',
      AppLanguage.ru: 'Таблица лидеров'
    },
    'quests_suggestions': {
      AppLanguage.tr: 'Senin için öneriler',
      AppLanguage.en: 'Suggestions for you',
      AppLanguage.ru: 'Рекомендации для тебя'
    },

    // Place detail
    'place_checkin': {
      AppLanguage.tr: 'Check-in',
      AppLanguage.en: 'Check-in',
      AppLanguage.ru: 'Отметиться'
    },
    'place_checkin_busy': {
      AppLanguage.tr: 'Konum alınıyor…',
      AppLanguage.en: 'Locating…',
      AppLanguage.ru: 'Определяем…'
    },
    'place_navigate': {
      AppLanguage.tr: 'Yol Tarifi',
      AppLanguage.en: 'Navigate',
      AppLanguage.ru: 'Маршрут'
    },
    'place_tour': {
      AppLanguage.tr: '360° Keşfet',
      AppLanguage.en: '360° Explore',
      AppLanguage.ru: '360° тур'
    },
    'place_tour_tap': {
      AppLanguage.tr: '360° turu görüntülemek için dokun',
      AppLanguage.en: 'Tap to open the 360° tour',
      AppLanguage.ru: 'Нажмите, чтобы открыть 360°'
    },
    'place_cover_add': {
      AppLanguage.tr: 'Kapak fotoğrafı ekle',
      AppLanguage.en: 'Add cover photo',
      AppLanguage.ru: 'Добавить обложку'
    },
    'place_cover_change': {
      AppLanguage.tr: 'Kapak fotoğrafını değiştir',
      AppLanguage.en: 'Change cover photo',
      AppLanguage.ru: 'Сменить обложку'
    },
    'place_photos': {
      AppLanguage.tr: 'Fotoğraflar',
      AppLanguage.en: 'Photos',
      AppLanguage.ru: 'Фото'
    },
    'place_reviews': {
      AppLanguage.tr: 'Yorumlar',
      AppLanguage.en: 'Reviews',
      AppLanguage.ru: 'Отзывы'
    },
    'place_recent_checkins': {
      AppLanguage.tr: 'Son check-inler',
      AppLanguage.en: 'Recent check-ins',
      AppLanguage.ru: 'Недавние отметки'
    },
    'place_report': {
      AppLanguage.tr: 'Şikayet Et',
      AppLanguage.en: 'Report',
      AppLanguage.ru: 'Пожаловаться'
    },

    // Settings screen
    'settings_title': {
      AppLanguage.tr: 'Ayarlar',
      AppLanguage.en: 'Settings',
      AppLanguage.ru: 'Настройки'
    },
    'settings_account': {
      AppLanguage.tr: 'Hesap',
      AppLanguage.en: 'Account',
      AppLanguage.ru: 'Аккаунт'
    },
    'settings_forgot_password': {
      AppLanguage.tr: 'Şifremi Unuttum',
      AppLanguage.en: 'Forgot Password',
      AppLanguage.ru: 'Забыли пароль'
    },
    'settings_biometric': {
      AppLanguage.tr: 'Biyometrik Kimlik Doğrulama',
      AppLanguage.en: 'Biometric Authentication',
      AppLanguage.ru: 'Биометрическая аутентификация'
    },

    // Social — feed filters
    'social_filter_for_you': {
      AppLanguage.tr: 'Senin için',
      AppLanguage.en: 'For you',
      AppLanguage.ru: 'Для тебя'
    },
    'social_filter_following': {
      AppLanguage.tr: 'Takip Ettiklerim',
      AppLanguage.en: 'Following',
      AppLanguage.ru: 'Подписки'
    },
    'social_filter_friends': {
      AppLanguage.tr: 'Arkadaşlar',
      AppLanguage.en: 'Friends',
      AppLanguage.ru: 'Друзья'
    },
    'social_pin': {
      AppLanguage.tr: 'Pinle',
      AppLanguage.en: 'Pin',
      AppLanguage.ru: 'Закрепить'
    },
    'social_unpin': {
      AppLanguage.tr: 'Sabitlemeyi Kaldır',
      AppLanguage.en: 'Unpin',
      AppLanguage.ru: 'Открепить'
    },
    'profile_private': {
      AppLanguage.tr: 'Hesabımı gizle',
      AppLanguage.en: 'Hide my account',
      AppLanguage.ru: 'Скрыть аккаунт'
    },
    'profile_private_sub': {
      AppLanguage.tr:
          'Açıksa takip etmeyenler gönderilerini ve profil içeriğini göremez',
      AppLanguage.en:
          'When on, people who do not follow you cannot see your posts or profile content',
      AppLanguage.ru: 'Если включено, неподписанные не видят ваши публикации'
    },
    'social_filter_official': {
      AppLanguage.tr: 'Resmi',
      AppLanguage.en: 'Official',
      AppLanguage.ru: 'Официальные'
    },
    'social_filter_campus': {
      AppLanguage.tr: 'Kampüs',
      AppLanguage.en: 'Campus',
      AppLanguage.ru: 'Кампус'
    },
    'social_filter_courses': {
      AppLanguage.tr: 'Dersler',
      AppLanguage.en: 'Courses',
      AppLanguage.ru: 'Курсы'
    },
    'social_filter_events': {
      AppLanguage.tr: 'Etkinlikler',
      AppLanguage.en: 'Events',
      AppLanguage.ru: 'События'
    },

    // Post types
    'post_type_normal': {
      AppLanguage.tr: 'Paylaşım',
      AppLanguage.en: 'Post',
      AppLanguage.ru: 'Публикация'
    },
    'post_type_ders': {
      AppLanguage.tr: 'Ders',
      AppLanguage.en: 'Course',
      AppLanguage.ru: 'Курс'
    },
    'post_type_proje': {
      AppLanguage.tr: 'Proje',
      AppLanguage.en: 'Project',
      AppLanguage.ru: 'Проект'
    },
    'post_type_basari': {
      AppLanguage.tr: 'Başarı',
      AppLanguage.en: 'Achievement',
      AppLanguage.ru: 'Достижение'
    },
    'post_type_etkinlik': {
      AppLanguage.tr: 'Etkinlik',
      AppLanguage.en: 'Event',
      AppLanguage.ru: 'Событие'
    },

    // Social — misc (stories, comments, report flow)
    'social_notifications': {
      AppLanguage.tr: 'Bildirimler',
      AppLanguage.en: 'Notifications',
      AppLanguage.ru: 'Уведомления'
    },
    'social_add_photo': {
      AppLanguage.tr: 'Fotoğraf ekle',
      AppLanguage.en: 'Add photo',
      AppLanguage.ru: 'Добавить фото'
    },
    'social_or_write_text': {
      AppLanguage.tr: 'veya metin yaz...',
      AppLanguage.en: 'or write text...',
      AppLanguage.ru: 'или напиши текст...'
    },
    'social_write_comment': {
      AppLanguage.tr: 'Yorum yaz...',
      AppLanguage.en: 'Write a comment...',
      AppLanguage.ru: 'Написать комментарий...'
    },
    'social_comments_label': {
      AppLanguage.tr: 'Yorumlar',
      AppLanguage.en: 'Comments',
      AppLanguage.ru: 'Комментарии'
    },
    'social_no_comments_yet': {
      AppLanguage.tr: 'Henüz yorum yok · ilk yorumu sen yaz.',
      AppLanguage.en: 'No comments yet · be the first to comment.',
      AppLanguage.ru: 'Комментариев пока нет · будь первым.'
    },
    'social_empty_category': {
      AppLanguage.tr: 'Bu kategoride henüz içerik yok',
      AppLanguage.en: 'No content in this category yet',
      AppLanguage.ru: 'В этой категории пока нет контента'
    },
    'social_report_reason_spam': {
      AppLanguage.tr: 'Spam',
      AppLanguage.en: 'Spam',
      AppLanguage.ru: 'Спам'
    },
    'social_report_reason_inappropriate': {
      AppLanguage.tr: 'Uygunsuz içerik',
      AppLanguage.en: 'Inappropriate content',
      AppLanguage.ru: 'Неприемлемый контент'
    },
    'social_report_reason_harassment': {
      AppLanguage.tr: 'Taciz',
      AppLanguage.en: 'Harassment',
      AppLanguage.ru: 'Домогательство'
    },
    'social_report_reason_other': {
      AppLanguage.tr: 'Diğer',
      AppLanguage.en: 'Other',
      AppLanguage.ru: 'Другое'
    },
    'social_report_post_title': {
      AppLanguage.tr: 'Gönderiyi şikayet et',
      AppLanguage.en: 'Report post',
      AppLanguage.ru: 'Пожаловаться на пост'
    },
    'social_cancel': {
      AppLanguage.tr: 'Vazgeç',
      AppLanguage.en: 'Cancel',
      AppLanguage.ru: 'Отмена'
    },
    'social_send': {
      AppLanguage.tr: 'Gönder',
      AppLanguage.en: 'Send',
      AppLanguage.ru: 'Отправить'
    },
    'social_report_sent': {
      AppLanguage.tr: 'Şikayetin alındı, kampüs ekibine iletilecek.',
      AppLanguage.en:
          'Your report was received and will be sent to the campus team.',
      AppLanguage.ru: 'Жалоба получена и будет передана команде кампуса.'
    },

    // Compose post sheet
    'compose_hint': {
      AppLanguage.tr: 'Kampüsteki bir anını paylaş...',
      AppLanguage.en: 'Share a moment from campus...',
      AppLanguage.ru: 'Поделись моментом из кампуса...'
    },
    'compose_add_photo': {
      AppLanguage.tr: 'Fotoğraf ekle (kamera/galeri)',
      AppLanguage.en: 'Add photo (camera/gallery)',
      AppLanguage.ru: 'Добавить фото (камера/галерея)'
    },
    'compose_add_media': {
      AppLanguage.tr: 'Fotoğraf Ekle',
      AppLanguage.en: 'Add photo',
      AppLanguage.ru: 'Добавить фото'
    },
    'compose_video_attached': {
      AppLanguage.tr: 'Video eklendi (onay kuyruğu)',
      AppLanguage.en: 'Video attached (review queue)',
      AppLanguage.ru: 'Видео добавлено (очередь проверки)'
    },
    'compose_location_added': {
      AppLanguage.tr: 'Konum eklendi',
      AppLanguage.en: 'Location added',
      AppLanguage.ru: 'Локация добавлена'
    },
    'compose_add_location': {
      AppLanguage.tr: 'Konum ekle',
      AppLanguage.en: 'Add location',
      AppLanguage.ru: 'Добавить локацию'
    },
    'compose_course_added': {
      AppLanguage.tr: 'Ders eklendi',
      AppLanguage.en: 'Course added',
      AppLanguage.ru: 'Курс добавлен'
    },
    'compose_add_course': {
      AppLanguage.tr: 'Ders ekle',
      AppLanguage.en: 'Add course',
      AppLanguage.ru: 'Добавить курс'
    },
    'compose_location_hint': {
      AppLanguage.tr: 'Örn. Atelier, The Garden…',
      AppLanguage.en: 'E.g. Atelier, The Garden…',
      AppLanguage.ru: 'Напр. Atelier, The Garden…'
    },
    'compose_course_hint': {
      AppLanguage.tr: 'Örn. Veri Yapıları',
      AppLanguage.en: 'E.g. Data Structures',
      AppLanguage.ru: 'Напр. Структуры данных'
    },
    'compose_hashtag_tip': {
      AppLanguage.tr:
          "İpucu: metnine #hashtag ekleyerek Keşfet'te bulunabilir yap.",
      AppLanguage.en:
          "Tip: add a #hashtag to your text so it's discoverable in Explore.",
      AppLanguage.ru:
          'Совет: добавь #хэштег в текст, чтобы его можно было найти в разделе Обзор.'
    },
    'compose_default_caption': {
      AppLanguage.tr: 'bir fotoğraf paylaştı',
      AppLanguage.en: 'shared a photo',
      AppLanguage.ru: 'поделился(-ась) фото'
    },

    // Notifications screen
    'notif_title': {
      AppLanguage.tr: 'Bildirimler',
      AppLanguage.en: 'Notifications',
      AppLanguage.ru: 'Уведомления'
    },
    'notif_scope_banner': {
      AppLanguage.tr:
          'Resmi ARUCAD duyuruları, etkinlik durumları ve sana yönelik etkileşim bildirimleri burada görünür.',
      AppLanguage.en:
          'Official ARUCAD announcements, event updates, and notifications addressed to you appear here.',
      AppLanguage.ru:
          'Здесь отображаются официальные объявления ARUCAD, обновления событий и уведомления для вас.'
    },
    'notif_empty': {
      AppLanguage.tr: 'Henüz bildirim yok.',
      AppLanguage.en: 'No notifications yet.',
      AppLanguage.ru: 'Пока нет уведомлений.'
    },
    'notif_new_announcement': {
      AppLanguage.tr: '{name} yeni bir duyuru paylaştı',
      AppLanguage.en: '{name} shared a new announcement',
      AppLanguage.ru: '{name} опубликовал(а) новое объявление'
    },

    // People / Explore search
    'people_search_hint': {
      AppLanguage.tr: 'Öğrenci, ders, konu veya #hashtag ara...',
      AppLanguage.en: 'Search students, courses, topics or #hashtags...',
      AppLanguage.ru: 'Искать студентов, курсы, темы или #хэштеги...'
    },
    'people_no_results': {
      AppLanguage.tr: 'Sonuç bulunamadı',
      AppLanguage.en: 'No results found',
      AppLanguage.ru: 'Ничего не найдено'
    },
    'people_posts_section': {
      AppLanguage.tr: 'Gönderiler',
      AppLanguage.en: 'Posts',
      AppLanguage.ru: 'Публикации'
    },
    'people_popular_students': {
      AppLanguage.tr: 'Popüler öğrenciler',
      AppLanguage.en: 'Popular students',
      AppLanguage.ru: 'Популярные студенты'
    },
    'people_unblock': {
      AppLanguage.tr: 'Engeli Kaldır',
      AppLanguage.en: 'Unblock',
      AppLanguage.ru: 'Разблокировать'
    },
    'people_send_message': {
      AppLanguage.tr: 'Mesaj gönder',
      AppLanguage.en: 'Send message',
      AppLanguage.ru: 'Отправить сообщение'
    },

    // Profile — extras
    'profile_avatar_pick_device': {
      AppLanguage.tr: 'Kameradan çek / Galeriden seç',
      AppLanguage.en: 'Take a photo / Choose from gallery',
      AppLanguage.ru: 'Сделать фото / Выбрать из галереи'
    },
    'profile_avatar_preset': {
      AppLanguage.tr: 'veya hazır bir avatar seç',
      AppLanguage.en: 'or pick a preset avatar',
      AppLanguage.ru: 'или выбери готовый аватар'
    },
    'profile_welcome_title': {
      AppLanguage.tr: 'Kampüse Hoş Geldin',
      AppLanguage.en: 'Welcome to Campus',
      AppLanguage.ru: 'Добро пожаловать в кампус'
    },
    'profile_welcome_sub': {
      AppLanguage.tr: 'İlk 30 gün rehberi',
      AppLanguage.en: 'Your first 30 days guide',
      AppLanguage.ru: 'Гид на первые 30 дней'
    },
    'profile_nearby_toggle': {
      AppLanguage.tr: 'Beni yakın çevrede göster',
      AppLanguage.en: 'Show me nearby',
      AppLanguage.ru: 'Показывать меня рядом'
    },
    'profile_nearby_toggle_sub': {
      AppLanguage.tr:
          '"X şu an yakında" gibi bildirimlerde görünürsün — kapalıyken hiç görünmezsin',
      AppLanguage.en:
          'You\'ll appear in "X is nearby" notifications — invisible when off',
      AppLanguage.ru:
          'Ты будешь появляться в уведомлениях вида «X рядом» — при выключении тебя не видно'
    },
    'profile_bio_achievements': {
      AppLanguage.tr: 'Başarılar',
      AppLanguage.en: 'Achievements',
      AppLanguage.ru: 'Достижения'
    },
    'profile_bio_projects': {
      AppLanguage.tr: 'Projeler',
      AppLanguage.en: 'Projects',
      AppLanguage.ru: 'Проекты'
    },

    // Appointments
    'appt_title': {
      AppLanguage.tr: 'Randevu',
      AppLanguage.en: 'Appointment',
      AppLanguage.ru: 'Запись'
    },
    'appt_mine': {
      AppLanguage.tr: 'Mevcut randevularım',
      AppLanguage.en: 'My appointments',
      AppLanguage.ru: 'Мои записи'
    },
    'appt_mine_empty': {
      AppLanguage.tr: 'Henüz randevu yok.',
      AppLanguage.en: 'No appointments yet.',
      AppLanguage.ru: 'Записей пока нет.'
    },
    'appt_new': {
      AppLanguage.tr: 'Yeni randevu',
      AppLanguage.en: 'New appointment',
      AppLanguage.ru: 'Новая запись'
    },
    'appt_no_staff': {
      AppLanguage.tr: 'Randevu alınabilecek personel henüz tanımlanmamış.',
      AppLanguage.en: 'No bookable staff has been set up yet.',
      AppLanguage.ru: 'Персонал для записи ещё не задан.'
    },
    'appt_staff': {
      AppLanguage.tr: 'Sorumlu kişi *',
      AppLanguage.en: 'Staff member *',
      AppLanguage.ru: 'Сотрудник *'
    },
    'appt_time': {
      AppLanguage.tr: 'Saat *',
      AppLanguage.en: 'Time *',
      AppLanguage.ru: 'Время *'
    },
    'appt_subject': {
      AppLanguage.tr: 'Randevu konusu *',
      AppLanguage.en: 'Subject *',
      AppLanguage.ru: 'Тема *'
    },
    'appt_subject_hint': {
      AppLanguage.tr: 'Ne için geleceksiniz?',
      AppLanguage.en: 'What is this for?',
      AppLanguage.ru: 'По какому вопросу?'
    },
    'appt_notes': {
      AppLanguage.tr: 'Açıklama / not (isteğe bağlı)',
      AppLanguage.en: 'Notes (optional)',
      AppLanguage.ru: 'Комментарий (необязательно)'
    },
    'appt_create': {
      AppLanguage.tr: 'Oluştur',
      AppLanguage.en: 'Create',
      AppLanguage.ru: 'Создать'
    },
    'appt_creating': {
      AppLanguage.tr: 'Oluşturuluyor…',
      AppLanguage.en: 'Creating…',
      AppLanguage.ru: 'Создание…'
    },
    'appt_confirm_title': {
      AppLanguage.tr: 'Randevu oluştur',
      AppLanguage.en: 'Create appointment',
      AppLanguage.ru: 'Создать запись'
    },
    'appt_cancel_title': {
      AppLanguage.tr: 'Randevuyu iptal et?',
      AppLanguage.en: 'Cancel this appointment?',
      AppLanguage.ru: 'Отменить запись?'
    },
    'appt_cancel_action': {
      AppLanguage.tr: 'İptal et',
      AppLanguage.en: 'Cancel it',
      AppLanguage.ru: 'Отменить'
    },
    'appt_dismiss': {
      AppLanguage.tr: 'Vazgeç',
      AppLanguage.en: 'Back',
      AppLanguage.ru: 'Назад'
    },
    'appt_retry': {
      AppLanguage.tr: 'Tekrar dene',
      AppLanguage.en: 'Try again',
      AppLanguage.ru: 'Повторить'
    },
    'appt_pick_staff': {
      AppLanguage.tr: 'Sorumlu kişi seçin.',
      AppLanguage.en: 'Choose a staff member.',
      AppLanguage.ru: 'Выберите сотрудника.'
    },
    'appt_need_subject': {
      AppLanguage.tr: 'Randevu konusu zorunludur.',
      AppLanguage.en: 'A subject is required.',
      AppLanguage.ru: 'Тема обязательна.'
    },
    'appt_need_slot': {
      AppLanguage.tr: 'Müsait bir saat seçin.',
      AppLanguage.en: 'Choose an available time.',
      AppLanguage.ru: 'Выберите свободное время.'
    },
    'appt_created': {
      AppLanguage.tr: 'Randevu oluşturuldu.',
      AppLanguage.en: 'Appointment created.',
      AppLanguage.ru: 'Запись создана.'
    },
    'appt_cancelled': {
      AppLanguage.tr: 'Randevu iptal edildi.',
      AppLanguage.en: 'Appointment cancelled.',
      AppLanguage.ru: 'Запись отменена.'
    },
    'appt_no_slots': {
      AppLanguage.tr: 'Bu gün için müsait saat yok.',
      AppLanguage.en: 'No available times this day.',
      AppLanguage.ru: 'На этот день нет свободного времени.'
    },
    'appt_no_open': {
      AppLanguage.tr: 'Bu gün müsait saat kalmadı. Başka bir gün seçin.',
      AppLanguage.en: 'No open times left today. Pick another day.',
      AppLanguage.ru: 'Свободного времени не осталось. Выберите другой день.'
    },
    'appt_slot_taken': {
      AppLanguage.tr: 'Bu slot artık müsait değil.',
      AppLanguage.en: 'This slot is no longer available.',
      AppLanguage.ru: 'Этот слот уже занят.'
    },
    'appt_already': {
      AppLanguage.tr: 'Bu saatte zaten randevunuz var.',
      AppLanguage.en: 'You already have an appointment at this time.',
      AppLanguage.ru: 'У вас уже есть запись на это время.'
    },
    'appt_past': {
      AppLanguage.tr: 'Geçmiş slot seçilemez.',
      AppLanguage.en: 'Past slots cannot be booked.',
      AppLanguage.ru: 'Прошедшее время выбрать нельзя.'
    },
    'appt_forbidden': {
      AppLanguage.tr: 'Bu işlem için yetkiniz yok.',
      AppLanguage.en: 'You are not allowed to do this.',
      AppLanguage.ru: 'Недостаточно прав.'
    },
    'appt_status_pending': {
      AppLanguage.tr: 'Beklemede',
      AppLanguage.en: 'Pending',
      AppLanguage.ru: 'Ожидает'
    },
    'appt_status_approved': {
      AppLanguage.tr: 'Onaylandı',
      AppLanguage.en: 'Approved',
      AppLanguage.ru: 'Одобрено'
    },
    'appt_status_rejected': {
      AppLanguage.tr: 'Reddedildi',
      AppLanguage.en: 'Rejected',
      AppLanguage.ru: 'Отклонено'
    },
    'appt_status_cancelled': {
      AppLanguage.tr: 'İptal',
      AppLanguage.en: 'Cancelled',
      AppLanguage.ru: 'Отменено'
    },
    'appt_status_completed': {
      AppLanguage.tr: 'Tamamlandı',
      AppLanguage.en: 'Completed',
      AppLanguage.ru: 'Завершено'
    },
    'appt_cancel': {
      AppLanguage.tr: 'İptal',
      AppLanguage.en: 'Cancel',
      AppLanguage.ru: 'Отмена'
    },
    'common_logout': {
      AppLanguage.tr: 'Çıkış yap',
      AppLanguage.en: 'Log out',
      AppLanguage.ru: 'Выйти'
    },
    'common_logout_confirm': {
      AppLanguage.tr: 'Hesabından çıkış yapmak istediğine emin misin?',
      AppLanguage.en: 'Log out of this account?',
      AppLanguage.ru: 'Выйти из этого аккаунта?'
    },
    'common_ok': {
      AppLanguage.tr: 'Tamam',
      AppLanguage.en: 'OK',
      AppLanguage.ru: 'ОК'
    },
    'common_continue': {
      AppLanguage.tr: 'Devam',
      AppLanguage.en: 'Continue',
      AppLanguage.ru: 'Продолжить'
    },
    'common_not_now': {
      AppLanguage.tr: 'Şimdi değil',
      AppLanguage.en: 'Not now',
      AppLanguage.ru: 'Не сейчас'
    },
    'location_soft_disabled': {
      AppLanguage.tr:
          'Yakınındaki yerler ve kampüs özellikleri için konum kapalı. Ayarlardan açabilirsin.',
      AppLanguage.en:
          'Location is off for nearby places and campus features. You can enable it in Settings.',
      AppLanguage.ru:
          'Геолокация для мест рядом и функций кампуса отключена. Её можно включить в настройках.'
    },
    'location_required_title': {
      AppLanguage.tr: 'Konum gerekli',
      AppLanguage.en: 'Location required',
      AppLanguage.ru: 'Требуется геолокация'
    },
    'location_required_body': {
      AppLanguage.tr:
          'Yakınındaki yerler, canlı harita, navigasyon ve check-in için cihaz konumunun açık olması gerekir.',
      AppLanguage.en:
          'Device location must be enabled for nearby places, the live map, navigation and check-in.',
      AppLanguage.ru:
          'Для мест рядом, живой карты, навигации и отметок необходимо включить геолокацию устройства.'
    },
    'location_permission_title': {
      AppLanguage.tr: 'Konum izni',
      AppLanguage.en: 'Location permission',
      AppLanguage.ru: 'Доступ к геолокации'
    },
    'location_permission_body': {
      AppLanguage.tr:
          'Yakınındaki yerler ve kampüs özellikleri konumuna ihtiyaç duyar. Devam ederek konum izni isteyeceğiz.',
      AppLanguage.en:
          'Nearby places and campus features need your location. Continue to request permission.',
      AppLanguage.ru:
          'Для мест рядом и функций кампуса нужна геолокация. Продолжите, чтобы запросить разрешение.'
    },
    'common_cancel': {
      AppLanguage.tr: 'Vazgeç',
      AppLanguage.en: 'Cancel',
      AppLanguage.ru: 'Отмена'
    },
    'common_remove': {
      AppLanguage.tr: 'Kaldır',
      AppLanguage.en: 'Remove',
      AppLanguage.ru: 'Удалить'
    },

    // Login
    'login_identifier': {
      AppLanguage.tr: 'E-posta veya Öğrenci No',
      AppLanguage.en: 'Email or Student ID',
      AppLanguage.ru: 'Email или номер студента'
    },
    'login_password': {
      AppLanguage.tr: 'Şifre',
      AppLanguage.en: 'Password',
      AppLanguage.ru: 'Пароль'
    },
    'login_remember': {
      AppLanguage.tr: 'Beni Hatırla',
      AppLanguage.en: 'Remember me',
      AppLanguage.ru: 'Запомнить меня'
    },
    'login_submit': {
      AppLanguage.tr: 'Giriş Yap',
      AppLanguage.en: 'Sign in',
      AppLanguage.ru: 'Войти'
    },
    'login_microsoft': {
      AppLanguage.tr: 'Microsoft ile Giriş Yap',
      AppLanguage.en: 'Sign in with Microsoft',
      AppLanguage.ru: 'Войти через Microsoft'
    },
    'login_failed': {
      AppLanguage.tr: 'Giriş yapılamadı. Bilgilerini kontrol et.',
      AppLanguage.en: 'Sign-in failed. Check your details.',
      AppLanguage.ru: 'Не удалось войти. Проверьте данные.'
    },
    'login_biometric_face': {
      AppLanguage.tr: 'Face ID ile giriş yap',
      AppLanguage.en: 'Sign in with Face ID',
      AppLanguage.ru: 'Войти с Face ID'
    },
    'login_biometric_finger': {
      AppLanguage.tr: 'Parmak izi ile giriş yap',
      AppLanguage.en: 'Sign in with fingerprint',
      AppLanguage.ru: 'Войти по отпечатку'
    },

    // Appearance
    'theme_appearance': {
      AppLanguage.tr: 'Görünüm',
      AppLanguage.en: 'Appearance',
      AppLanguage.ru: 'Оформление'
    },
    'theme_system': {
      AppLanguage.tr: 'Sistem ayarını kullan',
      AppLanguage.en: 'Use system setting',
      AppLanguage.ru: 'Как в системе'
    },
    'theme_light': {
      AppLanguage.tr: 'Açık tema',
      AppLanguage.en: 'Light',
      AppLanguage.ru: 'Светлая'
    },
    'theme_dark': {
      AppLanguage.tr: 'Koyu tema',
      AppLanguage.en: 'Dark',
      AppLanguage.ru: 'Тёмная'
    },
    'theme_system_sub': {
      AppLanguage.tr: 'Telefonun açık/koyu modunu takip eder.',
      AppLanguage.en: 'Follows your phone light/dark mode.',
      AppLanguage.ru: 'Следует светлой/тёмной теме телефона.'
    },

    // Settings extras
    'settings_forgot_body': {
      AppLanguage.tr:
          'Şifre sıfırlama ARUCAD Bilgi İşlem tarafından yönetilir. Lütfen kurumsal e-postan üzerinden destek@arucad.edu.tr adresine başvur.',
      AppLanguage.en:
          'Password resets are handled by ARUCAD IT. Email destek@arucad.edu.tr from your institutional address.',
      AppLanguage.ru:
          'Сброс пароля выполняет IT ARUCAD. Напишите на destek@arucad.edu.tr с корпоративной почты.'
    },
    'settings_biometric_unavailable': {
      AppLanguage.tr: 'Bu cihazda biyometrik doğrulama kullanılamıyor.',
      AppLanguage.en: 'Biometrics are not available on this device.',
      AppLanguage.ru: 'Биометрия на этом устройстве недоступна.'
    },
    'settings_biometric_face_on': {
      AppLanguage.tr: 'Face ID etkin',
      AppLanguage.en: 'Face ID enabled',
      AppLanguage.ru: 'Face ID включён'
    },
    'settings_biometric_finger_on': {
      AppLanguage.tr: 'Parmak izi etkin',
      AppLanguage.en: 'Fingerprint enabled',
      AppLanguage.ru: 'Отпечаток включён'
    },
    'settings_enroll_finger': {
      AppLanguage.tr: 'Parmak İzi ile Kaydol',
      AppLanguage.en: 'Enroll fingerprint',
      AppLanguage.ru: 'Зарегистрировать отпечаток'
    },
    'settings_enroll_face': {
      AppLanguage.tr: 'Face ID ile Kaydol',
      AppLanguage.en: 'Enroll Face ID',
      AppLanguage.ru: 'Зарегистрировать Face ID'
    },
    'settings_verify_title': {
      AppLanguage.tr: 'Kimliğini doğrula',
      AppLanguage.en: 'Verify your identity',
      AppLanguage.ru: 'Подтвердите личность'
    },
    'settings_bad_credentials': {
      AppLanguage.tr: 'E-posta veya şifre hatalı.',
      AppLanguage.en: 'Email or password is incorrect.',
      AppLanguage.ru: 'Неверный email или пароль.'
    },
    'settings_biometric_failed': {
      AppLanguage.tr: 'Biyometrik doğrulama tamamlanamadı.',
      AppLanguage.en: 'Biometric verification failed.',
      AppLanguage.ru: 'Биометрическая проверка не удалась.'
    },
    'settings_biometric_enabled': {
      AppLanguage.tr: 'Biyometrik giriş etkinleştirildi.',
      AppLanguage.en: 'Biometric sign-in enabled.',
      AppLanguage.ru: 'Биометрический вход включён.'
    },
    'settings_confirm_face': {
      AppLanguage.tr: 'Face ID kaydını onayla',
      AppLanguage.en: 'Confirm Face ID enrollment',
      AppLanguage.ru: 'Подтвердите Face ID'
    },
    'settings_confirm_finger': {
      AppLanguage.tr: 'Parmak izi kaydını onayla',
      AppLanguage.en: 'Confirm fingerprint enrollment',
      AppLanguage.ru: 'Подтвердите отпечаток'
    },
    'lang_tr': {
      AppLanguage.tr: 'Türkçe',
      AppLanguage.en: 'Türkçe',
      AppLanguage.ru: 'Türkçe'
    },
    'lang_en': {
      AppLanguage.tr: 'English',
      AppLanguage.en: 'English',
      AppLanguage.ru: 'English'
    },
    'lang_ru': {
      AppLanguage.tr: 'Русский',
      AppLanguage.en: 'Русский',
      AppLanguage.ru: 'Русский'
    },

    // In-app navigation
    'nav_mode_walking': {
      AppLanguage.tr: 'Yürüyerek',
      AppLanguage.en: 'Walk',
      AppLanguage.ru: 'Пешком'
    },
    'nav_mode_driving': {
      AppLanguage.tr: 'Araba',
      AppLanguage.en: 'Car',
      AppLanguage.ru: 'Авто'
    },
    'nav_mode_transit': {
      AppLanguage.tr: 'Otobüs',
      AppLanguage.en: 'Bus',
      AppLanguage.ru: 'Автобус'
    },
    'nav_min': {
      AppLanguage.tr: 'dk',
      AppLanguage.en: 'min',
      AppLanguage.ru: 'мин'
    },
    'nav_start': {
      AppLanguage.tr: 'Navigasyonu Başlat',
      AppLanguage.en: 'Start navigation',
      AppLanguage.ru: 'Начать маршрут'
    },
    'nav_finish': {
      AppLanguage.tr: 'Bitir',
      AppLanguage.en: 'Done',
      AppLanguage.ru: 'Готово'
    },
    'nav_mute': {
      AppLanguage.tr: 'Sesi kapat',
      AppLanguage.en: 'Mute guidance',
      AppLanguage.ru: 'Выключить звук'
    },
    'nav_unmute': {
      AppLanguage.tr: 'Sesi aç',
      AppLanguage.en: 'Unmute guidance',
      AppLanguage.ru: 'Включить звук'
    },
    'nav_overview': {
      AppLanguage.tr: 'Rota özeti',
      AppLanguage.en: 'Route overview',
      AppLanguage.ru: 'Обзор маршрута'
    },
    'nav_route_to': {
      AppLanguage.tr: '{place} konumuna rota',
      AppLanguage.en: 'Route to {place}',
      AppLanguage.ru: 'Маршрут до {place}'
    },
    'nav_arrival': {
      AppLanguage.tr: '{time} varış',
      AppLanguage.en: 'arrive {time}',
      AppLanguage.ru: 'прибытие {time}'
    },
    'nav_route_ready': {
      AppLanguage.tr: 'Yol çizgisi hazır',
      AppLanguage.en: 'Route line ready',
      AppLanguage.ru: 'Маршрут готов'
    },
    'nav_campus_entrance': {
      AppLanguage.tr: 'Kampüs girişi',
      AppLanguage.en: 'Campus entrance',
      AppLanguage.ru: 'Вход в кампус'
    },
    'nav_ask_needs_session': {
      AppLanguage.tr: 'AICAD için oturum açık olmalı.',
      AppLanguage.en: 'Sign in to use AICAD.',
      AppLanguage.ru: 'Войдите, чтобы использовать AICAD.'
    },
    'nav_calculating': {
      AppLanguage.tr: '{mode} rotası hesaplanıyor…',
      AppLanguage.en: 'Calculating {mode} route…',
      AppLanguage.ru: 'Считаем маршрут ({mode})…'
    },
    'nav_fallback_origin': {
      AppLanguage.tr: 'Konum alınamadı; kampüs girişinden gösteriliyor.',
      AppLanguage.en: 'Location unavailable; showing from campus entrance.',
      AppLanguage.ru: 'Геолокация недоступна; старт от входа в кампус.'
    },
    'home_weather_loading': {
      AppLanguage.tr: 'Girne · Hava durumu alınıyor…',
      AppLanguage.en: 'Kyrenia · Loading weather…',
      AppLanguage.ru: 'Кирения · Загружаем погоду…'
    },
    'home_weather_unavailable': {
      AppLanguage.tr: 'Girne · Hava durumu geçici olarak alınamıyor',
      AppLanguage.en: 'Kyrenia · Weather is temporarily unavailable',
      AppLanguage.ru: 'Кирения · Погода временно недоступна'
    },

    // Turn-by-turn. The provider sends an OSRM maneuver (type + modifier),
    // never a sentence, so the wording lives here in all three languages.
    'nav_directions': {
      AppLanguage.tr: 'Yol tarifi',
      AppLanguage.en: 'Directions',
      AppLanguage.ru: 'Маршрут'
    },
    'nav_steps_count': {
      AppLanguage.tr: '{count} adım',
      AppLanguage.en: '{count} steps',
      AppLanguage.ru: '{count} шаг.'
    },
    'nav_steps_unavailable': {
      AppLanguage.tr:
          'Bu rota için adım adım tarif alınamadı; harita üzerindeki çizgiyi takip et.',
      AppLanguage.en:
          'No turn-by-turn directions for this route; follow the line on the map.',
      AppLanguage.ru: 'Пошаговых указаний нет; следуйте линии на карте.'
    },
    'nav_route_unavailable': {
      AppLanguage.tr:
          'Yol ağına şu anda ulaşılamıyor. Araç veya otobüs için düz çizgi gösterilmiyor; lütfen tekrar deneyin.',
      AppLanguage.en:
          'The road network is unavailable right now. No straight-line substitute is shown for car or bus; please try again.',
      AppLanguage.ru:
          'Дорожная сеть временно недоступна. Для автомобиля и автобуса прямая линия не подменяет маршрут; повторите попытку.'
    },
    'nav_step_depart': {
      AppLanguage.tr: 'Yola çık',
      AppLanguage.en: 'Start',
      AppLanguage.ru: 'Начните движение'
    },
    'nav_step_arrive': {
      AppLanguage.tr: 'Varış',
      AppLanguage.en: 'Arrive',
      AppLanguage.ru: 'Прибытие'
    },
    'nav_step_straight': {
      AppLanguage.tr: 'Düz devam et',
      AppLanguage.en: 'Continue straight',
      AppLanguage.ru: 'Прямо'
    },
    'nav_step_left': {
      AppLanguage.tr: 'Sola dön',
      AppLanguage.en: 'Turn left',
      AppLanguage.ru: 'Налево'
    },
    'nav_step_right': {
      AppLanguage.tr: 'Sağa dön',
      AppLanguage.en: 'Turn right',
      AppLanguage.ru: 'Направо'
    },
    'nav_step_slight_left': {
      AppLanguage.tr: 'Hafif sola',
      AppLanguage.en: 'Slight left',
      AppLanguage.ru: 'Плавно налево'
    },
    'nav_step_slight_right': {
      AppLanguage.tr: 'Hafif sağa',
      AppLanguage.en: 'Slight right',
      AppLanguage.ru: 'Плавно направо'
    },
    'nav_step_sharp_left': {
      AppLanguage.tr: 'Keskin sola',
      AppLanguage.en: 'Sharp left',
      AppLanguage.ru: 'Резко налево'
    },
    'nav_step_sharp_right': {
      AppLanguage.tr: 'Keskin sağa',
      AppLanguage.en: 'Sharp right',
      AppLanguage.ru: 'Резко направо'
    },
    'nav_step_uturn': {
      AppLanguage.tr: 'U dönüşü yap',
      AppLanguage.en: 'Make a U-turn',
      AppLanguage.ru: 'Разворот'
    },
    'nav_step_roundabout': {
      AppLanguage.tr: 'Kavşağa gir',
      AppLanguage.en: 'Enter the roundabout',
      AppLanguage.ru: 'На круговом движении'
    },
    // Map legend while navigating: which mark is me, which is the route,
    // which is where I am going.
    'nav_legend_you': {
      AppLanguage.tr: 'Sen',
      AppLanguage.en: 'You',
      AppLanguage.ru: 'Вы'
    },
    'nav_legend_route': {
      AppLanguage.tr: 'Rota',
      AppLanguage.en: 'Route',
      AppLanguage.ru: 'Маршрут'
    },
    'nav_legend_destination': {
      AppLanguage.tr: 'Hedef',
      AppLanguage.en: 'Destination',
      AppLanguage.ru: 'Цель'
    },
    'nav_follow_on': {
      AppLanguage.tr: 'Kuş bakışı takip açık',
      AppLanguage.en: "Bird's-eye follow on",
      AppLanguage.ru: 'Слежение сверху вкл.'
    },
    'nav_follow_off': {
      AppLanguage.tr: 'Kuş bakışı takip kapalı',
      AppLanguage.en: "Bird's-eye follow off",
      AppLanguage.ru: 'Слежение сверху выкл.'
    },

    'common_retry': {
      AppLanguage.tr: 'Tekrar dene',
      AppLanguage.en: 'Try again',
      AppLanguage.ru: 'Повторить'
    },
    'common_join': {
      AppLanguage.tr: 'Katıl',
      AppLanguage.en: 'Join',
      AppLanguage.ru: 'Присоединиться'
    },
    'common_joined': {
      AppLanguage.tr: 'Katıldın',
      AppLanguage.en: 'Joined',
      AppLanguage.ru: 'Вы в деле'
    },
    'common_about': {
      AppLanguage.tr: 'Hakkında',
      AppLanguage.en: 'About',
      AppLanguage.ru: 'О событии'
    },
    'common_place': {
      AppLanguage.tr: 'Yer',
      AppLanguage.en: 'Place',
      AppLanguage.ru: 'Место'
    },
    'common_time': {
      AppLanguage.tr: 'Saat',
      AppLanguage.en: 'Time',
      AppLanguage.ru: 'Время'
    },

    'event_attendees': {
      AppLanguage.tr: 'Katılımcı',
      AppLanguage.en: 'Attendees',
      AppLanguage.ru: 'Участники'
    },
    'event_going_count': {
      AppLanguage.tr: '{n} kişi gidiyor',
      AppLanguage.en: '{n} going',
      AppLanguage.ru: '{n} идут'
    },
    'event_organizer': {
      AppLanguage.tr: 'Organizatör',
      AppLanguage.en: 'Organizer',
      AppLanguage.ru: 'Организатор'
    },
    'event_reward': {
      AppLanguage.tr: 'Ödül',
      AppLanguage.en: 'Reward',
      AppLanguage.ru: 'Награда'
    },
    'event_audience': {
      AppLanguage.tr: 'Hedef Kitle',
      AppLanguage.en: 'Audience',
      AppLanguage.ru: 'Аудитория'
    },
    'event_view_venue': {
      AppLanguage.tr: 'Mekanı Gör · {name}',
      AppLanguage.en: 'View place · {name}',
      AppLanguage.ru: 'Место · {name}'
    },
    'event_venue_sub': {
      AppLanguage.tr: 'yorumlar, 360° tur ve yol tarifi',
      AppLanguage.en: 'reviews, 360° tour & directions',
      AppLanguage.ru: 'отзывы, 360° и маршрут'
    },

    // Home extras
    'home_load_failed': {
      AppLanguage.tr: 'Ana sayfa yüklenemedi',
      AppLanguage.en: 'Home could not load',
      AppLanguage.ru: 'Не удалось загрузить главную'
    },
    'home_events_today_count': {
      AppLanguage.tr: 'Kampüste {n} yaklaşan etkinlik var.',
      AppLanguage.en: 'There are {n} upcoming events on campus.',
      AppLanguage.ru: 'На кампусе {n} ближайших событий.'
    },
    'home_explore_today': {
      AppLanguage.tr: 'Etkinlikleri Keşfet',
      AppLanguage.en: 'Explore Events',
      AppLanguage.ru: 'Смотреть события'
    },
    'home_event_item': {
      AppLanguage.tr: 'etkinlik',
      AppLanguage.en: 'event',
      AppLanguage.ru: 'событие'
    },
    'home_campus_now': {
      AppLanguage.tr: 'Kampüste Şimdi',
      AppLanguage.en: 'On Campus Now',
      AppLanguage.ru: 'Сейчас в кампусе'
    },
    'home_see_social': {
      AppLanguage.tr: 'Sosyali Gör',
      AppLanguage.en: 'See Social',
      AppLanguage.ru: 'В соцсеть'
    },

    // Home — greeting card. Times: 05–11 morning, 12–17 day, 18–21 evening,
    // 22–04 night.
    'greet_morning': {
      AppLanguage.tr: 'Günaydın',
      AppLanguage.en: 'Good morning',
      AppLanguage.ru: 'Доброе утро'
    },
    'greet_day': {
      AppLanguage.tr: 'İyi günler',
      AppLanguage.en: 'Good afternoon',
      AppLanguage.ru: 'Добрый день'
    },
    'greet_evening': {
      AppLanguage.tr: 'İyi akşamlar',
      AppLanguage.en: 'Good evening',
      AppLanguage.ru: 'Добрый вечер'
    },
    'greet_night': {
      AppLanguage.tr: 'İyi geceler',
      AppLanguage.en: 'Good night',
      AppLanguage.ru: 'Доброй ночи'
    },

    // One quote per local calendar day. The 14-day collection loops after
    // the final entry; GreetingCard owns the stable date-to-number mapping.
    'greet_quote_1': {
      AppLanguage.tr:
          'Sadece hayatını yaşamak yetmez, bir amaç için yaşamalısın.',
      AppLanguage.en:
          'It is not enough to just live life; you must live for a purpose.',
      AppLanguage.ru: 'Недостаточно просто жить; нужно жить ради цели.'
    },
    'greet_quote_2': {
      AppLanguage.tr: 'Olmak ya da olmamak, işte bütün mesele bu.',
      AppLanguage.en: 'To be, or not to be, that is the question.',
      AppLanguage.ru: 'Быть или не быть — вот в чём вопрос.'
    },
    'greet_quote_3': {
      AppLanguage.tr:
          'Kendi yolunda yanlış gitmek, başkasının yolunda doğru gitmekten iyidir.',
      AppLanguage.en:
          "To go wrong in one's own way is better than to go right in someone else's.",
      AppLanguage.ru:
          'Идти своим путем, пусть и ошибочным, лучше, чем идти чужим, пусть и правильным.'
    },
    'greet_quote_4': {
      AppLanguage.tr: 'Sorgulanmamış bir hayat, yaşanmaya değmez.',
      AppLanguage.en: 'The unexamined life is not worth living.',
      AppLanguage.ru: 'Неосмысленная жизнь не стоит того, чтобы её жить.'
    },
    'greet_quote_5': {
      AppLanguage.tr: 'Bilebildiğim tek şey, hiçbir şey bilmediğimdir.',
      AppLanguage.en: 'I know one thing, that I know nothing.',
      AppLanguage.ru: 'Я знаю только то, что ничего не знаю.'
    },
    'greet_quote_6': {
      AppLanguage.tr:
          'Büyük zihinler fikirleri tartışır, küçük zihinler ise insanları.',
      AppLanguage.en: 'Great minds discuss ideas; small minds discuss people.',
      AppLanguage.ru:
          'Великие умы обсуждают идеи, а мелкие умы обсуждают людей.'
    },
    'greet_quote_7': {
      AppLanguage.tr:
          'Bizi yöneten şeyler başımıza gelenler değil, onlara verdiğimiz tepkilerdir.',
      AppLanguage.en:
          'We are not disturbed by things, but by the views which we take of things.',
      AppLanguage.ru: 'Меняют нас не сами вещи, а наше отношение к ним.'
    },
    'greet_quote_8': {
      AppLanguage.tr: 'Ruhun rengi, düşüncelerinin rengidir.',
      AppLanguage.en: 'The soul becomes dyed with the color of its thoughts.',
      AppLanguage.ru: 'Душа окрашивается цветом своих мыслей.'
    },
    'greet_quote_9': {
      AppLanguage.tr: 'Seni sen yapan şey, zorluklara karşı verdiğin tepkidir.',
      AppLanguage.en: 'What does not kill me makes me stronger.',
      AppLanguage.ru: 'То, что меня не убивает, делает меня сильнее.'
    },
    'greet_quote_10': {
      AppLanguage.tr: 'Düşüncelerine dikkat et, zira onlar senin kaderin olur.',
      AppLanguage.en:
          'Keep your thoughts positive, because your thoughts become your destiny.',
      AppLanguage.ru:
          'Следите за своими мыслями, ибо они становятся вашей судьбой.'
    },
    'greet_quote_11': {
      AppLanguage.tr: 'Geleceği tahmin etmenin en iyi yolu, onu inşa etmektir.',
      AppLanguage.en: 'The best way to predict the future is to invent it.',
      AppLanguage.ru: 'Лучший способ предсказать будущее — создать его.'
    },
    'greet_quote_12': {
      AppLanguage.tr: 'Bilgiyle donanmış bir zihin, asla tutsak edilemez.',
      AppLanguage.en: 'Knowledge is power.',
      AppLanguage.ru: 'Знание — сила.'
    },
    'greet_quote_13': {
      AppLanguage.tr:
          'Karanlıktan korkan bir çocuğu kolayca affedebiliriz; hayatın gerçek trajedisi, insanların ışıktan korkmasıdır.',
      AppLanguage.en:
          'We can easily forgive a child who is afraid of the dark; the real tragedy of life is when men are afraid of the light.',
      AppLanguage.ru:
          'Легко простить ребенка, который боится темноты; настоящая трагедия жизни — когда взрослые боятся света.'
    },
    'greet_quote_14': {
      AppLanguage.tr: 'Dünyada görmek istediğin değişimin kendisi ol.',
      AppLanguage.en: 'Be the change that you wish to see in the world.',
      AppLanguage.ru: 'Будь тем изменением, которое ты хочешь видеть в мире.'
    },

    // Home — feedback / surveys
    'home_feedback': {
      AppLanguage.tr: 'Geri Bildirim',
      AppLanguage.en: 'Feedback',
      AppLanguage.ru: 'Обратная связь'
    },
    'home_feedback_title': {
      AppLanguage.tr: 'Kampüs anketleri',
      AppLanguage.en: 'Campus surveys',
      AppLanguage.ru: 'Опросы кампуса'
    },
    'home_feedback_sub': {
      AppLanguage.tr: 'Görüşünü paylaş',
      AppLanguage.en: 'Share your opinion',
      AppLanguage.ru: 'Поделись мнением'
    },
    'home_feedback_none': {
      AppLanguage.tr: 'Şu an yanıtını bekleyen bir anket yok.',
      AppLanguage.en: 'No survey is waiting for your answer right now.',
      AppLanguage.ru: 'Сейчас нет опросов, ожидающих вашего ответа.'
    },
    'home_feedback_error': {
      AppLanguage.tr: 'Anketler yüklenemedi. Tekrar deneyin.',
      AppLanguage.en: 'Could not load surveys. Please try again.',
      AppLanguage.ru: 'Не удалось загрузить опросы. Попробуйте снова.'
    },
    'home_create_activity': {
      AppLanguage.tr: 'Kendi Aktiviteni Oluştur',
      AppLanguage.en: 'Create Your Activity',
      AppLanguage.ru: 'Создать активность'
    },
    'home_need_help': {
      AppLanguage.tr: 'İhtiyacın mı var?',
      AppLanguage.en: 'Need help?',
      AppLanguage.ru: 'Нужна помощь?'
    },
    'home_all_services': {
      AppLanguage.tr: 'Tüm Hizmetler',
      AppLanguage.en: 'All Services',
      AppLanguage.ru: 'Все услуги'
    },
    // Built-in campus services (Need help hub). Keys: svc_<id>_title|desc|person|topic<N>.
    'svc_hours_weekdays': {
      AppLanguage.tr: 'Hafta içi 09:00–17:00',
      AppLanguage.en: 'Weekdays 09:00–17:00',
      AppLanguage.ru: 'По будням 09:00–17:00'
    },
    'svc_hours_appointment': {
      AppLanguage.tr: 'Randevu ile',
      AppLanguage.en: 'By appointment',
      AppLanguage.ru: 'По записи'
    },
    'svc_person_student_affairs': {
      AppLanguage.tr: 'Öğrenci İşleri',
      AppLanguage.en: 'Student Affairs',
      AppLanguage.ru: 'Студенческий отдел'
    },
    'svc_cat_admin': {
      AppLanguage.tr: 'İdari',
      AppLanguage.en: 'Administrative',
      AppLanguage.ru: 'Административное'
    },
    'svc_cat_academic': {
      AppLanguage.tr: 'Akademik',
      AppLanguage.en: 'Academic',
      AppLanguage.ru: 'Академическое'
    },
    'svc_cat_wellbeing': {
      AppLanguage.tr: 'Wellbeing',
      AppLanguage.en: 'Wellbeing',
      AppLanguage.ru: 'Благополучие'
    },
    'svc_cat_career': {
      AppLanguage.tr: 'Kariyer',
      AppLanguage.en: 'Career',
      AppLanguage.ru: 'Карьера'
    },
    'svc_cat_international': {
      AppLanguage.tr: 'International',
      AppLanguage.en: 'International',
      AppLanguage.ru: 'Международное'
    },
    'svc_cat_accommodation': {
      AppLanguage.tr: 'Konaklama',
      AppLanguage.en: 'Accommodation',
      AppLanguage.ru: 'Проживание'
    },
    'svc_cat_technical': {
      AppLanguage.tr: 'Teknik',
      AppLanguage.en: 'Technical',
      AppLanguage.ru: 'Техническое'
    },
    'svc_cat_accessibility': {
      AppLanguage.tr: 'Erişilebilirlik',
      AppLanguage.en: 'Accessibility',
      AppLanguage.ru: 'Доступность'
    },
    'svc_cat_help': {
      AppLanguage.tr: 'Yardım',
      AppLanguage.en: 'Help',
      AppLanguage.ru: 'Помощь'
    },
    'svc_student_affairs_title': {
      AppLanguage.tr: 'Öğrenci İşleri (Student Affairs)',
      AppLanguage.en: 'Student Affairs',
      AppLanguage.ru: 'Студенческий отдел (Student Affairs)'
    },
    'svc_student_affairs_desc': {
      AppLanguage.tr: 'Kayıt, akademik süreçler, öğrenci kimlik kartı, ders kaydı ve mezuniyete kadar tüm resmi süreçlerde danışmanlık sağlar.',
      AppLanguage.en: 'Guidance on registration, academic processes, student ID cards, course registration and all official procedures through to graduation.',
      AppLanguage.ru: 'Консультации по регистрации, учебным процессам, студенческим билетам, записи на курсы и всем официальным процедурам вплоть до выпуска.'
    },
    'svc_student_affairs_topic0': {
      AppLanguage.tr: 'Kayıt',
      AppLanguage.en: 'Registration',
      AppLanguage.ru: 'Регистрация'
    },
    'svc_student_affairs_topic1': {
      AppLanguage.tr: 'Öğrenci Kimlik Kartı',
      AppLanguage.en: 'Student ID Card',
      AppLanguage.ru: 'Студенческий билет'
    },
    'svc_student_affairs_topic2': {
      AppLanguage.tr: 'Ders Kaydı',
      AppLanguage.en: 'Course Registration',
      AppLanguage.ru: 'Запись на курсы'
    },
    'svc_student_affairs_topic3': {
      AppLanguage.tr: 'Resmi Belgeler',
      AppLanguage.en: 'Official Documents',
      AppLanguage.ru: 'Официальные документы'
    },
    'svc_student_affairs_topic4': {
      AppLanguage.tr: 'Mezuniyet',
      AppLanguage.en: 'Graduation',
      AppLanguage.ru: 'Выпуск'
    },
    'svc_academic_advising_title': {
      AppLanguage.tr: 'Akademik Danışmanlık',
      AppLanguage.en: 'Academic Advising',
      AppLanguage.ru: 'Академические консультации'
    },
    'svc_academic_advising_desc': {
      AppLanguage.tr: 'Her öğrencinin bölümünden bir akademik danışmanı vardır; ders seçimi ve akademik plan için başvurulur.',
      AppLanguage.en: 'Every student has an academic advisor in their department; contact them for course selection and academic planning.',
      AppLanguage.ru: 'У каждого студента есть академический консультант на кафедре; обращайтесь по вопросам выбора курсов и учебного плана.'
    },
    'svc_academic_advising_topic0': {
      AppLanguage.tr: 'Ders Seçimi',
      AppLanguage.en: 'Course Selection',
      AppLanguage.ru: 'Выбор курсов'
    },
    'svc_academic_advising_topic1': {
      AppLanguage.tr: 'Akademik Plan',
      AppLanguage.en: 'Academic Plan',
      AppLanguage.ru: 'Учебный план'
    },
    'svc_academic_advising_topic2': {
      AppLanguage.tr: 'Danışman Atama',
      AppLanguage.en: 'Advisor Assignment',
      AppLanguage.ru: 'Назначение консультанта'
    },
    'svc_pdr_title': {
      AppLanguage.tr: 'Psikolojik Danışmanlık Merkezi (PDR)',
      AppLanguage.en: 'Psychological Counselling Centre (PDR)',
      AppLanguage.ru: 'Центр психологического консультирования (PDR)'
    },
    'svc_pdr_desc': {
      AppLanguage.tr: 'Bireysel ve grup danışmanlığı; akademik, sosyal, duygusal ve kariyer konularında gizlilik esaslı, gönüllü destek.',
      AppLanguage.en: 'Individual and group counselling; confidential, voluntary support on academic, social, emotional and career matters.',
      AppLanguage.ru: 'Индивидуальное и групповое консультирование; конфиденциальная добровольная поддержка по академическим, социальным, эмоциональным и карьерным вопросам.'
    },
    'svc_pdr_person': {
      AppLanguage.tr: 'PDR Birimi',
      AppLanguage.en: 'PDR Unit',
      AppLanguage.ru: 'Отдел PDR'
    },
    'svc_pdr_topic0': {
      AppLanguage.tr: 'Bireysel Danışmanlık',
      AppLanguage.en: 'Individual Counselling',
      AppLanguage.ru: 'Индивидуальное консультирование'
    },
    'svc_pdr_topic1': {
      AppLanguage.tr: 'Grup Danışmanlığı',
      AppLanguage.en: 'Group Counselling',
      AppLanguage.ru: 'Групповое консультирование'
    },
    'svc_pdr_topic2': {
      AppLanguage.tr: 'Gizlilik',
      AppLanguage.en: 'Confidentiality',
      AppLanguage.ru: 'Конфиденциальность'
    },
    'svc_pdr_topic3': {
      AppLanguage.tr: 'Kariyer Danışmanlığı',
      AppLanguage.en: 'Career Counselling',
      AppLanguage.ru: 'Карьерное консультирование'
    },
    'svc_career_title': {
      AppLanguage.tr: 'Kariyer ve Mezun Ofisi',
      AppLanguage.en: 'Career & Alumni Office',
      AppLanguage.ru: 'Карьерный центр и офис выпускников'
    },
    'svc_career_desc': {
      AppLanguage.tr: 'İş/staj fırsatları, kariyer etkinlikleri, portfolyo değerlendirmesi ve mezun ağı bağlantıları.',
      AppLanguage.en: 'Job and internship opportunities, career events, portfolio reviews and alumni network connections.',
      AppLanguage.ru: 'Вакансии и стажировки, карьерные мероприятия, оценка портфолио и связи с сетью выпускников.'
    },
    'svc_career_person': {
      AppLanguage.tr: 'Kariyer Danışmanı',
      AppLanguage.en: 'Career Advisor',
      AppLanguage.ru: 'Карьерный консультант'
    },
    'svc_career_topic0': {
      AppLanguage.tr: 'İş/Staj Fırsatları',
      AppLanguage.en: 'Job/Internship Opportunities',
      AppLanguage.ru: 'Вакансии и стажировки'
    },
    'svc_career_topic1': {
      AppLanguage.tr: 'Kariyer Etkinlikleri',
      AppLanguage.en: 'Career Events',
      AppLanguage.ru: 'Карьерные мероприятия'
    },
    'svc_career_topic2': {
      AppLanguage.tr: 'Portfolyo Değerlendirmesi',
      AppLanguage.en: 'Portfolio Review',
      AppLanguage.ru: 'Оценка портфолио'
    },
    'svc_career_topic3': {
      AppLanguage.tr: 'Mezun Ağı',
      AppLanguage.en: 'Alumni Network',
      AppLanguage.ru: 'Сеть выпускников'
    },
    'svc_library_title': {
      AppLanguage.tr: 'Kütüphane',
      AppLanguage.en: 'Library',
      AppLanguage.ru: 'Библиотека'
    },
    'svc_library_desc': {
      AppLanguage.tr: 'Sanat, tasarım ve iletişim odaklı kaynaklar, sessiz çalışma alanları ve dijital çalışma istasyonları.',
      AppLanguage.en: 'Resources focused on art, design and communication, quiet study areas and digital workstations.',
      AppLanguage.ru: 'Ресурсы по искусству, дизайну и коммуникациям, тихие зоны для занятий и цифровые рабочие станции.'
    },
    'svc_library_person': {
      AppLanguage.tr: 'Kütüphane Müdürlüğü',
      AppLanguage.en: 'Library Directorate',
      AppLanguage.ru: 'Дирекция библиотеки'
    },
    'svc_library_topic0': {
      AppLanguage.tr: 'Kaynak Ödünç Alma',
      AppLanguage.en: 'Borrowing Resources',
      AppLanguage.ru: 'Взять ресурсы на время'
    },
    'svc_library_topic1': {
      AppLanguage.tr: 'Sessiz Çalışma Alanları',
      AppLanguage.en: 'Quiet Study Areas',
      AppLanguage.ru: 'Тихие зоны для занятий'
    },
    'svc_library_topic2': {
      AppLanguage.tr: 'Dijital İstasyonlar',
      AppLanguage.en: 'Digital Stations',
      AppLanguage.ru: 'Цифровые станции'
    },
    'svc_international_title': {
      AppLanguage.tr: 'Uluslararası Öğrenci Ofisi',
      AppLanguage.en: 'International Students Office',
      AppLanguage.ru: 'Офис международных студентов'
    },
    'svc_international_desc': {
      AppLanguage.tr: 'Vize/ikamet süreçleri, kayıt, ulaşım ve yeni gelen uluslararası öğrencilerin kampüse uyumu.',
      AppLanguage.en: 'Visa/residence procedures, registration, transport and campus orientation for newly arrived international students.',
      AppLanguage.ru: 'Визовые и миграционные процедуры, регистрация, транспорт и адаптация вновь прибывших иностранных студентов.'
    },
    'svc_international_person': {
      AppLanguage.tr: 'Uluslararası Ofis',
      AppLanguage.en: 'International Office',
      AppLanguage.ru: 'Международный офис'
    },
    'svc_international_topic0': {
      AppLanguage.tr: 'Vize/İkamet',
      AppLanguage.en: 'Visa/Residence',
      AppLanguage.ru: 'Виза и проживание'
    },
    'svc_international_topic1': {
      AppLanguage.tr: 'Kayıt',
      AppLanguage.en: 'Registration',
      AppLanguage.ru: 'Регистрация'
    },
    'svc_international_topic2': {
      AppLanguage.tr: 'Ulaşım',
      AppLanguage.en: 'Transport',
      AppLanguage.ru: 'Транспорт'
    },
    'svc_international_topic3': {
      AppLanguage.tr: 'Kampüse Uyum',
      AppLanguage.en: 'Campus Orientation',
      AppLanguage.ru: 'Адаптация на кампусе'
    },
    'svc_dormitory_title': {
      AppLanguage.tr: 'Yurt (Dormitory)',
      AppLanguage.en: 'Dormitory',
      AppLanguage.ru: 'Общежитие'
    },
    'svc_dormitory_desc': {
      AppLanguage.tr: 'Oda/bina bilgisi, ortak yaşam düzeni, bakım talepleri ve yurt duyuruları.',
      AppLanguage.en: 'Room and building information, shared-living rules, maintenance requests and dormitory announcements.',
      AppLanguage.ru: 'Информация о комнатах и корпусах, правила совместного проживания, заявки на обслуживание и объявления общежития.'
    },
    'svc_dormitory_person': {
      AppLanguage.tr: 'Yurt Koordinatörü',
      AppLanguage.en: 'Dormitory Coordinator',
      AppLanguage.ru: 'Координатор общежития'
    },
    'svc_dormitory_topic0': {
      AppLanguage.tr: 'Oda/Bina Bilgisi',
      AppLanguage.en: 'Room/Building Info',
      AppLanguage.ru: 'Информация о комнатах и корпусах'
    },
    'svc_dormitory_topic1': {
      AppLanguage.tr: 'Bakım Talepleri',
      AppLanguage.en: 'Maintenance Requests',
      AppLanguage.ru: 'Заявки на обслуживание'
    },
    'svc_dormitory_topic2': {
      AppLanguage.tr: 'Yurt Duyuruları',
      AppLanguage.en: 'Dormitory Announcements',
      AppLanguage.ru: 'Объявления общежития'
    },
    'svc_it_title': {
      AppLanguage.tr: 'Bilgi İşlem (IT)',
      AppLanguage.en: 'IT Services',
      AppLanguage.ru: 'ИТ-служба'
    },
    'svc_it_desc': {
      AppLanguage.tr: 'Kampüs ağı, e-posta/sistem erişimi ve teknik destek talepleri.',
      AppLanguage.en: 'Campus network, e-mail/system access and technical support requests.',
      AppLanguage.ru: 'Кампусная сеть, доступ к почте и системам и заявки на техническую поддержку.'
    },
    'svc_it_person': {
      AppLanguage.tr: 'BT Destek',
      AppLanguage.en: 'IT Support',
      AppLanguage.ru: 'ИТ-поддержка'
    },
    'svc_it_topic0': {
      AppLanguage.tr: 'Kampüs Ağı',
      AppLanguage.en: 'Campus Network',
      AppLanguage.ru: 'Кампусная сеть'
    },
    'svc_it_topic1': {
      AppLanguage.tr: 'E-posta/Sistem Erişimi',
      AppLanguage.en: 'E-mail/System Access',
      AppLanguage.ru: 'Доступ к почте и системам'
    },
    'svc_it_topic2': {
      AppLanguage.tr: 'Teknik Destek',
      AppLanguage.en: 'Technical Support',
      AppLanguage.ru: 'Техническая поддержка'
    },
    'svc_accessibility_title': {
      AppLanguage.tr: 'Engelli Öğrenci Destek Birimi',
      AppLanguage.en: 'Students with Disabilities Support Unit',
      AppLanguage.ru: 'Отдел поддержки студентов с ограниченными возможностями'
    },
    'svc_accessibility_desc': {
      AppLanguage.tr: 'Erişilebilir rota, sınıf/etkinlik düzenlemeleri ve bireysel destek ihtiyaçları için başvuru noktası.',
      AppLanguage.en: 'Contact point for accessible routes, classroom/event arrangements and individual support needs.',
      AppLanguage.ru: 'Контактный пункт по доступным маршрутам, организации занятий и мероприятий и индивидуальным потребностям в поддержке.'
    },
    'svc_accessibility_person': {
      AppLanguage.tr: 'Engelsiz Kampüs',
      AppLanguage.en: 'Accessible Campus',
      AppLanguage.ru: 'Доступный кампус'
    },
    'svc_accessibility_topic0': {
      AppLanguage.tr: 'Erişilebilir Rota',
      AppLanguage.en: 'Accessible Routes',
      AppLanguage.ru: 'Доступные маршруты'
    },
    'svc_accessibility_topic1': {
      AppLanguage.tr: 'Sınıf/Etkinlik Düzenlemeleri',
      AppLanguage.en: 'Classroom/Event Arrangements',
      AppLanguage.ru: 'Организация занятий и мероприятий'
    },
    'svc_accessibility_topic2': {
      AppLanguage.tr: 'Bireysel Destek',
      AppLanguage.en: 'Individual Support',
      AppLanguage.ru: 'Индивидуальная поддержка'
    },
    'svc_lost_found_title': {
      AppLanguage.tr: 'Kayıp & Bulunan',
      AppLanguage.en: 'Lost & Found',
      AppLanguage.ru: 'Бюро находок'
    },
    'svc_lost_found_desc': {
      AppLanguage.tr: 'Kampüste kaybolan veya bulunan eşyalar için başvuru.',
      AppLanguage.en: 'Applications for items lost or found on campus.',
      AppLanguage.ru: 'Заявки по вещам, потерянным или найденным на кампусе.'
    },
    'svc_lost_found_topic0': {
      AppLanguage.tr: 'Kayıp Eşya Bildirimi',
      AppLanguage.en: 'Lost Item Report',
      AppLanguage.ru: 'Заявление о потерянной вещи'
    },
    'svc_lost_found_topic1': {
      AppLanguage.tr: 'Bulunan Eşya Teslimi',
      AppLanguage.en: 'Found Item Handover',
      AppLanguage.ru: 'Сдача найденной вещи'
    },
    // Built-in clubs and sports (club_desc_<id>, sport_<id>_name, sport_fac_<kind>).
    'club_desc_architecture': {
      AppLanguage.tr: 'Mimari geziler, atölyeler ve öğrenci proje eleştirileri.',
      AppLanguage.en: 'Architecture trips, workshops and student project critiques.',
      AppLanguage.ru: 'Архитектурные поездки, мастер-классы и разборы студенческих проектов.'
    },
    'club_desc_art': {
      AppLanguage.tr: 'Karma teknik atölyeler ve öğrenci sergileri.',
      AppLanguage.en: 'Mixed-media workshops and student exhibitions.',
      AppLanguage.ru: 'Мастер-классы в смешанных техниках и студенческие выставки.'
    },
    'club_desc_blender': {
      AppLanguage.tr: '3D modelleme ve dijital tasarım pratiği.',
      AppLanguage.en: '3D modelling and digital design practice.',
      AppLanguage.ru: 'Практика 3D-моделирования и цифрового дизайна.'
    },
    'club_desc_bouldering': {
      AppLanguage.tr: 'Kaya tırmanışı meraklıları için düzenli çıkışlar.',
      AppLanguage.en: 'Regular outings for rock-climbing enthusiasts.',
      AppLanguage.ru: 'Регулярные выезды для любителей скалолазания.'
    },
    'club_desc_charity': {
      AppLanguage.tr: 'Sosyal sorumluluk ve bağış projeleri.',
      AppLanguage.en: 'Social responsibility and donation projects.',
      AppLanguage.ru: 'Проекты социальной ответственности и благотворительности.'
    },
    'club_desc_cinema': {
      AppLanguage.tr: 'Film gösterimleri ve tartışma geceleri.',
      AppLanguage.en: 'Film screenings and discussion nights.',
      AppLanguage.ru: 'Показы фильмов и вечера обсуждений.'
    },
    'club_desc_comic': {
      AppLanguage.tr: 'Çizgi roman ve anime kültürü etkinlikleri.',
      AppLanguage.en: 'Comic book and anime culture events.',
      AppLanguage.ru: 'Мероприятия по культуре комиксов и аниме.'
    },
    'club_desc_dance': {
      AppLanguage.tr: 'Farklı dans stillerinde açık provalar.',
      AppLanguage.en: 'Open rehearsals in different dance styles.',
      AppLanguage.ru: 'Открытые репетиции в разных танцевальных стилях.'
    },
    'club_desc_drama': {
      AppLanguage.tr: 'Oyunculuk atölyeleri ve sahne prodüksiyonları.',
      AppLanguage.en: 'Acting workshops and stage productions.',
      AppLanguage.ru: 'Актёрские мастер-классы и сценические постановки.'
    },
    'club_desc_esports': {
      AppLanguage.tr: 'Turnuvalar ve oyun tasarımı üzerine buluşmalar.',
      AppLanguage.en: 'Tournaments and meetups on game design.',
      AppLanguage.ru: 'Турниры и встречи по геймдизайну.'
    },
    'club_desc_fashion': {
      AppLanguage.tr: 'Moda tasarımı ve stil projeleri.',
      AppLanguage.en: 'Fashion design and styling projects.',
      AppLanguage.ru: 'Проекты по дизайну одежды и стилю.'
    },
    'club_desc_graffiti': {
      AppLanguage.tr: 'Sokak sanatı teknikleri ve ortak duvar projeleri.',
      AppLanguage.en: 'Street-art techniques and shared wall projects.',
      AppLanguage.ru: 'Техники уличного искусства и совместные проекты на стенах.'
    },
    'club_desc_hiphop': {
      AppLanguage.tr: 'Hip-hop dans ve müzik kültürü.',
      AppLanguage.en: 'Hip-hop dance and music culture.',
      AppLanguage.ru: 'Культура хип-хоп танцев и музыки.'
    },
    'club_desc_martial_arts': {
      AppLanguage.tr: 'Dövüş sanatları eğitimi ve pratik seansları.',
      AppLanguage.en: 'Martial arts training and practice sessions.',
      AppLanguage.ru: 'Обучение боевым искусствам и практические занятия.'
    },
    'club_desc_music': {
      AppLanguage.tr: 'Prova, jam session ve küçük performanslar.',
      AppLanguage.en: 'Rehearsals, jam sessions and small performances.',
      AppLanguage.ru: 'Репетиции, джем-сейшены и небольшие выступления.'
    },
    'club_desc_nature_sports': {
      AppLanguage.tr: 'Doğa yürüyüşü ve outdoor aktiviteler.',
      AppLanguage.en: 'Nature hikes and outdoor activities.',
      AppLanguage.ru: 'Походы на природе и активный отдых на свежем воздухе.'
    },
    'club_desc_photography': {
      AppLanguage.tr: 'Fotoğraf yürüyüşleri ve teknik atölyeler.',
      AppLanguage.en: 'Photo walks and technical workshops.',
      AppLanguage.ru: 'Фотопрогулки и технические мастер-классы.'
    },
    'club_desc_quality': {
      AppLanguage.tr: 'Kampüs kalite ve erişilebilirlik projelerine gönüllü katkı.',
      AppLanguage.en: 'Volunteer contributions to campus quality and accessibility projects.',
      AppLanguage.ru: 'Волонтёрский вклад в проекты качества и доступности кампуса.'
    },
    'sport_basketball_name': {
      AppLanguage.tr: 'Basketbol',
      AppLanguage.en: 'Basketball',
      AppLanguage.ru: 'Баскетбол'
    },
    'sport_3x3_name': {
      AppLanguage.tr: '3×3 Basketbol',
      AppLanguage.en: '3×3 Basketball',
      AppLanguage.ru: 'Баскетбол 3×3'
    },
    'sport_tennis_name': {
      AppLanguage.tr: 'Tenis',
      AppLanguage.en: 'Tennis',
      AppLanguage.ru: 'Теннис'
    },
    'sport_futsal_name': {
      AppLanguage.tr: 'Futsal',
      AppLanguage.en: 'Futsal',
      AppLanguage.ru: 'Футзал'
    },
    'sport_football_name': {
      AppLanguage.tr: 'Futbol',
      AppLanguage.en: 'Football',
      AppLanguage.ru: 'Футбол'
    },
    'sport_table_tennis_name': {
      AppLanguage.tr: 'Masa Tenisi',
      AppLanguage.en: 'Table Tennis',
      AppLanguage.ru: 'Настольный теннис'
    },
    'sport_bowling_name': {
      AppLanguage.tr: 'Bowling',
      AppLanguage.en: 'Bowling',
      AppLanguage.ru: 'Боулинг'
    },
    'sport_dart_name': {
      AppLanguage.tr: 'Dart',
      AppLanguage.en: 'Darts',
      AppLanguage.ru: 'Дартс'
    },
    'sport_billiards_name': {
      AppLanguage.tr: 'Bilardo',
      AppLanguage.en: 'Billiards',
      AppLanguage.ru: 'Бильярд'
    },
    'sport_fac_gym': {
      AppLanguage.tr: 'Spor Salonu',
      AppLanguage.en: 'Sports Hall',
      AppLanguage.ru: 'Спортзал'
    },
    'sport_fac_outdoor': {
      AppLanguage.tr: 'Açık Saha',
      AppLanguage.en: 'Outdoor Court',
      AppLanguage.ru: 'Открытая площадка'
    },
    'sport_fac_tennis_court': {
      AppLanguage.tr: 'Tenis Kortu',
      AppLanguage.en: 'Tennis Court',
      AppLanguage.ru: 'Теннисный корт'
    },
    'sport_fac_offcampus': {
      AppLanguage.tr: 'Kampüs Dışı Etkinlik',
      AppLanguage.en: 'Off-campus Activity',
      AppLanguage.ru: 'Мероприятие вне кампуса'
    },
    'sport_fac_social': {
      AppLanguage.tr: 'Sosyal Alan',
      AppLanguage.en: 'Social Area',
      AppLanguage.ru: 'Общая зона'
    },
    'home_welcome': {
      AppLanguage.tr: 'Kampüse Hoş Geldin',
      AppLanguage.en: 'Welcome to Campus',
      AppLanguage.ru: 'Добро пожаловать'
    },
    'home_tasks_left': {
      AppLanguage.tr: '{n} görev kaldı',
      AppLanguage.en: '{n} tasks left',
      AppLanguage.ru: 'Осталось заданий: {n}'
    },
    'home_off_campus': {
      AppLanguage.tr:
          'Şu an kampüs dışındasın — check-in ve canlı harita kampüs içinde çalışır.',
      AppLanguage.en:
          'You are off campus — check-in and the live map work on campus.',
      AppLanguage.ru:
          'Вы вне кампуса — check-in и карта работают на территории.'
    },
    'home_all_years': {
      AppLanguage.tr: 'Tüm Yıllar',
      AppLanguage.en: 'All Years',
      AppLanguage.ru: 'Все годы'
    },

    // Chat
    'chat_pick_person': {
      AppLanguage.tr: 'Kiminle konuşmak istersin?',
      AppLanguage.en: 'Who do you want to message?',
      AppLanguage.ru: 'Кому написать?'
    },
    'chat_title': {
      AppLanguage.tr: 'Mesajlar',
      AppLanguage.en: 'Messages',
      AppLanguage.ru: 'Сообщения'
    },
    'chat_empty': {
      AppLanguage.tr: 'Henüz mesajın yok.',
      AppLanguage.en: 'No messages yet.',
      AppLanguage.ru: 'Пока нет сообщений.'
    },
    'chat_new': {
      AppLanguage.tr: 'Yeni mesaj',
      AppLanguage.en: 'New message',
      AppLanguage.ru: 'Новое сообщение'
    },
    'chat_send_failed': {
      AppLanguage.tr: 'Mesaj gönderilemedi.',
      AppLanguage.en: 'Could not send message.',
      AppLanguage.ru: 'Не удалось отправить.'
    },
    'chat_thread_empty': {
      AppLanguage.tr: 'Henüz mesaj yok — ilk mesajı sen yaz.',
      AppLanguage.en: 'No messages yet — write the first one.',
      AppLanguage.ru: 'Пока пусто — напишите первым.'
    },
    'chat_hint': {
      AppLanguage.tr: 'Mesaj yaz...',
      AppLanguage.en: 'Write a message...',
      AppLanguage.ru: 'Напишите сообщение...'
    },
    'chat_realtime_note': {
      AppLanguage.tr:
          'Yeni mesajlar anlık gelir. Bağlantı koparsa geçmiş yenilenir.',
      AppLanguage.en:
          'New messages arrive live. History refreshes if the link drops.',
      AppLanguage.ru:
          'Новые сообщения приходят сразу. При обрыве история обновится.'
    },

    // Ask ARUCAD
    'ask_new_chat': {
      AppLanguage.tr: 'Yeni Sohbet',
      AppLanguage.en: 'New chat',
      AppLanguage.ru: 'Новый чат'
    },
    'ask_empty': {
      AppLanguage.tr: 'Henüz sohbet yok — bir soru sorarak başla.',
      AppLanguage.en: 'No chats yet — ask a question to start.',
      AppLanguage.ru: 'Чатов нет — задайте вопрос.'
    },
    'ask_hint': {
      AppLanguage.tr: 'Kampüs, ders, servis veya etkinlik hakkında sor...',
      AppLanguage.en: 'Ask about campus, classes, services or events...',
      AppLanguage.ru: 'Спросите о кампусе, учёбе, услугах или событиях...'
    },
    'ask_intro': {
      AppLanguage.tr:
          'Kampüsteki her şeyi sorabilirsin — yerler, etkinlikler, dersler, kulüpler ve servisler.',
      AppLanguage.en:
          'Ask anything about campus — places, events, classes, clubs and services.',
      AppLanguage.ru:
          'Спросите о кампусе: местах, событиях, занятиях, клубах и услугах.'
    },
    'ask_prompt_busy': {
      AppLanguage.tr: 'Şu an en yoğun yer neresi?',
      AppLanguage.en: 'Where is busiest right now?',
      AppLanguage.ru: 'Где сейчас больше всего людей?'
    },
    'ask_prompt_events': {
      AppLanguage.tr: 'Bugün hangi etkinlikler var?',
      AppLanguage.en: 'What events are on today?',
      AppLanguage.ru: 'Какие события проходят сегодня?'
    },
    'ask_prompt_library': {
      AppLanguage.tr: 'Kütüphane nerede, saat kaçta kapanıyor?',
      AppLanguage.en: 'Where is the library and when does it close?',
      AppLanguage.ru: 'Где библиотека и когда она закрывается?'
    },
    'ask_prompt_clubs': {
      AppLanguage.tr: 'Hangi kulüplere katılabilirim?',
      AppLanguage.en: 'Which clubs can I join?',
      AppLanguage.ru: 'В какие клубы можно вступить?'
    },
    'ask_directions': {
      AppLanguage.tr: 'Yol Tarifi',
      AppLanguage.en: 'Directions',
      AppLanguage.ru: 'Маршрут'
    },
    'ask_open': {
      AppLanguage.tr: 'Aç',
      AppLanguage.en: 'Open',
      AppLanguage.ru: 'Открыть'
    },
    'ask_open_360': {
      AppLanguage.tr: '360° Aç',
      AppLanguage.en: 'Open 360°',
      AppLanguage.ru: 'Открыть 360°'
    },
    'ask_conversation_load_failed': {
      AppLanguage.tr: 'Sohbet yüklenemedi. Tekrar seçerek deneyin.',
      AppLanguage.en:
          'The conversation could not be loaded. Select it again to retry.',
      AppLanguage.ru: 'Не удалось загрузить чат. Выберите его снова.'
    },
    'ask_preapply': {
      AppLanguage.tr: 'Ön Başvuru',
      AppLanguage.en: 'Pre-apply',
      AppLanguage.ru: 'Заявка'
    },
    'ask_details': {
      AppLanguage.tr: 'Detaylar',
      AppLanguage.en: 'Details',
      AppLanguage.ru: 'Подробнее'
    },
    'ask_open_club': {
      AppLanguage.tr: 'Kulübü Aç',
      AppLanguage.en: 'Open club',
      AppLanguage.ru: 'Открыть клуб'
    },
    'ask_preapply_join': {
      AppLanguage.tr: 'Ön Başvuru / Katıl',
      AppLanguage.en: 'Pre-apply / Join',
      AppLanguage.ru: 'Заявка / Вступить'
    },

    // Clubs
    'club_leave_title': {
      AppLanguage.tr: 'Kulüpten ayrıl?',
      AppLanguage.en: 'Leave this club?',
      AppLanguage.ru: 'Покинуть клуб?'
    },
    'club_leave_body': {
      AppLanguage.tr: '{name} üyeliğin sona erecek.',
      AppLanguage.en: 'Your membership in {name} will end.',
      AppLanguage.ru: 'Членство в {name} закончится.'
    },
    'club_leave': {
      AppLanguage.tr: 'Ayrıl',
      AppLanguage.en: 'Leave',
      AppLanguage.ru: 'Выйти'
    },
    'club_members_count': {
      AppLanguage.tr: '{n} üye',
      AppLanguage.en: '{n} members',
      AppLanguage.ru: '{n} участников'
    },
    'club_upcoming': {
      AppLanguage.tr: 'Yaklaşan Etkinlikler',
      AppLanguage.en: 'Upcoming Events',
      AppLanguage.ru: 'Ближайшие события'
    },
    'club_application_status': {
      AppLanguage.tr: 'Başvuru durumu',
      AppLanguage.en: 'Application status',
      AppLanguage.ru: 'Статус заявки'
    },
    'club_member_leave': {
      AppLanguage.tr: 'Üyesin · Ayrıl',
      AppLanguage.en: 'Member · Leave',
      AppLanguage.ru: 'Участник · Выйти'
    },
    'club_leaving': {
      AppLanguage.tr: 'Ayrılıyor…',
      AppLanguage.en: 'Leaving…',
      AppLanguage.ru: 'Выход…'
    },
    'club_complete_membership': {
      AppLanguage.tr: 'Üyeliği tamamla',
      AppLanguage.en: 'Complete membership',
      AppLanguage.ru: 'Завершить вступление'
    },
    'club_open_email_form': {
      AppLanguage.tr: 'E-postadaki formu aç',
      AppLanguage.en: 'Open email form',
      AppLanguage.ru: 'Открыть форму из письма'
    },
    'club_view_application': {
      AppLanguage.tr: 'Başvuruyu gör',
      AppLanguage.en: 'View application',
      AppLanguage.ru: 'Смотреть заявку'
    },
    'club_reapply': {
      AppLanguage.tr: 'Tekrar başvur',
      AppLanguage.en: 'Apply again',
      AppLanguage.ru: 'Подать снова'
    },

    // My applications
    'apps_title': {
      AppLanguage.tr: 'Başvurularım',
      AppLanguage.en: 'My Applications',
      AppLanguage.ru: 'Мои заявки'
    },
    'apps_load_failed': {
      AppLanguage.tr: 'Başvurular yüklenemedi.',
      AppLanguage.en: 'Could not load applications.',
      AppLanguage.ru: 'Не удалось загрузить заявки.'
    },
    'apps_empty': {
      AppLanguage.tr: 'Henüz bir başvurunuz yok.',
      AppLanguage.en: 'You have no applications yet.',
      AppLanguage.ru: 'Заявок пока нет.'
    },
    'apps_form': {
      AppLanguage.tr: 'Form',
      AppLanguage.en: 'Form',
      AppLanguage.ru: 'Форма'
    },

    // Need help / services hub
    'help_campus_services': {
      AppLanguage.tr: 'Kampüs Hizmetleri',
      AppLanguage.en: 'Campus Services',
      AppLanguage.ru: 'Услуги кампуса'
    },
    'help_campus_services_sub': {
      AppLanguage.tr:
          'Öğrenci İşleri, PDR, kariyer, yurt, IT ve diğer birimler.',
      AppLanguage.en:
          'Student Affairs, counseling, career, housing, IT and more.',
      AppLanguage.ru:
          'Студенческий отдел, консультации, карьера, общежитие, IT и др.'
    },
    'help_services_search': {
      AppLanguage.tr: 'Hizmet ara',
      AppLanguage.en: 'Search services',
      AppLanguage.ru: 'Поиск услуг'
    },
    'help_services_filter': {
      AppLanguage.tr: 'Filtrele',
      AppLanguage.en: 'Filter',
      AppLanguage.ru: 'Фильтр'
    },
    'help_services_empty': {
      AppLanguage.tr: 'Hizmet bulunamadı',
      AppLanguage.en: 'No services found',
      AppLanguage.ru: 'Услуги не найдены'
    },
    'help_book_appointment': {
      AppLanguage.tr: 'Randevu al',
      AppLanguage.en: 'Book appointment',
      AppLanguage.ru: 'Записаться'
    },
    'help_book_appointment_sub': {
      AppLanguage.tr: 'Öğretim elemanı veya birim ile slot seç',
      AppLanguage.en: 'Pick a slot with staff or a unit',
      AppLanguage.ru: 'Выберите слот у сотрудника или отдела'
    },

    // Apply sheet
    'apply_how': {
      AppLanguage.tr: 'Nasıl katılmak istiyorsun?',
      AppLanguage.en: 'How do you want to join?',
      AppLanguage.ru: 'Как хотите участвовать?'
    },
    'apply_received': {
      AppLanguage.tr: 'Başvurunuz Alındı ✓',
      AppLanguage.en: 'Application received ✓',
      AppLanguage.ru: 'Заявка получена ✓'
    },
    'apply_already_member': {
      AppLanguage.tr: 'Zaten Katılımcısınız',
      AppLanguage.en: 'Already joined',
      AppLanguage.ru: 'Вы уже участник'
    },
    'apply_revision': {
      AppLanguage.tr: 'Revizyon Bekleniyor',
      AppLanguage.en: 'Revision requested',
      AppLanguage.ru: 'Нужна доработка'
    },
    'apply_reviewing': {
      AppLanguage.tr: 'Başvurunuz İnceleniyor',
      AppLanguage.en: 'Under review',
      AppLanguage.ru: 'На рассмотрении'
    },
    'apply_failed_title': {
      AppLanguage.tr: 'Başvuru Gönderilemedi',
      AppLanguage.en: 'Could not submit',
      AppLanguage.ru: 'Не удалось отправить'
    },
    'apply_failed_generic': {
      AppLanguage.tr: 'Bir şeyler ters gitti. Lütfen tekrar dene.',
      AppLanguage.en: 'Something went wrong. Please try again.',
      AppLanguage.ru: 'Что-то пошло не так. Попробуйте ещё раз.'
    },
    'apply_go_listing': {
      AppLanguage.tr: 'İlana Git',
      AppLanguage.en: 'Go to listing',
      AppLanguage.ru: 'К объявлению'
    },

    // Shared actions. Worth having once: these appear in a dozen dialogs,
    // and a per-screen copy is how translations drift apart.
    'act_cancel': {
      AppLanguage.tr: 'Vazgeç',
      AppLanguage.en: 'Cancel',
      AppLanguage.ru: 'Отмена'
    },
    'act_save': {
      AppLanguage.tr: 'Kaydet',
      AppLanguage.en: 'Save',
      AppLanguage.ru: 'Сохранить'
    },
    'act_send': {
      AppLanguage.tr: 'Gönder',
      AppLanguage.en: 'Send',
      AppLanguage.ru: 'Отправить'
    },
    'act_edit': {
      AppLanguage.tr: 'Düzenle',
      AppLanguage.en: 'Edit',
      AppLanguage.ru: 'Изменить'
    },
    'act_create': {
      AppLanguage.tr: 'Oluştur',
      AppLanguage.en: 'Create',
      AppLanguage.ru: 'Создать'
    },
    'act_apply': {
      AppLanguage.tr: 'Başvur',
      AppLanguage.en: 'Apply',
      AppLanguage.ru: 'Подать заявку'
    },
    'act_report': {
      AppLanguage.tr: 'Şikayet et',
      AppLanguage.en: 'Report',
      AppLanguage.ru: 'Пожаловаться'
    },
    'act_undoable': {
      AppLanguage.tr: 'Bu işlem geri alınamaz.',
      AppLanguage.en: 'This cannot be undone.',
      AppLanguage.ru: 'Это действие необратимо.'
    },
    'act_server_unreachable': {
      AppLanguage.tr: 'Sunucuya ulaşılamadı. Tekrar dene.',
      AppLanguage.en: 'Could not reach the server. Try again.',
      AppLanguage.ru: 'Сервер недоступен. Попробуйте снова.'
    },
    'act_report_sent': {
      AppLanguage.tr: 'Şikayet alındı. Moderasyon ekibi inceleyecek.',
      AppLanguage.en: 'Report received. The moderation team will review it.',
      AppLanguage.ru: 'Жалоба принята. Команда модерации её рассмотрит.'
    },
    'act_report_failed': {
      AppLanguage.tr: 'Şikayet gönderilemedi. Tekrar deneyin.',
      AppLanguage.en: 'Could not send the report. Please try again.',
      AppLanguage.ru: 'Не удалось отправить жалобу. Попробуйте снова.'
    },

    // Social — profile
    'sp_edit_post': {
      AppLanguage.tr: 'Gönderiyi düzenle',
      AppLanguage.en: 'Edit post',
      AppLanguage.ru: 'Редактировать пост'
    },
    'sp_delete_post_q': {
      AppLanguage.tr: 'Gönderi silinsin mi?',
      AppLanguage.en: 'Delete this post?',
      AppLanguage.ru: 'Удалить пост?'
    },
    'sp_archived': {
      AppLanguage.tr: 'Gönderi arşive alındı.',
      AppLanguage.en: 'Post archived.',
      AppLanguage.ru: 'Пост в архиве.'
    },
    'sp_archive_failed': {
      AppLanguage.tr: 'Arşivlenemedi.',
      AppLanguage.en: 'Could not archive.',
      AppLanguage.ru: 'Не удалось архивировать.'
    },
    'sp_unarchived': {
      AppLanguage.tr: 'Gönderi arşivden kaldırıldı.',
      AppLanguage.en: 'Post removed from archive.',
      AppLanguage.ru: 'Пост убран из архива.'
    },
    'sp_unarchive_failed': {
      AppLanguage.tr: 'Arşivden kaldırılamadı.',
      AppLanguage.en: 'Could not remove from archive.',
      AppLanguage.ru: 'Не удалось убрать из архива.'
    },
    'sp_unarchive': {
      AppLanguage.tr: 'Arşivden kaldır',
      AppLanguage.en: 'Remove from archive',
      AppLanguage.ru: 'Убрать из архива'
    },
    'sp_archive': {
      AppLanguage.tr: 'Arşive al',
      AppLanguage.en: 'Archive',
      AppLanguage.ru: 'В архив'
    },
    'sp_change_photo': {
      AppLanguage.tr: 'Fotoğrafı değiştir',
      AppLanguage.en: 'Change photo',
      AppLanguage.ru: 'Сменить фото'
    },
    'sp_photo_source': {
      AppLanguage.tr: 'Kameradan çek / Galeriden seç',
      AppLanguage.en: 'Take a photo / Choose from gallery',
      AppLanguage.ru: 'Снять / Выбрать из галереи'
    },
    'sp_photo_failed': {
      AppLanguage.tr: 'Profil fotoğrafı kaydedilemedi',
      AppLanguage.en: 'Could not save the profile photo',
      AppLanguage.ru: 'Не удалось сохранить фото профиля'
    },
    'sp_edit_profile': {
      AppLanguage.tr: 'Profili Düzenle',
      AppLanguage.en: 'Edit Profile',
      AppLanguage.ru: 'Редактировать профиль'
    },
    'sp_department': {
      AppLanguage.tr: 'Bölüm',
      AppLanguage.en: 'Department',
      AppLanguage.ru: 'Факультет'
    },
    'sp_year': {
      AppLanguage.tr: 'Sınıf',
      AppLanguage.en: 'Year',
      AppLanguage.ru: 'Курс'
    },
    'sp_university': {
      AppLanguage.tr: 'Üniversite',
      AppLanguage.en: 'University',
      AppLanguage.ru: 'Университет'
    },
    'sp_clubs_hint': {
      AppLanguage.tr: 'Kulüpler (her satıra bir tane)',
      AppLanguage.en: 'Clubs (one per line)',
      AppLanguage.ru: 'Клубы (по одному в строке)'
    },
    'sp_achievements_hint': {
      AppLanguage.tr: 'Başarılar (her satıra bir tane)',
      AppLanguage.en: 'Achievements (one per line)',
      AppLanguage.ru: 'Достижения (по одному в строке)'
    },
    'sp_projects_hint': {
      AppLanguage.tr: 'Projeler (her satıra bir tane)',
      AppLanguage.en: 'Projects (one per line)',
      AppLanguage.ru: 'Проекты (по одному в строке)'
    },
    'sp_following_empty': {
      AppLanguage.tr: 'Henüz kimseyi takip etmiyorsun.',
      AppLanguage.en: 'You are not following anyone yet.',
      AppLanguage.ru: 'Вы пока ни на кого не подписаны.'
    },
    'sp_block_toggled': {
      AppLanguage.tr: 'Engel durumu güncellendi',
      AppLanguage.en: 'Block status updated',
      AppLanguage.ru: 'Статус блокировки обновлён'
    },
    'sp_report_user_q': {
      AppLanguage.tr: 'Bu kullanıcıyı şikayet etmek istiyor musun?',
      AppLanguage.en: 'Do you want to report this user?',
      AppLanguage.ru: 'Пожаловаться на этого пользователя?'
    },
    'sp_block_toggle': {
      AppLanguage.tr: 'Engelle / Engeli kaldır',
      AppLanguage.en: 'Block / Unblock',
      AppLanguage.ru: 'Заблокировать / Разблокировать'
    },
    'sp_posts_count': {
      AppLanguage.tr: 'Gönderi',
      AppLanguage.en: 'Posts',
      AppLanguage.ru: 'Посты'
    },
    'sp_followers': {
      AppLanguage.tr: 'Takipçi',
      AppLanguage.en: 'Followers',
      AppLanguage.ru: 'Подписчики'
    },
    // The stat beside it was the literal string 'Takip', so an English or
    // Russian profile read "Posts / Followers / Takip".
    'sp_following': {
      AppLanguage.tr: 'Takip',
      AppLanguage.en: 'Following',
      AppLanguage.ru: 'Подписки'
    },
    // "{name} · 5 dk önce check-in yaptı" — the whole sentence was built
    // in Turkish in campus_live_map.dart, elapsed time included.
    'legal_public_url': {
      AppLanguage.tr: 'Herkese açık adres',
      AppLanguage.en: 'Public address',
      AppLanguage.ru: 'Публичный адрес'
    },
    'story_frame_fill': {
      AppLanguage.tr: 'Doldur',
      AppLanguage.en: 'Fill',
      AppLanguage.ru: 'Заполнить'
    },
    'story_frame_fit': {
      AppLanguage.tr: 'Sığdır',
      AppLanguage.en: 'Fit',
      AppLanguage.ru: 'Вместить'
    },
    'story_frame_hint': {
      AppLanguage.tr:
          'Yakınlaştırmak için parmaklarınızı kullanın, konumlandırmak için sürükleyin',
      AppLanguage.en: 'Pinch to zoom, drag to position',
      AppLanguage.ru:
          'Сведите пальцы для масштаба, перетащите чтобы переместить'
    },
    'social_remove_photo': {
      AppLanguage.tr: 'Fotoğrafı kaldır',
      AppLanguage.en: 'Remove photo',
      AppLanguage.ru: 'Убрать фото'
    },
    'consent_title': {
      AppLanguage.tr: 'Gizliliğiniz ve Güvenliğiniz',
      AppLanguage.en: 'Your Privacy & Safety',
      AppLanguage.ru: 'Ваша конфиденциальность и безопасность'
    },
    'consent_subtitle': {
      AppLanguage.tr: 'Öğrencilere güvenli ve saygılı bir topluluk sunmayı '
          'taahhüt ediyoruz.',
      AppLanguage.en: 'We are committed to providing students with a safe and '
          'respectful community.',
      AppLanguage.ru: 'Мы стремимся дать студентам безопасное и уважительное '
          'сообщество.'
    },
    'consent_moderation_heading': {
      AppLanguage.tr: 'Moderasyon nasıl işler',
      AppLanguage.en: 'How moderation works',
      AppLanguage.ru: 'Как работает модерация'
    },
    'consent_moderation_automated': {
      AppLanguage.tr: 'Paylaşımlar otomatik güvenlik sistemleri tarafından '
          'denetlenebilir.',
      AppLanguage.en: 'Posts may be checked by automated safety systems.',
      AppLanguage.ru: 'Публикации могут проверяться автоматизированными '
          'системами безопасности.'
    },
    'consent_moderation_reviewers': {
      AppLanguage.tr: 'Yetkili moderatörler bildirilen içerikleri '
          'inceleyebilir.',
      AppLanguage.en: 'Authorized moderators may review reported content.',
      AppLanguage.ru: 'Уполномоченные модераторы могут рассматривать контент, '
          'на который поступили жалобы.'
    },
    'consent_moderation_referral': {
      AppLanguage.tr: 'Ciddi ihlaller üniversite birimlerine iletilebilir.',
      AppLanguage.en: 'Serious violations may be referred to university '
          'authorities.',
      AppLanguage.ru: 'Серьёзные нарушения могут быть переданы органам '
          'университета.'
    },
    'consent_privacy_link': {
      AppLanguage.tr: 'Gizlilik Politikası',
      AppLanguage.en: 'Privacy Policy',
      AppLanguage.ru: 'Политика конфиденциальности'
    },
    'consent_guidelines_link': {
      AppLanguage.tr: 'Topluluk Kuralları',
      AppLanguage.en: 'Community Guidelines',
      AppLanguage.ru: 'Правила сообщества'
    },
    'consent_accept': {
      AppLanguage.tr: 'Gizlilik Politikasını ve Topluluk Kurallarını okudum '
          've kabul ediyorum.',
      AppLanguage.en: 'I have read and agree to the Privacy Policy and '
          'Community Guidelines.',
      AppLanguage.ru: 'Я прочитал(а) и принимаю Политику конфиденциальности и '
          'Правила сообщества.'
    },
    'consent_continue': {
      AppLanguage.tr: 'Devam et',
      AppLanguage.en: 'Continue',
      AppLanguage.ru: 'Продолжить'
    },
    'consent_updated_title': {
      AppLanguage.tr: 'Politikamız güncellendi',
      AppLanguage.en: 'Our policy has been updated',
      AppLanguage.ru: 'Наша политика обновлена'
    },
    'consent_updated_body': {
      AppLanguage.tr: 'Gizlilik Politikası ve Topluluk Kuralları değişti. '
          'Devam etmeden önce lütfen yeni metni okuyup kabul edin.',
      AppLanguage.en: 'The Privacy Policy and Community Guidelines have '
          'changed. Please read and accept the new text before continuing.',
      AppLanguage.ru: 'Политика конфиденциальности и Правила сообщества '
          'изменились. Пожалуйста, прочитайте и примите новый текст, прежде '
          'чем продолжить.'
    },
    'time_yesterday': {
      AppLanguage.tr: 'Dün',
      AppLanguage.en: 'Yesterday',
      AppLanguage.ru: 'Вчера'
    },
    'map_checkin_by': {
      AppLanguage.tr: 'check-in yaptı',
      AppLanguage.en: 'checked in',
      AppLanguage.ru: 'отметился'
    },
    'sp_open_settings': {
      AppLanguage.tr: 'Ayarları aç',
      AppLanguage.en: 'Open settings',
      AppLanguage.ru: 'Открыть настройки'
    },
    'sp_private': {
      AppLanguage.tr:
          'Bu profil gizli. İçeriği yalnızca takipçileri görebilir.',
      AppLanguage.en:
          'This profile is private. Only followers can see its content.',
      AppLanguage.ru:
          'Это закрытый профиль. Содержимое видят только подписчики.'
    },
    'sp_posts_tab': {
      AppLanguage.tr: 'Gönderiler',
      AppLanguage.en: 'Posts',
      AppLanguage.ru: 'Посты'
    },
    'sp_archive_tab': {
      AppLanguage.tr: 'Arşivlerim',
      AppLanguage.en: 'My archive',
      AppLanguage.ru: 'Мой архив'
    },
    'sp_no_checkins': {
      AppLanguage.tr: 'Henüz check-in yapılmadı.',
      AppLanguage.en: 'No check-ins yet.',
      AppLanguage.ru: 'Отметок пока нет.'
    },
    'sp_no_saved': {
      AppLanguage.tr: 'Henüz kaydedilen gönderi yok.',
      AppLanguage.en: 'No saved posts yet.',
      AppLanguage.ru: 'Сохранённых постов пока нет.'
    },
    'sp_achievements': {
      AppLanguage.tr: 'Başarılar',
      AppLanguage.en: 'Achievements',
      AppLanguage.ru: 'Достижения'
    },

    // Place detail
    'pd_show_on_map': {
      AppLanguage.tr: 'Haritada göster',
      AppLanguage.en: 'Show on map',
      AppLanguage.ru: 'Показать на карте'
    },
    'pd_no_photos': {
      AppLanguage.tr: 'Bu oturumda henüz fotoğraf eklenmedi',
      AppLanguage.en: 'No photos added in this session yet',
      AppLanguage.ru: 'В этой сессии фото ещё не добавлены'
    },
    'pd_no_reviews': {
      AppLanguage.tr: 'Henüz yorum yok · ilk yorumu sen ekle.',
      AppLanguage.en: 'No reviews yet · be the first.',
      AppLanguage.ru: 'Отзывов пока нет · будьте первым.'
    },
    'pd_no_checkins': {
      AppLanguage.tr: 'Bu yerde henüz yakın zamanda check-in yok.',
      AppLanguage.en: 'No recent check-ins here yet.',
      AppLanguage.ru: 'Недавних отметок здесь пока нет.'
    },
    'pd_checkin_on_campus_only': {
      AppLanguage.tr:
          'Check-in yalnızca ARUCAD kampüs sınırları içinde yapılabilir.',
      AppLanguage.en: 'Check-in is only possible inside the ARUCAD campus.',
      AppLanguage.ru: 'Отметиться можно только на территории кампуса ARUCAD.'
    },
    'pd_checkin_ok': {
      AppLanguage.tr: 'Check-in başarılı olacak',
      AppLanguage.en: 'Check-in will succeed',
      AppLanguage.ru: 'Отметка пройдёт успешно'
    },
    'pd_xp_once': {
      AppLanguage.tr: 'XP bir kez verilir. Sosyal paylaşım isteğe bağlı.',
      AppLanguage.en: 'XP is awarded once. Sharing is optional.',
      AppLanguage.ru: 'XP начисляется один раз. Публикация — по желанию.'
    },
    'pd_not_in_feed': {
      AppLanguage.tr: 'Akışa düşmez · +10 XP',
      AppLanguage.en: 'Not posted to the feed · +10 XP',
      AppLanguage.ru: 'Не попадёт в ленту · +10 XP'
    },
    'pd_share_social': {
      AppLanguage.tr: 'Sosyalde paylaş',
      AppLanguage.en: 'Share on Social',
      AppLanguage.ru: 'Поделиться в соцсети'
    },
    'pd_checkin_failed': {
      AppLanguage.tr: 'Check-in kaydedilemedi. Lütfen tekrar dene.',
      AppLanguage.en: 'Could not save the check-in. Please try again.',
      AppLanguage.ru: 'Не удалось сохранить отметку. Попробуйте снова.'
    },
    'pd_location_off': {
      AppLanguage.tr: 'Konum servisi kapalı — check-in için açmalısın.',
      AppLanguage.en: 'Location services are off — turn them on to check in.',
      AppLanguage.ru: 'Геолокация выключена — включите её, чтобы отметиться.'
    },
    'pd_location_denied': {
      AppLanguage.tr: 'Konum izni yok — check-in yapılamaz.',
      AppLanguage.en: 'No location permission — cannot check in.',
      AppLanguage.ru: 'Нет доступа к геолокации — отметка невозможна.'
    },
    'pd_location_failed': {
      AppLanguage.tr: 'Konum alınamadı — check-in yapılamaz.',
      AppLanguage.en: 'Could not get your location — cannot check in.',
      AppLanguage.ru:
          'Не удалось определить местоположение — отметка невозможна.'
    },
    'pd_too_far': {
      AppLanguage.tr:
          'Bu mekâna çok uzaksın (~{d} m). Check-in için {r} m içinde olmalısın.',
      AppLanguage.en:
          'You are too far from this place (~{d} m). You must be within {r} m to check in.',
      AppLanguage.ru:
          'Вы слишком далеко (~{d} м). Для отметки нужно быть в пределах {r} м.'
    },
    'pd_rate_place': {
      AppLanguage.tr: '{name} için puan ver',
      AppLanguage.en: 'Rate {name}',
      AppLanguage.ru: 'Оценить {name}'
    },
    'pd_review_thanks': {
      AppLanguage.tr: 'Yorumun eklendi, teşekkürler!',
      AppLanguage.en: 'Your review was added, thank you!',
      AppLanguage.ru: 'Ваш отзыв добавлен, спасибо!'
    },
    'pd_report_place': {
      AppLanguage.tr: 'Bu yeri şikayet et',
      AppLanguage.en: 'Report this place',
      AppLanguage.ru: 'Пожаловаться на это место'
    },
    'pd_note_optional': {
      AppLanguage.tr: 'Ek açıklama (opsiyonel)',
      AppLanguage.en: 'Additional note (optional)',
      AppLanguage.ru: 'Примечание (необязательно)'
    },
    'pd_report_received': {
      AppLanguage.tr: 'Şikayetin alındı, kampüs ekibine iletilecek.',
      AppLanguage.en:
          'Your report was received and will reach the campus team.',
      AppLanguage.ru: 'Жалоба принята и будет передана команде кампуса.'
    },
    'pd_photo_added': {
      AppLanguage.tr: 'Fotoğraf eklendi',
      AppLanguage.en: 'Photo added',
      AppLanguage.ru: 'Фото добавлено'
    },

    // Social feed
    'sf_search_hint': {
      AppLanguage.tr: 'Öğrenci, ders, konu veya #hashtag ara...',
      AppLanguage.en: 'Search students, courses, topics or #hashtags...',
      AppLanguage.ru: 'Поиск студентов, курсов, тем или #хэштегов...'
    },
    'sf_clear_search': {
      AppLanguage.tr: 'Aramayı temizle',
      AppLanguage.en: 'Clear search',
      AppLanguage.ru: 'Очистить поиск'
    },
    'sf_like_failed': {
      AppLanguage.tr: 'Beğeni kaydedilemedi.',
      AppLanguage.en: 'Could not save the like.',
      AppLanguage.ru: 'Не удалось сохранить отметку «нравится».'
    },
    'sf_place_failed': {
      AppLanguage.tr: 'Mekân açılamadı.',
      AppLanguage.en: 'Could not open the place.',
      AppLanguage.ru: 'Не удалось открыть место.'
    },
    'sf_pin_failed': {
      AppLanguage.tr: 'Pin işlemi başarısız',
      AppLanguage.en: 'Could not pin the post',
      AppLanguage.ru: 'Не удалось закрепить пост'
    },
    'sf_viewers': {
      AppLanguage.tr: 'Görenler',
      AppLanguage.en: 'Viewers',
      AppLanguage.ru: 'Просмотры'
    },
    'sf_no_viewers': {
      AppLanguage.tr: 'Henüz kimse görmedi.',
      AppLanguage.en: 'Nobody has seen it yet.',
      AppLanguage.ru: 'Пока никто не видел.'
    },
    'sf_official': {
      AppLanguage.tr: 'RESMİ',
      AppLanguage.en: 'OFFICIAL',
      AppLanguage.ru: 'ОФИЦИАЛЬНО'
    },

    // Chat
    'ch_search_name': {
      AppLanguage.tr: 'İsim ara...',
      AppLanguage.en: 'Search a name...',
      AppLanguage.ru: 'Поиск по имени...'
    },
    'ch_no_match': {
      AppLanguage.tr: 'Eşleşen kimse yok',
      AppLanguage.en: 'No matches',
      AppLanguage.ru: 'Совпадений нет'
    },
    'ch_group_name': {
      AppLanguage.tr: 'Grup adı',
      AppLanguage.en: 'Group name',
      AppLanguage.ru: 'Название группы'
    },
    'ch_group_failed': {
      AppLanguage.tr: 'Grup oluşturulamadı. Sunucuya ulaşılamadı.',
      AppLanguage.en: 'Could not create the group. The server was unreachable.',
      AppLanguage.ru: 'Не удалось создать группу. Сервер недоступен.'
    },
    'ch_muted': {
      AppLanguage.tr: 'Sessize alındı',
      AppLanguage.en: 'Muted',
      AppLanguage.ru: 'Звук отключён'
    },
    'ch_mute_toggle': {
      AppLanguage.tr: 'Sessize al / Aç',
      AppLanguage.en: 'Mute / Unmute',
      AppLanguage.ru: 'Отключить / включить звук'
    },
    'ch_archive_toggle': {
      AppLanguage.tr: 'Arşive al / Çıkar',
      AppLanguage.en: 'Archive / Unarchive',
      AppLanguage.ru: 'В архив / из архива'
    },
    'ch_restrict_toggle': {
      AppLanguage.tr: 'Kısıtla / Kaldır',
      AppLanguage.en: 'Restrict / Unrestrict',
      AppLanguage.ru: 'Ограничить / снять'
    },

    // Career hub
    'cr_expertise': {
      AppLanguage.tr: 'Uzmanlık alanı',
      AppLanguage.en: 'Area of expertise',
      AppLanguage.ru: 'Область экспертизы'
    },
    'cr_view_cv': {
      AppLanguage.tr: 'CV görüntüle',
      AppLanguage.en: 'View CV',
      AppLanguage.ru: 'Посмотреть резюме'
    },
    'cr_cv_failed': {
      AppLanguage.tr: 'CV açılamadı',
      AppLanguage.en: 'Could not open the CV',
      AppLanguage.ru: 'Не удалось открыть резюме'
    },
    'cr_seeking_internship': {
      AppLanguage.tr: 'Staj arıyorum',
      AppLanguage.en: 'Looking for an internship',
      AppLanguage.ru: 'Ищу стажировку'
    },
    'cr_seeking_job': {
      AppLanguage.tr: 'İş arıyorum',
      AppLanguage.en: 'Looking for a job',
      AppLanguage.ru: 'Ищу работу'
    },
    'cr_office': {
      AppLanguage.tr: 'ARUCAD Kariyer ve Mezun Ofisi',
      AppLanguage.en: 'ARUCAD Career and Alumni Office',
      AppLanguage.ru: 'Офис карьеры и выпускников ARUCAD'
    },
    'cr_opportunities': {
      AppLanguage.tr: 'Fırsatlar',
      AppLanguage.en: 'Opportunities',
      AppLanguage.ru: 'Возможности'
    },
    'cr_search_opportunity': {
      AppLanguage.tr: 'Fırsat ara',
      AppLanguage.en: 'Search opportunities',
      AppLanguage.ru: 'Поиск возможностей'
    },
    'cr_no_listings': {
      AppLanguage.tr: 'Bu kategoride şu an ilan yok.',
      AppLanguage.en: 'No listings in this category right now.',
      AppLanguage.ru: 'В этой категории сейчас нет объявлений.'
    },
    'cr_consulting': {
      AppLanguage.tr: 'Bireysel Danışmanlık',
      AppLanguage.en: 'One-to-one consulting',
      AppLanguage.ru: 'Индивидуальные консультации'
    },
    'cr_no_consulting': {
      AppLanguage.tr: 'Şu an açık danışmanlık yok.',
      AppLanguage.en: 'No consulting slots are open right now.',
      AppLanguage.ru: 'Сейчас нет открытых консультаций.'
    },
    'cr_service_details': {
      AppLanguage.tr: 'Hizmet Detayları',
      AppLanguage.en: 'Service details',
      AppLanguage.ru: 'Детали услуги'
    },

    // Create your own activity
    'ca_submitted': {
      AppLanguage.tr:
          'Başvurunuz bölüm başkanına gönderilmiştir. Detaylı işlem için e-postanıza iletilen formu doldurmanız gerekmektedir.',
      AppLanguage.en:
          'Your request was sent to the department head. Please complete the form emailed to you to continue.',
      AppLanguage.ru:
          'Заявка отправлена заведующему кафедрой. Заполните форму, отправленную вам по почте.'
    },
    'ca_title_screen': {
      AppLanguage.tr: 'Kendi Aktiviteni Oluştur',
      AppLanguage.en: 'Create Your Own Activity',
      AppLanguage.ru: 'Создай свою активность'
    },
    'ca_form_failed': {
      AppLanguage.tr: 'Form yüklenemedi. Bağlantını kontrol et.',
      AppLanguage.en: 'Could not load the form. Check your connection.',
      AppLanguage.ru: 'Не удалось загрузить форму. Проверьте соединение.'
    },
    'ca_title': {
      AppLanguage.tr: 'Başlık',
      AppLanguage.en: 'Title',
      AppLanguage.ru: 'Название'
    },
    'ca_place': {
      AppLanguage.tr: 'Mekân (sadece kayıtlı yerler)',
      AppLanguage.en: 'Place (registered places only)',
      AppLanguage.ru: 'Место (только зарегистрированные)'
    },
    'ca_place_busy': {
      AppLanguage.tr: 'Bu mekân o gün şu saatlerde dolu:',
      AppLanguage.en: 'This place is already booked that day at:',
      AppLanguage.ru: 'В этот день место занято в:'
    },
    'ca_head': {
      AppLanguage.tr: 'Bölüm başkanı (onaylayan)',
      AppLanguage.en: 'Department head (approver)',
      AppLanguage.ru: 'Заведующий кафедрой (утверждает)'
    },
    'ca_no_head': {
      AppLanguage.tr: 'Aktif bölüm başkanı bulunamadı.',
      AppLanguage.en: 'No active department head was found.',
      AppLanguage.ru: 'Активный заведующий кафедрой не найден.'
    },
    'ca_description': {
      AppLanguage.tr: 'Açıklama',
      AppLanguage.en: 'Description',
      AppLanguage.ru: 'Описание'
    },
    'ca_intro': {
      AppLanguage.tr: 'Önerin bölüm başkanının onayına gider. Onaylandığında kampüs takviminde herkese görünür.',
      AppLanguage.en: 'Your proposal goes to the department head for approval. Once approved, it appears on the campus calendar for everyone.',
      AppLanguage.ru: 'Предложение уйдёт на утверждение заведующему кафедрой. После одобрения оно появится в календаре кампуса.'
    },
    'ca_section_details': {
      AppLanguage.tr: 'Etkinlik bilgileri',
      AppLanguage.en: 'Activity details',
      AppLanguage.ru: 'Детали активности'
    },
    'ca_section_place_time': {
      AppLanguage.tr: 'Yer ve zaman',
      AppLanguage.en: 'Place and time',
      AppLanguage.ru: 'Место и время'
    },
    'ca_section_approval': {
      AppLanguage.tr: 'Onay',
      AppLanguage.en: 'Approval',
      AppLanguage.ru: 'Утверждение'
    },
    'ca_date': {
      AppLanguage.tr: 'Tarih',
      AppLanguage.en: 'Date',
      AppLanguage.ru: 'Дата'
    },
    'ca_date_pick': {
      AppLanguage.tr: 'Tarih seç',
      AppLanguage.en: 'Choose a date',
      AppLanguage.ru: 'Выберите дату'
    },
    'ca_time_pick': {
      AppLanguage.tr: 'Saat (isteğe bağlı)',
      AppLanguage.en: 'Time (optional)',
      AppLanguage.ru: 'Время (необязательно)'
    },
    'ca_time_clear': {
      AppLanguage.tr: 'Saati kaldır',
      AppLanguage.en: 'Clear time',
      AppLanguage.ru: 'Убрать время'
    },
    'ca_category': {
      AppLanguage.tr: 'Kategori',
      AppLanguage.en: 'Category',
      AppLanguage.ru: 'Категория'
    },
    'ca_submit': {
      AppLanguage.tr: 'Onaya Gönder',
      AppLanguage.en: 'Send for approval',
      AppLanguage.ru: 'Отправить на утверждение'
    },
    'ca_submitting': {
      AppLanguage.tr: 'Gönderiliyor…',
      AppLanguage.en: 'Sending…',
      AppLanguage.ru: 'Отправка…'
    },
    'ca_required': {
      AppLanguage.tr: 'Başlık, mekân ve bölüm başkanı seçimi zorunlu.',
      AppLanguage.en: 'Title, place and department head are required.',
      AppLanguage.ru: 'Укажите название, место и заведующего кафедрой.'
    },
    'ca_failed': {
      AppLanguage.tr: 'Gönderilemedi. Lütfen tekrar dene.',
      AppLanguage.en: 'Could not send. Please try again.',
      AppLanguage.ru: 'Не удалось отправить. Попробуйте ещё раз.'
    },

    'bd_use_map': {
      AppLanguage.tr:
          'Harita için Ana Sayfa veya Keşfet → Kampüs Haritası’nı kullan.',
      AppLanguage.en: 'For the map, use Home or Discover → Campus Map.',
      AppLanguage.ru: 'Для карты откройте Главная или Обзор → Карта кампуса.'
    },

    // Campus live map
    'clm_zones': {
      AppLanguage.tr: 'Bölgeler',
      AppLanguage.en: 'Zones',
      AppLanguage.ru: 'Зоны'
    },
    'clm_busy': {
      AppLanguage.tr: 'Yoğun',
      AppLanguage.en: 'Busy',
      AppLanguage.ru: 'Много людей'
    },
    'clm_quiet': {
      AppLanguage.tr: 'Sakin',
      AppLanguage.en: 'Quiet',
      AppLanguage.ru: 'Свободно'
    },
    'clm_moderate': {
      AppLanguage.tr: 'Orta',
      AppLanguage.en: 'Moderate',
      AppLanguage.ru: 'Средне'
    },
    // Citations under an Ask answer. The backend reports which pages and
    // internal tables it retrieved; this labels them.
    'ask_sources_title': {
      AppLanguage.tr: 'Kaynaklar',
      AppLanguage.en: 'Sources',
      AppLanguage.ru: 'Источники'
    },
    'ask_source_open_failed': {
      AppLanguage.tr: 'Kaynak açılamadı.',
      AppLanguage.en: 'Could not open the source.',
      AppLanguage.ru: 'Не удалось открыть источник.'
    },
    'clm_map_info': {
      AppLanguage.tr: 'Harita bilgisi',
      AppLanguage.en: 'Map info',
      AppLanguage.ru: 'О карте'
    },
    'clm_map_information': {
      AppLanguage.tr: 'Harita Bilgileri',
      AppLanguage.en: 'Map Information',
      AppLanguage.ru: 'Информация о карте'
    },
    'clm_online_count': {
      AppLanguage.tr: '{count} çevrimiçi',
      AppLanguage.en: '{count} online',
      AppLanguage.ru: '{count} в сети'
    },
    'clm_shuttle_times': {
      AppLanguage.tr: 'Servis Güzergâhları',
      AppLanguage.en: 'Shuttle Routes',
      AppLanguage.ru: 'Маршруты автобусов'
    },
    'clm_shuttle_outbound': {
      AppLanguage.tr: 'Gidiş',
      AppLanguage.en: 'Outbound',
      AppLanguage.ru: 'Туда'
    },
    'clm_shuttle_return': {
      AppLanguage.tr: 'Dönüş',
      AppLanguage.en: 'Return',
      AppLanguage.ru: 'Обратно'
    },
    // Live crowd — real location pings, not check-ins. See LiveCrowd on
    // the backend for what is counted and what is refused.
    'clm_busiest_now': {
      AppLanguage.tr: 'Şu an en kalabalık',
      AppLanguage.en: 'Busiest right now',
      AppLanguage.ru: 'Сейчас многолюдно'
    },
    'clm_people_count': {
      AppLanguage.tr: '{count} kişi',
      AppLanguage.en: '{count} people',
      AppLanguage.ru: '{count} чел.'
    },
    'clm_people_on_campus': {
      AppLanguage.tr: 'Kampüste {count} kişi',
      AppLanguage.en: '{count} people on campus',
      AppLanguage.ru: 'На кампусе {count} чел.'
    },
    'clm_crowd_window': {
      AppLanguage.tr: 'Son {minutes} dakika',
      AppLanguage.en: 'Last {minutes} minutes',
      AppLanguage.ru: 'За последние {minutes} мин.'
    },
    'clm_crowd_empty': {
      AppLanguage.tr: 'Şu anda konumunu paylaşan kimse yok.',
      AppLanguage.en: 'Nobody is sharing their location right now.',
      AppLanguage.ru: 'Сейчас никто не делится местоположением.'
    },
    'clm_crowd_ghost_hint': {
      AppLanguage.tr: 'Gizli moddasın — sayıma katılmıyorsun.',
      AppLanguage.en: 'You are hidden, so you are not counted.',
      AppLanguage.ru: 'Вы в скрытом режиме и не учитываетесь.'
    },
    'clm_people_here': {
      AppLanguage.tr: 'Burada {count} kişi',
      AppLanguage.en: '{count} people here',
      AppLanguage.ru: 'Здесь {count} чел.'
    },
    'clm_all': {
      AppLanguage.tr: 'Tümü',
      AppLanguage.en: 'All',
      AppLanguage.ru: 'Все'
    },
    'clm_visibility': {
      AppLanguage.tr: 'Görünürlük',
      AppLanguage.en: 'Visibility',
      AppLanguage.ru: 'Видимость'
    },
    'clm_visibility_public': {
      AppLanguage.tr: 'Herkes',
      AppLanguage.en: 'Everyone',
      AppLanguage.ru: 'Все'
    },
    'clm_visibility_friends': {
      AppLanguage.tr: 'Arkadaşlarım',
      AppLanguage.en: 'My friends',
      AppLanguage.ru: 'Мои друзья'
    },
    'clm_visibility_community': {
      AppLanguage.tr: 'Topluluğum',
      AppLanguage.en: 'My community',
      AppLanguage.ru: 'Моё сообщество'
    },
    'clm_visibility_ghost': {
      AppLanguage.tr: 'Gizli',
      AppLanguage.en: 'Hidden',
      AppLanguage.ru: 'Скрыто'
    },
    'clm_ghost_status': {
      AppLanguage.tr: 'Hayalet modundasınız · konumunuz kimseyle paylaşılmıyor',
      AppLanguage.en:
          'You are in ghost mode · your location is not shared with anyone',
      AppLanguage.ru:
          'Вы в скрытом режиме · ваше местоположение никому не показывается'
    },
    'clm_visibility_status': {
      AppLanguage.tr: 'Görünürlük: {visibility}',
      AppLanguage.en: 'Visibility: {visibility}',
      AppLanguage.ru: 'Видимость: {visibility}'
    },
    'clm_just_now': {
      AppLanguage.tr: 'Az önce',
      AppLanguage.en: 'Just now',
      AppLanguage.ru: 'Только что'
    },
    'clm_no_checkins': {
      AppLanguage.tr: 'Henüz check-in yok',
      AppLanguage.en: 'No check-ins yet',
      AppLanguage.ru: 'Отметок пока нет'
    },
    'clm_floor_plan': {
      AppLanguage.tr: 'Kat Planı',
      AppLanguage.en: 'Floor plan',
      AppLanguage.ru: 'План этажа'
    },
    'clm_workshop_status': {
      AppLanguage.tr: 'Atölye Durumu',
      AppLanguage.en: 'Workshop status',
      AppLanguage.ru: 'Статус мастерской'
    },
    'clm_no_equipment': {
      AppLanguage.tr: 'Ekipman bilgisi henüz eklenmedi',
      AppLanguage.en: 'No equipment information yet',
      AppLanguage.ru: 'Информации об оборудовании пока нет'
    },
    'clm_available': {
      AppLanguage.tr: 'Müsait',
      AppLanguage.en: 'Available',
      AppLanguage.ru: 'Доступно'
    },
    'clm_unavailable': {
      AppLanguage.tr: 'Dolu',
      AppLanguage.en: 'Unavailable',
      AppLanguage.ru: 'Недоступно'
    },
    'clm_ask_aicad': {
      AppLanguage.tr: "AICAD'a Sor",
      AppLanguage.en: 'Ask AICAD',
      AppLanguage.ru: 'Спросить AICAD'
    },
    'clm_buildings': {
      AppLanguage.tr: 'Binalar',
      AppLanguage.en: 'Buildings',
      AppLanguage.ru: 'Здания'
    },
    'clm_details': {
      AppLanguage.tr: 'Detay',
      AppLanguage.en: 'Details',
      AppLanguage.ru: 'Подробнее'
    },
    'clm_social_map_title': {
      AppLanguage.tr: 'ARUVERSE Sosyal Harita',
      AppLanguage.en: 'ARUVERSE Social Map',
      AppLanguage.ru: 'Социальная карта ARUVERSE'
    },
    'clm_search_places': {
      AppLanguage.tr: 'Yer ara',
      AppLanguage.en: 'Search places',
      AppLanguage.ru: 'Поиск мест'
    },
    'clm_show_my_location': {
      AppLanguage.tr: 'Konumumu göster',
      AppLanguage.en: 'Show my location',
      AppLanguage.ru: 'Показать моё местоположение'
    },
    'clm_location_unavailable': {
      AppLanguage.tr:
          'Konum alınamadı. Tarayıcı veya cihaz ayarlarından konum iznini açın.',
      AppLanguage.en:
          'Location is unavailable. Enable location permission in your browser or device settings.',
      AppLanguage.ru:
          'Местоположение недоступно. Разрешите доступ к геопозиции в настройках браузера или устройства.'
    },
    'clm_collab_board': {
      AppLanguage.tr: 'İş Birliği Panosu',
      AppLanguage.en: 'Collaboration board',
      AppLanguage.ru: 'Доска сотрудничества'
    },
    'clm_no_listings': {
      AppLanguage.tr: 'Henüz ilan yok',
      AppLanguage.en: 'No listings yet',
      AppLanguage.ru: 'Объявлений пока нет'
    },
    'clm_collab_hint': {
      AppLanguage.tr: 'Malzeme takası, model arama...',
      AppLanguage.en: 'Material swaps, looking for a model...',
      AppLanguage.ru: 'Обмен материалами, поиск модели...'
    },
    'clm_start_nav': {
      AppLanguage.tr: 'Navigasyonu Başlat',
      AppLanguage.en: 'Start navigation',
      AppLanguage.ru: 'Начать навигацию'
    },
    'clm_how_to_get_there': {
      AppLanguage.tr: 'Nasıl gitmek istersin?',
      AppLanguage.en: 'How do you want to get there?',
      AppLanguage.ru: 'Как вы хотите добраться?'
    },
    'clm_search_hint': {
      AppLanguage.tr: 'Bir yer ara (bina, atölye, kütüphane...)',
      AppLanguage.en: 'Search a place (building, workshop, library...)',
      AppLanguage.ru: 'Поиск места (здание, мастерская, библиотека...)'
    },
    'clm_no_results': {
      AppLanguage.tr: 'Sonuç bulunamadı',
      AppLanguage.en: 'No results found',
      AppLanguage.ru: 'Ничего не найдено'
    },
    'clm_search_everything': {
      AppLanguage.tr: 'Mekan, kişi veya etkinlik ara',
      AppLanguage.en: 'Search places, people or events',
      AppLanguage.ru: 'Поиск мест, людей или событий'
    },
    'clm_people': {
      AppLanguage.tr: 'Kişiler',
      AppLanguage.en: 'People',
      AppLanguage.ru: 'Люди'
    },
    'clm_events': {
      AppLanguage.tr: 'Etkinlikler',
      AppLanguage.en: 'Events',
      AppLanguage.ru: 'События'
    },
    'clm_places': {
      AppLanguage.tr: 'Mekanlar',
      AppLanguage.en: 'Places',
      AppLanguage.ru: 'Места'
    },
    'clm_popular': {
      AppLanguage.tr: 'Popüler',
      AppLanguage.en: 'Popular',
      AppLanguage.ru: 'Популярное'
    },
    'clm_nearby_activity': {
      AppLanguage.tr: 'Yakınındaki hareketlilik',
      AppLanguage.en: 'Activity near you',
      AppLanguage.ru: 'Активность рядом'
    },
    'clm_activity_summary': {
      AppLanguage.tr: '{people} kişi · {events} etkinlik · {places} mekan',
      AppLanguage.en: '{people} people · {events} events · {places} places',
      AppLanguage.ru: '{people} чел. · {events} событий · {places} мест'
    },
    'clm_live_now': {
      AppLanguage.tr: 'Şu an canlı',
      AppLanguage.en: 'Live now',
      AppLanguage.ru: 'Сейчас'
    },

    // Group chat
    'cg_action_failed': {
      AppLanguage.tr: 'İşlem başarısız.',
      AppLanguage.en: 'That did not work.',
      AppLanguage.ru: 'Действие не выполнено.'
    },
    'cg_leave_q': {
      AppLanguage.tr: 'Gruptan çıkılsın mı?',
      AppLanguage.en: 'Leave this group?',
      AppLanguage.ru: 'Выйти из группы?'
    },
    'cg_leave': {
      AppLanguage.tr: 'Çık',
      AppLanguage.en: 'Leave',
      AppLanguage.ru: 'Выйти'
    },
    'cg_left': {
      AppLanguage.tr: 'Gruptan çıkıldı.',
      AppLanguage.en: 'You left the group.',
      AppLanguage.ru: 'Вы вышли из группы.'
    },
    'cg_leave_failed': {
      AppLanguage.tr: 'Gruptan çıkılamadı.',
      AppLanguage.en: 'Could not leave the group.',
      AppLanguage.ru: 'Не удалось выйти из группы.'
    },
    'cg_leave_group': {
      AppLanguage.tr: 'Gruptan çık',
      AppLanguage.en: 'Leave group',
      AppLanguage.ru: 'Выйти из группы'
    },

    // Profile / settings
    'pr_my_applications': {
      AppLanguage.tr: 'Başvurularım',
      AppLanguage.en: 'My applications',
      AppLanguage.ru: 'Мои заявки'
    },
    'pr_my_applications_sub': {
      AppLanguage.tr: 'Kulüp, etkinlik ve hizmet başvurularının durumu',
      AppLanguage.en: 'Status of your club, event and service applications',
      AppLanguage.ru: 'Статус заявок в клубы, на события и услуги'
    },
    'pr_my_appointments': {
      AppLanguage.tr: 'Randevularım',
      AppLanguage.en: 'My appointments',
      AppLanguage.ru: 'Мои записи'
    },
    'pr_my_appointments_sub': {
      AppLanguage.tr: 'Personel ile randevu al veya iptal et',
      AppLanguage.en: 'Book or cancel an appointment with staff',
      AppLanguage.ru: 'Запись к сотрудникам или её отмена'
    },
    'pr_location_visibility': {
      AppLanguage.tr: 'Konum görünürlüğüm',
      AppLanguage.en: 'My location visibility',
      AppLanguage.ru: 'Видимость моего местоположения'
    },
    // Reading the policies before consenting.
    'legal_scroll_to_end': {
      AppLanguage.tr: 'Sonuna kadar kaydır',
      AppLanguage.en: 'Scroll to the end',
      AppLanguage.ru: 'Прокрутите до конца'
    },
    'consent_read_first': {
      AppLanguage.tr:
          'Devam etmeden önce iki belgeyi de açıp sonuna kadar oku.',
      AppLanguage.en:
          'Open both documents and read them to the end before continuing.',
      AppLanguage.ru:
          'Откройте оба документа и прочитайте их до конца, прежде чем продолжить.'
    },
    'consent_doc_read': {
      AppLanguage.tr: 'Okundu',
      AppLanguage.en: 'Read',
      AppLanguage.ru: 'Прочитано'
    },

    // Post framing, the carousel composer and alt text.
    'story_overlay_add': {
      AppLanguage.tr: 'Yazı ekle',
      AppLanguage.en: 'Add text',
      AppLanguage.ru: 'Добавить текст'
    },
    'story_overlay_text': {
      AppLanguage.tr: 'Yazı',
      AppLanguage.en: 'Text',
      AppLanguage.ru: 'Текст'
    },
    'story_overlay_size': {
      AppLanguage.tr: 'Boyut',
      AppLanguage.en: 'Size',
      AppLanguage.ru: 'Размер'
    },
    'story_overlay_position': {
      AppLanguage.tr: 'Konum',
      AppLanguage.en: 'Position',
      AppLanguage.ru: 'Положение'
    },
    'story_overlay_limit': {
      AppLanguage.tr: 'En fazla 12 yazı ekleyebilirsin.',
      AppLanguage.en: 'You can add at most 12 pieces of text.',
      AppLanguage.ru: 'Можно добавить не более 12 надписей.'
    },
    'story_paused': {
      AppLanguage.tr: 'Duraklatıldı',
      AppLanguage.en: 'Paused',
      AppLanguage.ru: 'Пауза'
    },
    'frame_title': {
      AppLanguage.tr: 'Çerçeve',
      AppLanguage.en: 'Framing',
      AppLanguage.ru: 'Кадрирование'
    },
    'frame_explain': {
      AppLanguage.tr:
          'Fotoğrafın kendisi değişmez. Sadece nasıl görüneceğini seçersin.',
      AppLanguage.en:
          'The photo itself never changes. You only choose how it is shown.',
      AppLanguage.ru:
          'Само фото не меняется. Вы выбираете только то, как оно показано.'
    },
    'frame_ratio': {
      AppLanguage.tr: 'Oran',
      AppLanguage.en: 'Ratio',
      AppLanguage.ru: 'Соотношение'
    },
    'frame_ratio_original': {
      AppLanguage.tr: 'Orijinal',
      AppLanguage.en: 'Original',
      AppLanguage.ru: 'Оригинал'
    },
    'frame_ratio_square': {
      AppLanguage.tr: 'Kare (1:1)',
      AppLanguage.en: 'Square (1:1)',
      AppLanguage.ru: 'Квадрат (1:1)'
    },
    'frame_ratio_portrait': {
      AppLanguage.tr: 'Dikey (4:5)',
      AppLanguage.en: 'Portrait (4:5)',
      AppLanguage.ru: 'Портрет (4:5)'
    },
    'frame_fit_mode': {
      AppLanguage.tr: 'Doldur / sığdır',
      AppLanguage.en: 'Fill / fit',
      AppLanguage.ru: 'Заполнить / вписать'
    },
    'frame_fit_whole': {
      AppLanguage.tr: 'Tümünü göster',
      AppLanguage.en: 'Show all of it',
      AppLanguage.ru: 'Показать целиком'
    },
    'frame_fit_fill': {
      AppLanguage.tr: 'Çerçeveyi doldur',
      AppLanguage.en: 'Fill the frame',
      AppLanguage.ru: 'Заполнить кадр'
    },
    'frame_background': {
      AppLanguage.tr: 'Arka plan',
      AppLanguage.en: 'Background',
      AppLanguage.ru: 'Фон'
    },
    'frame_background_color': {
      AppLanguage.tr: 'Arka plan rengi',
      AppLanguage.en: 'Background colour',
      AppLanguage.ru: 'Цвет фона'
    },
    'frame_reset': {
      AppLanguage.tr: 'Sıfırla',
      AppLanguage.en: 'Reset',
      AppLanguage.ru: 'Сбросить'
    },
    'frame_apply': {
      AppLanguage.tr: 'Uygula',
      AppLanguage.en: 'Apply',
      AppLanguage.ru: 'Применить'
    },
    'compose_remove_photo': {
      AppLanguage.tr: 'Kaldır',
      AppLanguage.en: 'Remove',
      AppLanguage.ru: 'Убрать'
    },
    'compose_move_up': {
      AppLanguage.tr: 'Yukarı taşı',
      AppLanguage.en: 'Move up',
      AppLanguage.ru: 'Переместить вверх'
    },
    'compose_move_down': {
      AppLanguage.tr: 'Aşağı taşı',
      AppLanguage.en: 'Move down',
      AppLanguage.ru: 'Переместить вниз'
    },
    'compose_alt_hint': {
      AppLanguage.tr: 'Alternatif metin — görseli göremeyenler için',
      AppLanguage.en: 'Alt text — for people who cannot see the image',
      AppLanguage.ru: 'Альтернативный текст — для тех, кто не видит изображение'
    },
    'compose_not_an_image': {
      AppLanguage.tr: 'Bu dosya bir görsel olarak açılamadı.',
      AppLanguage.en: 'This file could not be opened as an image.',
      AppLanguage.ru: 'Этот файл не удалось открыть как изображение.'
    },
    'compose_low_resolution': {
      AppLanguage.tr:
          'Bu fotoğraf düşük çözünürlüklü ve akışta bulanık görünebilir.',
      AppLanguage.en:
          'This photo is low resolution and may look blurry in the feed.',
      AppLanguage.ru:
          'Это фото низкого разрешения и может выглядеть размытым в ленте.'
    },
    'compose_add_more_photos': {
      AppLanguage.tr: 'Fotoğraf ekle',
      AppLanguage.en: 'Add a photo',
      AppLanguage.ru: 'Добавить фото'
    },
    'post_share_failed': {
      AppLanguage.tr: 'Gönderi paylaşılamadı.',
      AppLanguage.en: 'The post could not be shared.',
      AppLanguage.ru: 'Не удалось опубликовать запись.'
    },

    'pr_admin_panel': {
      AppLanguage.tr: 'Yönetim paneli',
      AppLanguage.en: 'Admin panel',
      AppLanguage.ru: 'Панель администратора'
    },
    'pr_trainer_panel': {
      AppLanguage.tr: 'Eğitmen paneli',
      AppLanguage.en: 'Trainer panel',
      AppLanguage.ru: 'Панель преподавателя'
    },

    // Safety and legal. The safety entry carries a subtitle because it is
    // the one a person looks for while something is going wrong, and
    // "Güvenlik" alone does not say that reporting lives behind it.
    'legal_safety': {
      AppLanguage.tr: 'Güvenlik ve içerik bildirimi',
      AppLanguage.en: 'Safety and reporting',
      AppLanguage.ru: 'Безопасность и жалобы'
    },
    'legal_safety_sub': {
      AppLanguage.tr: 'Uygunsuz içerik bildir, engelle, itiraz et',
      AppLanguage.en: 'Report content, block users, appeal a decision',
      AppLanguage.ru: 'Пожаловаться, заблокировать, оспорить'
    },
    'legal_terms': {
      AppLanguage.tr: 'Kullanım şartları',
      AppLanguage.en: 'Terms of use',
      AppLanguage.ru: 'Условия использования'
    },
    'legal_privacy': {
      AppLanguage.tr: 'Gizlilik politikası',
      AppLanguage.en: 'Privacy policy',
      AppLanguage.ru: 'Политика конфиденциальности'
    },
    'pr_menu': {
      AppLanguage.tr: 'Menü',
      AppLanguage.en: 'Menu',
      AppLanguage.ru: 'Меню'
    },

    // Quests
    'qs_no_activity_year': {
      AppLanguage.tr: 'Bu yıl henüz kayıtlı bir aktivite yok.',
      AppLanguage.en: 'No recorded activity this year yet.',
      AppLanguage.ru: 'В этом году активности пока нет.'
    },
    'qs_score_note': {
      AppLanguage.tr:
          'Skor XP’yi ölçer; bu ise bu yıl kampüsü nasıl kullandığını gösterir.',
      AppLanguage.en:
          'The score measures XP; this shows how you used the campus this year.',
      AppLanguage.ru:
          'Счёт измеряет XP; здесь — как вы пользовались кампусом в этом году.'
    },
    'qs_checkin_reward': {
      AppLanguage.tr: 'Check-in yaparsan +30 XP kazanırsın',
      AppLanguage.en: 'Check in to earn +30 XP',
      AppLanguage.ru: 'Отметьтесь и получите +30 XP'
    },

    // Event and club categories (activityCategoryKey).
    'act_cat_event': {
      AppLanguage.tr: 'Etkinlik',
      AppLanguage.en: 'Event',
      AppLanguage.ru: 'Мероприятие'
    },
    'act_cat_academic': {
      AppLanguage.tr: 'Akademik',
      AppLanguage.en: 'Academic',
      AppLanguage.ru: 'Учёба'
    },
    'act_cat_student_event': {
      AppLanguage.tr: 'Öğrenci Etkinliği',
      AppLanguage.en: 'Student event',
      AppLanguage.ru: 'Студенческое мероприятие'
    },
    'act_cat_creative': {
      AppLanguage.tr: 'Yaratıcı',
      AppLanguage.en: 'Creative',
      AppLanguage.ru: 'Творчество'
    },
    'act_cat_film': {
      AppLanguage.tr: 'Film',
      AppLanguage.en: 'Film',
      AppLanguage.ru: 'Кино'
    },
    'act_cat_digital': {
      AppLanguage.tr: 'Dijital',
      AppLanguage.en: 'Digital',
      AppLanguage.ru: 'Цифровое'
    },
    'act_cat_art': {
      AppLanguage.tr: 'Sanat',
      AppLanguage.en: 'Art',
      AppLanguage.ru: 'Искусство'
    },
    'act_cat_performance': {
      AppLanguage.tr: 'Sahne',
      AppLanguage.en: 'Performance',
      AppLanguage.ru: 'Сцена'
    },
    'act_cat_community': {
      AppLanguage.tr: 'Topluluk',
      AppLanguage.en: 'Community',
      AppLanguage.ru: 'Сообщество'
    },
    'act_cat_design': {
      AppLanguage.tr: 'Tasarım',
      AppLanguage.en: 'Design',
      AppLanguage.ru: 'Дизайн'
    },
    'act_cat_sports': {
      AppLanguage.tr: 'Spor',
      AppLanguage.en: 'Sports',
      AppLanguage.ru: 'Спорт'
    },
    'act_cat_culture': {
      AppLanguage.tr: 'Kültür',
      AppLanguage.en: 'Culture',
      AppLanguage.ru: 'Культура'
    },
    'act_cat_club': {
      AppLanguage.tr: 'Kulüp',
      AppLanguage.en: 'Club',
      AppLanguage.ru: 'Клуб'
    },
    // Errors the app words itself (ApiClientException.displayMessage).
    'err_session_expired': {
      AppLanguage.tr: 'Oturumunuz sona erdi. Lütfen tekrar giriş yapın.',
      AppLanguage.en: 'Your session has expired. Please sign in again.',
      AppLanguage.ru: 'Сеанс истёк. Пожалуйста, войдите снова.'
    },
    'err_account_suspended': {
      AppLanguage.tr: 'Bu hesap askıya alındı. Lütfen öğrenci işleri ile iletişime geç.',
      AppLanguage.en: 'This account has been suspended. Please contact Student Affairs.',
      AppLanguage.ru: 'Этот аккаунт заблокирован. Обратитесь в студенческий отдел.'
    },
    'err_forbidden': {
      AppLanguage.tr: 'Bu işlem için yetkin yok.',
      AppLanguage.en: "You don't have permission to do this.",
      AppLanguage.ru: 'У вас нет прав на это действие.'
    },
    'err_rate_limited': {
      AppLanguage.tr: 'Çok fazla istek gönderildi. Lütfen biraz sonra tekrar dene.',
      AppLanguage.en: 'Too many requests. Please try again in a moment.',
      AppLanguage.ru: 'Слишком много запросов. Попробуйте чуть позже.'
    },
    'err_server': {
      AppLanguage.tr: 'Sunucu hatası. Lütfen daha sonra tekrar dene.',
      AppLanguage.en: 'Server error. Please try again later.',
      AppLanguage.ru: 'Ошибка сервера. Попробуйте позже.'
    },
    'err_invalid_credentials': {
      AppLanguage.tr: 'E-posta veya şifre hatalı.',
      AppLanguage.en: 'Incorrect email or password.',
      AppLanguage.ru: 'Неверный адрес электронной почты или пароль.'
    },
    'err_domain_not_allowed': {
      AppLanguage.tr: 'Bu e-posta adresiyle giriş yapılamaz. Kurumsal hesabınla giriş yap.',
      AppLanguage.en: "This email address can't be used to sign in. Use your institutional account.",
      AppLanguage.ru: 'С этим адресом войти нельзя. Используйте корпоративный аккаунт.'
    },
    'err_credentials_required': {
      AppLanguage.tr: 'Geçerli bir e-posta (veya öğrenci no) ve şifre gerekli.',
      AppLanguage.en: 'Enter a valid email (or student number) and password.',
      AppLanguage.ru: 'Введите действительный адрес электронной почты (или студенческий номер) и пароль.'
    },
    'err_network_unreachable': {
      AppLanguage.tr: 'Sunucuya ulaşılamadı. İnternet bağlantınızı kontrol edip tekrar deneyin.',
      AppLanguage.en: "Couldn't reach the server. Check your internet connection and try again.",
      AppLanguage.ru: 'Не удалось связаться с сервером. Проверьте подключение к интернету и повторите попытку.'
    },
    'err_service_unavailable': {
      AppLanguage.tr: 'ARUVERSE hizmeti şu anda kullanılamıyor. Lütfen daha sonra tekrar deneyin.',
      AppLanguage.en: 'ARUVERSE is unavailable right now. Please try again later.',
      AppLanguage.ru: 'Сервис ARUVERSE сейчас недоступен. Попробуйте позже.'
    },
    'err_server_slow': {
      AppLanguage.tr: 'Sunucu şu anda yoğun, yanıt gecikti. Lütfen biraz sonra tekrar deneyin.',
      AppLanguage.en: 'The server is busy and took too long to respond. Please try again in a moment.',
      AppLanguage.ru: 'Сервер перегружен и не ответил вовремя. Попробуйте чуть позже.'
    },
    'err_host_lookup': {
      AppLanguage.tr: 'ARUVERSE hizmetine bağlanılamadı. İnternet bağlantınızı kontrol edip tekrar deneyin.',
      AppLanguage.en: "Couldn't connect to ARUVERSE. Check your internet connection and try again.",
      AppLanguage.ru: 'Не удалось подключиться к ARUVERSE. Проверьте подключение к интернету и повторите попытку.'
    },
    'location_needs_https': {
      AppLanguage.tr:
          "Tarayıcılar konumu yalnızca güvenli (HTTPS) bağlantıda paylaşır. Site HTTPS'e geçene kadar yakınındaki yerler, canlı konum ve check-in doğrulaması çalışmaz.",
      AppLanguage.en:
          "Browsers share your location only over a secure (HTTPS) connection. Until the site moves to HTTPS, nearby places, live location and check-in verification won't work.",
      AppLanguage.ru:
          'Браузеры передают местоположение только по защищённому соединению (HTTPS). Пока сайт не перейдёт на HTTPS, места рядом, текущее местоположение и подтверждение отметок не работают.'
    },
    'location_permission_denied': {
      AppLanguage.tr: 'Konum izni verilmedi — yakınındaki yerler, canlı harita, navigasyon ve check-in doğrulaması kısıtlı çalışacak.',
      AppLanguage.en: 'Location permission was not granted — nearby places, the live map, navigation and check-in verification will be limited.',
      AppLanguage.ru: 'Доступ к геолокации не предоставлен — места рядом, карта в реальном времени, навигация и подтверждение отметок будут ограничены.'
    },
  };

  /// Read-only view of the table, so a test can assert that every key is
  /// translated into every language. Not for production code — `t()` is the
  /// only supported way to read a string.
  @visibleForTesting
  static Map<String, Map<AppLanguage, String>> get debugTable => _table;

  /// Strings published from the Admin panel, layered over the table above.
  ///
  /// The table stays in the binary and stays the fallback: it is what the
  /// app shows on first launch, offline, and if the server is unreachable.
  /// A published override wins when one exists, which is what lets a
  /// wording fix reach students without an App Store release.
  ///
  /// Written only by [TranslationStore]; read on every `t()`.
  static Map<AppLanguage, Map<String, String>> _overrides = const {};

  static void applyOverrides(Map<AppLanguage, Map<String, String>> values) {
    _overrides = values;
  }

  /// Drops back to the bundled table.
  ///
  /// Not test-only: this is how [TranslationStore] reverts after a cache it
  /// could not read, so the app shows reviewed wording rather than whatever
  /// half-decoded map it was holding.
  static void clearOverrides() => _overrides = const {};

  /// The text for [key], with `{placeholders}` filled in.
  ///
  /// Lookup order: the published override for this language, then the
  /// bundled table for this language, then English, then Turkish, then the
  /// key itself. The key is a last resort and should never be reached —
  /// a screen reading `sp_private` at a student is worse than one in the
  /// wrong language, which is why every earlier step falls back rather
  /// than failing.
  String t(String key, [Map<String, Object?>? args]) {
    final text = _overrides[language]?[key] ?? _bundled(key) ?? key;

    return args == null || args.isEmpty ? text : _fill(text, args);
  }

  String? _bundled(String key) {
    final row = _table[key];
    if (row == null) return null;
    return row[language] ?? row[AppLanguage.en] ?? row[AppLanguage.tr];
  }

  /// Plural-aware lookup.
  ///
  /// The published value is a JSON object keyed by CLDR category. Russian
  /// takes one/few/many/other and gets it wrong in the obvious ways if you
  /// treat it like English — "2 сообщения", not "2 сообщений".
  String plural(String key, int count, [Map<String, Object?>? args]) {
    final raw = _overrides[language]?[key] ?? _bundled(key);
    if (raw == null) return key;

    final forms = _decodeForms(raw);
    final form = forms[_category(count)] ?? forms['other'] ?? raw;

    return _fill(form, {'count': count, ...?args});
  }

  Map<String, String> _decodeForms(String raw) {
    if (!raw.trimLeft().startsWith('{')) return {'other': raw};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return decoded.map((k, v) => MapEntry('$k', '$v'));
      }
    } on FormatException {
      // Not a plural payload after all — treat it as a plain string.
    }
    return {'other': raw};
  }

  /// CLDR plural category for [count] in the current language.
  String _category(int count) {
    final n = count.abs();

    switch (language) {
      case AppLanguage.ru:
        final mod10 = n % 10;
        final mod100 = n % 100;
        if (mod10 == 1 && mod100 != 11) return 'one';
        if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
          return 'few';
        }
        return 'many';
      case AppLanguage.tr:
      case AppLanguage.en:
        return n == 1 ? 'one' : 'other';
    }
  }

  String _fill(String text, Map<String, Object?> args) {
    var out = text;
    args.forEach((name, value) {
      out = out.replaceAll('{$name}', '${value ?? ''}');
    });
    return out;
  }
}

/// Real translation for [PostCategory] labels — lives here (not on the enum
/// itself in `campus_models.dart`) since it needs an [AppStrings] instance
/// to pick a language. `.emoji` stays on the model as a plain getter since
/// emoji don't need translating.
extension PostCategoryLocalization on PostCategory {
  String label(AppStrings strings) => strings.t('post_type_$name');
}

class AppLocale extends InheritedWidget {
  final AppLanguage language;
  final AppStrings strings;

  AppLocale({super.key, required this.language, required super.child})
      : strings = AppStrings(language);

  static AppStrings of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppLocale>();
    return scope?.strings ?? const AppStrings(AppLanguage.tr);
  }

  /// The chosen language itself, for things that are formatted rather than
  /// translated — dates, times and elapsed-time labels, which need a locale
  /// tag rather than a table lookup.
  static AppLanguage languageOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppLocale>();
    return scope?.language ?? AppLanguage.tr;
  }

  @override
  bool updateShouldNotify(AppLocale oldWidget) =>
      oldWidget.language != language;
}
