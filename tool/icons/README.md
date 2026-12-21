# Icons

The app's icons (`assets/icons/*.svg`) are drawn by `build.js`, in the "spilled ink" style: heavy solid shapes that
drip, splatter dots, and a rough paint splash behind them.

```
cd tool/icons
npm install
node build.js
```

That rewrites every file in `assets/icons/`. Each SVG has at most two paths on a 24 x 24 grid:

- the splash, filled `#FF00FF`. `AppGlyphIcon` swaps this placeholder for the splash colour (see
  `AppGlyphIcon.splashFor`). Simple marks such as chevrons, the tick and the plus have no splash.
- the ink, filled `currentColor`.

## Adding or changing an icon

1. Describe it in `build.js` with `I(name, splash, ops, splatter)`:
   - `splash`: `[cx, cy, radius, seed]`, or `null` for a simple mark.
   - `ops`: steps applied in order. `['+', ...shapes]` adds solid shapes, `['-', ...shapes]` cuts them out.
     Shapes come from the helpers at the top of the file (`cap`, `rr`, `arcS`, `drip`, ...).
   - `splatter`: arguments of `splatter()` for a few stray dots, optional.
2. Keep the body between about y 2.5 and y 19.5 so the drips have room, and give it two or three drips of different
   lengths. The script warns when ink leaves the 24 box (the app clips there).
3. Run `node build.js`, then add the name to `AppGlyph` and give it a role in `AppIcons`.

`lib/ui/motion/ink_check.dart` redraws `checkCircle` by hand for its animation; if that icon changes, update it too.
