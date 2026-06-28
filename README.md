# morning-bouquet

A tiny macOS ritual: the first time you open your laptop each day, a bouquet of
flowers blooms on a black full screen, holds for a few seconds, then fades away —
a small, unearned moment of beauty before the workday starts.

A different bouquet is drawn every day (seeded by the date), so it never repeats.

## How it works

- `bouquet.html` — the animation and the daily generator. Each day picks a color
  theme, an arrangement, and a mix of flower types, then blooms them in with CSS.
- `MorningBouquet.swift` — a tiny native app. Default mode shows the bouquet once;
  `--watch` mode runs in the background, listens for wake/unlock, and shows the
  bouquet only on the first open of each day.
- A `LaunchAgent` keeps the watcher running across logins.

## Daily variety

- 7 color themes: sunset, pastel, jewel, spring, ocean, berry, all-white
- 6 flower types: daisy, aster, blossom, poppy, tulip, rose
- 4 arrangements: dome, wide spread, asymmetric spray, round posy
- baby's-breath filler on some days, plus varied counts, sizes, and greetings

## Install

```bash
# build + install the auto-fire (runs on login and first wake each day)
./install.command

# play today's bouquet on demand
./run.command

# remove the auto-fire (files are left untouched)
./uninstall.command
```

## Tuning

Everything visual lives in `bouquet.html`:

- add a theme → new entry in `PALETTES`
- add a flower type → new function in `TYPES`
- add an arrangement → new function, then add it to `ARR`
- edit the greetings → the `HELLOS` list
- change how long it holds → `HOLD_SECONDS` in `MorningBouquet.swift`

## Requirements

macOS with the Swift toolchain (`swiftc`). Built and tested on Apple Silicon.
