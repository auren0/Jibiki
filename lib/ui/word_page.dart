import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../data/kanji_service.dart';
import '../data/models.dart';
import '../data/search_service.dart';
import '../data/settings.dart';
import '../data/user_db.dart';
import 'app_theme.dart';
import 'examples.dart';
import 'fav_star.dart';
import 'kanji_page.dart';
import 'icons.dart';
import 'l10n.dart';
import 'tokens.dart';
import 'widgets.dart';
import 'word_row.dart';

/// Text where every kanji character is tappable.
class _KanjiText extends StatefulWidget {
  const _KanjiText({required this.text, required this.style, required this.onKanji});
  final String text;
  final TextStyle style;
  final void Function(String) onKanji;

  @override
  State<_KanjiText> createState() => _KanjiTextState();
}

class _KanjiTextState extends State<_KanjiText> {
  final _recognizers = <TapGestureRecognizer>[];

  @override
  void dispose() {
    for (final r in _recognizers) {
      r.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
    final color = Theme.of(context).colorScheme.primary;
    final spans = <InlineSpan>[];
    for (final rune in widget.text.runes) {
      final ch = String.fromCharCode(rune);
      if (isSingleKanji(ch)) {
        final r = TapGestureRecognizer()..onTap = () => widget.onKanji(ch);
        _recognizers.add(r);
        spans.add(TextSpan(
          text: ch,
          style: TextStyle(
              color: color,
              decoration: TextDecoration.underline,
              decorationStyle: TextDecorationStyle.dotted),
          recognizer: r,
        ));
      } else {
        spans.add(TextSpan(text: ch));
      }
    }
    return Text.rich(TextSpan(style: widget.style, children: spans));
  }
}


class WordPage extends StatefulWidget {
  const WordPage({super.key, required this.service, required this.userDb, required this.summary});
  final SearchService service;
  final UserDb userDb;
  final WordSummary summary;

  @override
  State<WordPage> createState() => _WordPageState();
}

class _WordPageState extends State<WordPage> {
  SearchService get service => widget.service;
  WordSummary get summary => widget.summary;
  late final Future<WordDetail?> _future = service.detail(summary.id);

  @override
  void initState() {
    super.initState();
    widget.userDb.addHistory(EntryType.word, '${summary.id}', summary.headline);
  }

  static final _langNames = {for (final l in GlossLang.values) l.code: l.label};

  void _openKanji(String k) => Navigator.of(context)
      .push(appRoute<void>((_) => KanjiPage(service: service, userDb: widget.userDb, literal: k)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.word), actions: [
        FavStar(userDb: widget.userDb, type: EntryType.word, id: '${summary.id}'),
        const SizedBox(width: Gap.xs),
      ]),
      body: ContentColumn(
        child: SelectionArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.sm, Gap.lg, Gap.xxl),
            children: [
              _header(context),
              FutureBuilder<WordDetail?>(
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
                        : d == null
                            ? EmptyState(key: const ValueKey('none'), icon: AppIcons.error, title: context.l10n.entryNotFound)
                            : KeyedSubtree(key: const ValueKey('detail'), child: _detail(context, d)),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final theme = Theme.of(context);
    final showReading = summary.written != null && summary.reading != null;
    return Padding(
      padding: const EdgeInsets.only(top: Gap.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(summary.headline,
              style: theme.textTheme.headlineLarge?.ja.copyWith(fontSize: GlyphSize.headword)),
          if (showReading)
            Text(summary.reading!, style: theme.textTheme.titleLarge?.ja.copyWith(color: theme.colorScheme.primary)),
          if (wordBadges(context, summary).isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: Gap.sm),
              child: Wrap(spacing: Gap.sm, runSpacing: Gap.sm, children: wordBadges(context, summary)),
            ),
        ],
      ),
    );
  }

  Widget _detail(BuildContext context, WordDetail d) {
    final kanji = <String>{
      for (final f in d.kanjiForms)
        for (final r in f.text.runes)
          if (isSingleKanji(String.fromCharCode(r))) String.fromCharCode(r),
    };
    final senses = [for (var i = 0; i < d.senses.length; i++) _sense(context, d, i)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (d.kanjiForms.isNotEmpty) ...[
          SectionHeader(context.l10n.writtenForms),
          _group([for (final f in d.kanjiForms) _form(context, d, f, copyTooltip: context.l10n.copyWord, tappable: true)]),
        ],
        SectionHeader(context.l10n.readings),
        _group([for (final f in d.kanaForms) _form(context, d, f, copyTooltip: context.l10n.copyReading)]),
        SectionHeader(context.l10n.meanings),
        _group(senses),
        SectionHeader(context.l10n.examples),
        ExamplesSection(examples: d.examples),
        if (kanji.isNotEmpty) ...[
          SectionHeader(context.l10n.kanji),
          Wrap(
            spacing: Gap.sm,
            runSpacing: Gap.sm,
            children: [for (final k in kanji) _kanjiChip(context, k)],
          ),
        ],
      ],
    );
  }

  /// A card holding rows separated by dividers.
  Widget _group(List<Widget> rows) => Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) const Divider(),
              rows[i],
            ],
          ],
        ),
      );

  Widget _kanjiChip(BuildContext context, String k) {
    final s = Theme.of(context).colorScheme;
    return Material(
      color: s.surfaceContainerHigh,
      borderRadius: Rad.mdAll,
      child: InkWell(
        borderRadius: Rad.mdAll,
        onTap: () => _openKanji(k),
        child: Tooltip(
          message: context.l10n.kanjiNamed(k),
          child: SizedBox.square(dimension: 56, child: Center(child: KanjiGlyph(k, size: GlyphSize.chip))),
        ),
      ),
    );
  }

  Widget _form(BuildContext context, WordDetail d, WordForm f, {required String copyTooltip, bool tappable = false}) {
    final theme = Theme.of(context);
    final tags = f.tags.map((t) => d.tags[t] ?? t);
    final formStyle = theme.textTheme.headlineSmall!.ja;
    return Padding(
      padding: const EdgeInsets.only(left: Gap.lg, top: Gap.xs, bottom: Gap.xs),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                tappable
                    ? _KanjiText(text: f.text, style: formStyle, onKanji: _openKanji)
                    : Text(f.text, style: formStyle),
                if (f.common || f.tags.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: Gap.xs),
                    child: Wrap(spacing: Gap.sm, runSpacing: Gap.sm, children: [
                      if (f.common) TagBadge(context.l10n.common),
                      for (final t in tags) AppChip(t, style: theme.textTheme.labelSmall),
                    ]),
                  ),
              ],
            ),
          ),
          const SizedBox(width: Gap.sm),
          IconButton(
            tooltip: copyTooltip,
            icon: const Icon(AppIcons.copy, size: 20),
            onPressed: () => copyText(context, f.text),
          ),
        ],
      ),
    );
  }

  Widget _sense(BuildContext context, WordDetail d, int i) {
    final theme = Theme.of(context);
    final s = d.senses[i];
    final shown = pickGlosses(s.glosses, AppSettingsScope.of(context).glossLangs);
    final prevPos = i > 0 ? d.senses[i - 1].pos.join(',') : null;
    final showPos = prevPos != s.pos.join(',');
    final labels = [
      if (showPos) ...s.pos.map((t) => posLabel(context.l10n, t) ?? d.tags[t] ?? t),
      ...[...s.misc, ...s.field].map((t) => d.tags[t] ?? t),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.md, Gap.xs, Gap.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: Gap.xl),
            child: Text('${i + 1}.',
                style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
          const SizedBox(width: Gap.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (labels.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Gap.xs),
                    child: Text(labels.join(' · '),
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary)),
                  ),
                for (final e in shown.entries)
                  Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: Gap.xs),
                          child: Text(
                            shown.length > 1
                                ? '${formatGlosses(e.value)}  (${_langNames[e.key] ?? e.key})'
                                : formatGlosses(e.value),
                            style: theme.textTheme.bodyLarge,
                          ),
                        ),
                      ),
                      const SizedBox(width: Gap.sm),
                      IconButton(
                        tooltip: context.l10n.copyMeaning,
                        icon: const Icon(AppIcons.copy, size: 20),
                        onPressed: () => copyText(context, formatGlosses(e.value)),
                      ),
                    ],
                  ),
                if (s.info.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(right: Gap.md),
                    child: Text(s.info,
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
