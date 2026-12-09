import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:arucad_campus_prototype/core/l10n/app_strings.dart';
import 'package:arucad_campus_prototype/core/theme/arucad_theme.dart';
import 'package:arucad_campus_prototype/features/widgets/linkified_text.dart';

/// One visual piece of an AICAD answer.
///
/// AICAD answers arrive as text: markdown when a model wrote them, and fixed
/// sentence shapes when the server answered from its own records ("Öğrenci
/// kulüpleri: A, B, C.", "… Konum: X. Saatler: Y. İletişim: Z.", "Kaynak:
/// https://…"). Shown as one paragraph, a nineteen-club list or a service's
/// hours were a wall of commas. [parseRichAnswer] recognises those shapes and
/// nothing else; anything it does not recognise stays an ordinary paragraph,
/// so no wording is ever dropped or invented.
sealed class RichBlock {
  const RichBlock();
}

class RichParagraph extends RichBlock {
  const RichParagraph(this.text);
  final String text;
}

class RichHeading extends RichBlock {
  const RichHeading(this.text);
  final String text;
}

class RichList extends RichBlock {
  const RichList(this.items, {this.title, this.ordered = false});
  final String? title;
  final List<String> items;
  final bool ordered;
}

class RichTable extends RichBlock {
  const RichTable(this.rows, {this.title, this.header});
  final String? title;
  final List<String>? header;
  final List<List<String>> rows;
}

enum RichFactKind { location, hours, contact }

class RichFact {
  const RichFact(this.kind, this.label, this.value);
  final RichFactKind kind;
  final String label;
  final String value;
}

/// A service or place described by labelled facts (where, when, how to
/// reach it).
class RichFactCard extends RichBlock {
  const RichFactCard(this.facts, {this.title, this.body});
  final String? title;
  final String? body;
  final List<RichFact> facts;
}

/// A passage quoted from an official page.
class RichQuote extends RichBlock {
  const RichQuote(this.text);
  final String text;
}

class RichSource extends RichBlock {
  const RichSource(this.label, {this.url});
  final String label;
  final String? url;
}

/// A parenthesised aside, such as the knowledge-only notice.
class RichNote extends RichBlock {
  const RichNote(this.text);
  final String text;
}

final _bullet = RegExp(r'^([-*•]|\d{1,2}[.)])\s+(.+)$');
final _heading = RegExp(r'^#{1,6}\s+(.+)$');
final _sourceLine = RegExp(
  r'^(?:Kaynak(?:lar)?|Sources?|Источники?)\s*:\s*(.+)$',
  caseSensitive: false,
);
final _inlineSource = RegExp(
  r'\s*\((?:Kaynak|Source|Источник)\s*:\s*([^()]+)\)\s*\.?$',
  caseSensitive: false,
);
final _url = RegExp(r'https?://[^\s,;<>"]+');
final _tableSeparator = RegExp(r'^\|?[\s:|-]+$');

/// The labels the server's own answers use (AskOperations, DirectAnswer,
/// FactSupplement), in all three languages. Only recognised at the start of
/// a sentence, so "09:00" or a colon inside prose never starts a fact.
final _factLabel = RegExp(
  r'(?:^|(?<=[.!?]\s))'
  r'(Konum|Saatler|Çalışma saatleri|İletişim|Telefon|E-posta|'
  r'Location|Opening hours|Hours|Contact|Phone|E-mail|Email|'
  r'Местоположение|Место|Часы работы|Часы|Контакты|Контакт|Телефон)'
  r'\s*:\s*',
);

/// "Lead sentence. Heading: rest" — the lead is optional and holds no colon.
final _listIntro = RegExp(r'^(?:([^:]*?[.!?])\s+)?([^.!?:\n]{2,70}):\s+(.+)$');

/// Where an inline list ends and ordinary prose resumes.
final _sentenceBreak = RegExp(r'\.\s+(?=\p{Lu})', unicode: true);

/// "Label: value" on a short line, drawn with the label in bold.
final _labelled = RegExp(r'^([^:.!?*\n]{2,60}):\s+(\S.*)$');

List<RichBlock> parseRichAnswer(String text) {
  final lines = text.replaceAll('\r\n', '\n').split('\n');
  final blocks = <RichBlock>[];
  var i = 0;

  while (i < lines.length) {
    final line = lines[i].trim();

    if (line.isEmpty) {
      i++;
      continue;
    }

    if (line.startsWith('|')) {
      final rows = <String>[];
      while (i < lines.length && lines[i].trim().startsWith('|')) {
        rows.add(lines[i].trim());
        i++;
      }
      blocks.add(_table(rows));
      continue;
    }

    if (_bullet.hasMatch(line) && !_loneNumber(lines, i)) {
      final ordered = RegExp(r'^\d').hasMatch(line);
      final items = <String>[];
      while (i < lines.length) {
        final m = _bullet.firstMatch(lines[i].trim());
        // Bullets followed by numbered steps are two lists, not one.
        if (m == null || RegExp(r'^\d').hasMatch(m[1]!) != ordered) break;
        items.add(_inline(m[2]!));
        i++;
      }
      // A "Heading:" line directly above the list is its title.
      String? title;
      final previous = blocks.isEmpty ? null : blocks.last;
      if (previous is RichParagraph &&
          previous.text.endsWith(':') &&
          previous.text.length <= 80) {
        blocks.removeLast();
        title = previous.text.substring(0, previous.text.length - 1);
      }
      blocks.add(RichList(items, title: title, ordered: ordered));
      continue;
    }

    final heading = _heading.firstMatch(line);
    if (heading != null) {
      blocks.add(RichHeading(_plain(heading[1]!)));
      i++;
      continue;
    }

    final source = _sourceLine.firstMatch(line);
    if (source != null) {
      blocks.addAll(_sources(source[1]!));
      i++;
      continue;
    }

    if (line.length > 8 && line.startsWith('(') && line.endsWith(')')) {
      blocks.add(RichNote(line.substring(1, line.length - 1).trim()));
      i++;
      continue;
    }

    blocks.addAll(_line(_inline(line)));
    i++;
  }

  return _quotePassages(blocks);
}

/// "8. Kardeş İndirimi …" on its own line is a passage that opens with a
/// clause number, as regulations do — not a one-step numbered list.
bool _loneNumber(List<String> lines, int i) {
  if (!RegExp(r'^\d').hasMatch(lines[i].trim())) return false;
  final next = i + 1 < lines.length ? lines[i + 1].trim() : '';
  return !RegExp(r'^\d{1,2}[.)]\s+').hasMatch(next);
}

RichBlock _table(List<String> rows) {
  List<String> cells(String row) {
    var r = row;
    if (r.startsWith('|')) r = r.substring(1);
    if (r.endsWith('|')) r = r.substring(0, r.length - 1);
    return r.split('|').map((c) => _inline(c.trim())).toList();
  }

  final hasHeader = rows.length > 1 && _tableSeparator.hasMatch(rows[1]);
  final body = [
    for (var i = hasHeader ? 2 : 0; i < rows.length; i++)
      if (!_tableSeparator.hasMatch(rows[i])) cells(rows[i]),
  ];
  if (body.isEmpty && !hasHeader) return RichParagraph(rows.join('\n'));
  return RichTable(body, header: hasHeader ? cells(rows[0]) : null);
}

List<RichBlock> _sources(String rest) {
  final urls = _url
      .allMatches(rest)
      .map((m) => m[0]!.replaceAll(RegExp(r'[.,;:!?)\]]+$'), ''))
      .toList();
  if (urls.isNotEmpty) {
    return [for (final url in urls) RichSource(_hostOf(url), url: url)];
  }
  return [
    for (final label in rest.split(';'))
      if (label.trim().isNotEmpty)
        RichSource(label.trim().replaceAll(RegExp(r'\.$'), '')),
  ];
}

String _hostOf(String url) {
  final host = Uri.tryParse(url)?.host ?? '';
  if (host.isEmpty) return url;
  return host.startsWith('www.') ? host.substring(4) : host;
}

/// One line of prose, possibly carrying a fact card or an inline list.
List<RichBlock> _line(String line) {
  var text = line;
  final trailing = <RichBlock>[];

  final cited = _inlineSource.firstMatch(text);
  if (cited != null) {
    trailing.addAll(_sources(cited[1]!));
    text = text.substring(0, cited.start).trim();
  }

  return [
    ..._factCard(text) ?? _inlineList(text) ?? _paragraph(text),
    ...trailing
  ];
}

List<RichBlock>? _factCard(String text) {
  final labels = _factLabel.allMatches(text).toList();
  if (labels.length < 2) return null;

  final facts = <RichFact>[];
  for (var i = 0; i < labels.length; i++) {
    final end = i + 1 < labels.length ? labels[i + 1].start : text.length;
    final value = _trimEnd(text.substring(labels[i].end, end));
    if (value.isEmpty) continue;
    final label = labels[i][1]!;
    facts.add(RichFact(_kindOf(label), label, value));
  }

  String? title;
  String? body;
  final intro = text.substring(0, labels.first.start).trim();
  final titled = RegExp(r'^([^:]{2,70}):\s+(.+)$').firstMatch(intro);
  if (titled != null) {
    title = titled[1]!.trim();
    body = _trimEnd(titled[2]!);
  } else if (intro.isNotEmpty) {
    final single = _trimEnd(intro);
    if (single.length <= 70 && !single.contains('. ')) {
      title = single;
    } else {
      body = single;
    }
  }

  return [RichFactCard(facts, title: title, body: body)];
}

RichFactKind _kindOf(String label) {
  const location = {'Konum', 'Location', 'Местоположение', 'Место'};
  const hours = {
    'Saatler',
    'Çalışma saatleri',
    'Opening hours',
    'Hours',
    'Часы работы',
    'Часы',
  };
  if (location.contains(label)) return RichFactKind.location;
  if (hours.contains(label)) return RichFactKind.hours;
  return RichFactKind.contact;
}

List<RichBlock>? _inlineList(String text) {
  final intro = _listIntro.firstMatch(text);
  if (intro == null) return null;

  var rest = intro[3]!;
  String? after;
  final stop = _sentenceBreak.firstMatch(rest);
  if (stop != null) {
    after = rest.substring(stop.end).trim();
    rest = rest.substring(0, stop.start);
  }
  rest = _trimEnd(rest);

  List<String>? items;
  final bySemicolon = rest.split(';').map((s) => s.trim()).toList();
  final byComma = rest.split(', ').map((s) => s.trim()).toList();
  if (bySemicolon.length >= 3 && bySemicolon.every((s) => _isItem(s, 90))) {
    items = bySemicolon;
  } else if (byComma.length >= 4 &&
      byComma.every((s) => _isItem(s, 48) && s.split(' ').length <= 6)) {
    items = byComma;
  }
  if (items == null) return null;

  final title = intro[2]!.trim();
  final pairs = items.map((s) => s.split(' — ')).toList();
  final list = pairs.every((p) => p.length == 2)
      ? RichTable([
          for (final p in pairs) [p[0].trim(), p[1].trim()]
        ], title: title)
      : RichList(items, title: title);

  return [
    if (intro[1] != null) RichParagraph(intro[1]!.trim()),
    list,
    if (after != null && after.isNotEmpty) ..._paragraph(after),
  ];
}

bool _isItem(String s, int maxLength) =>
    s.isNotEmpty && s.length <= maxLength && !s.contains('. ');

List<RichBlock> _paragraph(String text) {
  if (text.isEmpty) return const [];
  final labelled = _labelled.firstMatch(text);
  if (labelled != null && text.length <= 160 && !text.contains('**')) {
    return [RichParagraph('**${labelled[1]!.trim()}:** ${labelled[2]}')];
  }
  return [RichParagraph(text)];
}

/// The knowledge-only shape: "I found this on the official page:", the
/// passage, then its URL. The passage is a quotation, not AICAD's words.
List<RichBlock> _quotePassages(List<RichBlock> blocks) {
  final out = [...blocks];
  for (var i = 1; i + 1 < out.length; i++) {
    final before = out[i - 1];
    final passage = out[i];
    final next = out[i + 1];
    if (before is RichParagraph &&
        before.text.endsWith(':') &&
        passage is RichParagraph &&
        next is RichSource &&
        next.url != null) {
      out[i] = RichQuote(passage.text);
    }
  }
  return out;
}

/// Markdown a paragraph may still carry: single-star emphasis and code ticks
/// add nothing in a chat bubble. `**bold**` and links are drawn by
/// [LinkifiedText].
String _inline(String text) => text
    .replaceAllMapped(
        RegExp(r'(?<!\*)\*(?!\*)([^*\n]+?)(?<!\*)\*(?!\*)'), (m) => m[1]!)
    .replaceAll('`', '');

String _plain(String text) => _inline(text).replaceAll('**', '');

String _trimEnd(String text) =>
    text.trim().replaceAll(RegExp(r'[.;,]+$'), '').trim();

/// An AICAD answer, laid out from [parseRichAnswer].
class RichAnswer extends StatelessWidget {
  const RichAnswer(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final base = style ?? DefaultTextStyle.of(context).style;
    final blocks = parseRichAnswer(text);
    final children = <Widget>[];

    for (var i = 0; i < blocks.length; i++) {
      final block = blocks[i];
      if (block is RichSource) {
        // Consecutive citations share one row.
        final sources = <RichSource>[];
        while (i < blocks.length && blocks[i] is RichSource) {
          sources.add(blocks[i] as RichSource);
          i++;
        }
        i--;
        children.add(_Sources(sources: sources));
      } else {
        children.add(_block(context, block, base));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          children[i],
        ],
      ],
    );
  }

  Widget _block(BuildContext context, RichBlock block, TextStyle base) {
    return switch (block) {
      RichParagraph(:final text) => LinkifiedText(text, style: base),
      RichHeading(:final text) => Text(
          text,
          style: base.copyWith(
            fontSize: (base.fontSize ?? 14.5) + 1,
            fontWeight: FontWeight.w800,
            color: ArucadColors.primary,
          ),
        ),
      final RichList list => _RichListView(list: list, base: base),
      final RichTable table => _TableView(table: table, base: base),
      final RichFactCard card => _FactCardView(card: card, base: base),
      RichQuote(:final text) => _QuoteView(text: text, base: base),
      RichNote(:final text) => _NoteView(text: text, base: base),
      final RichSource source => _Sources(sources: [source]),
    };
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text, this.base);
  final String text;
  final TextStyle base;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          text,
          style: base.copyWith(fontWeight: FontWeight.w800),
        ),
      );
}

class _RichListView extends StatelessWidget {
  const _RichListView({required this.list, required this.base});
  final RichList list;
  final TextStyle base;

  @override
  Widget build(BuildContext context) {
    final chips = !list.ordered &&
        list.items.length >= 6 &&
        list.items.every((s) => s.length <= 40 && !s.contains('**'));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (list.title != null) _Title(list.title!, base),
        if (chips)
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final item in list.items)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: ArucadColors.primary.withValues(alpha: .07),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                        color: ArucadColors.primary.withValues(alpha: .18)),
                  ),
                  child: Text(
                    item,
                    style: base.copyWith(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: ArucadColors.primary,
                    ),
                  ),
                ),
            ],
          )
        else
          for (var i = 0; i < list.items.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 22,
                    child: list.ordered
                        ? Text(
                            '${i + 1}.',
                            style: base.copyWith(
                              fontWeight: FontWeight.w800,
                              color: ArucadColors.primary,
                            ),
                          )
                        : Padding(
                            padding: EdgeInsets.only(
                                top: (base.fontSize ?? 14.5) * .5),
                            child: Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: ArucadColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                  ),
                  Expanded(child: LinkifiedText(list.items[i], style: base)),
                ],
              ),
            ),
      ],
    );
  }
}

class _TableView extends StatelessWidget {
  const _TableView({required this.table, required this.base});
  final RichTable table;
  final TextStyle base;

  @override
  Widget build(BuildContext context) {
    final columns = [
      table.header?.length ?? 0,
      for (final row in table.rows) row.length,
    ].reduce((a, b) => a > b ? a : b);
    final cellStyle = base.copyWith(fontSize: 13);

    TableRow row(List<String> cells,
            {required Color color, bool header = false}) =>
        TableRow(
          decoration: BoxDecoration(color: color),
          children: [
            for (var c = 0; c < columns; c++)
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: LinkifiedText(
                  c < cells.length ? cells[c] : '',
                  style: header || (c == 0 && table.header == null)
                      ? cellStyle.copyWith(
                          fontWeight: FontWeight.w700,
                          color: header ? ArucadColors.primary : null,
                        )
                      : cellStyle,
                ),
              ),
          ],
        );

    final grid = Table(
      defaultColumnWidth:
          columns > 3 ? const IntrinsicColumnWidth() : const FlexColumnWidth(),
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      border: const TableBorder(
        horizontalInside: BorderSide(color: ArucadColors.border),
      ),
      children: [
        if (table.header != null)
          row(table.header!,
              color: ArucadColors.primary.withValues(alpha: .07), header: true),
        for (var r = 0; r < table.rows.length; r++)
          row(table.rows[r],
              color: r.isOdd ? ArucadColors.canvas : ArucadColors.paper),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (table.title != null) _Title(table.title!, base),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: ArucadColors.paper,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ArucadColors.border),
          ),
          // Wide tables scroll sideways instead of crushing every column.
          child: columns > 3
              ? SingleChildScrollView(
                  scrollDirection: Axis.horizontal, child: grid)
              : grid,
        ),
      ],
    );
  }
}

class _FactCardView extends StatelessWidget {
  const _FactCardView({required this.card, required this.base});
  final RichFactCard card;
  final TextStyle base;

  static (IconData, Color) _look(RichFactKind kind) => switch (kind) {
        RichFactKind.location => (Icons.place_outlined, ArucadColors.red),
        RichFactKind.hours => (Icons.schedule, ArucadColors.orange),
        RichFactKind.contact => (Icons.alternate_email, ArucadColors.primary),
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ArucadColors.paper,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ArucadColors.primary.withValues(alpha: .15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (card.title != null)
            Text(
              card.title!,
              style: base.copyWith(
                fontWeight: FontWeight.w800,
                color: ArucadColors.primary,
              ),
            ),
          if (card.body != null) ...[
            if (card.title != null) const SizedBox(height: 4),
            LinkifiedText(card.body!, style: base.copyWith(fontSize: 13.5)),
          ],
          for (final fact in card.facts) ...[
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: _look(fact.kind).$2.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(_look(fact.kind).$1,
                      size: 15, color: _look(fact.kind).$2),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fact.label,
                        style: base.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: ArucadColors.muted,
                        ),
                      ),
                      LinkifiedText(fact.value,
                          style: base.copyWith(fontSize: 13.5)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _QuoteView extends StatelessWidget {
  const _QuoteView({required this.text, required this.base});
  final String text;
  final TextStyle base;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: ArucadColors.paper,
        borderRadius: BorderRadius.circular(10),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 3, color: ArucadColors.primary),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: LinkifiedText(text,
                    style: base.copyWith(fontSize: 13.5, height: 1.4)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoteView extends StatelessWidget {
  const _NoteView({required this.text, required this.base});
  final String text;
  final TextStyle base;

  @override
  Widget build(BuildContext context) {
    final style = base.copyWith(
      fontSize: 11.5,
      fontStyle: FontStyle.italic,
      color: ArucadColors.muted,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 1),
          child: Icon(Icons.info_outline, size: 14, color: ArucadColors.muted),
        ),
        const SizedBox(width: 6),
        Expanded(child: Text(text, style: style)),
      ],
    );
  }
}

class _Sources extends StatelessWidget {
  const _Sources({required this.sources});
  final List<RichSource> sources;

  Future<void> _open(BuildContext context, String url) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final failed = AppLocale.of(context).t('link_open_failed');
    try {
      final ok =
          await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      if (!ok) messenger?.showSnackBar(SnackBar(content: Text(failed)));
    } catch (_) {
      messenger?.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final source in sources) _chip(context, source),
      ],
    );
  }

  Widget _chip(BuildContext context, RichSource source) {
    final url = source.url;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(url == null ? Icons.menu_book_outlined : Icons.link,
            size: 14, color: ArucadColors.primary),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            source.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: ArucadColors.primary,
            ),
          ),
        ),
        if (url != null) ...[
          const SizedBox(width: 3),
          const Icon(Icons.open_in_new, size: 12, color: ArucadColors.primary),
        ],
      ],
    );
    final decoration = BoxDecoration(
      color: ArucadColors.paper,
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: ArucadColors.primary.withValues(alpha: .25)),
    );
    const padding = EdgeInsets.symmetric(horizontal: 10, vertical: 6);

    if (url == null) {
      return Container(
          padding: padding, decoration: decoration, child: content);
    }
    return Tooltip(
      message: url,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: () => _open(context, url),
          child: Ink(padding: padding, decoration: decoration, child: content),
        ),
      ),
    );
  }
}
