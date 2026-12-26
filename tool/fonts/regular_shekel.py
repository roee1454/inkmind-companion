"""Gives Secular One the regular shekel sign.

Secular One draws ₪ in one line, like the letters "שח", which people do not read as the sign on a price.
This puts Heebo's sign in its place, at the height of Secular One's own Hebrew letters, where the strokes are about as thick.
See README.md.
"""

from pathlib import Path

from fontTools.pens.boundsPen import BoundsPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont
from fontTools.ttLib.removeOverlaps import removeOverlaps
from fontTools.varLib.instancer import instantiateVariableFont

FONTS = Path(__file__).resolve().parents[2] / "assets" / "fonts"
SHEKEL = 0x20AA
HET = 0x05D7
HEEBO_WEIGHT = 700


def bounds(font, codepoint):
    glyphs = font.getGlyphSet()
    pen = BoundsPen(glyphs)
    glyphs[font.getBestCmap()[codepoint]].draw(pen)
    return pen.bounds


secular = TTFont(FONTS / "SecularOne.ttf", recalcTimestamp=False)
heebo = instantiateVariableFont(TTFont(FONTS / "Heebo.ttf"), {"wght": HEEBO_WEIGHT})
source = heebo.getBestCmap()[SHEKEL]
target = secular.getBestCmap()[SHEKEL]
removeOverlaps(heebo, [source])

scale = bounds(secular, HET)[3] / bounds(heebo, SHEKEL)[3]
pen = TTGlyphPen(None)
heebo.getGlyphSet()[source].draw(TransformPen(pen, (scale, 0, 0, scale, 0, 0)))

glyph = pen.glyph()
glyph.recalcBounds(secular["glyf"])
secular["glyf"][target] = glyph
secular["hmtx"][target] = (round(heebo["hmtx"][source][0] * scale), glyph.xMin)
secular.save(FONTS / "SecularOne.ttf")
