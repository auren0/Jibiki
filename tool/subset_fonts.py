"""Builds assets/fonts from the upstream OFL variable fonts (run by hand; needs fonttools).

python tool/subset_fonts.py <dir with Manrope.ttf and NotoSansJP.ttf from github.com/google/fonts>

Both are cut to wght 400-700 (default 400). Noto Sans JP is also cut to CP932 (JIS X 0208),
kana, punctuation, radicals and graded/JLPT kanji; rarer kanji use the system fallback.
"""
import sqlite3
import sys
from pathlib import Path

from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

ROOT = Path(__file__).resolve().parent.parent


def japanese_chars():
    chars = set()
    for lead in [*range(0x81, 0xA0), *range(0xE0, 0xFD)]:
        for trail in range(0x40, 0xFD):
            try:
                chars.update(bytes([lead, trail]).decode('cp932'))
            except UnicodeDecodeError:
                pass
    for a, b in [(0x20, 0x7F), (0x2000, 0x2070), (0x2190, 0x2200), (0x2460, 0x2500), (0x2E80, 0x2FD6),
                 (0x3000, 0x3100), (0x31F0, 0x3200), (0xFF00, 0xFFF0), (0x20B9F, 0x20BA0)]:
        chars.update(map(chr, range(a, b)))
    db = sqlite3.connect(f'file:{ROOT / "assets/db/dictionary.db"}?mode=ro', uri=True)
    for (s,) in db.execute('SELECT display FROM radical UNION '
                           'SELECT literal FROM kanji WHERE grade IS NOT NULL OR jlpt IS NOT NULL'):
        chars.update(s)
    db.close()
    return chars


def build(src, dst, chars=None):
    font = TTFont(src)
    if chars:
        options = subset.Options(hinting=False, name_IDs=['*'], notdef_outline=True)
        s = subset.Subsetter(options)
        s.populate(unicodes=[ord(c) for c in chars])
        s.subset(font)
    font = instancer.instantiateVariableFont(font, {'wght': (400, 400, 700)})
    font.save(dst)
    print(f'{dst.name}: {dst.stat().st_size // 1024} KB')


if __name__ == '__main__':
    src = Path(sys.argv[1])
    out = ROOT / 'assets/fonts'
    out.mkdir(parents=True, exist_ok=True)
    build(src / 'Manrope.ttf', out / 'Manrope.ttf')
    build(src / 'NotoSansJP.ttf', out / 'NotoSansJP.ttf', japanese_chars())
