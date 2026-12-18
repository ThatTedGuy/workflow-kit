# Art bible

How the game world looks, in numbers and pictures, plus the setup that keeps the agent on that look. The agent drafts this doc and keeps it current. {{OWNER}} approves every LOCKED row and any change to one, and each change is logged in `docs/DECISIONS.md`. The UI's own look is in `docs/UI_GUIDE.md`; target hardware, frame time, and memory are in `docs/PERFORMANCE.md`.

**Settled in pre-production:**

- **Look in one sentence:** TODO-DESIGN: the whole look in one line, such as "a drowned harbor town under low winter light"
- **Realism level:** TODO-DESIGN: photoreal, grounded real, stylized real, or stylized
- **Pillars and anti-pillars:** TODO-DESIGN: three to five of each in section 2, each with a number or rule behind it

Every other row starts OPEN and is filled when its area reaches its art pass (Part B).

**Contents:** Part A, drift and the fix, engine terms. Part B, how to fill it in. Part C: 1 Snapshot, 2 Pillars, 3 References, 4 Color, 5 Lighting, 6 Shape and scale, 7 Materials, 8 Terrain, 9 Architecture and props, 10 Characters, 11 Animation, 12 VFX, 13 UI borrowing, 14 Camera, 15 Asset budgets, 16 Hard rules, 17 Art QA. Part D, setup files. Sources.

# Part A: Why the agent's art drifts, and the fix

A longer document alone won't stop drift. Turn the art direction into numbers, keep those numbers in one place in the code, and check every change against them, both automatically and with screenshots. {{OWNER}} stays the final judge, but judges finished screenshots instead of catching every slip.

## Why it drifts

- **Adjectives don't carry over.** "Warm, moody, grounded" fits a thousand fog and color settings, so each session picks new ones.
- **Every session starts blank.** A long doc read once loses weight as the session fills up; models use the middle of a long input poorly (Liu et al. 2023).
- **Rules files are advice, not locks.** `AGENTS.md` is context, not enforced configuration, and short, specific instructions are followed best.
- **Values get scattered.** Every script that types its own color or fog number is one more place the look can change.
- **It edits blind.** Without a render, the agent changes lighting and shader code without seeing the result.
- **Fixes pile up.** A quick fix for one scene breaks a rule elsewhere, and when two instructions conflict, the agent may follow either.

## The fix: seven layers

Each layer catches what the one above it misses. Layers 3 to 5 do the heavy lifting, because they don't depend on the agent remembering anything.

| # | Layer | Where it lives | What it stops |
| --- | --- | --- | --- |
| 1 | **Art bible:** this doc | `docs/ART_BIBLE.md` | Vague direction |
| 2 | **Short art rules file:** the hard rules and key numbers, under about 60 lines | `docs/art/ART_RULES.md`, which every agent reads before touching art, shader, or lighting files (Part D) | Forgetting the rules mid-task |
| 3 | **Art tokens:** one tokens asset for palette, fog, exposure, and similar numbers; post-processing only in shared profiles | `<art root>/ArtDirection`, `<art root>/PostProcess/` | Scattered one-off numbers |
| 4 | **Art lint:** a checker script run after every change: by the art loop always, and by a hook where one is wired | `tools/art_lint.py` (Part D) | Hard-coded colors, wrong texture sizes, materials off the master shader, banned settings |
| 5 | **Screenshot loop:** a fixed art test scene with set camera spots and times of day, compared with approved "golden" shots and the references | `<art test scene>`, `docs/art/golden/` (locked by a Git check, Part D), `docs/art/refs/`; a frame-by-frame capture tool for motion | Changes nobody looked at |
| 6 | **Art reviewer:** a subagent with its own context that sees only the bible, the rules, and the screenshots | `docs/art/ART_REVIEWER.md`, the brief a fresh subagent gets (Part D) | The builder grading its own work |
| 7 | **Decisions:** every art call {{OWNER}} makes, dated | `docs/DECISIONS.md` | Re-arguing settled choices |

The loop for look work on the whole scene (lighting, post-processing, shaders, terrain materials, placement rules): read the rules file, change tokens or assets (never one-off numbers), run the lint, render the test shots, compare them with the golden shots, run the reviewer, then {{OWNER}} looks. Only {{OWNER}} promotes a screenshot to golden.

Single assets made by `/art` (a prop, a texture, a sound) follow its own loop instead: the recipe's checks and the art lint on each asset, the reviewer's "Asset previews" mode (Part D), then {{OWNER}} keeps or redoes each one on the contact sheet. Keeping one makes no golden shot and no decision entry.

**Benchmarks:** one kept asset per kind, such as one rock or one crate, that every later asset of that kind must match. Each new asset is shown next to its benchmark on the contact sheet. The list lives in the Benchmark lines of `docs/art/RECIPE.md`, not here, and only {{OWNER}} sets or replaces one.

## Engine terms

This bible uses general terms. Once the engine is chosen, use its names in the filled-in sections and setup files.

| Term in this bible | Unity | Unreal | Godot |
| --- | --- | --- | --- |
| Tokens asset | ScriptableObject asset | Data Asset; shader-side values in a Material Parameter Collection | Resource (`.tres`) |
| Shared post-processing profile | Volume Profile | One shared Post Process Volume per level, its values set from the tokens | Environment resource on a WorldEnvironment |
| Master shader | Shader Graph or shader | Master material, used through material instances | Shader on a ShaderMaterial |
| Art test scene | Scene | Level (map) | Scene |
| Asset files on disk | Text, if Asset Serialization is Force Text | Binary (`.uasset`, `.umap`) | Text (`.tres`, `.tscn`) |
| Where asset checks run | The lint reads the files | Inside the editor, through its Python scripting | The lint reads the files, or a headless tool script |
| How the agent changes assets | Edits files, or editor scripts | Python editor scripts or an engine MCP server | Edits files, or tool scripts |

# Part B: How to fill it in

Fill the **Your value** column and set each row's status. No adjective stands alone without a number or a picture behind it.

**Status words:**

- **LOCKED:** decided. The agent follows it and changes it only with {{OWNER}}'s OK.
- **DRAFT:** the current best guess. The agent may propose changes, with screenshots.
- **OPEN:** not decided. The agent asks before building anything that depends on it. Every row starts here.
- **N/A:** doesn't apply to this project. The row can be deleted.

**Fill order:**

1. Pre-production: the three items at the top, then sections 1 and 2.
2. Section 3: gather 10 to 20 reference images and write what to take from each.
3. Build one art test scene, tune it until {{OWNER}} approves it, then copy its real numbers into sections 4 to 7. Numbers from an approved scene beat numbers guessed in a doc.
4. Sections 8 to 15 as each area of the game reaches its art pass.
5. Section 16: move every LOCKED rule that can be checked into the rules file and the art lint.

**Writing rules that hold up:**

- **Numbers beat adjectives.** "Fog density 0.012, color #8A97A3" holds from session to session; "light haze" doesn't. Write the adjective too, but never alone.
- **Pair every "do" with a "don't".** The agent learns the edges of a style faster from what is banned.
- **Name the picture.** Point to a file in `docs/art/refs/` for every look described.
- **One home per value.** If a value is in the tokens asset, the bible points to it instead of copying it.
- **Examples are only examples.** The Example column holds placeholders, not recommendations.

# Part C: The bible

## 1. Project snapshot

Target hardware, frame rate, and resolution are in `docs/PERFORMANCE.md`.

| Item | Example | Your value | Status |
| --- | --- | --- | --- |
| Engine and render pipeline | Unity 6 with URP; Unreal 5 with Lumen and Nanite; Godot 4 with Forward+ | | OPEN |
| Camera type (from `docs/DESIGN.md`) | Third person, over the shoulder | | OPEN |
| Setting and time span | Points to `docs/LORE_BIBLE.md`, "Core identity"; {{OWNER}} writes it there, never the agent | | OPEN |
| What the player should feel looking around | Quiet awe, lived in | | OPEN |

## 2. Pillars and anti-pillars

Three to five pillars that every asset is checked against, and the looks the game must never have. Anti-pillars are often the most useful lines in the bible.

| # | Example pillar, and what it means | Your pillar, and what it means in numbers or rules | Reference image | Status |
| --- | --- | --- | --- | --- |
| P1 | Grounded: real-world scale; materials within real PBR ranges (section 7) | | `refs/p1_*.jpg` | OPEN |
| P2 | Atmospheric: fog always on; distance fades toward the sky color | | `refs/p2_*.jpg` | OPEN |
| P3 | Weathered: every surface has wear, dirt, or moss | | `refs/p3_*.jpg` | OPEN |

| # | Example anti-pillar, and how to spot it | Your anti-pillar, and how to spot it | Status |
| --- | --- | --- | --- |
| A1 | Blocky: stair steps or cube edges on terrain at any distance | | OPEN |
| A2 | Flat low poly: faceted shading, single-color faces | | OPEN |
| A3 | Plastic: uniform roughness across a surface | | OPEN |
| A4 | Oversaturated: any non-UI color above the section 4 cap | | OPEN |
| A5 | Default engine look: stock skybox and materials, no color grade | | OPEN |

## 3. Reference board

Each reference says what to take and what to ignore. Without the "Ignore" column, the agent copies everything.

| File | Source (game, film, photo) | Take this | Ignore this | Section | Status |
| --- | --- | --- | --- | --- | --- |
| `refs/01_*.jpg` | Example: a photo of a misty forest | Fog falloff, blue-gray distance | The lens blur | 5 | OPEN |
| `refs/02_*.jpg` | Example: a screenshot from an admired game | Terrain blending, rock shapes | The UI, the fantasy colors | 8 | OPEN |

- [ ] Every reference is stored under `docs/art/refs/`, so the agent can open it, and named by section and number (`05_fog_02.jpg`).
- [ ] Two or three **negative** references show the look to avoid, named `NOT_*.jpg`.

## 4. Color and value

Color drifts first, so every color the game uses comes from here or from the tokens asset.

| Item | Example | Your value | Status |
| --- | --- | --- | --- |
| Master palette: 8 to 16 named colors with hex codes | `stone_warm #8C7B6A`, `moss #5E6B3A` | | OPEN |
| Accent colors, and where | Fire orange only on fire, embers, sunsets | | OPEN |
| Banned colors | Pure white #FFFFFF, pure black #000000, neon anything | | OPEN |
| Saturation cap (HSV S, 0 to 100) | 55 for world surfaces, 75 for accents | | OPEN |
| Albedo value range (0 to 255 sRGB) | 30 to 240 | | OPEN |
| Value structure of a typical frame | Dark foreground, mid-value middle, light hazy distance | | OPEN |
| Color by area | Forest green-gray, coast blue-gray, desert ochre | | OPEN |
| Color by time of day | Dawn pink-gold, noon neutral, dusk orange, night blue | | OPEN |
| Color by season or weather | Winter 20% less saturated | | OPEN |
| Color meaning (gameplay signals from `docs/DESIGN.md`, story meanings from `docs/LORE_BIBLE.md`) | Red only means danger | | OPEN |

## 5. Lighting, atmosphere, and post-processing

Most of the look lives here. Tune it in the art test scene first, then record the values or point to the tokens asset and shared profiles.

| Item | Example | Your value | Status |
| --- | --- | --- | --- |
| Lighting model and GI | Realtime sun, baked probes for interiors | | OPEN |
| Sun color and intensity per key time of day | Noon: #FFF4E5, intensity 1.3 | | OPEN |
| Sky | HDRI `sky_overcast_01.exr` for cloudy | | OPEN |
| Ambient light | Sky color, intensity 0.8 | | OPEN |
| Shadows: distance, cascades, softness, color | 150 m, 4 cascades, soft, never pure black | | OPEN |
| Fog: type, density, color, start | Exponential, 0.012, matches the horizon sky | | OPEN |
| Height fog or mist | Low ground at dawn only | | OPEN |
| Exposure and tonemapping | Fixed per time of day; ACES | | OPEN |
| Color grading | `grade_main.cube`, contrast +5, saturation -10 | | OPEN |
| Bloom | Threshold 1.1, intensity at most 0.3 | | OPEN |
| Ambient occlusion | SSAO on, intensity 0.6 | | OPEN |
| Banned effects | Chromatic aberration, heavy vignette, lens dirt | | OPEN |
| Interiors | Darker, warmer, firelight as the key light | | OPEN |
| Night | Moonlit blue, still readable at 20% brightness | | OPEN |
| Which shared profile owns which area | `PostProcess/Global`, `PostProcess/Interior` | | OPEN |

## 6. Shape language, scale, and detail

| Item | Example | Your value | Status |
| --- | --- | --- | --- |
| Primary shapes | Rounded natural forms, heavy horizontal built forms | | OPEN |
| Edges | Every hard edge beveled 1 to 3 cm and worn | | OPEN |
| Scale: units and reference sizes | 1 unit = 1 m; doors 2.0 m; adult 1.7 m | | OPEN |
| Proportions | Realistic; tools and props never oversized | | OPEN |
| Where detail goes and where it rests | High at eye level, low on rooftops and far terrain | | OPEN |
| Silhouettes from far away | Every building type reads as different at 100 m | | OPEN |
| Straight and organic lines | Nothing perfectly straight, even in buildings | | OPEN |
| Finish by culture or wealth | Poor district patched and uneven; rich district cut stone, clean joints | | OPEN |

## 7. Materials and textures

| Item | Example | Your value | Status |
| --- | --- | --- | --- |
| Texture sources | CC0 scans only, such as Poly Haven or ambientCG | | OPEN |
| Master shaders every material uses | `WorldLit` with tint, wear, dirt, and moss inputs | | OPEN |
| Texel density by distance class | 512 px/m near, 256 px/m props, 128 px/m far | | OPEN |
| Texture detail level: the finest detail a texture keeps (found textures are simplified to it) | Nothing finer than 2 cm; photo grain and pores painted out | | OPEN |
| Albedo range | 30 to 240 sRGB (matches section 4) | | OPEN |
| Roughness | 0.4 to 0.95; never one flat value across a surface | | OPEN |
| Metallic | 0 or 1 only; 1 only on bare metal | | OPEN |
| Normal strength | 0.6 to 1.2 | | OPEN |
| Tiling breakup | Macro variation, a detail map, world-space noise | | OPEN |
| Weathering | Moss on north-facing and low surfaces; dirt up to 30 cm from the ground | | OPEN |
| Wetness | Rain and shorelines darken albedo and lower roughness | | OPEN |
| Approved material library | `<art root>/Materials/Approved/` | | OPEN |
| Naming | `M_<Surface>_<Variant>`, `T_<Surface>_<Map>` | | OPEN |

Textures, models, and sounds come from CC0 or creditable sources first, and AI-generated ones only as a last resort with {{OWNER}}'s OK each time (game add-on rule 10). Each is logged in `CREDITS.md` before use. Texture sizes are in section 15.

## 8. Terrain and environment

| Item | Example | Your value | Status |
| --- | --- | --- | --- |
| Terrain surface | Smooth, never stepped, at every distance | | OPEN |
| Terrain blending | Height-based, no hard seams | | OPEN |
| Rock style | Layered sedimentary, big forms broken by cracks | | OPEN |
| Vegetation | Mixed broadleaf; grass to knee height; gentle sway | | OPEN |
| Water | Murky green-brown, foam at rocks | | OPEN |
| Far terrain | Fog, less saturation, lower detail; no visible pop-in | | OPEN |
| Ground clutter | Stones, sticks, leaves everywhere walkable | | OPEN |
| Ground the player changes | Scorch marks fade over two minutes | | OPEN |

## 9. Architecture and props

| Item | Example | Your value | Status |
| --- | --- | --- | --- |
| Building style, one row per culture in `docs/LORE_BIBLE.md` | `<Culture A>`: whitewashed stone, flat roofs | | OPEN |
| Construction logic | Every beam rests on something; no floating parts | | OPEN |
| Modular kit: piece sizes and snap grid | 0.5 m grid; wall pieces 2 m by 2.5 m | | OPEN |
| Age and wear | Sagging, patched, streaked by rain | | OPEN |
| Props | Tools, pots, baskets at realistic size, used looking | | OPEN |
| Interiors | Dense clutter, smoke-darkened ceilings | | OPEN |

## 10. Characters and creatures

Who each character is and what they wear in the story is in `docs/LORE_BIBLE.md`; stats and AI are in `docs/DESIGN.md`. This section sets how they are built and shaded.

| Item | Example | Your value | Status |
| --- | --- | --- | --- |
| Body proportions | Realistic, 7.5 heads tall | | OPEN |
| Variety | Height within 10%, build, skin, hair, age | | OPEN |
| Faces | Plain, weathered, no idealized faces | | OPEN |
| Skin | Subtle subsurface; sun and dirt marks | | OPEN |
| Clothing | Hand woven, uneven, patched | | OPEN |
| Hair | Card based, never helmet-like | | OPEN |
| Animals | Real species only, real sizes | | OPEN |
| Rig standard | One humanoid skeleton for all people | | OPEN |

## 11. Animation and motion

| Item | Example | Your value | Status |
| --- | --- | --- | --- |
| Motion style | Realistic weight; nothing faster than a real person | | OPEN |
| Sources | Library mocap base, procedural foot and hand IK | | OPEN |
| Clips every character needs | Idle, walk, run, turn, sit, carry | | OPEN |
| Task animations | `<Action>`: list of clips | | OPEN |
| Blend times | 0.15 to 0.3 s, no snapping | | OPEN |
| Feet and hands | No foot sliding; hands touch what they hold | | OPEN |
| Secondary motion | Light cloth sway; none on tight clothing | | OPEN |
| Review method | Clips captured frame by frame into contact sheets for the reviewer | | OPEN |

Mocap and animation libraries follow the sourcing rule in section 7.

## 12. Visual effects

What magic or technology can do is in `docs/LORE_BIBLE.md`, and when effects fire is in `docs/DESIGN.md`. This section sets how they look.

| Item | Example | Your value | Status |
| --- | --- | --- | --- |
| VFX style | Realistic, understated | | OPEN |
| Fire and smoke | Orange core, gray smoke that drifts with the wind | | OPEN |
| Dust, sparks, splashes | On impacts and tool use only | | OPEN |
| Weather | Rain streaks, wet surfaces, ripples | | OPEN |
| Brightness cap | HDR value 3 or less, except the fire core | | OPEN |
| Particles on screen, at most | 5,000 | | OPEN |
| Banned | Glowing outlines, magic sparkles, screen shake on normal hits | | OPEN |

## 13. What the UI borrows from the world

The UI's look and behavior are in `docs/UI_GUIDE.md`. This section covers only what the UI borrows from the world.

| Item | Example | Your value | Status |
| --- | --- | --- | --- |
| Section 4 colors the UI may use | `stone_warm`, a dark ink from the palette | | OPEN |
| World materials UI panels may use | Parchment, worn wood, leather | | OPEN |
| Icons and previews rendered from models | Same lighting as the art test scene | | OPEN |
| Markers and outlines in the 3D world | Thin, low saturation, fade with fog | | OPEN |

## 14. Camera and framing

| Item | Example | Your value | Status |
| --- | --- | --- | --- |
| Field of view | 70°, player adjustable 60° to 90° | | OPEN |
| Third-person height and distance | 1.6 m high, 3 m behind | | OPEN |
| Camera motion | Light smoothing; head bob off by default | | OPEN |
| Depth of field | Only in menus and cutscenes | | OPEN |
| Art test shots: fixed camera spots for every comparison | 8 shots: 4 places at noon and at dusk | | OPEN |

## 15. Asset budgets and pipeline

The lint checks these, so make them exact. Frame time, target hardware, and memory totals are in `docs/PERFORMANCE.md`, and these per-asset budgets must fit inside the rendering rows of its "The split by system" table.

| Asset type | Example: triangles, textures, draw calls | Your value | Status |
| --- | --- | --- | --- |
| Hero prop | 10k, 2K, 2 | | OPEN |
| Small prop | 1k, 512, 1 | | OPEN |
| Modular building piece | 2k, 1K, 1 | | OPEN |
| Whole building | 20k, shared kit textures, 8 | | OPEN |
| Character, near | 15k, 2K, 3 | | OPEN |
| Character, far LOD | 2k, 512, 1 | | OPEN |
| Tree, LOD0 | 3k, 1K atlas, 2 | | OPEN |
| Largest texture allowed | 2K; never 4K | | OPEN |

| Item | Example | Your value | Status |
| --- | --- | --- | --- |
| LOD levels and switch distances, or which assets automatic LOD handles | LOD0 under 20 m, LOD1 under 60 m, LOD2 under 150 m, then impostor | | OPEN |
| Shader rules | No new shaders without approval; all world materials on the master shader | | OPEN |
| Import settings | Albedo sRGB, others linear; mipmaps on | | OPEN |
| Folder structure | `<art root>/<Type>/<Name>/` | | OPEN |
| Name prefixes | `SM_` mesh, `M_` material, `T_` texture, `A_` animation | | OPEN |
| Tokens asset | `<art root>/ArtDirection` | | OPEN |
| Assets generated in code | Use the tokens and master shader like any other asset | | OPEN |

## 16. Hard rules for the agent

The short list that goes into the art rules file. Each rule says what checks it, so it's clear which ones still rely on the agent remembering.

| # | Rule | Type | Checked by | Status |
| --- | --- | --- | --- | --- |
| R1 | Never type a color, fog, light, or post value in code; read it from the tokens asset | Never | Art lint (hard-coded values) | OPEN |
| R2 | Every world material uses the master shader | Always | Art lint (material scan) | OPEN |
| R3 | Texture sizes and texel density stay within sections 7 and 15 | Always | Art lint (import scan) | OPEN |
| R4 | Post-processing changes go in the shared profiles only | Always | Art lint (no per-scene overrides) | OPEN |
| R5 | No banned colors or effects (sections 4, 5, 12) | Never | Art lint and reviewer | OPEN |
| R6 | After any change to the whole scene's look, render the test shots and compare them with the golden shots. Single assets from `/art` are judged on its contact sheet instead | Always | The art loop, or a hook where one is wired | OPEN |
| R7 | Never replace a golden screenshot; only {{OWNER}} approves new ones | Never | Git pre-commit check (Part D) and reviewer | OPEN |
| R8 | Ask before changing anything LOCKED, with before and after shots | Ask first | Reviewer | OPEN |
| R9 | Ask before building anything that depends on an OPEN row | Ask first | Reviewer | OPEN |
| R10 | Check `docs/DECISIONS.md` before changing a setting; don't undo a logged decision | Always | Reviewer | OPEN |
| R11 | | | | OPEN |
| R12 | | | | OPEN |

## 17. Art QA checklist and sign-off

The art reviewer runs this on every change to the whole scene's look and reports in this order. Any fail blocks the change until it's fixed or {{OWNER}} approves it. Single assets made by `/art` don't go through this list: the reviewer pre-checks their previews in its "Asset previews" mode (Part D), and {{OWNER}}'s keep on the contact sheet is the sign-off.

**Automatic checks, which must all pass first:**

- [ ] Art lint: 0 errors
- [ ] The test scene stays inside the section 15 budgets and the rendering rows of "The split by system" in `docs/PERFORMANCE.md`
- [ ] All test shots are rendered at the same camera spots and times as the golden shots

**Visual checks** (the reviewer answers pass or fail for each shot, then {{OWNER}} confirms):

- [ ] Pillars: does each shot clearly show them?
- [ ] Anti-pillars: does any part of any shot match one?
- [ ] Palette: any color outside the palette or above the saturation cap?
- [ ] Value: is the dark-to-light structure from section 4 still there?
- [ ] Lighting and fog: does it match the golden shot, and if not, is the change intended?
- [ ] Materials: any surface that looks flat, plastic, repeated, or too clean?
- [ ] Scale: anything the wrong size next to a person or a door?
- [ ] Consistency: does the new asset belong next to its neighbors?
- [ ] References: closer to or further from the reference images than before?

**Sign-off:** {{OWNER}} looks at the before and after shots and either approves (the new shot becomes golden, and the decision goes in `docs/DECISIONS.md`) or sends it back with a note.

# Part D: Setup files

The project can add these once sections 1 to 7 and 16 are filled. Swap the paths and names for the project's engine (see "Engine terms"). They work the same in every agent the kit supports and under any harness: the shared files live in `docs/` and `tools/`, and what must be enforced is enforced by Git or by a plain script.

**1. Short rules file:** `docs/art/ART_RULES.md`. Agents don't load it on their own, so add this line to "Project rules" in `AGENTS.md`:

> - **Art rules:** before touching art, shader, material, lighting, or rendering files (`<art root>`, `<shader or material folder>`, `<rendering settings folder>`, `<rendering code folder>`, `<engine scripts folder>`), or changing assets through an engine tool, read `docs/art/ART_RULES.md`.

```markdown
# Art rules (full detail: docs/ART_BIBLE.md)

- The look in one line: <the look in one sentence>
- Never: <anti-pillars, one line each>
- All colors, fog, light, and post values come from <art root>/ArtDirection. Never type them in code.
- All world materials use <master shader or master material>.
- Post-processing lives only in <shared post-processing profiles>.
- Texture sizes: <from section 15>. Texel density: <from section 7>.
- LOCKED rows in the bible: ask before changing. OPEN rows: ask before building on them.
- Check docs/DECISIONS.md before changing any setting.
- After a change to the whole scene's look: run the art lint, render the art test shots, compare them with docs/art/golden/, and report the differences. Single assets from /art: its contact sheet instead, and no golden shots.
- Never replace a golden shot. Only the owner approves new ones.
```

**2. Art lint:** `tools/art_lint.py`, a script the project writes (item 5 lists what it can check). Any agent or harness runs it the same way:

- `python tools/art_lint.py [files]` checks the files given, or everything when none are. It exits 0 when clean, and 2 on a rule break, with each problem on its own line on stderr.
- `--hook` also accepts Claude Code's hook input on stdin, for the example below.

The art loop (R6) always runs it after a change. To run it after every edit too, wire the same command into the tool's or the harness's post-edit hook. For Claude Code, in `.claude/settings.json`:

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Edit|Write|mcp__<engine server>__.*",
        "hooks": [
          { "type": "command", "command": "python tools/art_lint.py --hook" }
        ]
      }
    ]
  }
}
```

Replace `<engine server>` with the engine's MCP server name, or drop it. Engine scripts run from the shell don't trigger an edit hook, so the art loop runs the lint after them.

**3. Locked golden folders:** a Git check. Add these lines to `.githooks/pre-commit`, below the kit's. List every golden folder, separated by spaces, with no spaces inside a path; the UI guide's `ui/golden` is one (its rule UR7).

```sh
# Golden shots: only the owner approves new ones (art bible R7, UI guide UR7).
golden="docs/art/golden ui/golden"
if [ "$(git config --bool kit.approveGolden)" != "true" ] && [ -n "$(git diff --cached --name-only -- $golden)" ]; then
    echo "Commit blocked: it changes approved golden shots ($golden)."
    echo "Only the owner approves them, with: git -c kit.approveGolden=true commit"
    exit 1
fi
```

- Git runs it whichever agent or harness made the change, and it also catches a file copied in from the shell.
- {{OWNER}} approves new golden shots by committing with `git -c kit.approveGolden=true commit`. The agent never uses it, just as it never skips the hook with `--no-verify`.
- It stops the commit, not the file write. The reviewer checks that `git status --porcelain -- docs/art/golden` prints nothing, so an overwritten shot is caught before it reaches a commit.

**4. Art reviewer brief:** `docs/art/ART_REVIEWER.md`. The agent gives it to a fresh subagent as its brief (kit rules, "Subagents"), with the work to judge: the test shots for a scene change, or the previews for `/art` and the phase gate. So the kit's commands use it, add this line under "Project additions to the commands" in `AGENTS.md`:

> - **`/art` and `/qa-docreview`, art reviewer:** `docs/art/ART_REVIEWER.md`, in its "Asset previews" mode.

```markdown
# Art reviewer for <Project>

You are the art reviewer. You did not make the work; judge it cold. Change nothing: read, look, run the art lint, and report.

Scene changes (the default):

1. Read docs/ART_BIBLE.md sections 2, 4, 5, 16, and 17, and the art entries in docs/DECISIONS.md.
2. Run the art lint and report the result.
3. Check that `git status --porcelain -- docs/art/golden` prints nothing. A changed golden shot is a fail.
4. Open each new test shot, its golden shot in docs/art/golden/, and the matching reference images.
5. Fill the section 17 checklist. Rank problems by severity. Skip trivial points.
6. Say plainly if it passes. Never approve a change to a LOCKED row; flag it for the owner.

Asset previews (when the brief says so): you get numbered previews or contact sheets, each asset's name, kind and reference, each kind's benchmark preview, and the checks to apply. Previews aren't scene changes, so don't render test shots or compare golden shots.

1. Read docs/ART_BIBLE.md sections 2, 4, 5, and 16.
2. Look at each preview. Report obvious failures by number, in words: the wrong object, a broken shape, colors off the palette, stray text, logos or real brands, or a poor match with its reference.
3. Compare each asset with its kind's benchmark (the Benchmark line in that kind's section of docs/art/RECIPE.md; skip kinds with none). Report each mismatch by number: palette, materials, detail level, or scale.
4. For a phase gate's sheets, also check that the assets share one look: the palette, materials, scale and consistency points of section 17.
5. Say plainly which pass. Skip trivial points.
```

**5. What the art lint can check** (pick what fits, and add more as rules get broken):

- [ ] Color literals (constructors, hex strings) in code outside the tokens code
- [ ] Fog, ambient, or light values set outside the one lighting script
- [ ] Materials not on the master shader or master material
- [ ] Texture imports above the size limit or in the wrong color space, found textures included
- [ ] Texel density outside section 7, found textures included: a texture's pixel size over the real-world size one tile covers
- [ ] Banned post effects in any post-processing profile
- [ ] Post-processing overrides in scenes or levels instead of the shared profiles
- [ ] File names that break the naming rules
- [ ] Rendered test shots with pixels above the saturation cap or outside the value range

**Binary assets.** The lint reads assets as files only if the engine saves them as text. Otherwise, write the asset checks as an engine script that `tools/art_lint.py` runs in a headless editor. That is slow, so run it only when a tool call touched assets, and the fast code and screenshot checks every time.

# Sources

- [Claude Code docs: memory and rules](https://code.claude.com/docs/en/memory): instruction files are context, not enforced; keep them short and specific.
- [Claude Code docs: hooks guide](https://code.claude.com/docs/en/hooks-guide) and [hooks reference](https://code.claude.com/docs/en/hooks): the Part D example, `PostToolUse` with an `Edit|Write` matcher; exit code 2.
- [Git docs: githooks](https://git-scm.com/docs/githooks): `pre-commit` runs before every commit, and a non-zero exit stops it.
- [Unity docs: URP Volumes](https://docs.unity.com/en-us/engine/6000.6/manual/post-processing-and-full-screen-effects/urp/volumes-landing-page/volumes): one example of a shared post-processing profile.
- [Liu et al. 2023, "Lost in the Middle"](https://arxiv.org/abs/2307.03172): why the always-loaded rules stay short.
- [Art bible template overview (kiwitrek)](https://kiwitrek.github.io/ArtBible) and [Art Bible guide (laiapachon)](https://laiapachon.github.io/Art-Bible): the usual art bible sections.
