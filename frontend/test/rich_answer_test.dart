import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:arucad_campus_prototype/features/guide/rich_answer.dart';

/// The answers below are verbatim from the production API (2026-10-30), so
/// the parser is pinned to what students actually receive.
void main() {
  group('parseRichAnswer', () {
    test('a long name list becomes a titled list', () {
      final blocks = parseRichAnswer(
        'Öğrenci kulüpleri: Blender Modelleme ve Tasarım Kulübü, Çizgi Roman '
        've Anime Kulübü, Dans Kulübü, Doğa Sporları Kulübü, Dövüş Sanatları '
        'Kulübü, E-Spor ve Oyun Tasarımı Kulübü, Fars Kulübü, Tiyatro Kulübü, '
        'Tırmanış Kulübü.',
      );

      expect(blocks, hasLength(1));
      final list = blocks.single as RichList;
      expect(list.title, 'Öğrenci kulüpleri');
      expect(list.items, hasLength(9));
      expect(list.items.first, 'Blender Modelleme ve Tasarım Kulübü');
      expect(list.items.last, 'Tırmanış Kulübü');
    });

    test('"name — place" items become a two-column table after the lead', () {
      final blocks = parseRichAnswer(
        'Yes. Verified sports and facilities: ARUCAD 3×3 Basketbol Takımı '
        '(Erkek ve Kadın) — Açık Saha; ARUCAD Bilardo — Sosyal Alan; Tenis '
        '(Girne Belediyesi Kortları) — Tenis Kortu.',
      );

      expect((blocks[0] as RichParagraph).text, 'Yes.');
      final table = blocks[1] as RichTable;
      expect(table.title, 'Verified sports and facilities');
      expect(table.rows, [
        ['ARUCAD 3×3 Basketbol Takımı (Erkek ve Kadın)', 'Açık Saha'],
        ['ARUCAD Bilardo', 'Sosyal Alan'],
        ['Tenis (Girne Belediyesi Kortları)', 'Tenis Kortu'],
      ]);
    });

    test('prose after an inline list stays a paragraph', () {
      final blocks = parseRichAnswer(
        'Doğrulanmış servis hatları: ARUCAD – Lefkoşa – ARUCAD; ARUCAD – '
        'Alsancak – ARUCAD; ARUCAD – Çatalköy – ARUCAD. Canlı kalkış saatleri '
        'bağlı değil; durakları Keşfet ve haritada görebilirsin.',
      );

      final list = blocks[0] as RichList;
      expect(list.items, [
        'ARUCAD – Lefkoşa – ARUCAD',
        'ARUCAD – Alsancak – ARUCAD',
        'ARUCAD – Çatalköy – ARUCAD',
      ]);
      expect((blocks[1] as RichParagraph).text,
          startsWith('Canlı kalkış saatleri bağlı değil'));
    });

    test('a service answer becomes a card of labelled facts', () {
      final blocks = parseRichAnswer(
        'Psikolojik Danışmanlık Merkezi (PDR): Bireysel ve grup danışmanlığı; '
        'akademik, sosyal, duygusal ve kariyer konularında gizlilik esaslı, '
        'gönüllü destek. Konum: Minotaur. Saatler: Randevu ile. İletişim: '
        'destek@arucad.edu.tr.',
      );

      final card = blocks.single as RichFactCard;
      expect(card.title, 'Psikolojik Danışmanlık Merkezi (PDR)');
      expect(card.body, startsWith('Bireysel ve grup danışmanlığı'));
      expect(
        [for (final f in card.facts) (f.kind, f.value)],
        [
          (RichFactKind.location, 'Minotaur'),
          (RichFactKind.hours, 'Randevu ile'),
          (RichFactKind.contact, 'destek@arucad.edu.tr'),
        ],
      );
    });

    test('a clock time is not mistaken for a label', () {
      final blocks =
          parseRichAnswer('Kütüphane çalışma saatleri: Hafta içi 09:00–17:00.');

      expect((blocks.single as RichParagraph).text,
          '**Kütüphane çalışma saatleri:** Hafta içi 09:00–17:00.');
    });

    test('a knowledge-only answer quotes the page and cites its URL', () {
      final blocks = parseRichAnswer(
        'Bu bilgiyi resmi ARUCAD sayfasında buldum:\n'
        'Görsel İletişim Tasarımı - ARUCAD Program, öğrencilerin fikirlerini '
        'dijital ve basılı dergiler, kitaplar, illüstrasyon gibi mecralarda '
        'ifade edebilme yetkinliği kazanmalarını sağlar.\n'
        'Kaynak: https://arucad.edu.tr/rt-program/gorsel-iletisim-tasarimi/\n'
        '\n'
        '(Bu yanıt, yapay zeka geçici olarak kullanılamadığı için doğrudan '
        'ARUCAD kaynaklarından hazırlanmıştır.)',
      );

      expect(blocks[0], isA<RichParagraph>());
      expect((blocks[1] as RichQuote).text, startsWith('Görsel İletişim'));
      final source = blocks[2] as RichSource;
      expect(source.label, 'arucad.edu.tr');
      expect(source.url,
          'https://arucad.edu.tr/rt-program/gorsel-iletisim-tasarimi/');
      expect((blocks[3] as RichNote).text, startsWith('Bu yanıt'));
    });

    test('a quoted clause that starts with its number stays a quote', () {
      final blocks = parseRichAnswer(
        'Bu bilgiyi resmi ARUCAD sayfasında buldum:\n'
        '8. BURS VE INDIRIM YONETMELIGI 1 8. Kardeş İndirimi Kardeşlerin '
        'her birine %10 indirim uygulanır.\n'
        'Kaynak: https://arucad.edu.tr/wp-content/uploads/2024/12/8.pdf',
      );

      expect((blocks[0] as RichParagraph).text,
          'Bu bilgiyi resmi ARUCAD sayfasında buldum:');
      expect((blocks[1] as RichQuote).text, startsWith('8. BURS VE'));
      expect(blocks[2], isA<RichSource>());
    });

    test('an inline citation by name becomes a source label', () {
      final blocks = parseRichAnswer(
        '2026–2027 Güz dönemi — dönem sonu sınavları: 13 Ocak 2027 – 20 Ocak '
        '2027. (Kaynak: ARUCAD Lisans Akademik Takvim)',
      );

      expect((blocks[0] as RichParagraph).text,
          contains('13 Ocak 2027 – 20 Ocak 2027'));
      final source = blocks[1] as RichSource;
      expect(source.label, 'ARUCAD Lisans Akademik Takvim');
      expect(source.url, isNull);
    });

    test('model markdown: heading, titled bullets, numbered steps, table', () {
      final blocks = parseRichAnswer(
        '## Başvuru\n'
        'Gerekli belgeler:\n'
        '- **Kimlik** fotokopisi\n'
        '- Lise *diploması*\n'
        '1. Formu doldur\n'
        '2. Belgeleri yükle\n'
        '| Program | Dil |\n'
        '|---|---|\n'
        '| Mimarlık | İngilizce |\n',
      );

      expect((blocks[0] as RichHeading).text, 'Başvuru');
      final bullets = blocks[1] as RichList;
      expect(bullets.title, 'Gerekli belgeler');
      expect(bullets.items, ['**Kimlik** fotokopisi', 'Lise diploması']);
      final steps = blocks[2] as RichList;
      expect(steps.ordered, isTrue);
      expect(steps.items, ['Formu doldur', 'Belgeleri yükle']);
      final table = blocks[3] as RichTable;
      expect(table.header, ['Program', 'Dil']);
      expect(table.rows, [
        ['Mimarlık', 'İngilizce'],
      ]);
    });

    test('ordinary prose with commas is left alone', () {
      const text = 'Program, öğrencilerin fikirlerini dijital ve basılı '
          'dergiler, kitaplar, illüstrasyon, markalaşma ve görsel kimlik gibi '
          'çeşitli mecralarda ifade edebilme yetkinliği kazanmalarını sağlar.';

      final blocks = parseRichAnswer(text);

      expect((blocks.single as RichParagraph).text, text);
    });
  });

  testWidgets('every block renders on a phone-width bubble', (tester) async {
    tester.view.physicalSize = const Size(360, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: SizedBox(
            width: 280,
            child: RichAnswer(
              'Psikolojik Danışmanlık Merkezi (PDR): Destek. Konum: Minotaur. '
              'Saatler: Randevu ile. İletişim: destek@arucad.edu.tr.\n'
              'Öğrenci kulüpleri: Dans Kulübü, Fars Kulübü, Grafiti Kulübü, '
              'Hip-Hop Kulübü, Moda Kulübü, Müzik Kulübü.\n'
              '| A | B | C | D |\n|---|---|---|---|\n| 1 | 2 | 3 | 4 |\n'
              'Kaynak: https://arucad.edu.tr/kampus-yasami/\n'
              '(Bu yanıt kaynaklardan hazırlanmıştır.)',
            ),
          ),
        ),
      ),
    ));

    expect(tester.takeException(), isNull);
    expect(find.text('Minotaur'), findsOneWidget);
    expect(find.text('Psikolojik Danışmanlık Merkezi (PDR)'), findsOneWidget);
    expect(find.text('Hip-Hop Kulübü'), findsOneWidget);
    expect(find.text('arucad.edu.tr'), findsOneWidget);
    expect(find.byIcon(Icons.info_outline), findsOneWidget);
  });
}
