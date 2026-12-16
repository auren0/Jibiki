import 'package:material_ui/material_ui.dart';

import '../data/user_db.dart';
import 'app_theme.dart';
import 'icons.dart';
import 'l10n.dart';
import 'tokens.dart';

/// Star toggle for the app bar of the word and kanji pages. The icon pops when toggled.
class FavStar extends StatefulWidget {
  const FavStar({super.key, required this.userDb, required this.type, required this.id});
  final UserDb userDb;
  final EntryType type;
  final String id;

  @override
  State<FavStar> createState() => _FavStarState();
}

class _FavStarState extends State<FavStar> {
  late bool _on = widget.userDb.isFavorite(widget.type, widget.id);

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: _on ? context.l10n.removeFavorite : context.l10n.addFavorite,
        onPressed: () => setState(() => _on = widget.userDb.toggleFavorite(widget.type, widget.id)),
        icon: AnimatedSwitcher(
          duration: context.dur(),
          switchInCurve: Curves.easeOutBack,
          transitionBuilder: (child, a) => ScaleTransition(scale: a, child: FadeTransition(opacity: a, child: child)),
          child: Icon(
            _on ? AppIcons.starFilled : AppIcons.star,
            key: ValueKey(_on),
            color: _on ? AppTheme.star : null,
          ),
        ),
      );
}
