import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/settings.dart';
import 'app_theme.dart';
import 'l10n.dart';
import 'tokens.dart';
import 'widgets.dart';

/// Uppercases the first letter only; the rest is left untouched.
String capitalizeFirst(String s) {
  final t = s.trimLeft();
  if (t.isEmpty) return t;
  final first = String.fromCharCode(t.runes.first);
  return first.toUpperCase() + t.substring(first.length);
}

/// Display form of a gloss summary: each gloss capitalized, joined by "; ".
/// [raw] may use ';' or newlines as separators.
String formatGlosses(Iterable<String> raw) => raw
    .expand((g) => g.split(RegExp(r'[;\n]')))
    .map((g) => capitalizeFirst(g.trim()))
    .where((g) => g.isNotEmpty)
    .join('; ');

/// Summaries to show for the selected [langs], in the fixed order EN, DE, RU (one per language).
/// If none of the selected languages has text: English, then any other language.
/// Returns raw (unformatted) strings; may be empty.
List<String> pickSummaries(String? en, String? de, String? ru, Set<GlossLang> langs) {
  final all = {
    GlossLang.en: (en ?? '').trim(),
    GlossLang.de: (de ?? '').trim(),
    GlossLang.ru: (ru ?? '').trim(),
  };
  final shown = [for (final l in GlossLang.values) if (langs.contains(l) && all[l]!.isNotEmpty) all[l]!];
  if (shown.isNotEmpty) return shown;
  return [for (final l in GlossLang.values) if (all[l]!.isNotEmpty) all[l]!].take(1).toList();
}

/// Row meanings: one formatted line per language.
String summaryText(WordSummary w, Set<GlossLang> langs) =>
    pickSummaries(w.sumEn, w.sumDe, w.sumRu, langs).map((s) => formatGlosses([s])).join('\n');

/// Glosses of one sense to show for [langs] (language code -> glosses, in EN, DE, RU order),
/// with the same fallback as [pickSummaries].
Map<String, List<String>> pickGlosses(Map<String, List<String>> g, Set<GlossLang> langs) {
  bool has(GlossLang l) => (g[l.code] ?? const []).isNotEmpty;
  var shown = [for (final l in GlossLang.values) if (langs.contains(l) && has(l)) l];
  if (shown.isEmpty) shown = [for (final l in GlossLang.values) if (has(l)) l].take(1).toList();
  return {for (final l in shown) l.code: g[l.code]!};
}

/// Shared list row: headword, reading below, meanings (max 2 lines), badges.
/// A rounded tile with hover/focus/press states.
class WordRow extends StatelessWidget {
  const WordRow({
    super.key,
    required this.headword,
    this.reading,
    required this.meanings,
    this.badges = const [],
    this.leading,
    this.trailing,
    this.onTap,
    this.japanese = true,
  });

  /// Whether [headword] is Japanese text.
  final bool japanese;
  final String headword;
  final String? reading;
  final String meanings;
  final List<Widget> badges;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = theme.textTheme.titleLarge!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Gap.sm, vertical: Gap.xs / 2),
      child: InkWell(
        onTap: onTap,
        borderRadius: Rad.mdAll,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: Layout.touch),
          child: Padding(
            padding: Pad.rowH,
            child: Row(
              crossAxisAlignment: leading == null ? CrossAxisAlignment.start : CrossAxisAlignment.center,
              children: [
                if (leading != null) Padding(padding: const EdgeInsets.only(right: Gap.lg), child: leading),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(headword,
                                style: japanese ? title.ja : title, maxLines: 1, overflow: TextOverflow.ellipsis),
                          ),
                          for (final b in badges) Padding(padding: const EdgeInsets.only(left: Gap.sm), child: b),
                        ],
                      ),
                      if (reading != null && reading!.isNotEmpty)
                        Text(reading!,
                            style: theme.textTheme.bodyMedium?.ja.copyWith(color: theme.colorScheme.primary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      if (meanings.isNotEmpty) ...[
                        const SizedBox(height: Gap.xs),
                        for (final line in meanings.split('\n'))
                          Text(line,
                              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                              maxLines: meanings.contains('\n') ? 1 : 2,
                              overflow: TextOverflow.ellipsis),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) Padding(padding: const EdgeInsets.only(left: Gap.sm), child: trailing),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Small tag/badge, e.g. "common".
class TagBadge extends StatelessWidget {
  const TagBadge(this.label, {super.key});
  final String label;

  @override
  Widget build(BuildContext context) =>
      AppChip(label, accent: true, style: Theme.of(context).textTheme.labelSmall);
}

/// JLPT badge (N5..N1) for [level] 5..1, or nothing.
List<Widget> levelBadge(int? level) => [if (level != null) TagBadge('N$level')];

/// Badges of a word row: common + JLPT level.
List<Widget> wordBadges(BuildContext context, WordSummary w) =>
    [if (w.common) TagBadge(context.l10n.common), ...levelBadge(w.jlpt)];

/// Kanji list row in the shared row style: glyph, meanings, readings, strokes, level badge.
class KanjiRow extends StatelessWidget {
  const KanjiRow({super.key, required this.kanji, this.trailing, this.onTap});
  final KanjiDetail kanji;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final k = kanji;
    return WordRow(
      leading: KanjiGlyph(k.literal, size: GlyphSize.card),
      headword: capitalizeFirst(k.meanings.take(3).join(', ')),
      reading: [...k.on, ...k.kun].join('、'),
      meanings: k.strokes == null ? '' : context.l10n.strokes(k.strokes!),
      japanese: false,
      badges: levelBadge(k.jlpt),
      trailing: trailing,
      onTap: onTap,
    );
  }
}

