# {{PROJECT_NAME}} UI guide

How the game's interface looks and behaves, down to rules a check can enforce. The agent drafts this doc and keeps it current as the UI is built. {{OWNER}} approves anything marked LOCKED and any change to a LOCKED value, and each such change is logged in `docs/DECISIONS.md`. Which screens exist and what each one shows lives in `docs/DESIGN.md` ("Core systems design"). The world palette and materials the UI borrows live in `docs/ART_BIBLE.md`.

## Contents

0. Status words and basics
1. UI snapshot
2. UI pillars and the "made by default" look
3. References
4. UI types: where each piece of info lives
5. Layout, spacing, and scaling
6. Type
7. UI color and contrast
8. Components
9. States and feedback
10. Motion and UI sound
11. Icons
12. Input and navigation
13. HUD rules
14. UI text style
15. UI accessibility
16. Screen template
17. Hard rules
18. UI review checklist

## 0. Status words and basics

**LOCKED** is decided: ask {{OWNER}} before changing it. **DRAFT** is a best guess: changes are allowed, with screenshots. **OPEN** is undecided: ask before building on it. **N/A** doesn't apply to this game. Rows start with an empty "Your value" and status OPEN.

- **Numbers beat adjectives.** "Body text 28 px at 1080p, panel padding 16 px" can be checked. "Clean and readable" can't.
- **UI numbers live in one place in code:** a UI tokens file or theme (colors, sizes, spacing, durations). This doc points to it instead of copying values.
- **A UI test screen** shows every component in every state. After any UI change, screenshot it at each test resolution and compare against the approved shots.
- **Settled in pre-production:** sections 1 and 2 (the snapshot and the UI pillars), marked LOCKED or DRAFT with {{OWNER}}. The rest stay OPEN until a step needs them.
- **Fill order:** sections 1 to 4, then 5 to 7 (build the tokens file from them), then 8 and 9 (build the test screen). Section 16 is filled as each screen is built.

## 1. UI snapshot

| Item | What to write | Example | Your value | Status |
| --- | --- | --- | --- | --- |
| UI system | Engine UI framework | `<UI framework>` | | OPEN |
| UI tokens file | Where shared UI numbers live | `<UI root>/UITokens` | | OPEN |
| Reference resolution | The resolution layouts are designed at | 1920×1080 | | OPEN |
| Resolutions to test | Every shot in the review loop | 1280×720, 1920×1080, 2560×1440, 3840×2160 | | OPEN |
| Aspect ratios | Supported range | 16:9 to 21:9 | | OPEN |
| UI scale setting | Range the player can set | 80% to 150% | | OPEN |
| Viewing distance | Desk monitor or TV | Desk, about 60 cm | | OPEN |
| Inputs | Mouse and keyboard, gamepad, touch | Mouse and keyboard first, full gamepad support | | OPEN |
| UI in one sentence | The feel of the whole UI | "A field notebook: plain, calm, out of the way" | | OPEN |

## 2. UI pillars and the "made by default" look

| # | Pillar (the UI must be...) | What it means in rules | Status |
| --- | --- | --- | --- |
| U1 | e.g. Quiet | Nothing on screen the player doesn't need right now | OPEN |
| U2 | e.g. Of the world | Materials and colors come from the art direction in `docs/ART_BIBLE.md` | OPEN |
| U3 | e.g. Fast | Any common action in 2 clicks or fewer | OPEN |
| U4 | | | OPEN |

**Anti-pillars.** Generic UI usually comes from defaults nobody chose, not from any one style ([SaaS UI guide](https://www.saasui.design/blog/saas-ui-looks-ai-generated); mixed icon sets from the [Hallmark AI UI tells catalogue](https://instagit.com/Nutlope/hallmark/hallmark-anti-patterns-detected.md)). Mark the ones this game must avoid and add the project's own. A screen can match none of these and still look like a template, if only its colors and fonts were swapped ([avoid-ai-design](https://github.com/funboy322/avoid-ai-design)). Its look should come from this game's world and `docs/ART_BIBLE.md`.

| # | Never | How to spot it | Status |
| --- | --- | --- | --- |
| X1 | Default font | The engine's font or a common web font used everywhere, unchanged | OPEN |
| X2 | Mixed icon sets | Icons from several libraries or styles, or emoji used as icons | OPEN |
| X3 | Panels all alike | Every box has the same size, border, radius, and shadow, so nothing stands out | OPEN |
| X4 | Generic web look | Rounded cards, soft drop shadows, gradients, and glass blur that belong to a website, not this world | OPEN |
| X5 | Everything centered | Centered text and layouts with no alignment grid | OPEN |
| X6 | Random spacing | Gaps that aren't on the spacing scale in section 5 | OPEN |
| X7 | Missing states | Buttons that don't react to hover, press, focus, or disabled | OPEN |
| X8 | Placeholder text at release | Lorem ipsum, "Item Name", "Description here", stock names, or a `TODO-TEXT` left in a release build | OPEN |
| X9 | Rainbow color coding | Many unrelated accent colors with no meaning | OPEN |
| X10 | Swapped default | One default replaced by the next well-known one: a "tasteful" palette or font many other products use, such as cream with terracotta or near black with one acid green accent | OPEN |

## 3. References

Each reference says what to take and what to ignore. Images go in `docs/ui/refs/`.

| File | Source game or product | Take this | Ignore this | Used for section | Status |
| --- | --- | --- | --- | --- | --- |
| `ui/refs/01_*.jpg` | e.g. a game whose inventory you like | Slot grid, item tooltip layout | Its colors | 8 | OPEN |
| `ui/refs/NOT_*.jpg` | A UI you don't want | Nothing | Everything | 2 | OPEN |

## 4. UI types: where each piece of info lives

Game UI is often sorted into four types by whether it exists in the game's story and whether it sits in the 3D world ([Fagerholt and Lorentzon 2009](https://www3.cs.stonybrook.edu/~tony/ui/lectures/game_design/gameUI.pdf)):

- **Diegetic:** in the world and in the story (a watch on the wrist, a map the character holds).
- **Meta:** in the story but not placed in 3D space (blood spatter on screen when hurt).
- **Spatial:** placed in 3D space but not part of the story (outlines, floating markers).
- **Non-diegetic:** classic HUD and menus, outside the world entirely.

More of the UI in the world isn't always better. One study found players did best with a HUD for health but with diegetic or spatial displays for ammo ([Peacocke et al. 2018](https://www.yorku.ca/mack/ec2018.pdf)). Choose per piece of info, then test.

| Info the player needs | Type | Where and how | Why this type | Status |
| --- | --- | --- | --- | --- |
| e.g. Health | Non-diegetic | Bottom left bar, fades when full | Needs to be read at a glance | OPEN |
| e.g. Time of day | Diegetic | Sun position, plus a wristwatch | Fits the world | OPEN |
| e.g. Objective marker | Spatial | Small marker in the world, hidden by default | Optional help | OPEN |

## 5. Layout, spacing, and scaling

| Item | What to write | Example | Your value | Status |
| --- | --- | --- | --- | --- |
| Safe area | Margin no UI may enter | 5% of the screen edge | | OPEN |
| Grid | Columns and gutters at the reference resolution | 12 columns, 24 px gutters | | OPEN |
| Spacing scale | The only gap sizes allowed | 4, 8, 16, 24, 32, 48 px | | OPEN |
| Panel padding | Space inside panels | 16 px small, 24 px large | | OPEN |
| Screen regions | Where HUD groups live | Top left: status. Bottom: hotbar. Top right: notifications | | OPEN |
| Anchoring | How elements stay put on other aspect ratios | Anchor to the nearest corner; never stretch text | | OPEN |
| Scaling | How UI grows with resolution and the scale setting | Scale with screen height; snap to whole pixels | | OPEN |
| Density | How full a screen may get | At most 7 groups per screen | | OPEN |

## 6. Type

| Item | What to write | Example | Your value | Status |
| --- | --- | --- | --- | --- |
| Font files | Heading, body, numbers | Heading `<Font A>`, body `<Font B>`, numbers `<Font B, tabular>` | | OPEN |
| Size scale | The only sizes allowed, at the reference resolution | 20 / 24 / 28 / 36 / 48 px | | OPEN |
| Minimum body size | Smallest normal text | 24 px at 1080p | | OPEN |
| Subtitle size | Default and range | 46 px at 1080p, adjustable (section 15) | | OPEN |
| Weights | Allowed weights and their uses | Regular for body, Bold for labels; no Light | | OPEN |
| Line length | Most characters per line | 60 for body, 38 for subtitles | | OPEN |
| Case | Which text uses capitals | Sentence case everywhere; capitals only for tiny labels | | OPEN |
| Numbers | Formatting | Thousands separator, units after a space | | OPEN |
| Room for translation | Extra width text may need | Layouts allow 30% longer text | | OPEN |

## 7. UI color and contrast

UI colors draw from the world palette in `docs/ART_BIBLE.md`. Exact values live in the UI tokens file.

| Item | What to write | Example | Your value | Status |
| --- | --- | --- | --- | --- |
| UI palette | 4 to 8 named colors | `slate #1F2630`, `bone #E6E1D6`, `accent #D9822B` | | OPEN |
| Signal colors | Colors with gameplay meaning (the meanings come from `docs/DESIGN.md`) | Danger, warning, success, rarity tiers | | OPEN |
| Text contrast | Minimum ratio | 4.5:1 normal text, 3:1 large text | | OPEN |
| Color plus shape | Rule for color blind players | Every color signal also has an icon, shape, or label | | OPEN |
| Backgrounds behind text | When text sits over the 3D world | Always on a panel or a 50% dark band | | OPEN |

Common guidance is at least 4.5:1 contrast for normal text and 3:1 for large text ([Unity accessibility basics](https://unity.com/blog/video-game-accessibility-basics)).

## 8. Components

The only building blocks screens may use. Each one exists once as a reusable widget (a Unity prefab, an Unreal Widget Blueprint, a Godot scene, or a template or style) and is reused everywhere.

| Component | Look (short) | Sizes | File or reusable widget | Status |
| --- | --- | --- | --- | --- |
| Button (primary, secondary) | | | | OPEN |
| Panel or window | | | | OPEN |
| List row | | | | OPEN |
| Tab | | | | OPEN |
| Item slot | | | | OPEN |
| Tooltip | | | | OPEN |
| Progress bar | | | | OPEN |
| Slider, toggle, dropdown | | | | OPEN |
| Notification | | | | OPEN |
| Dialog or confirm box | | | | OPEN |
| Context menu | | | | OPEN |

Add rows for the game's own components.

## 9. States and feedback

Every interactive component shows every state that applies to it.

| State | How it looks | Sound | Status |
| --- | --- | --- | --- |
| Normal | | None | OPEN |
| Hover | | | OPEN |
| Pressed | | | OPEN |
| Focused (keyboard or gamepad) | | None | OPEN |
| Selected | | None | OPEN |
| Disabled (with the reason in a tooltip) | | | OPEN |
| Error or not allowed | | | OPEN |

| Item | Example | Your value | Status |
| --- | --- | --- | --- |
| Response time | Visible reaction within 1 frame of input | | OPEN |
| Confirm before | Deleting saves, dropping rare items, quitting without saving | | OPEN |
| Undo instead of confirm | Moving items, changing settings | | OPEN |

## 10. Motion and UI sound

| Item | What to write | Example | Your value | Status |
| --- | --- | --- | --- | --- |
| Durations | Allowed animation lengths | 0.1 s hover, 0.2 s open and close | | OPEN |
| Easing | Allowed curves | Ease out only | | OPEN |
| What may move | Elements allowed to animate | Panels open and close, notifications slide in | | OPEN |
| Banned motion | Never allowed | Bounce, overshoot, spinning, looping idle animation | | OPEN |
| UI sounds | Which actions make sound | Open, close, confirm, error; not hover | | OPEN |
| Sound style | What UI sounds are made of | Soft clicks and short tones | | OPEN |

## 11. Icons

| Item | What to write | Example | Your value | Status |
| --- | --- | --- | --- | --- |
| Icon source | One set or one style | All icons drawn to one style; no stock packs mixed | | OPEN |
| Grid and sizes | Base grid and allowed sizes | 64 px grid; 32 / 48 / 64 px | | OPEN |
| Style | Line, filled, or painted | Single color silhouettes | | OPEN |
| Silhouette test | Must read at the smallest size | Recognizable at 32 px in grayscale | | OPEN |
| Item icons | Rendered from models or drawn | Rendered from the 3D model, same light and angle | | OPEN |
| Banned | Never allowed | Emoji, mixed line weights, text inside icons | | OPEN |

## 12. Input and navigation

| Item | What to write | Example | Your value | Status |
| --- | --- | --- | --- | --- |
| Input parity | What must work on every input | Every screen fully usable on gamepad | | OPEN |
| Focus order | How focus moves | Left to right, top to bottom; first item focused on open | | OPEN |
| Back or cancel | Always the same key | Esc or B closes the top panel | | OPEN |
| Shortcuts | Where keys are shown | In tooltips and on buttons | | OPEN |
| Button prompts | Match the active device | Prompts swap when the input device changes | | OPEN |
| Hold or toggle | Player choice | Every hold can be set to toggle | | OPEN |

## 13. HUD rules

| Item | What to write | Example | Your value | Status |
| --- | --- | --- | --- | --- |
| Always visible | The short list | Nothing; everything fades when not needed | | OPEN |
| Contextual | What appears when, and for how long | Health shows when it changes, fades after 3 s | | OPEN |
| Most on screen | Element count during normal play | 4 | | OPEN |
| Priority | What wins when space is tight | Danger, then objective, then notifications | | OPEN |
| Hide HUD option | For screenshots and immersion | One key hides the whole HUD | | OPEN |
| Placement | Exact spots, using the regions from section 5 | Status top left, hotbar bottom center | | OPEN |

## 14. UI text style

Labels, tooltips, and system messages are in-game text, so the words are {{OWNER}}'s (game add-on rule 7). Until {{OWNER}} gives them, each is a `TODO-TEXT` placeholder. This section holds the style rules for {{OWNER}}'s words and the limits the layout must fit. Story and dialogue style live in `docs/LORE_BIBLE.md`.

| Item | What to write | Example | Your value | Status |
| --- | --- | --- | --- | --- |
| Button labels | Word style | A verb that names the action, not "OK" | | OPEN |
| Tooltip length | Most text | 2 lines, 60 characters each | | OPEN |
| Tone | Voice of system text | Plain and short; words from the world where they fit | | OPEN |
| Units | How they're shown | Metric, with a space before the unit | | OPEN |
| Errors | How to word them | Say what happened and what to do | | OPEN |
| Length limits | Per component | Button 14 characters, tab 12 characters | | OPEN |

## 15. UI accessibility

Which accessibility features ship is decided in `docs/DESIGN.md`. These are the UI rules for them.

- [ ] Text size can be raised, and the layout survives it
- [ ] Subtitles meet the size and line length set in section 6, always on a background
- [ ] Color is never the only signal (section 7)
- [ ] Text meets the contrast minimums (section 7)
- [ ] Every hold can be a toggle (section 12)
- [ ] Screen shake and flashing can be turned off
- [ ] Every screen works with keyboard only and with gamepad only

Common subtitle guidance: no smaller than 46 px at 1080p ([Game Accessibility Guidelines](https://gameaccessibilityguidelines.com/?p=3272)) and no more than 38 characters per line ([IGDA GA-SIG Top Ten](https://igda-gasig.org/?p=42)).

## 16. Screen template

One copy per screen listed in `docs/DESIGN.md`, added when the screen is built.

### Screen: name

- **Purpose:** one line
- **Opened from, closes to:**
- **Layout sketch:**

  ```text
  +--------------------------------+
  | [title]                [close] |
  | [tabs]                         |
  | [list]        | [detail]       |
  |               | [actions]      |
  +--------------------------------+
  ```

- **Components used (section 8):**
- **Info shown, by priority:**
- **Gamepad focus start and order:**
- **Reference image:** `ui/refs/...`
- **Approved screenshot:** `ui/golden/...`
- **Status:** OPEN

## 17. Hard rules

| # | Rule | Type | Checked by | Status |
| --- | --- | --- | --- | --- |
| UR1 | Every UI color, size, spacing, and duration comes from the UI tokens file; none are typed into code | Always | UI lint | OPEN |
| UR2 | Screens are built only from section 8 components | Always | UI lint and reviewer | OPEN |
| UR3 | Only fonts and sizes from section 6 | Always | UI lint | OPEN |
| UR4 | Gaps only from the spacing scale (section 5) | Always | UI lint | OPEN |
| UR5 | Every interactive component has all its states (section 9) | Always | UI test screen and reviewer | OPEN |
| UR6 | After any UI change, screenshot the UI test screen and the changed screens at every test resolution and compare them to the approved shots | Always | Workflow step | OPEN |
| UR7 | Never replace an approved screenshot; only {{OWNER}} approves new ones | Never | Git pre-commit check: `ui/golden` is on the golden folder list in the art bible's Part D | OPEN |
| UR8 | No placeholder text shown to the player at release. During development, `TODO-TEXT` placeholders are expected, and only {{OWNER}}'s words replace them | Never, at release | UI lint (text scan of release builds) | OPEN |
| UR9 | Ask before changing anything marked LOCKED | Ask first | Reviewer | OPEN |

Add rows for the project's own rules. The UI lint is a script the project writes. If the engine saves UI assets as binary (Unreal's Widget Blueprints, for example), those checks run inside the engine.

The project can put its LOCKED rules in a short rules file, `docs/UI_RULES.md`. Agents don't load it on their own, so add this line to "Project rules" in `AGENTS.md`:

> - **UI rules:** before touching UI files (`<UI root>`), read `docs/UI_RULES.md`.

An example `docs/UI_RULES.md`:

```markdown
# UI rules (from docs/UI_GUIDE.md, section 17)

- UR1: every UI color, size, spacing, and duration comes from <UI root>/UITokens.
- UR8: TODO-TEXT placeholders are fine during development; never replace one with made-up text.
- UR9: ask before changing anything marked LOCKED in docs/UI_GUIDE.md.
```

## 18. UI review checklist

Run on screenshots at every test resolution (section 1).

Automatic checks first:

- [ ] UI lint: 0 errors
- [ ] The UI test screen shows every component in every state
- [ ] No text clipped or overflowing at the largest text size and the longest language

Visual checks:

| Check | Question | Pass or fail | Notes |
| --- | --- | --- | --- |
| Pillars | Does it show U1 to U4? | | |
| Default look | Does anything match X1 to X10? | | |
| Hierarchy | Is the most important thing on screen clear at a glance? | | |
| Alignment | Does everything sit on the grid and the spacing scale? | | |
| Readability | Is all text readable at 720p and at the viewing distance? | | |
| Consistency | Does it match the other screens and the components? | | |
| World fit | Does it look like it belongs to this game's world? | | |
| Input | Can it be fully used with mouse, keyboard only, and gamepad? | | |
