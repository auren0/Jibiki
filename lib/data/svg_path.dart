import 'dart:ui';

final _tokRe = RegExp(r'[a-zA-Z]|-?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?');

/// Minimal SVG path parser for KanjiVG data (M L H V C S Q T Z, absolute and
/// relative). Arcs are not used by KanjiVG and are not supported.
Path parseSvgPath(String d) {
  final toks = _tokRe.allMatches(d).map((m) => m.group(0)!).toList();
  final path = Path();
  var i = 0;
  var cx = 0.0, cy = 0.0, sx = 0.0, sy = 0.0;
  double? lcx, lcy; // last cubic control point (for S)
  double? lqx, lqy; // last quad control point (for T)
  String cmd = '';

  bool isCmd(String t) => RegExp(r'^[a-zA-Z]$').hasMatch(t);
  double num() => double.parse(toks[i++]);

  while (i < toks.length) {
    if (isCmd(toks[i])) cmd = toks[i++];
    if (cmd.isEmpty) throw FormatException('Path must start with a command', d);
    final rel = cmd == cmd.toLowerCase();
    final ox = rel ? cx : 0.0, oy = rel ? cy : 0.0;
    switch (cmd.toUpperCase()) {
      case 'M':
        cx = ox + num();
        cy = oy + num();
        sx = cx;
        sy = cy;
        path.moveTo(cx, cy);
        cmd = rel ? 'l' : 'L'; // implicit lineto after the first pair
        lcx = lcy = lqx = lqy = null;
      case 'L':
        cx = ox + num();
        cy = oy + num();
        path.lineTo(cx, cy);
        lcx = lcy = lqx = lqy = null;
      case 'H':
        cx = ox + num();
        path.lineTo(cx, cy);
        lcx = lcy = lqx = lqy = null;
      case 'V':
        cy = oy + num();
        path.lineTo(cx, cy);
        lcx = lcy = lqx = lqy = null;
      case 'C':
        final x1 = ox + num(), y1 = oy + num();
        final x2 = ox + num(), y2 = oy + num();
        final x = ox + num(), y = oy + num();
        path.cubicTo(x1, y1, x2, y2, x, y);
        lcx = x2;
        lcy = y2;
        lqx = lqy = null;
        cx = x;
        cy = y;
      case 'S':
        final x1 = lcx == null ? cx : 2 * cx - lcx, y1 = lcy == null ? cy : 2 * cy - lcy;
        final x2 = ox + num(), y2 = oy + num();
        final x = ox + num(), y = oy + num();
        path.cubicTo(x1, y1, x2, y2, x, y);
        lcx = x2;
        lcy = y2;
        lqx = lqy = null;
        cx = x;
        cy = y;
      case 'Q':
        final x1 = ox + num(), y1 = oy + num();
        final x = ox + num(), y = oy + num();
        path.quadraticBezierTo(x1, y1, x, y);
        lqx = x1;
        lqy = y1;
        lcx = lcy = null;
        cx = x;
        cy = y;
      case 'T':
        final x1 = lqx == null ? cx : 2 * cx - lqx, y1 = lqy == null ? cy : 2 * cy - lqy;
        final x = ox + num(), y = oy + num();
        path.quadraticBezierTo(x1, y1, x, y);
        lqx = x1;
        lqy = y1;
        lcx = lcy = null;
        cx = x;
        cy = y;
      case 'Z':
        path.close();
        cx = sx;
        cy = sy;
        lcx = lcy = lqx = lqy = null;
        cmd = ''; // Z takes no arguments; a number after it is an error
      default:
        throw FormatException('Unsupported path command $cmd', d);
    }
  }
  return path;
}
