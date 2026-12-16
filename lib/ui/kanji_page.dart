import 'package:material_ui/material_ui.dart';


import '../data/models.dart';
import '../data/search_service.dart';
import '../data/settings.dart';
import '../data/user_db.dart';
import 'app_theme.dart';
import 'l10n.dart';
import 'fav_star.dart';
import 'stroke_order.dart';
import 'icons.dart';
import 'tokens.dart';
import 'widgets.dart';
import 'word_page.dart';
import 'word_row.dart';

class _KanjiData {
  const _KanjiData(this.kanji, this.strokes, this.words);
  final KanjiDetail? kanji;
  final List<KanjiStroke> strokes;
  final List<WordSummary> words;
}


class KanjiPage extends StatefulWidget {
  const KanjiPage({super.key, required this.service, required this.userDb, required this.literal});
  final SearchService service;
  final UserDb userDb;
  final String literal;

  @override
  State<KanjiPage> createState() => _KanjiPageState();
}

class _KanjiPageState extends State<KanjiPage> {
  late final Future<_KanjiData> _future = _load();

  @override
  void initState() {
    super.initState();
    widget.userDb.addHistory(EntryType.kanji, widget.literal, widget.literal);
  }

  Future<_KanjiData> _load() async {
    final r = await Future.wait([
      widget.service.kanji(widget.literal),
      widget.service.strokes(widget.literal),
      widget.service.wordsWithKanji(widget.literal),
    ]);
    return _KanjiData(r[0] as KanjiDetail?, r[1] as List<KanjiStroke>, r[2] as List<WordSummary>);
  }

  static String _grade(AppLocalizations l, int g) => switch (g) {
        8 => l.secondarySchool,
        9 || 10 => l.jinmeiyo,
        _ => l.grade('$g'),
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.kanji), actions: [
        FavStar(userDb: widget.userDb, type: EntryType.kanji, id: widget.literal),
        const SizedBox(width: Gap.xs),
      ]),
      body: ContentColumn(
        child: SelectionArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.sm, Gap.lg, Gap.xxl),
            children: [
              // The glyph is on screen at once, so the Hero flight has a destination.
              Card(
                color: theme.colorScheme.surfaceContainer,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.sm, Gap.sm, Gap.xl),
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.centerRight,
                        child: IconButton(
                          tooltip: context.l10n.copyKanji,
                          icon: const Icon(AppIcons.copy, size: 20),
                          onPressed: () => copyText(context, widget.literal),
                        ),
                      ),
                      KanjiGlyph(widget.literal, size: GlyphSize.hero),
                    ],
                  ),
                ),
              ),
              FutureBuilder<_KanjiData>(
                future: _future,
                builder: (context, snap) {
                  final done = snap.connectionState == ConnectionState.done;
                  final d = snap.data;
                  return AnimatedSwitcher(
                    duration: context.dur(),
                    layoutBuilder: (current, previous) => Stack(
                      fit: StackFit.passthrough,
                      alignment: Alignment.topCenter,
                      children: [...previous, ?current],
                    ),
                    child: !done
                        ? const Padding(key: ValueKey('loading'), padding: Pad.xl, child: LoadingState())
                        : d == null || d.kanji == null
                            ? EmptyState(key: const ValueKey('none'), icon: AppIcons.error, title: context.l10n.kanjiNotFound)
                            : KeyedSubtree(key: const ValueKey('detail'), child: _details(context, d)),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chips(Iterable<String> items, {bool accent = false, bool japanese = false}) {
    final style = Theme.of(context).textTheme.titleMedium!;
    return Wrap(
      spacing: Gap.sm,
      runSpacing: Gap.sm,
      children: [for (final s in items) AppChip(s, accent: accent, style: japanese ? style.ja : style)],
    );
  }

  Widget _label(String s) => Padding(
        padding: const EdgeInsets.only(top: Gap.md, bottom: Gap.sm),
        child: Text(s,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
      );

  Widget _details(BuildContext context, _KanjiData d) {
    final theme = Theme.of(context);
    final k = d.kanji!;
    final l = context.l10n;
    final info = <String>[
      if (k.strokes != null) l.strokes(k.strokes!),
      if (k.jlpt != null) 'JLPT N${k.jlpt}',
      if (k.grade != null) _grade(l, k.grade!),
      if (k.freq != null) l.frequencyRank('${k.freq}'),
    ];
    final readings = [...k.on, ...k.kun];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (info.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: Gap.md),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: Gap.sm,
              runSpacing: Gap.sm,
              children: [for (final s in info) AppChip(s, accent: true)],
            ),
          ),
        if (k.meanings.isNotEmpty) ...[
          SectionHeader(l.meanings,
              trailing: IconButton(
                tooltip: l.copyMeanings,
                icon: const Icon(AppIcons.copy, size: 20),
                onPressed: () => copyText(context, k.meanings.join(', ')),
              )),
          _chips(k.meanings),
        ],
        if (readings.isNotEmpty) ...[
          SectionHeader(l.readings,
              trailing: IconButton(
                tooltip: l.copyReadings,
                icon: const Icon(AppIcons.copy, size: 20),
                onPressed: () => copyText(context, readings.join('、')),
              )),
          if (k.on.isNotEmpty) ...[_label(l.onReading), _chips(k.on, accent: true, japanese: true)],
          if (k.kun.isNotEmpty) ...[_label(l.kunReading), _chips(k.kun, accent: true, japanese: true)],
        ],
        if (k.radical != null) ...[
          SectionHeader(l.radical),
          Align(
            alignment: Alignment.centerLeft,
            child: _chips([l.kangxiRadical(String.fromCharCode(0x2F00 + k.radical! - 1), '${k.radical}')]),
          ),
        ],
        SectionHeader(l.strokeOrder),
        Card(
          child: Padding(
            padding: Pad.lg,
            child: Center(child: StrokeOrderView(strokes: d.strokes)),
          ),
        ),
        SectionHeader(l.wordsWith(k.literal)),
        Text(l.commonFirst,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: Gap.sm),
        if (d.words.isEmpty)
          Padding(padding: Pad.sm, child: Text(l.noneFound))
        else
          Card(
            child: Column(
              children: [
                for (final w in d.words)
                  WordRow(
                    key: ValueKey('w${w.id}'),
                    headword: w.headline,
                    reading: w.written != null ? w.reading : null,
                    meanings: summaryText(w, AppSettingsScope.of(context).glossLangs),
                    badges: wordBadges(context, w),
                    onTap: () => Navigator.of(context).push(appRoute<void>(
                        (_) => WordPage(service: widget.service, userDb: widget.userDb, summary: w))),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
