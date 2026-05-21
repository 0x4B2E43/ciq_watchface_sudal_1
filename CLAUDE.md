# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

`sudal_1` is a Garmin Connect IQ **watch face** written in Monkey C. Its signature feature is a custom **Dot Matrix rendering engine** that draws time, data fields, and icons as retro high-contrast pixel grids. Target devices: `fr970`, `venux1`, `vivoactive6` (see `manifest.xml`, `minApiLevel 5.2.0`).

The README (`README.md`) is the authoritative, detailed architecture doc and is written in Traditional Chinese — read it for deep dives on data flow, night mode, and dynamic spacing.

## Build, run, and font tooling

This is a VS Code Monkey C extension project. The SDK and developer key are wired up in `.vscode/settings.json`; `.vscode/launch.json` defines run configs per device. Prefer "Run/Debug" from VS Code when possible.

Command-line equivalents (SDK bin is in `.vscode/settings.json`; add it to `$PATH` or use full paths):

```bash
# Build a .prg for one device
monkeyc -f monkey.jungle -d fr970 -o bin/sudal_1.prg -y developer_key

# Run in the simulator (start the simulator first via `connectiq`)
monkeydo bin/sudal_1.prg fr970

# Build a distributable .iq for the store (all devices)
monkeyc -f monkey.jungle -e -o bin/sudal_1.iq -y developer_key
```

There is no automated test suite. `test` is an empty file; the `/test` and `/refactor` git history are work-in-progress commits.

**Bitmap fonts are generated, not hand-edited.** The dot-matrix glyphs in `resources/fonts/*.fnt` + `*.png` are produced from `resources/json/patterns.json` by Python scripts (require `Pillow`):

```bash
python3 json2fnt.py    # regenerates all dot-matrix fonts (digits, icons, letters) from patterns.json
python3 gen_az_fnt.py  # regenerates the Orbitron A-Z/0-9 font (Orbitron_az.fnt) from the letter PNGs
```

After editing `patterns.json` (e.g. adding an icon), rerun `json2fnt.py` so the `.fnt`/`.png` resources match. Font sizes (dotSize/spacing per variant) live in `json2fnt.py`'s `main()`.

## Architecture

The code is split into a reusable **barrel** and the **app**. `monkey.jungle` declares `barrelPath = core`, so everything under `core/` is namespaced `module Core` and is meant to be portable to other watch faces; everything under `source/` is this app's concrete implementation.

```
core/    →  module Core: managers, components, interfaces, Constants (reusable engine-agnostic logic)
source/  →  app entry, view, layout, and the dot_matrix rendering style
```

### Render path (the key flow to understand)

1. `source/sudal_1App.mc` boots, calling `Core.SettingsManager.getInstance().loadSettings()`.
2. `source/views/sudal_1View.mc` `onUpdate` → calls `DataManager.update()` (refresh sensor data), then draws the layout.
3. `source/drawables/MainLayoutDrawable.mc` instantiates the renderer + UI components once and **injects** `Renderer`, `SettingsManager`, and `DataManager` into them (dependency injection). It computes layout coordinates and calls each element's `draw()`.
4. Reusable components (`core/source/components/`: `TimeElement`, `ProgressBarElement`) ask `SettingsManager` what to show (respecting day/night), pull values from `DataManager`, and issue draw calls against the **`BaseRenderer`** interface — they never touch the dot-matrix engine directly.
5. `source/styles/dot_matrix/ThemeRenderer.mc` implements `BaseRenderer` and translates abstract draw calls into `DotMatrix.mc` operations. `DotMatrix` reads the 0/1 matrices from `patterns.json`, caches rendered symbols in `BufferedBitmap`s, and blits them. Note: the four top **data fields** are rendered directly inside `ThemeRenderer.drawTopDataFields()` (not via a component); their values are formatted by `DataManager.getFormattedValue()`.

The `BaseRenderer` interface (`core/source/interfaces/`) is the seam that decouples components from the dot-matrix style — a different visual style could be added under `source/styles/` without touching `core/`.

### Two concepts worth knowing before editing

- **Settings / Night Mode** (`core/source/managers/SettingsManager.mc`): handles `Properties`, premium-vs-free gating, and night mode. Free = global day/night switch; Premium = per-field `*_Night` overrides (e.g. `Data1` vs `Data1_Night`). Properties are defined in `resources/settings/properties.xml` and the on-device menu in `source/menus/OnDeviceSettingsMenu.mc`. Keep `DEFAULT_*` constants in `SettingsManager` in sync with `properties.xml` defaults.
- **Data-field spacing** (`ThemeRenderer.drawTopDataFields()`): data fields use a fixed `iconGap` between icon and value. (The old `DotMatrix.mc` pixel-bounds padding engine and the `getIconRightPadding`/`getTextLeftPadding` helpers were removed in the health-check cleanup — `DotMatrix.mc` no longer exists; `ThemeRenderer` now holds the foreground color directly in `_color`.)

### Adding a data field / icon

1. Add the 0/1 matrix to `patterns.json` `icons`, then rerun `json2fnt.py`.
2. Define the data-type ID in `core/source/managers/DataManager.mc`: add the fetch logic and a branch in `getFormattedValue()`.
3. The field renders automatically via `ThemeRenderer.drawTopDataFields()` for the configured positions (0=TL, 1=MidL, 2=TR, 3=MidR).

## Project conventions (from `.agent/` rules — these are enforced)

- **Memory is the hard constraint.** Garmin watch faces have very little RAM. Never call `new` (no allocations, no string concatenation creating temporaries) inside `onUpdate`/`onPartialUpdate`/`onDraw`. Pre-allocate member variables and mutate them. Heavy `BufferedBitmap` caching already pushes memory limits on older devices — overflow or out-of-bounds drawing makes the watch fall back to the system default face.
- **Keep logic out of draw calls.** `onUpdate` should only draw; fetch/format data in managers beforehand.
- **All code comments must be in English**, even though the README/user-facing docs are Traditional Chinese. Document public functions' params and returns.
- Avoid global variables; use `static` / singleton managers (as `SettingsManager` and `DataManager` already do).
- Always handle `null` (e.g. off-wrist sensor reads).

`bin/`, `gen/`, `mir/`, `internal-mir/` are build artifacts (gitignored where applicable) — don't edit them.

## Design System

Always read `DESIGN.md` before any visual/UI change. It defines: the aesthetic (retro-functional dot-matrix), the governing rule (**dot-matrix renders DATA, never decoration**), the font split (data = dot-matrix fonts, text labels = Orbitron `FontAZ`), the layered color system (single high-contrast white main + per-field electric-Morandi icon accents over pure-black AMOLED), circle-first layout (two round devices + one rectangular `venux1`), and always-on / burn-in / memory constraints. Technical values in DESIGN.md are kept in sync with `core/source/Constants.mc` and `source/styles/dot_matrix/`. Do not deviate without explicit user approval; when reviewing or adding UI, flag anything that contradicts DESIGN.md.
