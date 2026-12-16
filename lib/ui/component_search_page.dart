import 'package:material_ui/material_ui.dart';

import '../data/component_service.dart';
import '../data/search_service.dart';
import '../data/user_db.dart';
import 'icons.dart';
import 'kanji_page.dart';
import 'l10n.dart';
import 'app_theme.dart';
import 'level_filter.dart';
import 'tokens.dart';
import 'widgets.dart';

const _normal = 0, _selected = 1, _disabled = 2;
const _maxStroke = 30; // slider end = "no upper bound"
const _cellExtent = 56.0; // max cell width; with Gap.sm gaps cells stay >= 44 px on phones

/// Find kanji by the components they contain (EDRDG RADKFILE).
class ComponentSearchPage extends StatefulWidget {
  const ComponentSearchPage({super.key, required this.service, required this.userDb});
  final SearchService service;
  final UserDb userDb;

  @override
  State<ComponentSearchPage> createState() => _ComponentSearchPageState();
}

class _ComponentSearchPageState extends State<ComponentSearchPage> {
  final _selection = <String>[];
  // One notifier per component: a selection change rebuilds only the cells whose state changed.
  final _cells = <String, ValueNotifier<int>>{};
  final _display = <String, String>{};
  Widget? _grid; // built once; never rebuilt by selection changes
  RangeValues _range = const RangeValues(1, _maxStroke + 0.0);
  Set<int> _levels = const {};
  ComponentResult? _result;
  int _requestId = 0;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    widget.service.components().then((list) {
      if (!mounted) return;
      for (final c in list) {
        _cells[c.id] = ValueNotifier(_normal);
        _display[c.id] = c.display;
      }
      setState(() => _grid = _buildGrid(list));
    });
  }

  @override
  void dispose() {
    for (final n in _cells.values) {
      n.dispose();
    }
    super.dispose();
  }

  int? get _min => _range.start.round() <= 1 ? null : _range.start.round();
  int? get _max => _range.end.round() >= _maxStroke ? null : _range.end.round();

  void _toggle(String id) {
    final cell = _cells[id]!;
    if (cell.value == _disabled) return;
    if (!_selection.remove(id)) _selection.add(id);
    cell.value = _selection.contains(id) ? _selected : _normal;
    _refresh();
  }

  void _clear() {
    _selection.clear();
    _range = const RangeValues(1, _maxStroke + 0.0);
    _levels = const {};
    _refresh();
  }

  Future<void> _refresh() async {
    final id = ++_requestId;
    final empty = _selection.isEmpty && _min == null && _max == null && _levels.isEmpty;
    if (empty) {
      _apply(const ComponentResult(0, [], null));
      setState(() => _loading = false);
      return;
    }
    setState(() => _loading = true);
    final r = await widget.service.byComponents(List.of(_selection), minStrokes: _min, maxStrokes: _max, levels: _levels);
    if (!mounted || id != _requestId) return;
    _apply(r);
    setState(() => _loading = false);
  }

  void _apply(ComponentResult r) {
    _result = r;
    for (final e in _cells.entries) {
      final s = _selection.contains(e.key)
          ? _selected
          : (r.enabled == null || r.enabled!.contains(e.key))
              ? _normal
              : _disabled;
      if (e.value.value != s) e.value.value = s; // notifies only on change
    }
  }

  @override
  Widget build(BuildContext context) {
    final grid = _grid;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.searchByComponents)),
      body: AnimatedSwitcher(
        duration: context.dur(),
        child: grid == null
            ? LoadingState(key: const ValueKey('loading'), label: context.l10n.loadingComponents)
            : ContentColumn(
                key: const ValueKey('page'),
                maxWidth: Layout.contentWide,
                child: LayoutBuilder(builder: (context, c) {
                  if (c.maxWidth >= 800) {
                    return Row(children: [
                      Expanded(child: grid),
                      const VerticalDivider(),
                      SizedBox(width: 380, child: _results(context)),
                    ]);
                  }
                  return Column(children: [
                    SizedBox(height: c.maxHeight * 0.5, child: _results(context)),
                    const Divider(),
                    Expanded(child: grid),
                  ]);
                }),
              ),
      ),
    );
  }

  Widget _results(BuildContext context) {
    final theme = Theme.of(context);
    final t = theme.textTheme;
    final r = _result;
    final l = context.l10n;
    final nothing = _selection.isEmpty && _min == null && _max == null && _levels.isEmpty;
    final String status;
    if (nothing) {
      status = l.tapComponents;
    } else if (r == null) {
      status = '…';
    } else if (r.total > r.kanji.length) {
      status = l.kanjiCountFirst(r.total, r.kanji.length);
    } else {
      status = l.kanjiCount(r.total);
    }
    final lo = _range.start.round(), hi = _range.end.round();
    final strokeLabel = _min == null && _max == null
        ? l.strokesAny
        : lo == hi
            ? '$lo'
            : '$lo–${hi >= _maxStroke ? '$_maxStroke+' : hi}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.md, Gap.sm, Gap.xs, 0),
          child: Row(children: [
            Expanded(
              child: Text(
                _selection.isEmpty ? status : '${_selection.map((s) => _display[s]).join(' ')}   ·   $status',
                style: t.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (_loading) ...[
              const SizedBox(width: Gap.sm),
              const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
            ],
            const SizedBox(width: Gap.sm),
            TextButton(onPressed: nothing ? null : _clear, child: Text(l.clear)),
          ]),
        ),
        Row(children: [
          Padding(
            padding: const EdgeInsets.only(left: Gap.md),
            child: Text(l.strokesFilter(strokeLabel), style: t.bodySmall),
          ),
          Expanded(
            child: RangeSlider(
              values: _range,
              min: 1,
              max: _maxStroke.toDouble(),
              divisions: _maxStroke - 1,
              onChanged: (v) => setState(() => _range = v),
              onChangeEnd: (_) => _refresh(),
            ),
          ),
        ]),
        LevelFilter(
          selected: _levels,
          onChanged: (s) {
            setState(() => _levels = s);
            _refresh();
          },
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: context.dur(),
            child: r == null || r.kanji.isEmpty
                ? (nothing
                    ? EmptyState(
                        key: const ValueKey('hint'),
                        icon: AppIcons.components,
                        title: l.pickComponents,
                        hint: l.pickComponentsHint)
                    : _loading
                        ? const SizedBox.shrink(key: ValueKey('wait'))
                        : EmptyState(key: const ValueKey('none'), icon: AppIcons.noResults, title: l.noKanjiMatch))
                : _resultGrid(context, r),
          ),
        ),
      ],
    );
  }

  Widget _resultGrid(BuildContext context, ComponentResult r) {
    final cs = Theme.of(context).colorScheme;
    return GridView.builder(
      key: const ValueKey('results'),
      padding: Pad.sm,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: _cellExtent, mainAxisSpacing: Gap.sm, crossAxisSpacing: Gap.sm),
      itemCount: r.kanji.length,
      itemBuilder: (context, i) {
        final k = r.kanji[i];
        return Tooltip(
          message: k.strokes == null ? '' : context.l10n.strokes(k.strokes!),
          child: Material(
            color: k.common ? cs.secondaryContainer : cs.surfaceContainerHighest,
            borderRadius: Rad.smAll,
            child: InkWell(
              borderRadius: Rad.smAll,
              onTap: () => Navigator.of(context).push(appRoute<void>(
                  (_) => KanjiPage(service: widget.service, userDb: widget.userDb, literal: k.literal))),
              onLongPress: () => copyText(context, k.literal),
              child: Center(
                child: KanjiGlyph(k.literal, size: GlyphSize.chip, color: k.common ? cs.onSecondaryContainer : null),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGrid(List<Component> list) {
    final groups = <int, List<Component>>{};
    for (final c in list) {
      groups.putIfAbsent(c.strokes, () => []).add(c);
    }
    return CustomScrollView(
      slivers: [
        for (final e in groups.entries) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(Gap.md, Gap.md, Gap.md, Gap.xs),
              child: _GroupHeader(e.key),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.sm),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: _cellExtent, mainAxisSpacing: Gap.sm, crossAxisSpacing: Gap.sm),
              itemCount: e.value.length,
              itemBuilder: (_, i) {
                final c = e.value[i];
                return _ComponentCell(
                    key: ValueKey(c.id), label: c.display, state: _cells[c.id]!, onTap: () => _toggle(c.id));
              },
            ),
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: Gap.xl)),
      ],
    );
  }
}

// A widget (not a baked TextStyle) so the once-built grid still follows theme changes.
class _GroupHeader extends StatelessWidget {
  const _GroupHeader(this.strokes);
  final int strokes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(context.l10n.strokes(strokes),
        style: theme.textTheme.labelLarge
            ?.copyWith(color: theme.colorScheme.onSurfaceVariant, fontWeight: FontWeight.w700));
  }
}

class _ComponentCell extends StatelessWidget {
  const _ComponentCell({super.key, required this.label, required this.state, required this.onTap});
  final String label;
  final ValueNotifier<int> state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final d = context.dur(Dur.fast);
    return ValueListenableBuilder<int>(
      valueListenable: state,
      builder: (_, s, _) => Semantics(
        selected: s == _selected,
        enabled: s != _disabled,
        button: true,
        label: label,
        excludeSemantics: true,
        child: Material(
          animationDuration: d, // animates the fill when the selection changes
          color: s == _selected ? cs.primary : cs.surfaceContainerHighest,
          borderRadius: Rad.smAll,
          child: InkWell(
            borderRadius: Rad.smAll,
            onTap: s == _disabled ? null : onTap,
            child: Center(
              child: AnimatedDefaultTextStyle(
                duration: d,
                style: AppTheme.glyph(GlyphSize.cell).copyWith(
                  color: s == _selected
                      ? cs.onPrimary
                      : s == _disabled
                          ? cs.onSurface.withValues(alpha: 0.2)
                          : cs.onSurface,
                ),
                child: Text(label),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
