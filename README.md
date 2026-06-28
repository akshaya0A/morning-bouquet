# morning-bouquet

A tiny macOS ritual: the first time you open your laptop each day, a bouquet of
flowers blooms on a black full screen, holds for a few seconds, then fades away —
a small, unearned moment of beauty before the workday starts.

A different bouquet is drawn every day (seeded by the date), so it never repeats.

## How it works

The whole thing is two files: an HTML animation and a small Swift app that shows it.

1. At login, a `LaunchAgent` starts `MorningBouquet.swift` in `--watch` mode — a
   tiny background app that just waits and listens.
2. It listens for the moments you "open" the laptop: wake from sleep, screens
   waking, and unlock.
3. On the first such moment each day, it checks a marker file
   (`~/.morning-bouquet-lastshown`). If today hasn't been shown yet, it records
   today's date and continues; otherwise it does nothing.
4. It opens a borderless, black, full-screen window and loads `bouquet.html`.
5. `bouquet.html` seeds a random generator from today's date, then picks a color
   theme, an arrangement, and a mix of flower types and blooms them in with CSS —
   so the bouquet is different every day but always the same on a given day.
6. After a few seconds (or the instant you touch a key or the trackpad), the
   window fades out and the app goes back to waiting.

Because the trigger is keyed to the date, you see exactly one bouquet per day — on
the first open — and nothing on later opens.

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

## License

MIT — see [LICENSE](LICENSE). Use it, change it, share it.
