// Cappy, front view, in a 200 x 200 box standing on y = 189. One function gives every pose's values;
// the SVG template only places them. b is the breath, 0 to 1 (Breathing passes breathPhase's open value).
function cappyVals(pose, b, night) {
  b = Math.max(0, Math.min(1, b || 0));
  const paw = (x, y, rx = 10, ry = 13, t = '') => ({ x, y, rx, ry, t });
  const v = {
    shadowRx: 58, shadowA: night ? 0.32 : 0.14, cushion: 'none', rootT: '', headT: '', bodyT: '',
    bodyCy: 147, bodyRx: 56, bodyRy: 40, bellyCy: 157, bellyRx: 34, bellyRy: 26, feet: 'inline',
    eyesOpen: 'inline', eyesClosed: 'none', eyeCy: 52, eyeRy: 6, glint: 'inline',
    mug: 'none', book: 'none', pawL: paw(52, 150, 9, 14, 'rotate(12 52 150)'), pawR: paw(148, 150, 9, 14, 'rotate(-12 148 150)'),
  };
  const closed = () => { v.eyesOpen = 'none'; v.eyesClosed = 'inline'; };
  if (pose === 'wave') {
    v.pawR = paw(156, 113, 10, 15, 'rotate(-22 156 113)');
    v.headT = 'rotate(-3 100 120)';
  } else if (pose === 'peek') {
    v.mug = 'inline';
    v.pawL = paw(84, 153, 9, 11); v.pawR = paw(116, 153, 9, 11);
    v.headT = 'rotate(4 100 120)';
  } else if (pose === 'read') {
    v.book = 'inline';
    v.pawL = paw(64, 160, 9, 11); v.pawR = paw(136, 160, 9, 11);
    v.eyeCy = 55; v.eyeRy = 3.4; v.glint = 'none';
    v.headT = 'translate(0 3)';
  } else if (pose === 'sleep') {
    closed();
    v.feet = 'none'; v.shadowRx = 68;
    v.bodyCy = 158; v.bodyRx = 66; v.bodyRy = 31; v.bellyCy = 168; v.bellyRx = 40; v.bellyRy = 17;
    v.headT = 'translate(0 18) rotate(-7 100 120)';
    v.pawL = paw(76, 162, 13, 8); v.pawR = paw(124, 162, 13, 8);
  } else if (pose === 'breathe') {
    closed();
    v.cushion = 'inline'; v.shadowRx = 78; v.rootT = 'translate(0 -7)';
    const sx = 1 + 0.035 * b, sy = 1 + 0.06 * b;
    v.bodyT = 'translate(100 186) scale(' + sx.toFixed(4) + ' ' + sy.toFixed(4) + ') translate(-100 -186)';
    v.headT = 'translate(0 ' + (-4 * b).toFixed(2) + ')';
    v.pawL = paw(50, 166, 9, 12, 'rotate(20 50 166)'); v.pawR = paw(150, 166, 9, 12, 'rotate(-20 150 166)');
  }
  return v;
}
