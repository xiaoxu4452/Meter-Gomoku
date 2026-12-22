# Meter Gomoku — Website

Desktop activation · QQ 2166131315 · Groups 1078273227 and 669067795. Send your device ID privately to the author for an offline activation code.

Static site and usage guide for Meter Gomoku, a Gomoku AI trainer for Windows. It covers the main
window, analysis tools and engine settings, plus a full walkthrough from starting a game to the
three-state pause key. Chinese version: [README.md](README.md).

The current desktop release is **4.58**: hovering a coordinate in the analysed route previews the whole
predicted line on the board (translucent numbered stones, gone as soon as the pointer leaves); the web
renju forbidden-move check is now a direct port of Wenzhe Lu's ForbiddenPointFinder reference (fixing the
false double-threes); the web calculator reports v20261214a.

> The Rapfi sources and desktop releases live in the **main repository**
> <https://github.com/xiaoxu4452/Meter-Gomoku-AI-trainer-Line-Version>; this repository only hosts the
> website / documentation and the web calculator. Repository map, links and version pairing:
> [main-repo/README.md](main-repo/README.md).

```
index.html            main page (single file, ZH/EN toggle, light/dark theme)
ui-4.52.html          4.52 desktop interface + detailed review guide (layout / controls / chart / history / report / shortcuts / FAQ)
preview/app-*.html    frozen interface pages: main, review analysis and settings, ZH|EN x light|dark
preview/calc-4.52.css the 4.52 stylesheet those pages were frozen against (older pages keep app.css)
preview/app.css       the app's own stylesheet (older pages)
preview/assets/*.png  board and static bitmaps used by the interface
assets/calc.png       site icon / favicon
assets/calc-og.png    1200×630 social preview image
```

The frozen pages are the real interface code rendered once in a browser without a host, then exported
as static HTML: every script is gone and the canvases are baked into inline bitmaps, so they are
read-only and run nothing. There is one file per language and theme, and the site swaps the iframe
`src` when either changes.


- Download the desktop version: <https://github.com/xiaoxu4452/Meter-Gomoku/releases>

## Publishing a release: the download link never changes

On load the page resolves the download target itself, so a new release needs no page edit:

1. **three sources, tried in order** — `api.github.com` (`releases?per_page=10`), then the same endpoint
   through `gh-proxy.com` (CORS-readable, and its rate-limit bucket is not this visitor's IP), then
   `ungh.cc` (a key-less mirror whose list is cached and can still describe the previous release);
2. **newest tag by time** — sorted by `published_at` here (not GitHub's `/latest`, which follows
   `created_at`); drafts never count, and a prerelease only counts when no stable release exists;
3. **version from the tag** — the tag wins; only when it is not numeric does the version in the
   release title take over (older releases were tagged `4.50` while titled 4.51);
4. **the file that release published** — ranked, not filtered: installer `.exe`, then any `.exe`,
   then an archive (`.7z/.zip/.rar/.tar.gz/…`), then anything else with a download URL. Signature and
   hash side files (`.sig/.sha256/.txt`) are never mistaken for the build.

So **the file name and type are free**: `MeterGomoku-Setup-4.53.exe` or `meter-gomoku-4.523.7z` are
both followed, and the button shows the matching `v4.52.7` / `38.9 MB` (size from the real file). The
lookup repeats after ten minutes, when the tab is brought back to the front, and every fifteen minutes.

**A known version is never downgraded**: a mirror can lag behind a fresh publish, so a candidate older
than the remembered one (compared by `published_at`) is discarded instead of overwriting the label.

Five fallback layers:

| Layer | Source | Fails when |
|---|---|---|
| 1 | `api.github.com` | blocked or rate-limited (403) |
| 2 | `gh-proxy.com` + the same endpoint | the mirror is rate-limited too (shared quota) |
| 3 | `ungh.cc` | its data lags, or it is unreachable |
| 4 | `localStorage` (7 days, applied before any request) | first visit / another device / after 7 days |
| 5 | the version-free href in the markup | only when the asset is not the constant name |

Layer 5,
`https://github.com/xiaoxu4452/Meter-Gomoku/releases/latest/download/MeterGomoku-Setup.exe`, always
points at the **true** newest release: so even when layers 1-3 all fail and the label still shows the
previous version, the click downloads the current installer. It needs the asset to be called
`MeterGomoku-Setup.exe`; with another name the page rebinds the link to the real file once it resolves
it. A 404 needs all three sources down, no cache, and a non-constant name at once — for that case the
note under the buttons links to the release page, which always works.

`tools/publish-release.ps1` publishes under the constant name and verifies the result:

```powershell
# publish
.\tools\publish-release.ps1 -Installer "C:\...\MeterGomoku-Setup-4.53.exe" -Tag 4.53
# check what the site serves right now (stable URL status + newest tag / size)
.\tools\publish-release.ps1 -Check
```

## Two online calculators

| Entry | What it is | URL |
|---|---|---|
| `/calc/` | **Meter Web** — this project's own web calculator: the desktop dashboard and win-rate bar, balance points, per-colour AI, 15 board palettes, stone style and think time | <https://xiaoxu4452.github.io/Meter-Gomoku/calc/> |
| External | **Rapfi official calculator** (gomocalc, maintained by the Rapfi author) | <https://www.gomocalc.com/#/> |

`/calc/` is plain static HTML + CSS + JS: `worker.js` loads the Rapfi WebAssembly build with
`importScripts` and speaks the engine protocol directly; `sw.js` injects COOP/COEP (so the pthread
build can use several threads) and caches the 41 MB engine package in Cache Storage; when the site
itself is unreachable the files are pulled through public GitHub mirrors instead. It is calculation
only — no play, review, vision or Link.

```
calc/index.html   UI (board above the dashboard in portrait, two columns in landscape)
calc/guide.html   the full manual (bilingual, covers the game database, annotation shortcuts and official balance search)
calc/app.js       board drawing, search scheduling, settings, ZH/EN switching
calc/worker.js    engine bridge + asset preloading progress
calc/sw.js        COOP/COEP injection, shell and engine caches, mirror fallback
calc/engine/      Rapfi WASM and NNUE weights (~41 MB)
calc/serve.py     local preview with COOP/COEP headers
calc/manifest.json, theme.js, icon-*.png
                  installable as a standalone app (PWA shell, theme colour, icons)
```



