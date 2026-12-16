import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/search_service.dart';
import '../data/settings.dart';
import '../data/user_db.dart';
import 'app_theme.dart';
import 'icons.dart';
import 'kanji_page.dart';
import 'l10n.dart';
import 'motion.dart';
import 'tokens.dart';
import 'widgets.dart';
import 'word_page.dart';
import 'word_row.dart';

class _Favs {
  const _Favs(this.words, this.kanji);
  final List<WordSummary> words;
  final List<KanjiDetail> kanji;
}

/// First gloss group of each shown language.
List<String> _firsts(WordSummary w, Set<GlossLang> langs) =>
    [for (final s in pickSummaries(w.sumEn, w.sumDe, w.sumRu, langs)) s.split(';').first.trim()];

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key, required this.service, required this.userDb});
  final SearchService service;
  final UserDb userDb;

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  late Future<_Favs> _future = _load();

  Future<_Favs> _load() async {
    final wordIds = [for (final e in widget.userDb.favorites(EntryType.word)) int.parse(e.id)];
    final lits = [for (final e in widget.userDb.favorites(EntryType.kanji)) e.id];
    final words = await widget.service.summaries(wordIds);
    final kanji = [
      for (final k in await Future.wait(lits.map(widget.service.kanji))) ?k,
    ];
    return _Favs(words, kanji);
  }

  void _reload() {
    if (mounted) {
      setState(() {
        _future = _load();
      });
    }
  }

  void _remove(EntryType t, String id) => widget.userDb.removeFavorite(t, id);

  void _copyAll(_Favs f) {
    final lang = AppSettingsScope.of(context).glossLangs;
    final lines = [
      for (final w in f.words)
        [w.written ?? w.reading ?? '', w.reading ?? '', _firsts(w, lang).join(' / ')].join('\t'),
      for (final k in f.kanji)
        [k.literal, [...k.on, ...k.kun].join('、'), k.meanings.isEmpty ? '' : k.meanings.first].join('\t'),
    ];
    copyText(context, lines.join('\n'), message: context.l10n.copiedFavorites(lines.length));
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_Favs>(
      future: _future,
      builder: (context, snap) {
        final f = snap.data;
        final l = context.l10n;
        return DefaultTabController(
          length: 2,
          animationDuration: context.dur(),
          child: Scaffold(
            appBar: AppBar(
              title: Text(l.favorites),
              actions: [
                IconButton(
                  tooltip: l.copyAllText,
                  icon: const Icon(AppIcons.copyAll),
                  onPressed: f == null ? null : () => _copyAll(f),
                ),
                const SizedBox(width: Gap.xs),
              ],
              bottom: TabBar(tabs: [Tab(text: l.words), Tab(text: l.kanji)]),
            ),
            body: ContentColumn(
              child: AnimatedSwitcher(
                duration: context.dur(),
                child: f == null
                    ? const LoadingState(key: ValueKey('loading'))
                    : TabBarView(key: const ValueKey('tabs'), children: [_words(f), _kanji(f)]),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _star(VoidCallback onPressed) => IconButton(
        tooltip: context.l10n.remove,
        icon: const Icon(AppIcons.starFilled, color: AppTheme.star),
        onPressed: onPressed,
      );

  Widget _words(_Favs f) {
    if (f.words.isEmpty) {
      return FadeIn(
        child: EmptyState(
            icon: AppIcons.emptyFavorites,
            title: context.l10n.noFavoriteWords,
            hint: context.l10n.favoriteWordHint),
      );
    }
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: Gap.sm),
      children: [
        for (final w in f.words)
          AnimatedRow(
            key: ValueKey('w${w.id}'),
            builder: (remove) => Dismissible(
              key: ValueKey('w${w.id}'),
              background: const DismissBackground(alignment: Alignment.centerLeft),
              secondaryBackground: const DismissBackground(alignment: Alignment.centerRight),
              onDismissed: (_) {
                _remove(EntryType.word, '${w.id}');
                setState(() => f.words.remove(w));
              },
              child: WordRow(
                headword: w.headline,
                reading: w.written != null ? w.reading : null,
                meanings: _firsts(w, AppSettingsScope.of(context).glossLangs).map((s) => formatGlosses([s])).join('\n'),
                badges: wordBadges(context, w),
                trailing: _star(() => remove(() {
                      _remove(EntryType.word, '${w.id}');
                      _reload();
                    })),
                onTap: () async {
                  await Navigator.of(context).push(appRoute<void>(
                    (_) => WordPage(service: widget.service, userDb: widget.userDb, summary: w),
                  ));
                  _reload();
                },
              ),
            ),
          ),
      ],
    );
  }
  Widget _kanji(_Favs f) {
    if (f.kanji.isEmpty) {
      return FadeIn(
        child: EmptyState(
            icon: AppIcons.emptyFavorites,
            title: context.l10n.noFavoriteKanji,
            hint: context.l10n.favoriteKanjiHint),
      );
    }
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: Gap.sm),
      children: [
        for (final k in f.kanji)
          AnimatedRow(
            key: ValueKey('k${k.literal}'),
            builder: (remove) => Dismissible(
              key: ValueKey('k${k.literal}'),
              background: const DismissBackground(alignment: Alignment.centerLeft),
              secondaryBackground: const DismissBackground(alignment: Alignment.centerRight),
              onDismissed: (_) {
                _remove(EntryType.kanji, k.literal);
                setState(() => f.kanji.remove(k));
              },
              child: KanjiRow(
                kanji: k,
                trailing: _star(() => remove(() {
                      _remove(EntryType.kanji, k.literal);
                      _reload();
                    })),
                onTap: () async {
                  await Navigator.of(context).push(appRoute<void>(
                    (_) => KanjiPage(service: widget.service, userDb: widget.userDb, literal: k.literal),
                  ));
                  _reload();
                },
              ),
            ),
          ),
      ],
    );
  }
}
