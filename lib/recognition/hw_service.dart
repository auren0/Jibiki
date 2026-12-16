import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:sqlite3/sqlite3.dart';

import 'recognizer.dart';

/// Loads every handwriting template (table hw_template, see tool/build_db.py) with its
/// commonness prior (KANJIDIC2 frequency, JLPT level).
Recognizer loadRecognizerSync(String dbPath) {
  final db = sqlite3.open(dbPath, mode: OpenMode.readOnly);
  try {
    final kRow = db.select("SELECT value FROM meta WHERE key = 'hw_points'");
    if (kRow.isEmpty) throw StateError('dictionary.db has no handwriting data');
    final k = int.parse(kRow.first['value'].toString());
    final rows = db.select('SELECT h.literal, h.data, k.freq, k.jlpt FROM hw_template h '
        'LEFT JOIN kanji k ON k.literal = h.literal');
    return Recognizer([
      for (final r in rows)
        HwTemplate.fromBytes(r['literal'] as String, r['data'] as Uint8List, k,
            prior: hwPrior(r['literal'] as String, r['freq'] as int?, r['jlpt'] as int?), jlpt: r['jlpt'] as int?),
    ], k: k);
  } finally {
    db.close();
  }
}

/// Runs the recognizer in one long-lived background isolate (templates load once, on the
/// first request). Requests are coalesced: while one runs, only the newest waits; superseded
/// requests complete with null, so stale results never reach the UI.
class HandwritingService {
  HandwritingService(this.dbPath);
  final String dbPath;

  Future<SendPort>? _worker;
  Completer<List<HwCandidate>?>? _next;
  List<List<double>>? _nextInput;
  bool _busy = false;

  Isolate? _isolate;

  void dispose() {
    _next?.complete(null);
    _next = _nextInput = null;
    _isolate?.kill();
  }

  Future<List<HwCandidate>?> recognize(List<List<double>> strokes) {
    _next?.complete(null);
    final c = _next = Completer<List<HwCandidate>?>();
    _nextInput = strokes;
    _pump();
    return c.future;
  }

  Future<void> _pump() async {
    if (_busy || _next == null) return;
    _busy = true;
    final c = _next!, input = _nextInput!;
    _next = _nextInput = null;
    try {
      final port = await (_worker ??= _spawn());
      final reply = ReceivePort();
      port.send((input, reply.sendPort));
      final r = await reply.first;
      if (r is String) throw StateError(r);
      c.complete(_next == null ? r as List<HwCandidate> : null);
    } catch (e, st) {
      c.completeError(e, st);
    } finally {
      _busy = false;
      unawaited(_pump());
    }
  }

  Future<SendPort> _spawn() async {
    final ready = ReceivePort();
    _isolate = await Isolate.spawn(_main, (ready.sendPort, dbPath), debugName: 'handwriting');
    return await ready.first as SendPort;
  }

  static void _main((SendPort, String) args) {
    final (out, path) = args;
    final inbox = ReceivePort();
    out.send(inbox.sendPort);
    Recognizer? rec;
    inbox.listen((msg) {
      final (strokes, reply) = msg as (List<List<double>>, SendPort);
      try {
        rec ??= loadRecognizerSync(path);
        reply.send(rec!.recognize(strokes));
      } catch (e) {
        reply.send(e.toString());
      }
    });
  }
}
