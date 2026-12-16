import 'dart:ui' show BoxHeightStyle;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/search_service.dart';
import '../data/settings.dart';
import '../data/text_lookup.dart';
import '../data/user_db.dart';
import 'app_theme.dart';
import 'fav_star.dart';
import 'icons.dart';
import 'kanji_page.dart';
import 'l10n.dart';
import 'motion.dart';
import 'tokens.dart';
import 'widgets.dart';
import 'word_page.dart';
import 'word_row.dart';

/// The last text, kept while the app runs (not persisted).
String _lastText = '';

/// Test hook: forget the remembered text.
void resetTextPageMemory() => _lastText = '';

/// Read Japanese text and tap any position to look up the word there.
class TextPage extends StatefulWidget {
  const TextPage({super.key, required this.service, required this.userDb});
  final SearchService service;
  final UserDb userDb;

  @override
  State<TextPage> createState() => _TextPageState();
}

class _TextPageState extends State<TextPage> {
  late final _ctl = TextEditingController(text: _lastText);
  final _paraKey = GlobalKey();
  late String _text = _lastText;
  late bool _editing = _lastText.isEmpty;
  int _req = 0;
  bool _panel = false, _loading = false;
  ({int start, int length})? _sel;
  String? _kanji;
  TextMatch? _match;
  int _alt = 0;

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  void _closePanel() {
    _req++; // drop any in-flight lookup
    setState(() {
      _panel = false;
      _loading = false;
      _sel = null;
      _match = null;
      _kanji = null;
    });
  }

  void _setText(String t) {
    _req++;
    _lastText = _text = t;
    _panel = false;
    _loading = false;
    _sel = null;
    _match = null;
    _kanji = null;
    _editing = t.trim().isEmpty;
  }

  Future<void> _paste() async {
    final d = await Clipboard.getData(Clipboard.kTextPlain);
    final t = d?.text ?? '';
    if (!mounted) return;
    if (t.trim().isEmpty) {
      showToast(context, context.l10n.clipboardEmpty);
      return;
    }
    setState(() {
      _ctl.text = t;
      _setText(t);
    });
  }

  void _clear() => setState(() {
        _ctl.clear();
        _setText('');
      });

  int? _indexAt(RenderParagraph rp, Offset local) {
    final pos = rp.getPositionForOffset(local).offset;
    for (final i in [pos, pos - 1]) {
      if (i < 0 || i >= _text.length) continue;
      var s = i;
      if (s > 0 && _text.codeUnitAt(s) >= 0xDC00 && _text.codeUnitAt(s) <= 0xDFFF) s--;
      final e = s + String.fromCharCode(_text.runeAt(s)).length;
      // Full line height, so taps in the leading above/below a glyph still count.
      final boxes = rp.getBoxesForSelection(TextSelection(baseOffset: s, extentOffset: e),
          boxHeightStyle: BoxHeightStyle.max);
      if (boxes.any((b) => b.toRect().inflate(0.5).contains(local))) return s;
    }
    return null;
  }

  Future<void> _onTap(TapUpDetails d) async {
    final rp = _paraKey.currentContext?.findRenderObject();
    if (rp is! RenderParagraph) return;
    final local = rp.globalToLocal(d.globalPosition);
    if (!rp.size.contains(local)) return;
    final idx = _indexAt(rp, local);
    if (idx == null) return;
    final ch = String.fromCharCode(_text.runeAt(idx));
    final span = lookupSpan(_text, idx);
    final id = ++_req;
    setState(() {
      _panel = true;
      _sel = (start: idx, length: ch.length);
      _kanji = isKanjiChar(ch) ? ch : null;
      _match = null;
      _alt = 0;
      _loading = span.isNotEmpty;
    });
    if (span.isEmpty) return;
    TextMatch? m;
    try {
      m = await widget.service.textLookup(span);
    } catch (_) {
      m = null;
    }
    if (!mounted || id != _req) return; // stale
    setState(() {
      _match = m;
      _loading = false;
      if (m != null) _sel = (start: idx, length: m.length);
    });
  }

  void _openWord(WordSummary w) => Navigator.of(context)
      .push(appRoute<void>((_) => WordPage(service: widget.service, userDb: widget.userDb, summary: w)));

  void _openKanji(String k) => Navigator.of(context)
      .push(appRoute<void>((_) => KanjiPage(service: widget.service, userDb: widget.userDb, literal: k)));

  Widget _btn(IconData icon, String label, VoidCallback? onTap, {bool filled = false}) {
    final style = ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(Layout.touch, Layout.touch)));
    return filled
        ? FilledButton.icon(style: style, onPressed: onTap, icon: Icon(icon), label: Text(label))
        : OutlinedButton.icon(style: style, onPressed: onTap, icon: Icon(icon), label: Text(label));
  }

  Widget _editor() => SingleChildScrollView(
        padding: Pad.lg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _ctl,
              minLines: 4,
              maxLines: 10,
              keyboardType: TextInputType.multiline,
              decoration: InputDecoration(hintText: context.l10n.pasteOrType),
              onChanged: (v) => setState(() => _lastText = v),
            ),
            const SizedBox(height: Gap.md),
            Wrap(spacing: Gap.sm, runSpacing: Gap.sm, children: [
              _btn(AppIcons.paste, context.l10n.paste, _paste),
              _btn(AppIcons.clear, context.l10n.clear, _clear),
              _btn(AppIcons.check, context.l10n.readAction, _ctl.text.trim().isEmpty ? null : () => setState(() => _setText(_ctl.text)),
                  filled: true),
            ]),
          ],
        ),
      );

  Widget _reader(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final base = theme.textTheme.headlineSmall!.ja.copyWith(color: scheme.onSurface, height: 1.8, fontWeight: FontWeight.w400);
    final hl = base.copyWith(backgroundColor: scheme.primaryContainer, color: scheme.onPrimaryContainer);
    final s = _sel;
    final span = s == null || s.start + s.length > _text.length
        ? TextSpan(text: _text, style: base)
        : TextSpan(style: base, children: [
            TextSpan(text: _text.substring(0, s.start)),
            TextSpan(text: _text.substring(s.start, s.start + s.length), style: hl),
            TextSpan(text: _text.substring(s.start + s.length)),
          ]);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.sm, Gap.lg, 0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Wrap(spacing: Gap.sm, runSpacing: Gap.sm, children: [
              _btn(AppIcons.paste, context.l10n.paste, _paste),
              _btn(AppIcons.language, context.l10n.edit, () => setState(() {
                    _ctl.text = _text;
                    _editing = true;
                    _closePanelQuiet();
                  })),
              _btn(AppIcons.clear, context.l10n.clear, _clear),
            ]),
          ),
        ),
        Expanded(
          child: Align(
            alignment: Alignment.topLeft, // lines up with the buttons
            child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.md, Gap.lg, Gap.xxl),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                key: const Key('text-reader'),
                behavior: HitTestBehavior.opaque,
                onTapUp: _onTap,
                child: RichText(
                  key: _paraKey,
                  text: span,
                  textScaler: MediaQuery.textScalerOf(context),
                  textDirection: Directionality.of(context),
                ),
              ),
            ),
          ),
          ),
        ),
      ],
    );
  }

  void _closePanelQuiet() {
    _req++;
    _panel = false;
    _loading = false;
    _sel = null;
    _match = null;
    _kanji = null;
  }

  @override
  Widget build(BuildContext context) {
    final compact = Layout.isCompact(context);
    final scheme = Theme.of(context).colorScheme;
    final main = ContentColumn(child: _editing ? _editor() : _reader(context));
    final content = _panel
        ? _WordPanel(
            service: widget.service,
            userDb: widget.userDb,
            match: _match,
            loading: _loading,
            kanji: _kanji,
            alt: _alt,
            onAlt: (i) => setState(() {
              _alt = i;
              final m = _match;
              if (m != null && _sel != null) _sel = (start: _sel!.start, length: m.length);
            }),
            onClose: _closePanel,
            onWord: _openWord,
            onKanji: _openKanji,
          )
        : null;
    final border = BorderSide(color: scheme.outlineVariant, width: Layout.outline);
    final Widget body;
    if (compact) {
      body = Column(children: [
        Expanded(child: main),
        Reveal(
          child: content == null
              ? null
              : ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.5),
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: scheme.surfaceContainer, border: Border(top: border)),
                    child: SafeArea(top: false, child: content),
                  ),
                ),
        ),
      ]);
    } else {
      body = Row(children: [
        Expanded(child: main),
        Reveal(
          axis: Axis.horizontal,
          child: content == null
              ? null
              : SizedBox(
                  width: MediaQuery.sizeOf(context).width >= Layout.wide ? 360 : 300,
                  height: double.infinity, // full-height side panel
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: scheme.surfaceContainer, border: Border(left: border)),
                    child: SafeArea(left: false, child: content),
                  ),
                ),
        ),
      ]);
    }
    return Scaffold(appBar: AppBar(title: Text(context.l10n.textTitle)), body: body);
  }
}

extension on String {
  /// Code point starting at code-unit [i].
  int runeAt(int i) => codeUnitAt(i) >= 0xD800 && codeUnitAt(i) <= 0xDBFF && i + 1 < length
      ? ((codeUnitAt(i) - 0xD800) << 10) + (codeUnitAt(i + 1) - 0xDC00) + 0x10000
      : codeUnitAt(i);
}

class _WordPanel extends StatelessWidget {
  const _WordPanel({
    required this.service,
    required this.userDb,
    required this.match,
    required this.loading,
    required this.kanji,
    required this.alt,
    required this.onAlt,
    required this.onClose,
    required this.onWord,
    required this.onKanji,
  });
  final SearchService service;
  final UserDb userDb;
  final TextMatch? match;
  final bool loading;
  final String? kanji;
  final int alt;
  final ValueChanged<int> onAlt;
  final VoidCallback onClose;
  final ValueChanged<WordSummary> onWord;
  final ValueChanged<String> onKanji;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final langs = AppSettingsScope.of(context).glossLangs;
    final m = match;
    final Widget body;
    if (loading) {
      body = const Padding(
          key: ValueKey('loading'), padding: Pad.md, child: LinearProgressIndicator());
    } else if (m == null) {
      body = Padding(
        key: const ValueKey('none'),
        padding: const EdgeInsets.symmetric(vertical: Gap.sm),
        child: Text(l.noMatch,
            style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      );
    } else {
      final w = m.words[alt.clamp(0, m.words.length - 1)];
      final s = w.summary;
      final head = s.written ?? s.reading ?? '';
      final reading = s.written != null ? (s.reading ?? '') : '';
      final meaning = summaryText(s, langs);
      body = Column(
        key: ValueKey('word-${s.id}'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: Gap.sm,
            runSpacing: Gap.sm,
            children: [
              Text(head, style: theme.textTheme.headlineSmall?.ja),
              ...wordBadges(context, s),
            ],
          ),
          if (reading.isNotEmpty)
            Text(reading, style: theme.textTheme.bodyLarge?.ja.copyWith(color: theme.colorScheme.primary)),
          if (w.chain.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: Gap.xs),
              child: Text('${w.surface} = ${[w.dictForm, for (final r in w.chain) deinflectLabel(l, r)].join(' + ')}',
                  style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ),
          if (meaning.isNotEmpty) ...[
            const SizedBox(height: Gap.sm),
            for (final line in meaning.split('\n')) Text(line, style: theme.textTheme.bodyMedium),
          ],
          const SizedBox(height: Gap.sm),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: Gap.sm,
            runSpacing: Gap.sm,
            children: [
              FavStar(key: ValueKey('fav-${s.id}'), userDb: userDb, type: EntryType.word, id: '${s.id}'),
              PopupMenuButton<String>(
                tooltip: l.copy,
                icon: const Icon(AppIcons.copy),
                popUpAnimationStyle: AnimationStyle(duration: context.dur(), reverseDuration: context.dur(Dur.fast)),
                onSelected: (v) => copyText(context, v),
                itemBuilder: (_) => [
                  if (head.isNotEmpty) PopupMenuItem(value: head, child: Text(l.copyWordValue(head))),
                  if ((s.reading ?? '').isNotEmpty)
                    PopupMenuItem(value: s.reading!, child: Text(l.copyReadingValue(s.reading!))),
                  if (meaning.isNotEmpty) PopupMenuItem(value: meaning, child: Text(l.copyMeaning)),
                ],
              ),
              FilledButton.tonalIcon(
                style: const ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(Layout.touch, Layout.touch))),
                onPressed: () => onWord(s),
                icon: const Icon(AppIcons.word),
                label: Text(l.fullEntry),
              ),
            ],
          ),
          if (m.words.length > 1) ...[
            const SizedBox(height: Gap.sm),
            Wrap(spacing: Gap.sm, runSpacing: Gap.sm, children: [
              for (final (i, o) in m.words.indexed)
                ChoiceChip(
                  label: Text(o.summary.headline, style: theme.textTheme.labelLarge?.ja),
                  chipAnimationStyle: ChipAnimationStyle(selectAnimation: AnimationStyle(duration: context.dur(Dur.fast))),
                  selected: i == alt,
                  onSelected: (_) => onAlt(i),
                ),
            ]),
          ],
        ],
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.sm, Gap.sm, Gap.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AnimatedSwitcher(
                  duration: context.dur(),
                  layoutBuilder: (cur, prev) => Stack(
                    alignment: Alignment.topLeft,
                    children: [...prev, ?cur],
                  ),
                  child: body,
                ),
              ),
              const SizedBox(width: Gap.sm),
              IconButton(tooltip: l.close, icon: const Icon(AppIcons.clear), onPressed: onClose),
            ],
          ),
          if (kanji != null)
            Padding(
              padding: const EdgeInsets.only(top: Gap.sm),
              child: ActionChip(
                avatar: const Icon(AppIcons.kanji),
                label: Text(l.kanjiNamed(kanji!)),
                onPressed: () => onKanji(kanji!),
              ),
            ),
        ],
      ),
    );
  }
}
