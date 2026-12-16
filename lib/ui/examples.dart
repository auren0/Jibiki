import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/settings.dart';
import 'app_theme.dart';
import 'icons.dart';
import 'l10n.dart';
import 'tokens.dart';
import 'widgets.dart';
import 'word_row.dart';

/// Example sentences card on the word page: 3 shown, "Show all" expands to every stored one.
class ExamplesSection extends StatefulWidget {
  const ExamplesSection({super.key, required this.examples});
  final List<Example> examples;
  static const collapsed = 3;

  @override
  State<ExamplesSection> createState() => _ExamplesSectionState();
}

class _ExamplesSectionState extends State<ExamplesSection> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ex = widget.examples;
    if (ex.isEmpty) {
      return Card(
        child: Padding(
          padding: Pad.lg,
          child: Row(children: [
            Icon(AppIcons.noResults, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: Gap.md),
            Expanded(
              child: Text(context.l10n.noExamples,
                  key: const ValueKey('examples-empty'),
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ),
          ]),
        ),
      );
    }
    final more = ex.length > ExamplesSection.collapsed;
    final shown = _all || !more ? ex : ex.take(ExamplesSection.collapsed).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: AnimatedSize(
            duration: context.dur(),
            curve: Ease.emphasized,
            alignment: Alignment.topCenter,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < shown.length; i++) ...[
                  if (i > 0) const Divider(),
                  ExampleTile(key: ValueKey('example-${shown[i].id}'), example: shown[i]),
                ],
              ],
            ),
          ),
        ),
        if (more)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              key: const ValueKey('examples-more'),
              onPressed: () => setState(() => _all = !_all),
              child: Text(_all ? context.l10n.showFewer : context.l10n.showAllExamples(ex.length)),
            ),
          ),
      ],
    );
  }
}

class ExampleTile extends StatelessWidget {
  const ExampleTile({super.key, required this.example});
  final Example example;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final settings = AppSettingsScope.of(context);
    final tr = pickGlosses({for (final e in example.translations.entries) e.key: [e.value]}, settings.glossLangs);
    final langs = {for (final l in GlossLang.values) l.code: l.label};
    final sentenceStyle = theme.textTheme.titleMedium!.ja.copyWith(fontSize: 18, height: 1.6);
    final i = example.surface.isEmpty ? -1 : example.ja.indexOf(example.surface);
    final copyTranslation = tr.values.map((v) => v.first).join('\n');
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.md, Gap.xs, Gap.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  i < 0
                      ? TextSpan(text: example.ja, style: sentenceStyle)
                      : TextSpan(style: sentenceStyle, children: [
                          TextSpan(text: example.ja.substring(0, i)),
                          TextSpan(
                              text: example.surface,
                              style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w700)),
                          TextSpan(text: example.ja.substring(i + example.surface.length)),
                        ]),
                ),
                if (settings.showExampleReadings && example.reading != null)
                  Padding(
                    padding: const EdgeInsets.only(top: Gap.xs),
                    child: Text(example.reading!,
                        style: theme.textTheme.bodySmall?.ja.copyWith(color: scheme.onSurfaceVariant)),
                  ),
                for (final e in tr.entries)
                  Padding(
                    padding: const EdgeInsets.only(top: Gap.sm),
                    child: Text(
                      tr.length > 1 ? '${e.value.first}  (${langs[e.key] ?? e.key})' : e.value.first,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: Gap.sm),
          // Tap copies the sentence, long press the translation(s).
          Tooltip(
            message: context.l10n.copySentenceHint,
            triggerMode: TooltipTriggerMode.manual,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onLongPress: () => copyText(context, copyTranslation),
              child: IconButton(
                icon: const Icon(AppIcons.copy, size: 20),
                onPressed: () => copyText(context, example.ja),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
