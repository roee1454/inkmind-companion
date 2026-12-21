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
2. Keep the body between about y 2.5 and y 19.5 so the drips have room, and give it one or two drips of different
   lengths, well apart. The script warns when ink leaves the 24 box (the app clips there).
3. Run `node build.js`, then add the name to `AppGlyph` and give it a role in `AppIcons`.

## Drips

`drip(x, y, len, w)` only says where a drip is: it leaves the shape near (x, y), a little inside it, and its tip is
`len` lower. The script fits the outline to the shape itself. It draws the drip 1.45 times as wide as written, and on
each side rolls a ball up the drip until it touches the shape: the ink leaves the shape along that ball, so it flows
out of a level edge, a slope, a round end or a point in one soft curve. A long drip narrows into a neck and ends in a
round drop; a short one is a round tongue. `drip(x, y, len, w, true)` is a plain drip for carrying on a line of its
own width (the fingerprint): exactly `w` wide and without fillets.

Look at the result large before keeping it (open the SVG in a browser at 400 px). A drip on a point or on a thin
tooth reads best when it sits on the middle of that point; two drips closer than about three widths run together.

The app draws the same drip itself where ink moves: `lib/ui/motion/ink_spill.dart` (the logo, the loading screen,
the loading states), with the same numbers as `shapes.js`.

`lib/ui/motion/ink_check.dart` redraws `checkCircle` by hand for its animation; if that icon changes, update it too.
