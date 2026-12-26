# Fonts

`assets/fonts/SecularOne.ttf` is Secular One with one glyph changed: the shekel sign (₪).

Secular One draws it in one line, like the letters "שח", and people did not read it as the sign on a price. The sign
now comes from Heebo Bold, scaled to the height of Secular One's Hebrew letters, where the strokes of the two fonts are
about as thick. Everything else in the font is as published.

Run this again after replacing either font file with a newer version:

```
pip install fonttools skia-pathops
python3 tool/fonts/regular_shekel.py
```

Both fonts are under the SIL Open Font License, which allows this; neither reserves its name.
