import 'package:material_ui/material_ui.dart';

import '../data/dictionary_db.dart';
import '../data/error_log.dart';
import '../data/settings.dart';
import 'icons.dart';
import 'l10n.dart';
import 'motion.dart';
import 'widgets.dart';

typedef PrepareDictionary = Future<String> Function({void Function(double)? onProgress, bool force});

/// Installs the bundled dictionary (first run, update, or reinstall), then shows
/// [builder]. A failure shows an error screen with Retry.
class BootPage extends StatefulWidget {
  const BootPage({super.key, required this.builder, this.prepare = DictionaryDb.prepare, this.onReset});
  final Widget Function(String dbPath) builder;
  final PrepareDictionary prepare;

  /// Called before a reinstall, to drop whatever still uses the old database.
  final VoidCallback? onReset;

  @override
  State<BootPage> createState() => _BootPageState();
}

class _BootPageState extends State<BootPage> {
  final _progress = ValueNotifier<double?>(null);
  late Future<String> _db;
  int _attempt = 0;
  bool _force = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    AppSettingsScope.of(context).reinstallDictionary = _reinstall;
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  void _start() {
    _attempt++;
    _progress.value = null;
    _db = widget.prepare(onProgress: (v) => _progress.value = v, force: _force).then((path) {
      _force = false;
      return path;
    }, onError: (Object e, StackTrace st) {
      ErrorLog.write(e, st);
      Error.throwWithStackTrace(e, st);
    });
  }

  void _reinstall() {
    Navigator.of(context).popUntil((r) => r.isFirst);
    widget.onReset?.call();
    setState(() {
      _force = true;
      _start();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      key: ValueKey(_attempt), // no stale data or error from the previous attempt
      future: _db,
      builder: (context, snap) {
        final l = context.l10n;
        if (snap.hasError) {
          final full = DictionaryDb.isDiskFull(snap.error!);
          return Scaffold(
            body: EmptyState(
              icon: AppIcons.error,
              title: full ? l.noSpace : l.installFailed,
              hint: full ? l.noSpaceHint : l.installFailedHint('${snap.error}'),
              action: FilledButton(onPressed: () => setState(_start), child: Text(l.retry)),
            ),
          );
        }
        if (snap.connectionState != ConnectionState.done) {
          return Scaffold(
            body: ValueListenableBuilder<double?>(
              valueListenable: _progress,
              builder: (_, v, _) => LoadingState(
                label: v == null ? l.preparing : l.preparingPercent('${(v * 100).round()}'),
                hint: l.preparingHint,
                progress: v,
              ),
            ),
          );
        }
        return FadeIn(child: widget.builder(snap.data!));
      },
    );
  }
}
