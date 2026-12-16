# Jibiki
Offline Japanese dictionary for Android, Windows, Linux only (Flutter; JMdict + KANJIDIC2 + KanjiVG + RADKFILE + JLPT + Tatoeba in SQLite). Search, word/kanji pages, stroke order, history, favorites, component search, handwriting, text lookup, JLPT filters, themes, UI in EN/RU/DE, meanings in EN/DE/RU.
## Structure
- `lib/data/` dictionary_db (first launch: gzip parts -> temp -> rename), search_service (isolate wrappers; `searchSync`/`browseSync` take `levels`), kanji_service, component_service, text_lookup + deinflect (rules + POS masks; reasons are English keys), user_db (history, favorites, settings; user_version 6, migrations are `if (v < N)` blocks), settings (`theme`, `gloss_langs` 'en,de,ru', `ui_lang` 'en' default, `ex_readings`)
- `lib/recognition/` pure-Dart handwriting recognizer (weights `HwParams`), hw_service (one long-lived isolate, stale -> null)
- `lib/ui/` pages + `tokens` (Gap/Pad/Rad/Dur/Ease/Motion), `motion` (page transition, Reveal, FadeIn, AnimatedRow), `app_theme` (fonts + type scale), `icons` (only place to swap icons), `l10n` (`context.l10n`), `labels` (deinflection + POS labels), `widgets` (appRoute, showToast, copyText), `word_row` (`formatGlosses`, `pickSummaries`/`pickGlosses`: fallback English, then any)
- `lib/l10n/app_{en,ru,de}.arb` -> generated app_localizations*.dart (`flutter gen-l10n`). `assets/fonts` built by `tool/subset_fonts.py` (needs fonttools).
- `tool/` build_db.py (-> assets/db/dictionary.db; `--hw-only`, `JIBIKI_PAGE_SIZE`), examples.py (`--ex-only`, `JIBIKI_EX_PER_WORD=6`), split_db.py (-> assets/db_parts). DB outputs are gitignored. JLPT lists: tanos.co.uk CC BY, unofficial.
- DB ~186 MB: `word.jlpt`/`kanji.jlpt` 5..1|NULL; form/lookup/sense/kanji_stroke/example WITHOUT ROWID; gloss_fts FTS5 `columnsize=0, detail=column` (no bm25/phrase!); `idx_gloss_text` partial (`lang<>'rus'`); Cyrillic queries use FTS only. `assets/db/version.txt` bump triggers reinstall; never touches user.db.
## UI rules
- All visible strings in the 3 ARBs (same keys, ICU plurals); Japanese content, N5..N1 and dictionary data stay as is. Interface language and meaning language are separate settings; a language switch is instant (no fade or re-keying).
- Text styles from the theme only; `style.ja` for Japanese text, `AppTheme.glyph()` for large glyphs; font switch = `appFont` in app_theme. Colors from `Theme.of`; no Material `Icons`.
- Motion: `context.dur(Dur.x)` / `Motion.of` (honors reduce motion), `Ease.emphasized`; no infinite animations outside loading states. `animations` package not usable (imports flutter/material, app uses material_ui; delegates = `GlobalMaterialLocalizations.delegates` from material_ui).
- `ContentColumn` 720 px; phones (<600) search field + chips at bottom; touch targets >= 44, >= 8 px apart; spacing via Gap/Pad. Ctrl+K or / focus search, Esc back.
- Text lookup: clipboard read only on button tap. Isolate closures capture only plain data.
## Commands
- After clone: `tool/setup.ps1` or `tool/setup.sh` (build_db.py + split_db.py), `git config core.hooksPath .githooks`. `flutter run -d windows` / `flutter analyze` / `flutter test` (layout_test: 3 languages with real fonts; handwriting harness env HW_AMOUNT/HW_PARAMS/HW_VERBOSE/HW_SAMPLES)
- Release: `tool/installer/package_windows.ps1`; signing android/key.properties; do not run flutter_launcher_icons. See RELEASE.md, THIRD_PARTY.md (open: DE/RU gloss permission).
## Git workflow
- Commit directly to `main`; short-lived branches only for risky experiments. After each task/stage make focused commits, one logical change each.
- Conventional Commits (feat, fix, refactor, perf, test, docs, build, chore, i18n, style): imperative subject <= 72 chars, body only to explain why.
- Before committing: `flutter analyze` + `flutter test`. Never commit secrets, generated DB files or files > 5 MB.
- Push to origin after committing. Never force-push or rewrite pushed history without explicit permission. Tags `vMAJOR.MINOR.PATCH` only when asked.
## Stages
Done 1-11 (features, release prep), 12 (fonts, UI languages, motion, spacing). Next: 13 (not defined).
Rule: save tokens - read only needed files, never re-read unchanged ones, never print large data (DB, assets/db_parts, tool/data, tool/cache), batch edits, keep replies short.
