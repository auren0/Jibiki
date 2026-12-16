import 'package:material_ui/material_ui.dart';

import 'l10n.dart';
import 'tokens.dart';

/// Multi-select JLPT level chips: "All" (nothing selected) and N5..N1.
/// One scrolling row, so it never overflows at large text scales; every chip is >= 44 px tall.
class LevelFilter extends StatelessWidget {
  const LevelFilter({super.key, required this.selected, required this.onChanged});
  final Set<int> selected;
  final ValueChanged<Set<int>> onChanged;

  static const levels = [5, 4, 3, 2, 1];

  void _toggle(int level) {
    final next = {...selected};
    if (!next.remove(level)) next.add(level);
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final style = ChipAnimationStyle(selectAnimation: AnimationStyle(duration: context.dur(Dur.fast)));
    Widget chip(String label, bool on, VoidCallback tap, String semantics) => Padding(
          padding: const EdgeInsets.only(right: Gap.sm),
          child: Semantics(
            label: semantics,
            excludeSemantics: true,
            selected: on,
            button: true,
            child: FilterChip(
              label: Text(label),
              selected: on,
              showCheckmark: false,
              chipAnimationStyle: style,
              materialTapTargetSize: MaterialTapTargetSize.padded, // 48 px target
              onSelected: (_) => tap(),
            ),
          ),
        );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: Gap.md),
      child: Row(
        children: [
          chip(context.l10n.filterAll, selected.isEmpty, () => onChanged(const {}), context.l10n.allLevels),
          for (final l in levels) chip('N$l', selected.contains(l), () => _toggle(l), 'JLPT N$l'),
        ],
      ),
    );
  }
}
