"""Gzips assets/db/dictionary.db and splits it into 4 MB parts in assets/db_parts/ so the app
can copy + decompress it chunk by chunk (Flutter assets cannot be streamed).
Run after build_db.py. The app (DictionaryDb.prepare) concatenates the parts and gunzips."""
import gzip, pathlib, shutil

CHUNK = 4 * 1024 * 1024
root = pathlib.Path(__file__).resolve().parent.parent / 'assets'
out = root / 'db_parts'
shutil.rmtree(out, ignore_errors=True)
out.mkdir()
n = 0
raw = root / 'db' / 'dictionary.db'
gz = out / 'all.gz.tmp'
with open(raw, 'rb') as f, gzip.GzipFile(gz, 'wb', compresslevel=9, mtime=0) as g:
    shutil.copyfileobj(f, g, 1 << 22)
with open(gz, 'rb') as f:
    while data := f.read(CHUNK):
        (out / f'p{n:03d}.bin').write_bytes(data)
        n += 1
gz.unlink()
(out / 'parts.txt').write_text(str(n))
print(f'{n} parts, {sum(p.stat().st_size for p in out.glob("p*.bin")) / 1e6:.0f} MB (gzip)')
