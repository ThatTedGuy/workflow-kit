# Art recipe

How each kind of art asset is made in this project: the steps, the checks, the preview, where it goes, and how to remove it. `/art` reads only the section for the kind it's making, plus "Shared settings".

This file and its scripts belong to the project. They're written and changed through the Build track, and the owner approves them. `/art` may change a setting here (which generator, step order, a tool setting) only with the owner's OK, and a lasting change gets an entry in `docs/DECISIONS.md`. Changes to script code go to `/quick-fix` or the Build track, so they get tested. Budgets live in the art bible, if the project has one: point to it, don't copy it.

Each kind has a **Benchmark** line: one kept asset that every later asset of that kind must match. Only the owner sets or replaces a benchmark. The agent writes the line only after the owner picks the asset, and logs it in `docs/DECISIONS.md`.

## Shared settings

- **Scratch folder** (git-ignored): `.art-scratch/`. Raw output, contact sheets, rejected tries, and sketch scripts.
- **Saved previews of kept assets:** `docs/art/previews/<group>/<name>.png`. The gate's contact sheets reuse them.
- **Open the contact sheet:** add `-Open` to the contact sheet script, or write how.
- **Imports can break the build:** no. Write yes if they can, and `/art` runs the Build check before committing.
- **Large files:** which file types go to Git LFS, or "the project doesn't use LFS".
- **Before every batch:** anything to do first, such as closing the editor, or "nothing".

## Kind: example prop model

Copy this section once per kind, such as `prop model`, `texture`, `icon` or `sound effect`, and delete this example. The name after "Kind:" is what the asset list's Kind column uses.

- **Steps and tools:** each step with its tool and command. Where possible, one command makes the whole batch. Say roughly how long a batch takes, and mark any step that costs money per run.
- **Steps the owner does by hand:** click steps, or "none".
- **Checks:** the commands that check each asset, plus the project's asset check if it has one. Every preview is also checked for stray text, logos and real brands.
- **How the owner reviews it:** the contact sheet for still assets, or a numbered list of clips or sound files for things that move or make sound.
- **Preview:** how each preview is rendered, and in which lighting (the project's test lighting, if it has one).
- **Where it goes:** the folder for finished assets, where source files go, and whether they're committed.
- **Remove cleanly:** how to delete one asset in this engine so nothing is left behind.
- **Budgets:** the art bible section that applies, or "none".
- **Credits:** the `CREDITS.md` entry that covers this kind's files, such as one "Generated with ..." entry for its folder.
- **Benchmark:** none yet. Once the owner sets it: the kept asset's name and its saved preview, such as `wooden crate`, `docs/art/previews/storage/wooden crate.png`.

## Kind: found texture

A texture found online and used because it fits the art style. Keep this section if the project uses found textures, and delete it otherwise. Free CC0 sites such as Poly Haven and ambientCG are mostly photo scans, so every found texture goes through the same steps, in this order. The section numbers below are from the game add-on's art bible; a project without one names where it keeps each value.

- **Where to look:** the sites to search first, such as Poly Haven and ambientCG. `/art` searches only when the agent's tools can reach the web. Otherwise it says so, and the owner downloads the texture into the source folder.
- **Source folder:** where original downloads are kept, such as `art-source/found/`, and whether it's committed.

1. **License first.** Only a license kit rule 6 allows. Write the `CREDITS.md` entry before the texture is used, with the source page link, and a `- Files:` line naming the original and the processed copy.
2. **Keep the original.** The download stays untouched in the source folder. Only the processed copy goes into the game.
3. **Process it the same way every time,** with the tool and command for each step:
   - Shift its colors onto the project palette (section 4).
   - Simplify fine detail to the texture detail level (section 7).
   - Scale it to the texel density (section 7), within the texture sizes (section 15).
   - Keep its roughness inside the range of the material it goes into (section 7).
   - Check that it tiles with no visible seam.
4. **Then the normal `/art` loop:** the art lint, or the project's asset check, on the processed copy; its preview next to this kind's benchmark on the contact sheet; and the owner's keep or redo.

- **Preview:** how each preview is rendered, such as tiled across a plane in the project's test lighting.
- **Where it goes:** the folder for processed textures.
- **Remove cleanly:** delete the processed copy and its original, and any `CREDITS.md` lines that named only them.
- **Benchmark:** none yet. Once the owner sets it: the kept texture's name and its saved preview.
