# Asset list

The art assets this project needs, grouped by where they show up: a room, a building, an item category. Each group's rows are in its own file in `assets/`, listed under "Contents" below. Sessions read rows with the helper, `.agents/kit/tools/art-list.ps1`, never whole files.

The owner directs this list and can add, cut, reorder or change rows at any time. The agent only suggests rows: a row becomes "to make" only with the owner's OK. `/art` makes only rows with the status "to make", plus what the owner asks for on the spot. The list grows sub-step by sub-step.

## Columns

| Column | What goes in it |
| --- | --- |
| Name | What the asset is, in plain words and the project's naming rules, such as `kitchen table` or `cereal box`. Never an invented brand or product name. Each name is used once in the whole list |
| Kind | The section of `docs/art/RECIPE.md` that makes it, such as `prop model`, `decal` or `sound effect` |
| Reference | What it should look like: an image path, a link, a short description, or `owner's photo` |
| Replaces | The path of the placeholder asset it replaces, or `-` |
| Sub-step | The roadmap sub-step it belongs to, or `-` for one made on the spot. An asset used in several places is listed once, under the first, with the others in Notes |
| Status | One of the statuses below |
| Tries | How many times the owner has sent it back. Starts at 0 |
| Kept | The date the owner kept it, or `-` |
| Overrides | One-off changes from the recipe or the art bible for this asset, such as a bigger budget, or `-` |
| Notes | The owner's review calls, placeholder labels, the checks a sketch skipped, and other places it's used |

There's no budget column: the kind sets the budget, and a one-off change is an override. Tools and licenses live in `CREDITS.md`, not here.

## Statuses

| Status | Meaning |
| --- | --- |
| suggested | The agent suggested it. Nothing is made until the owner approves it |
| to make | Approved. `/art` makes it |
| waiting for review | Made, and not yet kept or sent back. Set as soon as it's made, so a session that gets cut off can be picked up |
| kept | The owner kept it |
| sketch | Kept as a placeholder, made without a recipe section. Becomes kept when the owner says so, or goes back to "to make" |
| on hold | Set aside, but still needed. Not the parking lot (`docs/AFTER_V1.md`) |
| cut | The project no longer needs it |

A remake (after a style change, a failed gate check, or redoing a sketch) sets a kept or sketch row back to "to make" with a note saying why, sets Tries back to 0, and keeps the same name and path so placed copies keep working.

## Contents

One line per group. Rows is the group file's row count.

| Group | File | Rows |
| --- | --- | --- |
