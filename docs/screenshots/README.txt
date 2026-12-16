Screenshots used by README.md and README.ru.md
==============================================

Overwrite the placeholders with real screenshots. Keep these exact file names:

  01-search.png            search screen with results
  02-word.png              word page (meanings, examples)
  03-kanji-strokes.png     kanji page with stroke order
  04-handwriting.png       handwriting input
  05-components.png        search by components (radicals)
  06-text-reader.png       pasted text with recognised words
  07-settings-themes.png   settings with the theme choice

  stroke-order-placeholder.png
      Placeholder for a stroke-order animation. Record it as stroke-order.gif
      (about 600x600, under 5 MB) and add it to the READMEs.

Recommended sizes
  Phone:   1080x2400
  Desktop: about 1600x1000
  Use one format for all seven so the grid lines up. Every file must stay
  under 5 MB (the pre-commit hook rejects larger ones).

How to capture
  Android:  Power + Volume Down, or: adb exec-out screencap -p > 01-search.png
            (run that line in cmd or Git Bash; PowerShell corrupts the binary)
  Windows:  resize the app window, then Win + Shift + S > Window.
  Linux:    your desktop's screenshot tool (Spectacle, GNOME Screenshot, grim).
  GIF:      ScreenToGif (Windows) or Peek (Linux).

Do not include notifications, personal history or other private content.
