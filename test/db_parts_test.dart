import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('db_parts gunzip to exactly assets/db/dictionary.db (size + SQLite header)', () async {
    final dir = Directory('assets/db_parts');
    final n = int.parse(File('assets/db_parts/parts.txt').readAsStringSync().trim());
    Stream<List<int>> parts() async* {
      for (var i = 0; i < n; i++) {
        yield File('${dir.path}/p${i.toString().padLeft(3, '0')}.bin').readAsBytesSync();
      }
    }

    var total = 0;
    List<int>? head;
    await for (final c in gzip.decoder.bind(parts())) {
      head ??= c.take(15).toList();
      total += c.length;
    }
    expect(String.fromCharCodes(head!), 'SQLite format 3');
    expect(total, File('assets/db/dictionary.db').lengthSync());
  });
}
