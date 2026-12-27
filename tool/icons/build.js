// Draws the app's icons (assets/icons/*.svg) in the "spilled ink" style: heavy solid shapes that drip, with a rough
// paint splash behind them.
//
// Each icon is described below as a few solid shapes, cut-outs and drips. This script merges them (paper.js boolean
// operations) into two plain paths per file:
//   the splash, filled #FF00FF (the placeholder AppGlyphIcon swaps for the splash colour), and
//   the ink, filled currentColor.
//
// Run from this folder:  npm install && node build.js
// Options: --out <dir> writes the SVGs somewhere else; --set <file.js> also writes all paths as `window.INK = {...}`
// for a preview page.
const fs = require('fs');
const path = require('path');
const paper = require('paper/dist/paper-core');
const { circ, pol, dripSize, dripPath, splat, splatter, gear, heart, sp, f } = require('./shapes.js');
paper.setup(new paper.Size(24, 24));
const arg = (name) => { const i = process.argv.indexOf(name); return i > 0 ? process.argv[i + 1] : null; };

// ---------- shape helpers (all return path data of filled shapes) ----------
// Ink running down from the shape drawn so far: it leaves the edge near (x, y) and ends `len` lower in a drop about
// `w` wide. Its real outline is worked out later (see hang), once the shape it hangs from is known. `plain` is for a
// drip that carries on a line of its own width: exactly `w` wide, with no fillets.
const drip = (x, y, len, w, plain = false) => ({ drip: [x, y, len, w, plain] });
// Line with round ends; w2 lets the far end be thinner, like a brush stroke running out of ink.
function cap(x1, y1, x2, y2, w1, w2 = w1) {
  const r1 = w1 / 2, r2 = w2 / 2, dx = x2 - x1, dy = y2 - y1, d = Math.hypot(dx, dy);
  if (d < 1e-6) return circ(x1, y1, r1);
  const th = Math.atan2(dy, dx), al = Math.acos(Math.max(-1, Math.min(1, (r1 - r2) / d)));
  const P = (x, y, r, a) => `${f(x + r * Math.cos(a))} ${f(y + r * Math.sin(a))}`;
  return `M${P(x1, y1, r1, th + al)}L${P(x2, y2, r2, th + al)}A${f(r2)} ${f(r2)} 0 0 0 ${P(x2, y2, r2, th - al)}L${P(x1, y1, r1, th - al)}A${f(r1)} ${f(r1)} 0 1 0 ${P(x1, y1, r1, th + al)}Z`;
}
// Several joined lines.
const line = (pts, w) => pts.slice(1).map((p, i) => cap(pts[i][0], pts[i][1], p[0], p[1], w));
// Rounded rectangle.
function rr(x, y, w, h, r) {
  r = Math.min(r, w / 2, h / 2);
  return `M${f(x + r)} ${f(y)}H${f(x + w - r)}A${r} ${r} 0 0 1 ${f(x + w)} ${f(y + r)}V${f(y + h - r)}A${r} ${r} 0 0 1 ${f(x + w - r)} ${f(y + h)}H${f(x + r)}A${r} ${r} 0 0 1 ${f(x)} ${f(y + h - r)}V${f(y + r)}A${r} ${r} 0 0 1 ${f(x + r)} ${f(y)}Z`;
}
// Thick arc, clockwise from a1 to a2 (degrees, 0 = right, 90 = down), round ends.
function arcS(cx, cy, r, a1, a2, w) {
  const ro = r + w / 2, ri = r - w / 2, big = a2 - a1 > 180 ? 1 : 0, h = f(w / 2);
  const o1 = pol(cx, cy, ro, a1), o2 = pol(cx, cy, ro, a2), i1 = pol(cx, cy, ri, a1), i2 = pol(cx, cy, ri, a2);
  return `M${o1.join(' ')}A${ro} ${ro} 0 ${big} 1 ${o2.join(' ')}A${h} ${h} 0 0 1 ${i2.join(' ')}A${ri} ${ri} 0 ${big} 0 ${i1.join(' ')}A${h} ${h} 0 0 1 ${o1.join(' ')}Z`;
}
// A shape turned around a point.
const rot = (d, deg, cx = 12, cy = 12) => (Array.isArray(d) ? d.map((x) => rot(x, deg, cx, cy)) : { d, rot: [deg, cx, cy] });
const rotPt = (x, y, deg, cx = 12, cy = 12) => {
  const a = (deg * Math.PI) / 180, dx = x - cx, dy = y - cy;
  return [cx + dx * Math.cos(a) - dy * Math.sin(a), cy + dx * Math.sin(a) + dy * Math.cos(a)];
};
// Falling drop with its point up.
const drop = (x, y, r) => `M${f(x)} ${f(y - r * 2.1)}C${f(x + r * 0.8)} ${f(y - r * 1.1)} ${f(x + r)} ${f(y - r * 0.55)} ${f(x + r)} ${f(y)}A${r} ${r} 0 0 1 ${f(x - r)} ${f(y)}C${f(x - r)} ${f(y - r * 0.55)} ${f(x - r * 0.8)} ${f(y - r * 1.1)} ${f(x)} ${f(y - r * 2.1)}Z`;
const star5 = (cx, cy, R, r, rot0 = -90) => Array.from({ length: 10 }, (_, i) => (i ? 'L' : 'M') + pol(cx, cy, i % 2 ? r : R, rot0 + i * 36).join(' ')).join('') + 'Z';
const person = (cx, cy, s = 1) => [circ(cx, cy - 4.6 * s, 3.5 * s), `M${f(cx - 7.8 * s)} ${f(cy + 7.8 * s)}Q${f(cx - 7.8 * s)} ${f(cy + 0.6 * s)} ${f(cx)} ${f(cy + 0.6 * s)}Q${f(cx + 7.8 * s)} ${f(cy + 0.6 * s)} ${f(cx + 7.8 * s)} ${f(cy + 7.8 * s)}Z`];
const checkCut = (cx, cy, s, w) => line([[cx - 3.6 * s, cy + 0.2 * s], [cx - 1 * s, cy + 2.8 * s], [cx + 3.8 * s, cy - 2.6 * s]], w);
const shekel = (cx, cy, s, w) => [
  ...line([[cx - 2.9 * s, cy + 2.6 * s], [cx - 2.9 * s, cy - 2.6 * s], [cx + 0.2 * s, cy - 2.6 * s], [cx + 0.9 * s, cy - 1.9 * s], [cx + 0.9 * s, cy + 0.7 * s]], w),
  ...line([[cx + 2.9 * s, cy - 2.6 * s], [cx + 2.9 * s, cy + 2.6 * s], [cx - 0.2 * s, cy + 2.6 * s], [cx - 0.9 * s, cy + 1.9 * s], [cx - 0.9 * s, cy - 0.7 * s]], w),
];
const arrowDown = (x, y1, y2, w, hw) => [cap(x, y1, x, y2, w), cap(x - hw, y2 - hw, x, y2, w), cap(x + hw, y2 - hw, x, y2, w)];
const arrowUp = (x, y1, y2, w, hw) => [cap(x, y1, x, y2, w), cap(x - hw, y1 + hw, x, y1, w), cap(x + hw, y1 + hw, x, y1, w)];

// ---------- the icons ----------
const ICONS = {};
// splash: [cx, cy, R, seed] or null. ops: ['+' | '-', shapes...] applied in order. spl: splatter() arguments.
const I = (name, splash, ops, spl) => { ICONS[name] = { splash, ops, spl }; };
const SHIELD = 'M12 2.2 L20.2 5 V10.4 C20.2 15 16.8 18 12 19.8 C7.2 18 3.8 15 3.8 10.4 V5Z';
const DISC = circ(12, 10.8, 8.5);
const PAGE = 'M7.6 2.6 H14 L19 7.6 V17.6 Q19 19.6 17 19.6 H7.6 Q5.6 19.6 5.6 17.6 V4.6 Q5.6 2.6 7.6 2.6Z';
const CAL = 'M5.2 4.6 H18.8 Q21.2 4.6 21.2 7 V17.2 Q21.2 19.6 18.8 19.6 H5.2 Q2.8 19.6 2.8 17.2 V7 Q2.8 4.6 5.2 4.6Z';
const calRings = [cap(7.6, 2.6, 7.6, 6, 1.9), cap(16.4, 2.6, 16.4, 6, 1.9)];
const calCuts = ['M2 8.6 H22 V9.5 H2Z', cap(7.6, 3, 7.6, 6, 3.7), cap(16.4, 3, 16.4, 6, 3.7)];

I('home', [14, 9.6, 8.6, 11], [
  ['+', 'M12 2.4 L21.8 11 H19.2 V19.6 H4.8 V11 H2.2Z', drip(7.4, 19.2, 4, 1.6), drip(16.6, 19.2, 2.4, 1.3)],
  ['-', 'M10 19.9 V15.2 A2 2 0 0 1 14 15.2 V19.9Z', circ(12, 9.6, 1.5)],
], [4, 20, 0.6, 3.2, 4, 7, 120, 250]);

I('chat', [10, 11.4, 8.6, 23], [
  ['+', 'M5.4 3 H18.6 Q21.8 3 21.8 6.2 V12 Q21.8 15.2 18.6 15.2 H11.2 L5.8 19.8 L6.6 15.2 H5.4 Q2.2 15.2 2.2 12 V6.2 Q2.2 3 5.4 3Z', drip(15.4, 14.8, 4.6, 1.6), drip(18.6, 14.8, 2.4, 1.2)],
  ['-', circ(7.6, 9.1, 1.3), circ(12, 9.1, 1.3), circ(16.4, 9.1, 1.3)],
], [20.6, 20.4, 0.4, 2.4, 3, 5]);

I('calendar', [13.6, 10.6, 8.8, 31], [
  ['+', CAL, drip(6.8, 19.2, 2.6, 1.3), drip(13.2, 19.2, 4.2, 1.7), drip(17.4, 19.2, 1.8, 1.1)],
  ['-', ...calCuts, circ(7.4, 12.8, 1.05), circ(12, 12.8, 1.05), circ(16.6, 12.8, 1.05), circ(7.4, 16.2, 1.05), circ(12, 16.2, 1.05)],
  ['+', ...calRings],
], [21.4, 22, 0.3, 1.6, 3, 9]);

I('closures', [13.4, 10.8, 8.7, 37], [
  ['+', CAL, drip(7.4, 19.2, 3.8, 1.5), drip(16.6, 19.2, 2.4, 1.2)],
  ['-', ...calCuts, cap(9, 11.6, 15, 17.2, 1.7), cap(15, 11.6, 9, 17.2, 1.7)],
  ['+', ...calRings],
], [3, 22, 0.3, 1.6, 3, 4]);

// claw hammer, tilted, ink running off the claw and off the striking face
I('projects', [12.4, 10.6, 8.4, 47], [
  ['+',
    rot('M10.4 3.2 H14.2 V9.2 H10.8 C8.6 9.1 6.4 10.2 4.6 13.2 C4.1 14 3.2 13.7 3.3 12.6 C3.8 6.8 6.4 3.4 10.4 3.2Z', 35), // head and claw
    rot([rr(13.4, 4.1, 3.6, 4.2, 0.4), rr(16.3, 2.4, 4.2, 7.6, 1.2)], 35), // neck and face
    rot('M10.8 8.8 H13.6 L14.2 20.4 Q14.3 22.2 12.2 22.2 Q10.1 22.2 10.2 20.4Z', 35), // handle
  ],
  ['-', rot(cap(9.4, 17.6, 15.2, 16.6, 1.1), 35)], // the grip's wrap
  ['+', drip(18.2, 13.6, 4.2, 1.5), drip(5.6, 11.2, 2.2, 1.2)],
], [3.8, 4.6, 0.5, 2.6, 4, 3, 150, 320]);

I('more', [12.4, 11, 8, 59], [
  ['+', circ(4.8, 9.6, 2.6), circ(12, 9.6, 2.6), circ(19.2, 9.6, 2.6), drip(4.8, 10.6, 6.6, 1.5), drip(12, 10.6, 10.4, 1.7), drip(19.2, 10.6, 4.4, 1.3)],
], [19.4, 19.6, 0.4, 2.4, 3, 13]);

I('moreVertical', null, [
  ['+', circ(12, 4.2, 2.3), circ(12, 10.6, 2.3), circ(12, 17, 2.3), drip(12, 18, 5.4, 1.4)],
]);

I('customers', [13.2, 9.8, 8.6, 71], [
  ['+', circ(16.6, 6.6, 2.9), 'M12.6 19.6 Q12.8 11.6 17 11.6 Q21.8 11.6 21.8 19.6Z'],
  ['-', circ(9, 7.4, 4.5), 'M1.4 20.4 Q1.4 11.6 9 11.6 Q16.6 11.6 16.6 20.4Z'],
  ['+', circ(9, 7.4, 3.4), 'M2.4 19.6 Q2.4 12.6 9 12.6 Q15.6 12.6 15.6 19.6Z', drip(5.6, 19.2, 3, 1.4), drip(12.4, 19.2, 4.2, 1.5), drip(19.4, 19.2, 2, 1.1)],
], [3.6, 22, 0.3, 1.4, 2, 21]);

I('user', [13.4, 9.8, 8.4, 73], [
  ['+', ...person(12, 11.8), drip(7.2, 19.2, 3, 1.4), drip(15.6, 19.2, 4.2, 1.6)],
], [3.6, 22, 0.3, 1.6, 3, 22]);

I('userBlock', [12, 10, 8.4, 75], [
  ['+', ...person(9.6, 11.8, 0.92), drip(5.6, 18.6, 3.4, 1.4)],
  ['-', circ(17.6, 15.4, 5)],
  ['+', circ(17.6, 15.4, 4.1)],
  ['-', circ(17.6, 15.4, 2.5)],
  ['+', cap(15.6, 13.4, 19.6, 17.4, 1.5), drip(17.6, 19, 3.6, 1.3)],
]);

I('team', [13.2, 10.6, 8.6, 79], [
  ['+', rr(4.6, 2.8, 14.8, 16.8, 2.4), drip(8.4, 19.2, 3.8, 1.5), drip(15.8, 19.2, 2.2, 1.2)],
  ['-', cap(10.2, 5.2, 13.8, 5.2, 1.3), circ(12, 10.4, 2.3), 'M7.8 17.4 Q7.8 13.6 12 13.6 Q16.2 13.6 16.2 17.4Z'],
], [20.4, 21.4, 0.3, 1.8, 3, 6]);

I('contacts', [12.6, 10.6, 8.6, 83], [
  ['+', rr(3.4, 2.8, 14.6, 16.8, 2.2), rr(19, 5.2, 2.2, 3.6, 0.9), rr(19, 10.2, 2.2, 3.6, 0.9), drip(7.2, 19.2, 2.6, 1.3), drip(14.2, 19.2, 4, 1.5)],
  ['-', cap(6.4, 2, 6.4, 20.4, 0.9), circ(12.2, 9, 2.2), 'M8.4 16 Q8.4 12.2 12.2 12.2 Q16 12.2 16 16Z'],
], [20.6, 21.2, 0.3, 1.6, 3, 8]);

I('payments', [13, 10.6, 8.6, 89], [
  ['+', rot(rr(2.4, 5.4, 19.2, 12.4, 2.4), -8), drip(8, 17.6, 4.2, 1.5), drip(15.6, 16.6, 3, 1.3)],
  ['-', rot('M1 8.2 H23 V10.3 H1Z', -8), rot(rr(5.2, 12.4, 3.8, 2.9, 0.7), -8), rot(cap(12.6, 13.9, 18.4, 13.9, 0.95), -8)],
], [20.4, 21, 0.3, 1.8, 3, 17]);

I('bell', [12.8, 10, 8.4, 97], [
  ['+', 'M12 1.6 A1.6 1.6 0 0 1 13.6 3.2 V3.7 C16.9 4.7 18 7.6 18 10.6 C18 13.6 18.8 15.2 20.4 16.4 V17.8 H3.6 V16.4 C5.2 15.2 6 13.6 6 10.6 C6 7.6 7.1 4.7 10.4 3.7 V3.2 A1.6 1.6 0 0 1 12 1.6Z', drip(6.6, 17.4, 2.6, 1.2), drip(17.2, 17.4, 3.8, 1.4)],
  ['-', 'M3 14.6 H21 V15.4 H3Z'],
  ['+', drop(12, 21.9, 1.75)],
]);

I('settings', [13, 10.4, 8.4, 109], [
  ['+', gear(12, 10.8, 9.2, 6.6, 8, 0.52), drip(12, 19.2, 3.8, 1.25), drip(9.5, 16.6, 3.4, 1)],
  ['-', circ(12, 10.8, 2.7)],
], [18.6, 21, 0.3, 2, 3, 29]);

// ----- strokes and marks (no splash) -----
I('check', null, [['+', cap(4.6, 11.6, 9.6, 16.6, 3.4), cap(9.6, 16.6, 19.8, 5.4, 3.4, 2.2), drip(9.4, 17.4, 4.6, 1.5)]]);
I('checkDouble', null, [
  ['+', cap(2.6, 12, 6.6, 16, 2.7), cap(6.6, 16, 14.4, 6.6, 2.7, 1.9)],
  ['-', cap(10.6, 14.6, 12.6, 16.6, 4.6), cap(12.6, 16.6, 21.2, 6.2, 4.6)],
  ['+', cap(11, 14.4, 12.6, 16, 2.7), cap(12.6, 16, 21.2, 6.2, 2.7, 1.9), drip(6.5, 16.8, 4.2, 1.3), drip(12.6, 16.8, 2.6, 1.1)],
]);
I('close', null, [['+', cap(5.6, 4.6, 18.4, 17.4, 3.4, 2.6), cap(18.4, 4.6, 5.6, 17.4, 3.4, 2.6), drip(5.8, 17.6, 3.6, 1.3), drip(18.2, 17.6, 2.2, 1.1)]]);
I('plus', null, [['+', cap(12, 3.4, 12, 18.2, 3.4), cap(4.6, 10.8, 19.4, 10.8, 3.4), drip(12, 19, 3.8, 1.5), drip(6.4, 11.8, 3, 1.2)]]);
I('chevronForward', null, [['+', cap(8.8, 4, 16, 11.2, 3.4), cap(16, 11.2, 8.8, 18.4, 3.4, 2.6), drip(8.8, 18.8, 3.4, 1.3)]]);
I('chevronBack', null, [['+', cap(15.2, 4, 8, 11.2, 3.4), cap(8, 11.2, 15.2, 18.4, 3.4, 2.6), drip(15.2, 18.8, 3.4, 1.3)]]);
I('chevronDown', null, [['+', cap(4.8, 7.4, 12, 14.6, 3.4), cap(19.2, 7.4, 12, 14.6, 3.4), drip(12, 15.4, 5.4, 1.5)]]);
I('chevronUp', null, [['+', cap(4.8, 14.2, 12, 7, 3.4), cap(19.2, 14.2, 12, 7, 3.4), drip(5, 15, 4, 1.3), drip(19, 15, 2.4, 1.1)]]);
I('filter', null, [['+', cap(3.8, 5.4, 20.2, 5.4, 3), cap(6.8, 11, 17.2, 11, 3), cap(10, 16.6, 14, 16.6, 3), drip(12, 17.4, 4.6, 1.4), drip(17.4, 6.2, 2.6, 1.1)]]);
I('sort', null, [['+', ...arrowUp(7.4, 3.8, 17.6, 2.7, 3.8), ...arrowDown(16.6, 3.8, 17.6, 2.7, 3.8), drip(7.4, 18.2, 3.8, 1.3), drip(16.6, 18.4, 2.4, 1.1)]]);
I('trendUp', null, [['+', ...line([[3, 16.4], [9, 10.4], [12.8, 14.2], [20.2, 6.2]], 2.9), cap(14.8, 5.4, 20.8, 5.4, 2.7), cap(20.8, 5.4, 20.8, 11.4, 2.7), drip(12.8, 15, 4.4, 1.4), drip(3.2, 17.2, 2.6, 1.1)]]);
I('trendDown', null, [['+', ...line([[3, 5.4], [9, 11.4], [12.8, 7.6], [20.2, 15.6]], 2.9), cap(14.8, 16.6, 20.8, 16.6, 2.7), cap(20.8, 16.6, 20.8, 10.6, 2.7), drip(20.6, 17.4, 4.4, 1.4), drip(9, 12.2, 3, 1.1)]]);
I('download', null, [['+', ...arrowDown(12, 2.8, 14.2, 3, 5.2), cap(4.8, 19, 19.2, 19, 3), drip(7.4, 19.8, 3, 1.2), drip(15.6, 19.8, 1.8, 1)]]);
I('share', null, [
  ['+', ...line([[5, 11.4], [5, 17.4], [6.6, 19], [17.4, 19], [19, 17.4], [19, 11.4]], 2.8), drip(8, 19.8, 3, 1.2)],
  ['-', cap(12, 6, 12, 14.4, 5)],
  ['+', ...arrowUp(12, 3, 14, 2.8, 4.2)],
]);
I('logout', null, [
  ['+', 'M11.8 3.2 H5.6 Q3 3.2 3 5.8 V16.6 Q3 19.2 5.6 19.2 H11.8 V16.4 H5.8 V6 H11.8Z', drip(5.4, 18.8, 4, 1.4)],
  ['+', cap(9.8, 11.2, 19.8, 11.2, 2.8), cap(16.2, 7.4, 20.2, 11.2, 2.8), cap(16.2, 15, 20.2, 11.2, 2.8)],
]);
I('refresh', null, [
  ['+', arcS(12, 10.8, 7, -25, 250, 2.9), 'M8.4 0.9 L14.4 2.5 L10.8 7.4Z', drip(10.4, 18, 4.4, 1.4)],
]);
I('link', null, [
  ['+', rot(rr(2.6, 7.6, 10.6, 6.6, 3.3), -45, 7.9, 10.9), rot(rr(10.8, 7.6, 10.6, 6.6, 3.3), -45, 16.1, 10.9)],
  ['-', rot(rr(5.2, 10.2, 5.4, 1.4, 0.7), -45, 7.9, 10.9), rot(rr(13.4, 10.2, 5.4, 1.4, 0.7), -45, 16.1, 10.9)],
  ['+', drip(5.6, 15.4, 4.4, 1.3), drip(14, 14.6, 3, 1.1)],
]);
I('paperclip', null, [
  ['+', rot(rr(7.4, 1.6, 9.2, 18, 4.6), 40, 12, 10.8)],
  ['-', rot(rr(9.5, 3.7, 5, 13.8, 2.5), 40, 12, 10.8)],
  ['+', rot(rr(10.9, 6, 2.2, 9, 1.1), 40, 12, 10.8), drip(7.4, 16.6, 4.6, 1.3)],
]);
I('fingerprint', null, [
  ['+', arcS(12, 11, 2.4, 180, 360, 1.9), cap(9.6, 11, 9.6, 15.6, 1.9), cap(14.4, 11, 14.4, 13.6, 1.9),
    arcS(12, 11, 5.6, 180, 360, 1.9), cap(6.4, 11, 6.4, 14, 1.9), cap(17.6, 11, 17.6, 16.4, 1.9),
    arcS(12, 11, 8.8, 200, 340, 1.9),
    drip(9.6, 15.4, 5, 1.9, true), drip(17.6, 16.2, 3.4, 1.9, true), drip(6.4, 13.8, 3, 1.9, true), drip(14.4, 13.4, 2.6, 1.9, true)],
]);

// ----- round signs -----
I('checkCircle', [13.4, 10, 8.6, 113], [['+', DISC, drip(8.6, 18.4, 4, 1.5), drip(14.6, 18.6, 2.6, 1.2)], ['-', ...checkCut(12, 10.8, 1, 2.3)]], [19.6, 21, 0.3, 1.8, 3, 31]);
I('alertCircle', [13.2, 10.2, 8.6, 127], [['+', DISC, drip(9.4, 18.6, 3, 1.3), drip(15, 18.4, 4.2, 1.5)], ['-', cap(12, 6, 12, 11.6, 2.4), circ(12, 15.2, 1.4)]], [4, 21.4, 0.3, 1.6, 3, 33]);
I('warning', [12.6, 11, 8.6, 353], [
  ['+', 'M10.7 3.9 Q12 1.7 13.3 3.9 L20.9 16.4 Q22.1 18.8 19.5 18.8 H4.5 Q1.9 18.8 3.1 16.4Z', drip(7.6, 18.4, 3.6, 1.4), drip(15.8, 18.4, 2.4, 1.2)],
  ['-', cap(12, 7.9, 12, 12.4, 2.3), circ(12, 15.6, 1.35)],
], [20.8, 22, 0.3, 1.5, 3, 93]);
I('info', [13.2, 10, 8.6, 131], [['+', DISC, drip(8.4, 18.2, 3.6, 1.4), drip(13.6, 18.8, 2.2, 1.1)], ['-', cap(12, 10.4, 12, 15.4, 2.4), circ(12, 6.4, 1.45)]], [19.8, 20.8, 0.3, 1.8, 3, 35]);
I('helpCircle', [13.2, 10.2, 8.6, 137], [
  ['+', DISC, drip(9, 18.4, 2.6, 1.2), drip(15.4, 18.2, 4.2, 1.5)],
  ['-', arcS(12, 8.2, 2.7, 170, 420, 2), cap(13.6, 10.4, 12, 12.6, 2), circ(12, 15.6, 1.35)],
], [4, 21.2, 0.3, 1.6, 3, 37]);
I('clock', [13.4, 10, 8.6, 139], [['+', DISC, drip(7.8, 17.8, 3.6, 1.4), drip(14.8, 18.6, 3, 1.3)], ['-', cap(12, 5.8, 12, 11, 2), cap(12, 11, 15.4, 13.2, 2)]], [20, 21, 0.3, 1.6, 3, 39]);
I('deposit', [13.2, 10.2, 8.6, 149], [['+', DISC, drip(8.8, 18.4, 4, 1.5), drip(15.2, 18.4, 2.4, 1.2)], ['-', ...shekel(12, 10.8, 1.32, 1.45)]], [20, 21.2, 0.3, 1.6, 3, 41]);

// ----- objects -----
I('trash', [13, 10.4, 8.5, 151], [
  ['+', rr(3.6, 4.4, 16.8, 2.8, 1.4), rr(8.8, 2, 6.4, 3.6, 1.4), 'M5.6 8.4 H18.4 L17.4 17.8 Q17.2 19.6 15.4 19.6 H8.6 Q6.8 19.6 6.6 17.8Z', drip(8.8, 19.2, 3.8, 1.5), drip(14.6, 19.2, 2.2, 1.2)],
  ['-', cap(10, 11, 10.2, 16.4, 1.4), cap(14, 11, 13.8, 16.4, 1.4)],
], [20.2, 21.4, 0.3, 1.6, 3, 43]);

I('edit', [12.6, 10.6, 8.4, 157], [
  ['+', rot(rr(9.5, 0.2, 5, 14.4, 1.5), 42, 12, 11), rot('M9.5 15.4 H14.5 L12 21.4Z', 42, 12, 11)],
  ['-', rot('M9 3.9 H15 V4.9 H9Z', 42, 12, 11), rot('M9 14.2 H15 V15 H9Z', 42, 12, 11)],
  ['+', drop(4.4, 22.4, 1.1)],
], [6.4, 20, 1.4, 3, 3, 45, 200, 380]);

I('search', [12.4, 10.2, 8.4, 163], [
  ['+', circ(10.2, 9.6, 7.2), cap(15.4, 14.8, 20.4, 19.8, 3.6, 3.2), drip(7.6, 15.6, 5.4, 1.5), drip(12, 16, 3, 1.2)],
  ['-', circ(10.2, 9.6, 3.9)],
], [3.6, 21.6, 0.3, 1.4, 2, 47]);

I('send', [12.4, 10.6, 8.4, 167], [
  ['+', 'M21.8 2.4 L2 9.6 L9.6 12.8 L13 20.8Z', drip(12.6, 19.2, 4, 1.3)],
  ['-', cap(9.9, 12.5, 16.4, 7.4, 1.1)],
], [5.4, 17.6, 0.4, 2.4, 3, 49, 150, 300]);

I('mic', [13, 10, 8.4, 173], [
  ['+', rr(8.5, 1.8, 7, 12, 3.5), arcS(12, 10, 6.5, 0, 180, 2), cap(12, 16.6, 12, 19.2, 2), cap(8.4, 19.6, 15.6, 19.6, 2), drip(9.4, 20.2, 3, 1.2), drip(14.2, 20.2, 1.8, 1)],
  ['-', cap(10.4, 6, 13.6, 6, 0.9), cap(10.4, 8.4, 13.6, 8.4, 0.9)],
]);

I('fileText', [13.2, 10.4, 8.5, 179], [
  ['+', PAGE, drip(8.6, 19.2, 4, 1.5), drip(15.4, 19.2, 2.4, 1.2)],
  ['-', ...line([[13.6, 2], [13.6, 8], [19.6, 8]], 1), cap(8.8, 11.8, 15.8, 11.8, 1.3), cap(8.8, 15.2, 13.4, 15.2, 1.3)],
], [20.2, 21.6, 0.3, 1.5, 3, 51]);
I('file', [13.2, 10.4, 8.5, 181], [
  ['+', PAGE, drip(9.4, 19.2, 2.6, 1.3), drip(15, 19.2, 4, 1.5)],
  ['-', ...line([[13.6, 2], [13.6, 8], [19.6, 8]], 1)],
], [4.2, 21.8, 0.3, 1.5, 3, 53]);

I('copy', [12.6, 10.6, 8.5, 191], [
  ['+', rr(3, 2.6, 11.6, 12.4, 2.4)],
  ['-', rr(7.6, 6.2, 14.4, 15, 3.2)],
  ['+', rr(8.8, 7.4, 12, 12.2, 2.4), drip(12.4, 19.2, 4, 1.5), drip(17.6, 19.2, 2.2, 1.1)],
], [4, 21, 0.3, 1.6, 3, 55]);

I('sliders', [12.6, 10.6, 8.4, 193], [
  ['+', cap(3.4, 6.6, 20.6, 6.6, 2.2), cap(3.4, 15, 20.6, 15, 2.2)],
  ['-', circ(8.4, 6.6, 4.1), circ(15.4, 15, 4.1)],
  ['+', circ(8.4, 6.6, 3.3), circ(15.4, 15, 3.3), drip(15.4, 17.6, 5, 1.5), drip(5, 15.6, 3, 1.1)],
  ['-', circ(8.4, 6.6, 1.3), circ(15.4, 15, 1.3)],
]);

I('price', [12.4, 10.4, 8.5, 197], [
  ['+', 'M2.8 4.4 Q2.8 2.6 4.6 2.6 H10.6 Q11.4 2.6 12 3.2 L20 11.2 Q21 12.3 20 13.4 L13.6 19.6 Q12.5 20.6 11.4 19.6 L3.4 11.6 Q2.8 11 2.8 10.2Z', drip(12.4, 19.6, 3.8, 1.4), drip(7.6, 15.6, 3.4, 1.2)],
  ['-', circ(7, 6.8, 1.6)],
], [19.6, 20.6, 0.3, 1.8, 3, 57]);

I('mail', [12.8, 10.6, 8.6, 199], [
  ['+', rr(2.2, 4.2, 19.6, 14.6, 2.6), drip(6.8, 18.4, 3.4, 1.4), drip(16.2, 18.4, 4.6, 1.5)],
  ['-', ...line([[3, 6.4], [12, 12.8], [21, 6.4]], 1.3)],
]);

I('image', [13.2, 10.2, 8.6, 211], [
  ['+', rr(2.4, 3.2, 19.2, 15.6, 2.6), drip(7, 18.4, 4.4, 1.5), drip(16.2, 18.4, 2.6, 1.2)],
  ['-', circ(8, 8.2, 1.8), 'M4.4 16.6 L9.2 11.4 L12.4 14.6 L15.2 12 L19.6 16.6Z'],
], [20.4, 21.6, 0.3, 1.5, 3, 59]);
I('imageBroken', [13.2, 10.2, 8.6, 223], [
  ['+', rr(2.4, 3.2, 19.2, 15.6, 2.6), drip(7.4, 18.4, 2.8, 1.3), drip(12.6, 18.4, 4.6, 1.5)],
  ['-', ...line([[13.4, 2.6], [10.6, 7.6], [13.6, 11], [10.8, 14.6], [12.6, 19.4]], 1.5), circ(6.8, 8, 1.5)],
], [20.2, 21.4, 0.3, 1.5, 3, 61]);

I('camera', [13, 10.6, 8.6, 227], [
  ['+', rr(2.2, 5.8, 19.6, 13.6, 2.8), 'M7.6 6.6 L9.2 3.2 H14.8 L16.4 6.6Z', drip(6.4, 19, 2.6, 1.3), drip(16.6, 19, 4.2, 1.5)],
  ['-', circ(12, 12.4, 4.1), circ(18.2, 9, 0.85)],
  ['+', circ(12, 12.4, 2.4)],
], [3.6, 22, 0.3, 1.4, 2, 63]);

I('phone', [12.6, 10.6, 8.4, 229], [
  ['+', arcS(19.4, 3.6, 12.4, 100, 170, 3.6), rot(rr(3.6, 2.2, 5.6, 7.4, 2.2), -18, 6.4, 5.9), rot(rr(12.6, 13.6, 7.4, 5.6, 2.2), -18, 16.3, 16.4), drip(9.6, 15.4, 5.4, 1.4), drip(15.4, 19.4, 3.2, 1.2)],
], [4, 20.6, 0.3, 1.8, 3, 65]);

I('sparkle', [12.4, 10.6, 8.2, 233], [
  ['+', sp(10.2, 11, 8.6, 7), sp(18.8, 4.8, 3.6, 3), drip(10.2, 17.9, 5.3, 1.3)],
], [18.6, 18.6, 0.4, 2.4, 3, 67]);
I('star', [12.8, 10.2, 8.6, 239], [
  ['+', star5(12, 10.8, 9.6, 4.3), drip(6.7, 17.9, 4, 1.2), drip(17.3, 17.9, 2.6, 1)],
], [20, 21, 0.3, 1.5, 2, 69]);
I('bolt', [12.6, 10.6, 8.4, 241], [
  ['+', 'M14 1.6 L4.4 12.6 H10.2 L8.6 20.4 L19.6 8.6 H13.4Z', drip(9, 19.3, 3.9, 1.3)],
], [16.6, 19.4, 0.4, 2.2, 3, 71]);
I('play', [12.4, 10.4, 8.4, 251], [
  ['+', 'M6.6 4.2 Q6.6 2.4 8.2 3.2 L20 9.8 Q21.4 10.8 20 11.8 L8.2 18.4 Q6.6 19.2 6.6 17.4Z', drip(8.4, 17.8, 4.8, 1.5), drip(12.6, 15.8, 3.4, 1.2)],
]);
I('pause', [12.4, 10.4, 8.4, 257], [
  ['+', rr(5.2, 3, 5, 15.6, 1.8), rr(13.8, 3, 5, 15.6, 1.8), drip(7.6, 18.2, 4.8, 1.6), drip(16.4, 18.2, 3, 1.4)],
]);

I('lock', [13, 10.4, 8.5, 263], [
  ['+', rr(4.2, 9.2, 15.6, 10.4, 2.6), arcS(12, 7.6, 4.3, 180, 360, 2.5), cap(7.7, 7.6, 7.7, 10.4, 2.5), cap(16.3, 7.6, 16.3, 10.4, 2.5), drip(7.6, 19.2, 3.8, 1.5), drip(15.6, 19.2, 2.2, 1.2)],
  ['-', circ(12, 13.4, 1.6), cap(12, 14, 12, 16.6, 1.5)],
], [20.2, 21.4, 0.3, 1.5, 3, 73]);

I('health', [13, 10.2, 8.5, 269], [
  ['+', heart(12, 11, 9.2), drip(9.4, 17.6, 5, 1.5), drip(13.6, 18.4, 3, 1.2)],
], [18.4, 20.4, 0.3, 2, 3, 75]);

I('receipt', [13, 10.4, 8.5, 271], [
  ['+', 'M7.4 2.4 H16.6 Q18.6 2.4 18.6 4.4 V19.4 L16.4 17.8 L14.2 19.4 L12 17.8 L9.8 19.4 L7.6 17.8 L5.4 19.4 V4.4 Q5.4 2.4 7.4 2.4Z', drip(9.8, 18.8, 3.8, 1.3), drip(14.2, 18.8, 2.2, 1.1)],
  ['-', cap(8.6, 6.4, 15.4, 6.4, 1.4), cap(8.6, 10, 15.4, 10, 1.4), cap(8.6, 13.6, 12.6, 13.6, 1.4)],
], [20, 21.4, 0.3, 1.5, 3, 77]);

I('sun', [12.8, 10.6, 8.2, 277], [
  ['+', circ(12, 10.8, 4.5), ...Array.from({ length: 8 }, (_, i) => cap(...pol(12, 10.8, 6.9, i * 45), ...pol(12, 10.8, 9, i * 45), 2.3)), drip(12, 19.4, 3.8, 1.4), drip(9.6, 14.4, 4.6, 1.2)],
]);

I('plug', [12.8, 10.2, 8.4, 281], [
  ['+', rr(8.4, 1.8, 2.4, 6.6, 1.2), rr(13.2, 1.8, 2.4, 6.6, 1.2), 'M6.4 7.6 H17.6 V10.6 Q17.6 15.6 12 15.6 Q6.4 15.6 6.4 10.6Z', cap(12, 15, 12, 18.6, 2.6), drip(12, 18.6, 4.8, 1.7)],
  ['-', cap(9.4, 10.6, 14.6, 10.6, 1.1)],
], [17.6, 20.6, 0.3, 1.8, 3, 79]);

I('music', [12.8, 10.6, 8.4, 283], [
  ['+', circ(6.8, 16.6, 3.1), circ(16.8, 14.6, 3.1), cap(8.9, 16.6, 8.9, 5.6, 2), cap(18.9, 14.6, 18.9, 3.6, 2), 'M7.9 4.6 L19.9 2.2 V6.2 L7.9 8.6Z', drip(6.4, 18.6, 4.4, 1.4), drip(16.6, 16.8, 3.4, 1.2)],
]);

I('eye', [12.6, 10.4, 8.6, 293], [
  ['+', 'M1.6 10.8 Q12 0.8 22.4 10.8 Q12 20.8 1.6 10.8Z', drip(8.6, 15.6, 5.6, 1.4), drip(14.6, 15.8, 3.2, 1.2)],
  ['-', circ(12, 10.8, 4.1)],
  ['+', circ(12, 10.8, 2.2)],
]);
I('eyeOff', [12.6, 10.4, 8.6, 307], [
  ['+', 'M1.6 10.8 Q12 0.8 22.4 10.8 Q12 20.8 1.6 10.8Z', drip(8.4, 15.4, 5.6, 1.4)],
  ['-', circ(12, 10.8, 4.1)],
  ['+', circ(12, 10.8, 2.2)],
  ['-', cap(4, 2.4, 20.4, 19, 4.4)],
  ['+', cap(4, 2.6, 20.2, 19, 2.2), drip(19.6, 19, 3.4, 1.2)],
]);

I('bot', [13, 10.4, 8.6, 311], [
  ['+', rr(4.4, 6.6, 15.2, 12.6, 3.2), cap(12, 3.4, 12, 7, 1.9), circ(12, 3, 1.6), rr(1.4, 10.6, 2.2, 5, 1.1), rr(20.4, 10.6, 2.2, 5, 1.1), drip(8, 18.8, 3.8, 1.5), drip(15.6, 18.8, 2.2, 1.2)],
  ['-', circ(9, 11.4, 1.6), circ(15, 11.4, 1.6), cap(9.4, 15.4, 14.6, 15.4, 1.4)],
], [20.4, 21.4, 0.3, 1.5, 3, 81]);

I('decisions', [13, 10.4, 8.6, 313], [
  ['+', 'M7 3.2 H17 Q18.4 3.2 18.9 4.6 L21.8 12.4 V17 Q21.8 19.6 19.2 19.6 H4.8 Q2.2 19.6 2.2 17 V12.4 L5.1 4.6 Q5.6 3.2 7 3.2Z', drip(6.6, 19.2, 2.8, 1.3), drip(14.6, 19.2, 4.2, 1.5)],
  ['-', 'M7.5 5.6 H16.5 L18.9 11.8 H15.6 Q15.2 14.8 12 14.8 Q8.8 14.8 8.4 11.8 H5.1Z'],
], [20.2, 22, 0.3, 1.4, 2, 83]);

I('shield', [13.2, 10, 8.5, 317], [['+', SHIELD, drip(10.4, 18.4, 4.4, 1.5), drip(14.2, 18, 2.8, 1.2)]], [18.6, 21, 0.3, 1.8, 3, 85]);
I('shieldCheck', [13.2, 10, 8.5, 331], [['+', SHIELD, drip(9.6, 18, 3, 1.3), drip(13.4, 18.6, 4.4, 1.5)], ['-', ...checkCut(12, 10.2, 0.95, 2.1)]], [5.4, 21, 0.3, 1.6, 3, 87]);

I('moon', [12.6, 10.4, 8.4, 337], [
  ['+', circ(11.4, 10.8, 8.6), drip(8.4, 18.2, 4.4, 1.5), drip(13.4, 18.8, 2.6, 1.2)],
  ['-', circ(15.8, 7.6, 7.2)],
], [19, 19.6, 0.4, 2.2, 3, 89]);

I('addBox', [13.2, 10.4, 8.6, 347], [
  ['+', rr(3.4, 2.8, 17.2, 16.8, 3.2), drip(8.2, 19.2, 3, 1.4), drip(15.4, 19.2, 4.2, 1.5)],
  ['-', cap(12, 7, 12, 15.4, 2.3), cap(7.8, 11.2, 16.2, 11.2, 2.3)],
], [20.4, 21.6, 0.3, 1.5, 3, 91]);

I('installMobile', [11.6, 10.6, 8.4, 349], [
  ['+', rr(3.6, 2.2, 11.4, 17.4, 2.6), drip(7, 19.2, 4, 1.5), drip(12, 19.2, 2.2, 1.1)],
  ['-', cap(7.8, 16.6, 10.8, 16.6, 1.1), cap(8.4, 4.6, 10.2, 4.6, 0.9)],
  ['+', ...arrowDown(19.4, 5.4, 13.6, 2.3, 2.9)],
]);
I('installDesktop', [13, 10, 8.6, 353], [
  ['+', rr(2.2, 2.6, 19.6, 12.6, 2.4), cap(12, 15, 12, 18.6, 2.6), cap(8, 19.2, 16, 19.2, 2.4), drip(9.6, 19.8, 3.2, 1.2), drip(14.6, 19.8, 1.8, 1)],
  ['-', ...arrowDown(12, 5, 11.8, 1.8, 2.8)],
]);

// ----- gestures in the chats -----
// push pin, leaning, ink running off its collar
const PIN = [rot(rr(7.2, 1.4, 9.6, 3.2, 1.5), 32, 12, 11), rot('M9.1 4 H14.9 L15.9 10.6 H8.1Z', 32, 12, 11), rot(rr(5.4, 10, 13.2, 3.3, 1.6), 32, 12, 11), rot('M10.9 12.8 H13.1 L12 21.4Z', 32, 12, 11)];
I('pin', [12.6, 10, 8.4, 401], [
  ['+', ...PIN, drip(16.4, 15, 4.6, 1.5), drip(8, 10, 3, 1.2)],
  ['-', rot(cap(10.9, 5.8, 10.5, 9.2, 0.9), 32, 12, 11)],
], [19.6, 20.6, 0.3, 1.8, 3, 101]);
I('pinOff', [12.6, 10, 8.4, 403], [
  ['+', ...PIN, drip(16.4, 15, 4.6, 1.5)],
  ['-', cap(3.2, 4.4, 20.2, 18.4, 4.4)],
  ['+', cap(3.4, 4.6, 20, 18.2, 2.2), drip(19.6, 18.4, 3.4, 1.2)],
]);
// a box with a lid; the slot says what happens to it
const BOX = [rr(2.2, 2.8, 19.6, 5.4, 1.7), 'M3.6 7 H20.4 V17 Q20.4 19.6 17.8 19.6 H6.2 Q3.6 19.6 3.6 17Z', drip(7.4, 19.2, 4, 1.5), drip(16.2, 19.2, 2.4, 1.2)];
I('archive', [13, 10.4, 8.6, 407], [['+', ...BOX], ['-', 'M1.6 8.4 H22.4 V9.4 H1.6Z', ...arrowDown(12, 11.4, 16.8, 1.9, 2.7)]], [20.6, 21.6, 0.3, 1.5, 3, 103]);
I('unarchive', [13, 10.4, 8.6, 409], [['+', ...BOX], ['-', 'M1.6 8.4 H22.4 V9.4 H1.6Z', ...arrowUp(12, 11.8, 17, 1.9, 2.7)]], [20.6, 21.6, 0.3, 1.5, 3, 105]);
// the answer goes back to where the message came from: in Hebrew, to the right
I('reply', [12, 10.4, 8.4, 419], [
  ['+', 'M13.2 3.4 Q13.2 2 14.4 2.9 L21.8 9.2 Q22.6 10 21.8 10.8 L14.4 17.1 Q13.2 18 13.2 16.6 V13.2 C8.6 13 5.4 14.4 3.2 18.4 Q2.4 19.4 2.3 18 C2.4 11 6.4 7 13.2 6.8Z', drip(14.6, 16.4, 4.8, 1.4), drip(6.8, 13.6, 4, 1.2)],
], [4.6, 21.4, 0.3, 1.6, 3, 107]);
I('bellOff', [12.8, 10, 8.4, 421], [
  ['+', 'M12 1.6 A1.6 1.6 0 0 1 13.6 3.2 V3.7 C16.9 4.7 18 7.6 18 10.6 C18 13.6 18.8 15.2 20.4 16.4 V17.8 H3.6 V16.4 C5.2 15.2 6 13.6 6 10.6 C6 7.6 7.1 4.7 10.4 3.7 V3.2 A1.6 1.6 0 0 1 12 1.6Z', drip(7.2, 17.4, 3.4, 1.3)],
  ['-', cap(3.4, 3, 20.4, 19.4, 4.4)],
  ['+', cap(3.6, 3.2, 20.2, 19.2, 2.2), drip(19.8, 19.2, 3.2, 1.2), drop(12, 21.9, 1.5)],
]);
const TALK = 'M5.4 3 H18.6 Q21.8 3 21.8 6.2 V12 Q21.8 15.2 18.6 15.2 H11.2 L5.8 19.8 L6.6 15.2 H5.4 Q2.2 15.2 2.2 12 V6.2 Q2.2 3 5.4 3Z';
I('markUnread', [10, 11.4, 8.6, 431], [
  ['+', TALK, drip(15.4, 14.8, 4.6, 1.6), drip(11.6, 14.8, 2.4, 1.2)],
  ['-', circ(18.6, 5.4, 5.1)],
  ['+', circ(18.6, 5.4, 3.7)],
], [20.6, 20.4, 0.4, 2.4, 3, 5]);
I('markRead', [10, 11.4, 8.6, 433], [
  ['+', TALK, drip(15.4, 14.8, 4.6, 1.6), drip(18.6, 14.8, 2.4, 1.2)],
  ['-', ...checkCut(12, 9.1, 0.95, 2.1)],
], [20.6, 20.4, 0.4, 2.4, 3, 5]);
I('smile', [13.2, 10, 8.6, 439], [
  ['+', DISC, drip(8.6, 18.4, 3.8, 1.4), drip(14.8, 18.6, 2.4, 1.2)],
  ['-', circ(8.9, 8.8, 1.35), circ(15.1, 8.8, 1.35), arcS(12, 10.8, 4.2, 20, 160, 1.7)],
], [19.8, 20.8, 0.3, 1.8, 3, 35]);

// ---------- build ----------
const { Point, PathItem, Path } = paper;
function toItem(s) {
  const spec = typeof s === 'string' ? { d: s } : s;
  const item = PathItem.create(spec.d);
  if (spec.rot) item.rotate(spec.rot[0], new Point(spec.rot[1], spec.rot[2]));
  return item;
}
const flat = (a) => a.flat(Infinity);

// Drips are drawn wider than they are written above, and flow out of the edge in a fillet of this radius (in drip
// widths).
const DRIP_WIDTH = 1.45, DRIP_FLOW = 0.55;
// How far `p` is from `ink` (0 inside it).
const gap = (ink, p) => (ink.contains(p) ? 0 : ink.getNearestPoint(p).getDistance(p));
// The outline of a drip that flows out of `ink` near (x, y) (see drip above). The fillet on each side is found by
// rolling a ball up the side of the drip until it touches the shape: where it stops, the ink leaves the shape along
// the ball. That holds on level edges, slopes, round ends and points alike.
function hang(ink, x, y, len, w, plain) {
  const width = plain ? w : w * DRIP_WIDTH, tip = y + len;
  const size = dripSize(len, width), ye = tip - size.r;
  if (plain) size.n0 = width / 2;
  const roll = (s, round) => {
    const cx = x + s * (size.n0 + round), step = 0.04;
    let cy = y + round + 1.6;
    if (gap(ink, new Point(cx, cy)) <= round) return null;
    while (gap(ink, new Point(cx, cy - step)) > round) {
      cy -= step;
      if (cy < y - 2.5) return null;
    }
    let lo = cy - step, hi = cy;
    for (let i = 0; i < 12; i++) {
      const mid = (lo + hi) / 2;
      if (gap(ink, new Point(cx, mid)) > round) hi = mid; else lo = mid;
    }
    const from = ink.getNearestPoint(new Point(cx, hi));
    return { from: [from.x, from.y], at: hi, round };
  };
  // The fillet has to be done above the drop at the end, so a short drip gets a smaller one.
  const side = (s) => {
    for (let round = DRIP_FLOW * width; round > 0.12 * width; round *= 0.75) {
      const g = roll(s, round);
      if (!g || g.at <= ye) return g;
    }
    return null;
  };
  const left = plain ? null : side(-1), right = plain ? null : side(1);
  // With no edge on either side the drip grows out of a point or a thin line, slowly, from further up inside it.
  const top = Math.min(y, left ? left.from[1] : y, right ? right.from[1] : y) - (left || right || plain ? 0.5 : 1.6);
  return dripPath(x, y, top, tip, size, left, right);
}
function fmt(item) {
  // path data with two decimals
  return item.pathData.replace(/-?\d*\.\d+(e-?\d+)?/g, (m) => String(+(+m).toFixed(2)));
}
const outDir = arg('--out') || path.join(__dirname, '..', '..', 'assets', 'icons');
fs.mkdirSync(outDir, { recursive: true });
const set = {};
const warn = [];
for (const [name, ic] of Object.entries(ICONS)) {
  let ink = null;
  for (const [op, ...shapes] of ic.ops) {
    const all = flat(shapes);
    for (const s of all.filter((x) => !x.drip)) {
      const it = toItem(s);
      ink = !ink ? it : op === '+' ? ink.unite(it) : ink.subtract(it);
    }
    // Every drip of a step is fitted to the shape as it was before the step's drips, so neighbours do not hang from
    // each other.
    const body = ink;
    for (const s of all.filter((x) => x.drip)) ink = ink.unite(PathItem.create(hang(body, ...s.drip)));
  }
  if (ic.spl) {
    // splatter dots: one sub path each
    for (const m of splatter(...ic.spl).split(/(?=M)/)) ink = ink.unite(PathItem.create(m));
  }
  let plate = null;
  if (ic.splash) {
    plate = PathItem.create(splat(...ic.splash));
    const b = plate.bounds, lim = 0.35;
    const over = Math.max(lim - b.left, lim - b.top, b.right - (24 - lim), b.bottom - (24 - lim));
    if (over > 0) {
      const sx = Math.min(1, (24 - 2 * lim) / b.width), sy = Math.min(1, (24 - 2 * lim) / b.height);
      plate.scale(Math.min(sx, sy));
      const c = plate.bounds;
      plate.translate(new Point(Math.max(0, lim - c.left) - Math.max(0, c.right - (24 - lim)), Math.max(0, lim - c.top) - Math.max(0, c.bottom - (24 - lim))));
    }
  }
  const ib = ink.bounds;
  if (ib.left < 0 || ib.top < 0 || ib.right > 24 || ib.bottom > 24) warn.push(`${name}: ink ${ib.left.toFixed(1)},${ib.top.toFixed(1)} .. ${ib.right.toFixed(1)},${ib.bottom.toFixed(1)}`);
  const inkD = fmt(ink), plateD = plate ? fmt(plate) : null;
  set[name] = { plate: plateD, ink: inkD };
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none">\n${plateD ? `  <path d="${plateD}" fill="#FF00FF"/>\n` : ''}  <path d="${inkD}" fill="currentColor" fill-rule="evenodd"/>\n</svg>\n`;
  fs.writeFileSync(path.join(outDir, `${name}.svg`), svg);
}
if (arg('--set')) fs.writeFileSync(arg('--set'), '// Generated by tool/icons/build.js. plate = paint splash, ink = the drawing.\nwindow.INK = ' + JSON.stringify(set).replace(/},"/g, '},\n"') + ';\n');
console.log(Object.keys(set).length, 'icons');
if (warn.length) console.log('out of box:\n' + warn.join('\n'));
