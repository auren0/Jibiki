"""Tatoeba example sentences for build_db.py (CC BY 2.0 FR, tatoeba.org; word indices from JMdict).
Downloads go to tool/cache/tatoeba (not committed). Tables: sentence, example."""
import bz2, os, re, tarfile

TATOEBA_URL = 'https://downloads.tatoeba.org/exports/'
EX_PER_WORD = int(os.environ.get('JIBIKI_EX_PER_WORD', 6))
EX_MAX_LEN = int(os.environ.get('JIBIKI_EX_MAX_LEN', 50))
SCHEMA = """
CREATE TABLE sentence(id INTEGER PRIMARY KEY, ja TEXT NOT NULL, rd TEXT, en TEXT NOT NULL, de TEXT, ru TEXT);
CREATE TABLE example(word_id INTEGER NOT NULL, rank INTEGER NOT NULL, sentence_id INTEGER NOT NULL, surf TEXT,
  PRIMARY KEY(word_id, rank)) WITHOUT ROWID;
"""
_TOK = re.compile(r'^([^(\[{~]+)(?:\(([^)]*)\))?(?:\[(\d+)\])?(?:\{([^}]*)\})?(~)?$')
_FURI = re.compile(r'\[([^\]|]*)\|([^\]]*)\]')
_KANJI = re.compile(r'[㐀-䶿一-鿿豈-﫿々]')


def _path(name):
    from build_db import ROOT, download
    d = os.path.join(ROOT, 'tool', 'cache', 'tatoeba')
    p = os.path.join(d, os.path.basename(name))
    if not os.path.exists(p):
        os.makedirs(d, exist_ok=True)
        download(TATOEBA_URL + name, p)
    return p


def _tsv(name):
    with bz2.open(_path(name), 'rt', encoding='utf8') as f:
        for line in f:
            yield line.rstrip('\n').split('\t')


def _reading(s):
    """Tatoeba 'Hrkt' transcription '[行|い]って[場所|ば|しょ]' -> kana-only text."""
    return _FURI.sub(lambda m: m.group(2).replace('|', ''), s)


def build_examples(db):
    from build_db import hira
    print('building examples (Tatoeba) ...')
    db.executescript('DROP TABLE IF EXISTS sentence; DROP TABLE IF EXISTS example;' + SCHEMA)
    written, kana, kana_of, common, has_kanji = {}, {}, {}, set(), set()
    common = {i for i, c in db.execute('SELECT id, common FROM word') if c}
    for wid, kind, text in db.execute('SELECT word_id, kind, text FROM form'):
        if kind == 0:
            written.setdefault(text, set()).add(wid)
            has_kanji.add(wid)
        else:
            kana.setdefault(hira(text), set()).add(wid)
            kana_of.setdefault(wid, set()).add(hira(text))
    cache = {}

    def ids_for(hw, rd):
        key = (hw, rd)
        if key not in cache:
            if _KANJI.search(hw):
                ids = written.get(hw, set())
                if rd:
                    ids = {i for i in ids if hira(rd) in kana_of.get(i, ())} or ids
            else:
                ids = kana.get(hira(hw), set())
                ids = {i for i in ids if i not in has_kanji} or ids
            cache[key] = sorted(ids, key=lambda i: (i not in common, i))[:4]
        return cache[key]

    ja = {int(r[0]): r[2] for r in _tsv('per_language/jpn/jpn_sentences.tsv.bz2') if 5 <= len(r[2]) <= EX_MAX_LEN}
    links = {}
    for lg in ('eng', 'deu', 'rus'):
        d = links[lg] = {}
        for a, b in _tsv(f'per_language/jpn/jpn-{lg}_links.tsv.bz2'):
            if int(a) in ja:
                d.setdefault(int(a), []).append(int(b))
    ja = {k: v for k, v in ja.items() if k in links['eng']}
    print(f'jpn sentences with English: {len(ja)}')
    cands = {}  # word id -> {sentence id: (cost, surface)}
    with tarfile.open(_path('jpn_indices.tar.bz2')) as t:
        for raw in t.extractfile(t.getmembers()[0]):
            parts = raw.decode('utf8').rstrip('\n').split('\t')
            if len(parts) < 3 or int(parts[0]) not in ja:
                continue
            sid = int(parts[0])
            text = ja[sid]
            toks = []
            for tk in parts[2].split():
                m = _TOK.match(tk)
                if m:
                    hw, rd, _, sf, ok = m.groups()
                    toks.append((ids_for(hw, rd), sf or hw, bool(ok)))
            uncommon = sum(1 for ids, _, _ in toks if ids and not any(i in common for i in ids))
            nl = 1 + (sid in links['deu']) + (sid in links['rus'])
            n = len(text)
            base = n + (15 if n < 8 else 0) + 12 * uncommon - 10 * (nl - 1)
            for ids, sf, ok in toks:
                surf = sf if sf in text else ''
                for i in ids:
                    cands.setdefault(i, {})[sid] = (base - (6 if ok else 0), surf)
    rows, used = [], set()
    for wid, d in cands.items():
        best = sorted(d.items(), key=lambda kv: (kv[1][0], kv[0]))[:EX_PER_WORD]
        for r, (sid, (_, surf)) in enumerate(best):
            rows.append((wid, r, sid, surf))
            used.add(sid)
    print(f'words with examples {len(cands)}, pairs {len(rows)}, sentences {len(used)}')
    tr = {}
    for lg in ('eng', 'deu', 'rus'):
        want = {tid: sid for sid in used for tid in links[lg].get(sid, ())}
        best = {}
        for tid, _, text in _tsv(f'per_language/{lg}/{lg}_sentences.tsv.bz2'):
            sid = want.get(int(tid))
            if sid and (sid not in best or len(text) < len(best[sid])):
                best[sid] = text
        tr[lg] = best
    rd = {}
    for row in _tsv('per_language/jpn/jpn_transcriptions.tsv.bz2'):
        sid = int(row[0])
        if sid in used and row[2] == 'Hrkt' and sid not in rd:
            r = _reading(row[4])
            if r != ja[sid]:
                rd[sid] = r
    ok = {s for s in used if s in tr['eng']}
    db.executemany('INSERT INTO sentence VALUES(?,?,?,?,?,?)',
                   [(s, ja[s], rd.get(s), tr['eng'][s], tr['deu'].get(s), tr['rus'].get(s)) for s in sorted(ok)])
    db.executemany('INSERT INTO example VALUES(?,?,?,?)', [r for r in rows if r[2] in ok])
    print(f'sentences stored {len(ok)}, with readings {len([s for s in rd if s in ok])}')
