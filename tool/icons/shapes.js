// Geometry helpers for the icon drawings. Everything is on a 24 x 24 grid and returns SVG path data.
const f = (n) => +n.toFixed(2);

// Four-point sparkle with concave sides (the classic flash filler star).
function sp(cx, cy, r, r2 = r) {
  return `M${f(cx)} ${f(cy - r)}Q${f(cx)} ${f(cy)} ${f(cx + r2)} ${f(cy)}Q${f(cx)} ${f(cy)} ${f(cx)} ${f(cy + r)}Q${f(cx)} ${f(cy)} ${f(cx - r2)} ${f(cy)}Q${f(cx)} ${f(cy)} ${f(cx)} ${f(cy - r)}Z`;
}

// Point on a circle, angle in degrees, 0 = right, clockwise on screen.
function pol(cx, cy, r, deg) {
  const a = (deg * Math.PI) / 180;
  return [f(cx + r * Math.cos(a)), f(cy + r * Math.sin(a))];
}

// Circle as a path (so several can share one evenodd path).
function circ(cx, cy, r) {
  return `M${f(cx - r)} ${f(cy)}a${r} ${r} 0 1 0 ${f(2 * r)} 0a${r} ${r} 0 1 0 ${f(-2 * r)} 0Z`;
}

// Heart centred on (cx, cy), about 2*s wide.
function heart(cx, cy, s) {
  const p = (x, y) => `${f(cx + x * s)} ${f(cy + y * s)}`;
  return `M${p(0, 1)}C${p(-0.95, 0.35)} ${p(-1.1, -0.15)} ${p(-1, -0.5)}C${p(-0.85, -0.98)} ${p(-0.25, -1)} ${p(0, -0.5)}C${p(0.25, -1)} ${p(0.85, -0.98)} ${p(1, -0.5)}C${p(1.1, -0.15)} ${p(0.95, 0.35)} ${p(0, 1)}Z`;
}

// Regular gear outline.
function gear(cx, cy, R, r, n, frac = 0.5) {
  const step = 360 / n, h = (step * frac) / 2, h2 = h * 0.62;
  let d = '';
  for (let i = 0; i < n; i++) {
    const a = i * step;
    const pts = [pol(cx, cy, r, a - h), pol(cx, cy, R, a - h2), pol(cx, cy, R, a + h2), pol(cx, cy, r, a + h)];
    d += (i ? 'L' : 'M') + pts.map((p) => p.join(' ')).join('L');
    const [x, y] = pol(cx, cy, r, a + step - h);
    d += `A${r} ${r} 0 0 1 ${x} ${y}`;
  }
  return d + 'Z';
}

// Small repeatable random source, so splashes look the same on every render.
function rng(seed) {
  let s = seed % 2147483647;
  return () => (s = (s * 16807) % 2147483647) / 2147483647;
}

// Paint splash: a rough blob with a few longer spikes.
function splat(cx, cy, R, seed, n = 30, rough = 0.1, spikes = 5) {
  const r = rng(seed), pts = [];
  for (let i = 0; i < n; i++) {
    const ang = (i * 360) / n + (r() - 0.5) * 5;
    let rad = R * (1 + (r() - 0.5) * 2 * rough);
    if (r() < spikes / n) rad *= 1.28 + r() * 0.3;
    pts.push(pol(cx, cy, rad, ang));
  }
  const mid = (a, b) => [f((a[0] + b[0]) / 2), f((a[1] + b[1]) / 2)];
  let d = 'M' + mid(pts[n - 1], pts[0]).join(' ');
  for (let i = 0; i < n; i++) d += `Q${pts[i].join(' ')} ${mid(pts[i], pts[(i + 1) % n]).join(' ')}`;
  return d + 'Z';
}

// Ink drip hanging down from (x, y): a tapering neck that ends in a bulb.
function drip(x, y, len, w) {
  const h = w / 2, b = h * 1.05, yb = y + len;
  return `M${f(x - h)} ${f(y)}C${f(x - h)} ${f(y + len * 0.45)} ${f(x - h * 0.45)} ${f(yb - b * 2.6)} ${f(x - b)} ${f(yb - b)}A${f(b)} ${f(b)} 0 1 0 ${f(x + b)} ${f(yb - b)}C${f(x + h * 0.45)} ${f(yb - b * 2.6)} ${f(x + h)} ${f(y + len * 0.45)} ${f(x + h)} ${f(y)}Z`;
}

// Scattered splatter dots between two radii.
function splatter(cx, cy, r1, r2, n, seed, a0 = 0, a1 = 360) {
  const r = rng(seed);
  let d = '';
  for (let i = 0; i < n; i++) {
    const [x, y] = pol(cx, cy, r1 + (r2 - r1) * r(), a0 + (a1 - a0) * r());
    d += circ(x, y, f(0.22 + r() * r() * 0.6));
  }
  return d;
}

module.exports = { f, sp, pol, circ, heart, gear, rng, splat, drip, splatter };
