# Art script samples

Inputs for the asset list helper (`art-list.ps1`) and the contact sheet script (`contact-sheet.ps1`) tests in `tools/test-install.ps1`.

- `kitchen.md` and `pantry.md`: two asset list group files, with one row of every status.
- `crate.png`, `creak.wav`, `spin.webm`: a tiny image, sound and clip, made for these tests with FFmpeg's built-in test sources.
- `sheet.csv`: a contact sheet list of the three, a text file, and a flagged tile. To see the sheet, from the kit folder:

  `pwsh -NoProfile -File template/dot-claude/kit/tools/contact-sheet.ps1 -List tests/art/sheet.csv -Out $env:TEMP/sheet.html -Open`
