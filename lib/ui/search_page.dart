import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/kanji_service.dart';
import '../data/models.dart';
import '../data/search_service.dart';
import '../data/settings.dart';
import '../data/user_db.dart';
import 'app_theme.dart';
import 'component_search_page.dart';
import 'favorites_page.dart';
import 'handwriting_pad.dart';
import 'icons.dart';
import 'kanji_page.dart';
import 'l10n.dart';
import 'level_filter.dart';
import 'motion.dart';
import 'settings_page.dart';
import 'text_page.dart';
import 'tokens.dart';
import 'widgets.dart';
import 'word_page.dart';
import 'word_row.dart';

class _FocusSearch extends Intent {
  const _FocusSearch({this.onlyIfUnfocused = false});
  final bool onlyIfUnfocused;
}

class _FocusSearchAction extends Action<_FocusSearch> {
  _FocusSearchAction(this.node, this.controller);
  final FocusNode node;
  final TextEditingController controller;

  // "/" must stay a normal character while typing in the field.
  @override
  bool isEnabled(_FocusSearch intent) => !intent.onlyIfUnfocused || !node.hasFocus;

  @override
  Object? invoke(_FocusSearch intent) {
    node.requestFocus();
    controller.selection = TextSelection(baseOffset: 0, extentOffset: controller.text.length);
    return null;
  }
}

class SearchPage extends StatefulWidget {
  const SearchPage({super.key, required this.service, required this.userDb});
  final SearchService service;
  final UserDb userDb;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  static const _pageSize = 30;
  static const _animatedRows = 10;

  final _controller = TextEditingController();
  final _focus = FocusNode();
  final _page = FocusNode(
    debugLabel: 'search page',
    skipTraversal: true,
  ); // keeps shortcuts live when the field is unfocused
  final _scroll = ScrollController();
  final _results = <SearchItem>[];
  Set<int> _levels = const {}; // JLPT filter; kept while the screen lives
  final _animated = <int>{}; // row indexes already animated for the current result set
  Timer? _debounce;
  int _requestId = 0;
  bool _loading = false;
  bool _slow = false; // loading for > 150 ms: only then show the spinner
  bool _done = true;
  String _query = '';
  KanjiDetail? _kanji;
  bool _handwriting = false; // handwriting pad open
  Set<String>? _shownHistory; // history rows of the last build: new ones grow in

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.positions.length == 1 && _scroll.position.extentAfter < 400) _loadMore();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focus.dispose();
    _page.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () => _run(text.trim()));
  }

  void _clear() {
    _debounce?.cancel();
    _controller.clear();
    _run('');
    _focus.requestFocus();
  }

  void _toggleHandwriting() {
    setState(() => _handwriting = !_handwriting);
    if (_handwriting) _page.requestFocus(); // hide the soft keyboard while drawing
  }

  /// Handwriting candidate: appended, so words can be composed character by character.
  void _append(String c) {
    final t = _controller.text + c;
    _controller.value = TextEditingValue(text: t, selection: TextSelection.collapsed(offset: t.length));
    _debounce?.cancel();
    _run(t.trim());
  }

  Future<void> _run(String q) async {
    final id = ++_requestId;
    _query = q;
    if (q.isEmpty && _levels.isEmpty) {
      setState(() {
        _results.clear();
        _animated.clear();
        _kanji = null;
        _loading = false;
        _slow = false;
        _done = true;
      });
      return;
    }
    setState(() {
      _loading = true;
      _slow = false;
    });
    Timer(const Duration(milliseconds: 150), () {
      if (mounted && id == _requestId && _loading) setState(() => _slow = true);
    });
    final kanjiF = isSingleKanji(q) ? widget.service.kanji(q) : Future<KanjiDetail?>.value();
    final page = await _fetch(q, 0);
    final kanji = await kanjiF;
    if (!mounted || id != _requestId) return;
    setState(() {
      _kanji = kanji != null && (_levels.isEmpty || _levels.contains(kanji.jlpt)) ? kanji : null;
      _animated.clear();
      _results
        ..clear()
        ..addAll(page);
      _done = page.length < _pageSize;
      _loading = false;
      _slow = false;
    });
    if (_scroll.positions.length == 1) _scroll.jumpTo(0);
  }

  /// A page of results: search (optionally filtered), or browse a level when the query is empty.
  Future<List<SearchItem>> _fetch(String q, int offset) async {
    if (q.isEmpty) return widget.service.browse(_levels, limit: _pageSize, offset: offset);
    final words = await widget.service.search(q, limit: _pageSize, offset: offset, levels: _levels);
    return [for (final w in words) SearchItem.word(w)];
  }

  void _setLevels(Set<int> levels) {
    setState(() => _levels = levels);
    _debounce?.cancel();
    _run(_query);
  }

  Future<void> _loadMore() async {
    if (_loading || _done || (_query.isEmpty && _levels.isEmpty)) return;
    final id = _requestId;
    setState(() => _loading = true);
    final page = await _fetch(_query, _results.length);
    if (!mounted || id != _requestId) return;
    setState(() {
      _results.addAll(page);
      _done = page.length < _pageSize;
      _loading = false;
    });
  }

  Future<void> _open(Widget page) async {
    await Navigator.of(context).push(appRoute<void>((_) => page));
    if (mounted) setState(() {}); // history / favorites may have changed
  }

  @override
  Widget build(BuildContext context) {
    final compact = Layout.isCompact(context);
    final field = _SearchField(
      controller: _controller,
      focus: _focus,
      autofocus: !compact,
      onChanged: _onChanged,
      onClear: _clear,
      onTapOutside: _page.requestFocus,
      handwriting: _handwriting,
      onHandwriting: _toggleHandwriting,
    );
    final filter = LevelFilter(selected: _levels, onChanged: _setLevels);
    // Phones: docked above the field (hidden while the keyboard is up). Wide: side panel.
    final showPad = _handwriting && (!compact || MediaQuery.viewInsetsOf(context).bottom == 0);
    final pad = Reveal(
      axis: compact ? Axis.vertical : Axis.horizontal,
      child: !showPad
          ? null
          : compact
              ? HandwritingPad(recognize: widget.service.recognize, onPick: _append, onClose: _toggleHandwriting)
              : SizedBox(
                  width: MediaQuery.sizeOf(context).width >= Layout.wide ? 360 : 300,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(
                        left: BorderSide(color: Theme.of(context).colorScheme.outlineVariant, width: Layout.outline),
                      ),
                    ),
                    child: HandwritingPad(
                      wide: true,
                      recognize: widget.service.recognize,
                      onPick: _append,
                      onClose: _toggleHandwriting,
                    ),
                  ),
                ),
    );
    final list = AnimatedSwitcher(
      duration: context.dur(),
      layoutBuilder: (current, previous) => Stack(fit: StackFit.expand, children: [...previous, ?current]),
      child: _buildBody(),
    );
    return Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.keyK, control: true): _FocusSearch(),
        SingleActivator(LogicalKeyboardKey.keyK, meta: true): _FocusSearch(),
        SingleActivator(LogicalKeyboardKey.slash): _FocusSearch(onlyIfUnfocused: true),
      },
      child: Actions(
        actions: {_FocusSearch: _FocusSearchAction(_focus, _controller)},
        child: Focus(
          focusNode: _page,
          autofocus: compact,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Jibiki'),
              actions: [
                IconButton(
                  tooltip: context.l10n.readText,
                  icon: const Icon(AppIcons.text),
                  onPressed: () => _open(TextPage(service: widget.service, userDb: widget.userDb)),
                ),
                const SizedBox(width: Gap.sm),
                IconButton(
                  tooltip: context.l10n.searchByComponents,
                  icon: const Icon(AppIcons.components),
                  onPressed: () => _open(ComponentSearchPage(service: widget.service, userDb: widget.userDb)),
                ),
                const SizedBox(width: Gap.sm),
                IconButton(
                  tooltip: context.l10n.favorites,
                  icon: const Icon(AppIcons.star),
                  onPressed: () => _open(FavoritesPage(service: widget.service, userDb: widget.userDb)),
                ),
                const SizedBox(width: Gap.sm),
                IconButton(
                  tooltip: context.l10n.settings,
                  icon: const Icon(AppIcons.settings),
                  onPressed: () => _open(const SettingsPage()),
                ),
                const SizedBox(width: Gap.xs),
              ],
            ),
            // Phones: the field sits at the bottom, within thumb reach. Wide: on top.
            body: compact
                ? ContentColumn(
                    child: Column(
                      children: [
                        Expanded(child: list),
                        pad,
                        filter,
                        Padding(
                          padding: const EdgeInsets.fromLTRB(Gap.md, Gap.sm, Gap.md, Gap.md),
                          child: field,
                        ),
                      ],
                    ),
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: ContentColumn(
                          child: Column(
                            children: [
                              Padding(padding: Pad.md, child: field),
                              filter,
                              Expanded(child: list),
                            ],
                          ),
                        ),
                      ),
                      pad,
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_results.isNotEmpty || _kanji != null) return _buildList();
    if (_query.isEmpty && _levels.isEmpty) return _buildHistory();
    if (_loading) {
      return _slow
          ? LoadingState(key: const ValueKey('loading'), label: context.l10n.searching)
          : const SizedBox.shrink(key: ValueKey('blank'));
    }
    return EmptyState(
      key: const ValueKey('none'),
      icon: AppIcons.noResults,
      title: context.l10n.noResults,
      hint: _levels.isEmpty ? context.l10n.noResultsHint : context.l10n.noResultsLevelHint,
    );
  }

  Widget _buildList() {
    final k = _kanji;
    final off = k == null ? 0 : 1; // kanji card is item 0
    return ListView.builder(
      key: const ValueKey('results'),
      controller: _scroll,
      padding: const EdgeInsets.symmetric(vertical: Gap.sm),
      itemCount: _results.length + off + (_done ? 0 : 1),
      itemBuilder: (context, i) {
        if (k != null && i == 0) {
          return AppearIn(
            key: ValueKey('a${k.literal}'),
            index: 0,
            play: _animated.add(-1),
            child: _kanjiCard(k),
          );
        }
        i -= off;
        if (i >= _results.length) {
          return const Padding(
            padding: Pad.lg,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final item = _results[i];
        final Widget row;
        if (item.kanji case final k?) {
          row = KanjiRow(
            key: ValueKey(item.key),
            kanji: k,
            onTap: () => _open(KanjiPage(service: widget.service, userDb: widget.userDb, literal: k.literal)),
          );
        } else {
          final w = item.word!;
          row = WordRow(
            key: ValueKey(item.key),
            headword: w.headline,
            reading: w.written != null && w.reading != null ? w.reading : null,
            meanings: summaryText(w, AppSettingsScope.of(context).glossLangs),
            badges: wordBadges(context, w),
            onTap: () => _open(WordPage(service: widget.service, userDb: widget.userDb, summary: w)),
          );
        }
        final wrapKey = ValueKey('a:${item.key}');
        if (i >= _animatedRows) return KeyedSubtree(key: wrapKey, child: row);
        return AppearIn(key: wrapKey, index: i + off, play: _animated.add(i), child: row);
      },
    );
  }

  Widget _kanjiCard(KanjiDetail k) => Padding(
        padding: const EdgeInsets.fromLTRB(Gap.sm, Gap.xs, Gap.sm, Gap.sm),
        child: Card(
          color: Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.5),
          child: KanjiRow(
            kanji: k,
            trailing: const Icon(AppIcons.chevron),
            onTap: () => _open(KanjiPage(service: widget.service, userDb: widget.userDb, literal: k.literal)),
          ),
        ),
      );

  Widget _buildHistory() {
    final items = widget.userDb.history();
    if (items.isEmpty) {
      final wasShown = _shownHistory?.isNotEmpty ?? false;
      _shownHistory = {};
      final empty = EmptyState(
        icon: AppIcons.search,
        title: context.l10n.searchIdleTitle,
        hint: context.l10n.searchHint,
      );
      return KeyedSubtree(key: const ValueKey('idle'), child: wasShown ? FadeIn(child: empty) : empty);
    }
    final theme = Theme.of(context);
    final before = _shownHistory;
    _shownHistory = {for (final e in items) '${e.type.name}:${e.id}'};
    return Column(
      key: const ValueKey('idle'),
      children: [
        Padding(
          padding: const EdgeInsets.only(left: Gap.lg, right: Gap.sm),
          child: Row(
            children: [
              const Icon(AppIcons.history, size: 20),
              const SizedBox(width: Gap.sm),
              Expanded(child: Text(context.l10n.recent, style: theme.textTheme.titleSmall)),
              const SizedBox(width: Gap.sm),
              TextButton(
                onPressed: () => setState(widget.userDb.clearHistory),
                child: Text(context.l10n.clearHistory),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: Gap.sm),
            children: [
              for (final e in items)
                AnimatedRow(
                  key: ValueKey('${e.type.name}:${e.id}'),
                  appear: before != null && !before.contains('${e.type.name}:${e.id}'),
                  builder: (_) => Dismissible(
                  key: ValueKey('${e.type.name}:${e.id}'),
                  background: const DismissBackground(alignment: Alignment.centerLeft),
                  secondaryBackground: const DismissBackground(alignment: Alignment.centerRight),
                  onDismissed: (_) => setState(() => widget.userDb.removeHistory(e.type, e.id)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Gap.sm),
                    child: ListTile(
                      leading: Icon(e.type == EntryType.word ? AppIcons.word : AppIcons.kanji),
                      title: Text(e.text, style: theme.textTheme.titleMedium?.ja),
                      onTap: () => _openHistory(e),
                    ),
                  ),
                )),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _openHistory(UserEntry e) async {
    if (e.type == EntryType.kanji) {
      await _open(KanjiPage(service: widget.service, userDb: widget.userDb, literal: e.id));
    } else {
      final s = await widget.service.summaries([int.parse(e.id)]);
      if (s.isEmpty || !mounted) return;
      await _open(WordPage(service: widget.service, userDb: widget.userDb, summary: s.first));
    }
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.focus,
    required this.autofocus,
    required this.onChanged,
    required this.onClear,
    required this.onTapOutside,
    required this.handwriting,
    required this.onHandwriting,
  });
  final TextEditingController controller;
  final FocusNode focus;
  final bool autofocus;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final VoidCallback onTapOutside;
  final bool handwriting;
  final VoidCallback onHandwriting;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focus,
      autofocus: autofocus,
      onChanged: onChanged,
      onTapOutside: (_) => onTapOutside(),
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: context.l10n.searchHint,
        prefixIcon: const Icon(AppIcons.search),
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (context, v, _) => AnimatedSwitcher(
                duration: context.dur(Dur.fast),
                transitionBuilder: (child, a) => ScaleTransition(scale: a, child: FadeTransition(opacity: a, child: child)),
                child: v.text.isEmpty
                    ? const SizedBox.shrink()
                    : IconButton(tooltip: context.l10n.clear, icon: const Icon(AppIcons.clear), onPressed: onClear),
              ),
            ),
            const SizedBox(width: Gap.sm),
            IconButton(
              tooltip: handwriting ? context.l10n.closeHandwriting : context.l10n.handwriting,
              isSelected: handwriting,
              icon: const Icon(AppIcons.handwriting),
              onPressed: onHandwriting,
            ),
            const SizedBox(width: Gap.xs),
          ],
        ),
      ),
    );
  }
}
