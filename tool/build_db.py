#!/usr/bin/env python3
"""Builds assets/db/dictionary.db from JMdict, KANJIDIC2 (jmdict-simplified JSON) and KanjiVG.

Usage (from project root):  python tool/build_db.py
Downloads are cached in tool/cache/raw (delete to force re-download).
"""
import gzip, json, os, re, sqlite3, sys, time, urllib.request, zipfile, zlib
import xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RAW = os.path.join(ROOT, 'tool', 'cache', 'raw')
OUT_DIR = os.path.join(ROOT, 'assets', 'db')
OUT = os.path.join(OUT_DIR, 'dictionary.db')
LANGS = ('eng', 'ger', 'rus')
PAGE_SIZE = int(os.environ.get('JIBIKI_PAGE_SIZE', 4096))
KVG_NS = '{http://kanjivg.tagaini.net}'
# Tags that mark a kanji/kana form as not suitable as the headline form.
BAD_FORM_TAGS = {'sK', 'rK', 'iK', 'oK', 'ik', 'sk', 'rk', 'ok'}


def api(url):
    req = urllib.request.Request(url, headers={'User-Agent': 'jibiki-build'})
    return urllib.request.urlopen(req)


def download(url, dest):
    print('download', url)
    with api(url) as r, open(dest, 'wb') as f:
        while chunk := r.read(1 << 20):
            f.write(chunk)


def fetch_json_dataset(prefix):
    """Returns path of the extracted JSON for e.g. 'jmdict-all'."""
    os.makedirs(RAW, exist_ok=True)
    folder = os.path.join(RAW, prefix)
    if os.path.isdir(folder):
        for n in os.listdir(folder):
            if n.endswith('.json'):
                return os.path.join(folder, n)
    rel = json.load(api('https://api.github.com/repos/scriptin/jmdict-simplified/releases/latest'))
    asset = next(a for a in rel['assets']
                 if a['name'].startswith(prefix + '-') and a['name'].endswith('.json.zip'))
    zpath = os.path.join(RAW, prefix + '.zip')
    download(asset['browser_download_url'], zpath)
    with zipfile.ZipFile(zpath) as z:
        z.extractall(folder)
    return fetch_json_dataset(prefix)


def fetch_kanjivg():
    path = os.path.join(RAW, 'kvg.xml.gz')
    if not os.path.exists(path):
        os.makedirs(RAW, exist_ok=True)
        rel = json.load(api('https://api.github.com/repos/KanjiVG/kanjivg/releases/latest'))
        asset = next(a for a in rel['assets'] if a['name'].endswith('.xml.gz'))
        download(asset['browser_download_url'], path)
    return path


def fetch_krad():
    """RADKFILE/RADKFILE2 (EDRDG, EUC-JP) from kradzip.zip."""
    path = os.path.join(RAW, 'kradzip.zip')
    if not os.path.exists(path):
        os.makedirs(RAW, exist_ok=True)
        download('http://ftp.edrdg.org/pub/Nihongo/kradzip.zip', path)
    return path


# RADKFILE headers use stand-in kanji for radicals that have no own code point.
RAD_DISPLAY = dict(zip('化个刈乞込尚忙扎汁犯艾邦阡老杰礼疔禹初買滴',
                       ['亻', '𠆢', '刂', '气', '辶', '⺌', '忄', '扌', '氵', '犭', '艹', '阝', '阝',
                        '耂', '灬', '礻', '疒', '禸', '衤', '罒', '啇']))


def build_radicals(db, path):
    print('parsing RADKFILE ...')
    strokes, pairs = {}, set()
    with zipfile.ZipFile(path) as z:
        for name in ('radkfile', 'radkfile2'):
            cur = None
            for line in z.read(name).decode('euc-jp').splitlines():
                if line.startswith('#') or not line.strip():
                    continue
                if line.startswith('$'):
                    parts = line.split()
                    cur = parts[1]
                    strokes[cur] = int(parts[2])
                elif cur:
                    pairs.update((cur, ch) for ch in line.strip())
    known = {r[0] for r in db.execute('SELECT literal FROM kanji')}
    rows = sorted((r, k) for r, k in pairs if k in known)
    used = {r for r, _ in rows}
    db.executemany('INSERT INTO radical VALUES(?,?,?)',
                   [(r, s, RAD_DISPLAY.get(r, r)) for r, s in strokes.items() if r in used])
    db.executemany('INSERT INTO kanji_radical VALUES(?,?)', rows)
    print(f'radicals {len(used)}, pairs {len(rows)}')


def hira(s):
    """Katakana -> hiragana (so kana and romaji input share one key space)."""
    return ''.join(chr(ord(c) - 0x60) if 'ァ' <= c <= 'ヶ' else c for c in s)


SCHEMA = """
CREATE TABLE meta(key TEXT PRIMARY KEY, value TEXT);
CREATE TABLE tag(code TEXT PRIMARY KEY, descr TEXT);
CREATE TABLE word(
  id INTEGER PRIMARY KEY, common INTEGER NOT NULL,
  written TEXT, reading TEXT, sum_en TEXT, sum_de TEXT, jlpt INTEGER, sum_ru TEXT);
CREATE TABLE form(
  word_id INTEGER NOT NULL, kind INTEGER NOT NULL, idx INTEGER NOT NULL,
  text TEXT NOT NULL, common INTEGER NOT NULL, tags TEXT, applies TEXT,
  PRIMARY KEY(word_id, kind, idx)) WITHOUT ROWID;
CREATE TABLE lookup(key TEXT NOT NULL, word_id INTEGER NOT NULL, kind INTEGER NOT NULL,
  PRIMARY KEY(key, word_id, kind)) WITHOUT ROWID;
CREATE TABLE sense(word_id INTEGER NOT NULL, idx INTEGER NOT NULL, pos TEXT, misc TEXT, field TEXT, info TEXT,
  PRIMARY KEY(word_id, idx)) WITHOUT ROWID;
CREATE TABLE gloss(
  id INTEGER PRIMARY KEY, word_id INTEGER NOT NULL, sense_idx INTEGER NOT NULL,
  lang TEXT NOT NULL, text TEXT NOT NULL);
CREATE TABLE kanji(
  literal TEXT PRIMARY KEY, strokes INTEGER, grade INTEGER, jlpt INTEGER, freq INTEGER,
  radical INTEGER, on_readings TEXT, kun_readings TEXT, meanings TEXT);
-- data = zlib("type<TAB>path" per stroke, joined by newline), in drawing order
CREATE TABLE kanji_stroke(literal TEXT PRIMARY KEY, data BLOB NOT NULL) WITHOUT ROWID;
CREATE TABLE radical(id TEXT PRIMARY KEY, strokes INTEGER NOT NULL, display TEXT NOT NULL);
CREATE TABLE kanji_radical(radical TEXT NOT NULL, literal TEXT NOT NULL, PRIMARY KEY(radical, literal)) WITHOUT ROWID;
"""

INDEXES = """
CREATE INDEX idx_gloss_word ON gloss(word_id);  -- rowid order = ORDER BY id
CREATE INDEX idx_gloss_text ON gloss(text COLLATE NOCASE) WHERE lang <> 'rus';  -- Russian goes via FTS only
CREATE INDEX idx_kanji_strokes ON kanji(strokes, freq);
CREATE INDEX idx_word_jlpt ON word(jlpt, common DESC, id) WHERE jlpt IS NOT NULL;
CREATE INDEX idx_kanji_jlpt ON kanji(jlpt, freq) WHERE jlpt IS NOT NULL;
CREATE INDEX idx_kanji_radical_lit ON kanji_radical(literal);
CREATE VIRTUAL TABLE gloss_fts USING fts5(
  text, content='gloss', content_rowid='id', tokenize='unicode61 remove_diacritics 2',
  columnsize=0, detail=column);  -- no bm25/phrase queries are used
INSERT INTO gloss_fts(gloss_fts) VALUES('rebuild');
"""


def good_form(forms):
    for f in forms:
        if not (set(f['tags']) & BAD_FORM_TAGS):
            return f['text']
    return forms[0]['text'] if forms else None


def summary(senses, lang):
    parts = []
    for s in senses:
        g = [x['text'].lstrip(': ') for x in s['gloss'] if x['lang'] == lang][:3]
        if g:
            parts.append(', '.join(g))
        if len(parts) >= 3:
            break
    return '; '.join(parts)[:220] or None


def build_words(db, path):
    print('loading JMdict ...')
    with open(path, encoding='utf8') as f:
        data = json.load(f)
    db.executemany('INSERT INTO tag VALUES(?,?)', data['tags'].items())
    dict_date = data.get('dictDate', '')
    words, forms, lookups, senses, glosses = [], [], [], [], []
    for w in data['words']:
        wid = int(w['id'])
        ks, rs = w['kanji'], w['kana']
        common = int(any(x['common'] for x in ks + rs))
        sense_rows, w_senses, w_glosses = [], [], []
        for s in w['sense']:
            gl = [g for g in s['gloss'] if g['lang'] in LANGS]
            if not gl:
                continue
            n = len(sense_rows)
            sense_rows.append({**s, 'gloss': gl})
            w_senses.append((wid, n, ','.join(s['partOfSpeech']),
                             ','.join(s['misc']), ','.join(s['field']), '; '.join(s['info'])))
            for g in gl:
                w_glosses.append((wid, n, g['lang'], g['text']))
        if not sense_rows:  # no eng/ger/rus glosses: keep out of the app DB
            continue
        for kind, lst in ((0, ks), (1, rs)):
            for i, x in enumerate(lst):
                forms.append((wid, kind, i, x['text'], int(x['common']), ','.join(x['tags']),
                              ','.join(x.get('appliesToKanji', [])) if kind else ''))
                lookups.append((hira(x['text']) if kind else x['text'], wid, kind))
        senses += w_senses
        glosses += w_glosses
        words.append((wid, common, good_form(ks), good_form(rs),
                      summary(sense_rows, 'eng'), summary(sense_rows, 'ger'), summary(sense_rows, 'rus')))
    del data
    db.executemany('INSERT INTO word(id,common,written,reading,sum_en,sum_de,sum_ru) VALUES(?,?,?,?,?,?,?)', words)
    db.executemany('INSERT INTO form VALUES(?,?,?,?,?,?,?)', forms)
    db.executemany('INSERT OR IGNORE INTO lookup VALUES(?,?,?)', lookups)
    db.executemany('INSERT INTO sense VALUES(?,?,?,?,?,?)', senses)
    db.executemany('INSERT INTO gloss(word_id,sense_idx,lang,text) VALUES(?,?,?,?)', glosses)
    print(f'words {len(words)}, glosses {len(glosses)}')
    return dict_date


def build_kanji(db, path):
    print('loading KANJIDIC2 ...')
    with open(path, encoding='utf8') as f:
        chars = json.load(f)['characters']
    rows = []
    for c in chars:
        m = c['misc']
        rm = c.get('readingMeaning') or {'groups': []}
        on, kun, mean = [], [], []
        for g in rm['groups']:
            on += [r['value'] for r in g['readings'] if r['type'] == 'ja_on']
            kun += [r['value'] for r in g['readings'] if r['type'] == 'ja_kun']
            mean += [x['value'] for x in g['meanings'] if x['lang'] == 'en']
        rad = next((r['value'] for r in c['radicals'] if r['type'] == 'classical'), None)
        rows.append((c['literal'], (m['strokeCounts'] or [None])[0], m.get('grade'),
                     m.get('jlptLevel'), m.get('frequency'), rad,
                     json.dumps(on, ensure_ascii=False), json.dumps(kun, ensure_ascii=False),
                     json.dumps(mean, ensure_ascii=False)))
    db.executemany('INSERT INTO kanji VALUES(?,?,?,?,?,?,?,?,?)', rows)
    print('kanji', len(rows))


def build_strokes(db, path):
    print('parsing KanjiVG ...')
    rows, n = [], 0
    with gzip.open(path, 'rb') as f:
        for _, el in ET.iterparse(f, events=('end',)):
            if el.tag != 'kanji':
                continue
            m = re.fullmatch(r'kvg:kanji_([0-9a-f]{5})', el.get('id', ''))
            if m:  # skip variants such as kanji_065e5-Kaisho
                lit = chr(int(m.group(1), 16))
                strokes = [f"{p.get(KVG_NS + 'type') or ''}\t{p.get('d')}" for p in el.iter('path')]
                if strokes:
                    n += len(strokes)
                    rows.append((lit, zlib.compress('\n'.join(strokes).encode('utf8'), 9)))
            el.clear()
    db.executemany('INSERT INTO kanji_stroke VALUES(?,?)', rows)
    print('strokes', n, 'kanji', len(rows))


HW_POINTS = 8  # resampled points per template stroke (keep in sync: meta hw_points)
_HW_TOK = re.compile(r'[a-zA-Z]|-?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?')


def svg_points(d, steps=16):
    """Dense polyline of a KanjiVG path (M L H V C S Z, absolute + relative)."""
    toks, i, cmd = _HW_TOK.findall(d), 0, ''
    cx = cy = sx = sy = 0.0
    lc = None
    pts = []

    def num():
        nonlocal i
        i += 1
        return float(toks[i - 1])

    def cubic(x1, y1, x2, y2, x, y):
        for s in range(1, steps + 1):
            t = s / steps
            a, b, c, e = (1 - t) ** 3, 3 * t * (1 - t) ** 2, 3 * t * t * (1 - t), t ** 3
            pts.append((a * cx + b * x1 + c * x2 + e * x, a * cy + b * y1 + c * y2 + e * y))

    while i < len(toks):
        if toks[i].isalpha():
            cmd = toks[i]
            i += 1
        rel, up = cmd.islower(), cmd.upper()
        ox, oy = (cx, cy) if rel else (0.0, 0.0)
        if up == 'M':
            cx, cy = ox + num(), oy + num()
            sx, sy, lc = cx, cy, None
            pts.append((cx, cy))
            cmd = 'l' if rel else 'L'
        elif up in 'LHV':
            if up == 'L':
                x, y = ox + num(), oy + num()
            elif up == 'H':
                x, y = ox + num(), cy
            else:
                x, y = cx, oy + num()
            pts.append((x, y))
            cx, cy, lc = x, y, None
        elif up in 'CS':
            if up == 'C':
                x1, y1 = ox + num(), oy + num()
            else:
                x1, y1 = (2 * cx - lc[0], 2 * cy - lc[1]) if lc else (cx, cy)
            x2, y2 = ox + num(), oy + num()
            x, y = ox + num(), oy + num()
            cubic(x1, y1, x2, y2, x, y)
            cx, cy, lc = x, y, (x2, y2)
        elif up == 'Z':
            pts.append((sx, sy))
            cx, cy, lc, cmd = sx, sy, None, ''
        else:
            raise ValueError(f'unsupported path command {cmd} in {d}')
    return pts


def resample(pts, k):
    """k points equally spaced along the polyline's arc length."""
    if len(pts) == 1:
        return pts * k
    cum = [0.0]
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        cum.append(cum[-1] + ((x1 - x0) ** 2 + (y1 - y0) ** 2) ** 0.5)
    total, out, j = cum[-1], [], 0
    if total <= 0:
        return [pts[0]] * k
    for s in range(k):
        t = total * s / (k - 1)
        while j < len(cum) - 2 and cum[j + 1] < t:
            j += 1
        seg = cum[j + 1] - cum[j]
        f = 0 if seg <= 0 else min(1, (t - cum[j]) / seg)
        out.append((pts[j][0] + f * (pts[j + 1][0] - pts[j][0]), pts[j][1] + f * (pts[j + 1][1] - pts[j][1])))
    return out


def is_hw_char(c):
    o = ord(c)
    return 0x3041 <= o <= 0x30ff or o == 0x3005 or 0x3400 <= o <= 0x9fff or 0xf900 <= o <= 0xfaff


def build_hw(db):
    """Handwriting templates: per character, every stroke resampled to HW_POINTS points, normalized
    to the character's bounding box (longer side -> 0..1, centered) and quantized to one byte per
    coordinate. data = x0 y0 x1 y1 ... per stroke, strokes in drawing order (lib/recognition)."""
    rows, size = [], 0
    for lit, blob in db.execute('SELECT literal, data FROM kanji_stroke'):
        if not is_hw_char(lit):
            continue
        strokes = [svg_points(line.split('\t', 1)[1]) for line in zlib.decompress(blob).decode('utf8').split('\n')]
        xs = [x for s in strokes for x, _ in s]
        ys = [y for s in strokes for _, y in s]
        x0, y0 = min(xs), min(ys)
        sc = max(max(xs) - x0, max(ys) - y0, 1e-6)
        ox, oy = (sc - (max(xs) - x0)) / 2, (sc - (max(ys) - y0)) / 2
        out = bytearray()
        for s in strokes:
            for x, y in resample(s, HW_POINTS):
                out += bytes((round((x - x0 + ox) / sc * 255), round((y - y0 + oy) / sc * 255)))
        rows.append((lit, bytes(out)))
        size += len(out)
    db.execute('DROP TABLE IF EXISTS hw_template')
    db.execute('CREATE TABLE hw_template(literal TEXT PRIMARY KEY, data BLOB NOT NULL) WITHOUT ROWID')
    db.executemany('INSERT INTO hw_template VALUES(?,?)', rows)
    db.execute('INSERT OR REPLACE INTO meta VALUES(?,?)', ('hw_points', str(HW_POINTS)))
    print(f'handwriting templates {len(rows)}, {size / 1e6:.2f} MB raw')


def apply_jlpt(db):
    """Unofficial JLPT N5-N1 lists by Jonathan Waller (tanos.co.uk/jlpt, CC BY), see tool/data.
    Words match on (written form, reading); kana-only entries fall back to reading alone.
    The list level replaces KANJIDIC2's old 4-level jlpt value (kanji not on the lists get
    NULL). The easiest level (highest N) wins when an entry appears twice."""
    by_written, by_kana, kana_of, has_kanji = {}, {}, {}, set()
    for wid, kind, text in db.execute('SELECT word_id, kind, text FROM form'):
        if kind == 0:
            by_written.setdefault(text, set()).add(wid)
            has_kanji.add(wid)
        else:
            by_kana.setdefault(hira(text), set()).add(wid)
            kana_of.setdefault(wid, set()).add(hira(text))
    level, total, miss = {}, 0, 0
    with open(os.path.join(ROOT, 'tool', 'data', 'jlpt_words.tsv'), encoding='utf8') as f:
        for line in f:
            n, written, reading = line.rstrip('\n').split('\t')
            n, total = int(n), total + 1
            rds = [hira(r.strip()) for r in reading.split('/') if r.strip()]
            hits = set()
            for w in re.split(r'[／/]', written):
                w = w.strip()
                for cand in {w, w.replace('・', '')}:
                    hits |= {i for i in by_written.get(cand, ()) if kana_of.get(i, set()) & set(rds)}
            if not hits and (not written.strip() or hira(written) in rds):  # kana word: reading only
                ids = set().union(*(by_kana.get(r, set()) for r in rds))
                hits = {i for i in ids if i not in has_kanji} or ids
            miss += not hits
            for i in hits:
                level[i] = max(level.get(i, 0), n)
    db.executemany('UPDATE word SET jlpt = ? WHERE id = ?', [(n, i) for i, n in level.items()])
    print(f'jlpt words: {total - miss}/{total} matched, {miss} unmatched, {len(level)} words tagged')
    db.execute('UPDATE kanji SET jlpt = NULL')
    ok = miss = 0
    with open(os.path.join(ROOT, 'tool', 'data', 'jlpt_kanji.tsv'), encoding='utf8') as f:
        rows = {}
        for line in f:
            n, lit = line.rstrip('\n').split('\t')
            rows[lit] = max(rows.get(lit, 0), int(n))
    for lit, n in rows.items():
        if db.execute('UPDATE kanji SET jlpt = ? WHERE literal = ?', (n, lit)).rowcount:
            ok += 1
        else:
            miss += 1
    print(f'jlpt kanji: {ok} tagged, {miss} unmatched')


def stamp(db):
    version = time.strftime('%Y%m%d%H%M%S')
    db.execute('INSERT OR REPLACE INTO meta VALUES(?,?)', ('db_version', version))
    return version


def finish(db, version, t0):
    db.commit()
    db.execute('ANALYZE')
    db.commit()
    db.execute('VACUUM')
    db.close()
    with open(os.path.join(OUT_DIR, 'version.txt'), 'w') as f:
        f.write(version)
    print(f'done in {time.time() - t0:.0f}s, {os.path.getsize(OUT) / 1e6:.0f} MB, version {version}')


def main():
    t0 = time.time()
    if '--hw-only' in sys.argv:  # rebuild only the handwriting templates of an existing DB
        db = sqlite3.connect(OUT)
        build_hw(db)
        return finish(db, stamp(db), t0)
    if '--ex-only' in sys.argv:  # rebuild only the example sentences of an existing DB
        db = sqlite3.connect(OUT)
        from examples import build_examples
        build_examples(db)
        return finish(db, stamp(db), t0)
    jm, kd, kvg = fetch_json_dataset('jmdict-all'), fetch_json_dataset('kanjidic2-all'), fetch_kanjivg()
    os.makedirs(OUT_DIR, exist_ok=True)
    if os.path.exists(OUT):
        os.remove(OUT)
    db = sqlite3.connect(OUT)
    db.execute(f'PRAGMA page_size={PAGE_SIZE}')
    db.execute('PRAGMA journal_mode=OFF')
    db.execute('PRAGMA synchronous=OFF')
    db.executescript(SCHEMA)
    date = build_words(db, jm)
    build_kanji(db, kd)
    build_strokes(db, kvg)
    apply_jlpt(db)
    build_radicals(db, fetch_krad())
    build_hw(db)
    from examples import build_examples
    build_examples(db)
    print('indexing ...')
    db.executescript(INDEXES)
    db.execute('INSERT INTO meta VALUES(?,?)', ('jmdict_date', date))
    finish(db, stamp(db), t0)


if __name__ == '__main__':
    sys.exit(main())
