// Cappy renderer: CPU lighting into vertex colours and back-face culling, then plain coloured triangles
// with a depth buffer and anti-aliasing. The app ships pictures rendered from this, so it only has to look
// right here. (The back-to-front sort and part bias date from a live drawVertices plan; harmless now.)
// detail multiplies every part's mesh segments: 1 for live views, 2 or more for exported pictures.
function makeCappy(model, detail = 1) {
  const D = Math.PI / 180;
  const hex = (h) => [1, 3, 5].map((i) => parseInt(h.slice(i, i + 2), 16) / 255);
  const rot = (r) => {
    const [a, b, c] = (r || [0, 0, 0]).map((v) => v * D);
    const ca = Math.cos(a), sa = Math.sin(a), cb = Math.cos(b), sb = Math.sin(b), cc = Math.cos(c), sc = Math.sin(c);
    return [cb * cc, sa * sb * cc - ca * sc, ca * sb * cc + sa * sc,
            cb * sc, sa * sb * sc + ca * cc, ca * sb * sc - sa * cc,
            -sb, sa * cb, ca * cb]; // Rz·Ry·Rx
  };
  const mul = (m, v) => [m[0] * v[0] + m[1] * v[1] + m[2] * v[2], m[3] * v[0] + m[4] * v[1] + m[5] * v[2], m[6] * v[0] + m[7] * v[1] + m[8] * v[2]];
  const norm = (v) => { const l = Math.hypot(v[0], v[1], v[2]) || 1; return [v[0] / l, v[1] / l, v[2] / l]; };
  const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
  const lerp = (a, b, k) => a + (b - a) * k;

  // Unit shapes: positions and normals in [-1, 1], plus triangle indices.
  // round < 1 makes a superellipsoid: boxier, like a capybara's snout.
  const pw = (u, e) => Math.sign(u) * Math.pow(Math.abs(u), e);
  function shape(kind, seg, round) {
    const P = [], N = [], T = [];
    if (kind === 'ellipsoid') {
      const [sl, st] = seg || [16, 12], e = round || 1;
      for (let i = 0; i <= st; i++) {
        const th = Math.PI * i / st;
        for (let j = 0; j <= sl; j++) {
          const ph = 2 * Math.PI * j / sl;
          const p = [pw(Math.sin(th), e) * pw(Math.cos(ph), e), pw(Math.cos(th), e), pw(Math.sin(th), e) * pw(Math.sin(ph), e)];
          P.push(p); N.push(norm(p.map((x) => pw(x, 2 / e - 1))));
        }
      }
      for (let i = 0; i < st; i++) for (let j = 0; j < sl; j++) {
        const a = i * (sl + 1) + j, b = a + sl + 1;
        if (i > 0) T.push([a, b, a + 1]);
        if (i < st - 1) T.push([a + 1, b, b + 1]);
      }
    } else if (kind === 'cylinder') {
      const sl = (seg || [16])[0];
      for (const y of [-1, 1]) for (let j = 0; j <= sl; j++) {
        const ph = 2 * Math.PI * j / sl, c = Math.cos(ph), s = Math.sin(ph);
        P.push([c, y, s]); N.push([c, 0, s]);
      }
      for (let j = 0; j < sl; j++) T.push([j, j + sl + 1, j + 1], [j + 1, j + sl + 1, j + sl + 2]);
      for (const y of [-1, 1]) {
        const o = P.length;
        P.push([0, y, 0]); N.push([0, y, 0]);
        for (let j = 0; j <= sl; j++) { const ph = 2 * Math.PI * j / sl; P.push([Math.cos(ph), y, Math.sin(ph)]); N.push([0, y, 0]); }
        for (let j = 0; j < sl; j++) T.push([o, o + 1 + j, o + 2 + j]);
      }
    } else { // box
      for (const ax of [0, 1, 2]) for (const sg of [-1, 1]) {
        const o = P.length, u = (ax + 1) % 3, w = (ax + 2) % 3;
        for (const [a, b] of [[-1, -1], [1, -1], [1, 1], [-1, 1]]) {
          const p = [0, 0, 0], n = [0, 0, 0];
          p[ax] = sg; p[u] = a; p[w] = b; n[ax] = sg;
          P.push(p); N.push(n);
        }
        T.push([o, o + 1, o + 2], [o, o + 2, o + 3]);
      }
    }
    return { P, N, T };
  }

  // Model-space geometry per part. Eye parts keep their unit shape: they squash per frame.
  // Fur shading: a part may darken towards its top (over) and lighten towards its belly (under),
  // chosen by the model-space normal, so the colour stays put as Cappy moves.
  const ramp = (a, b, x) => Math.min(1, Math.max(0, (x - a) / (b - a)));
  const parts = model.parts.map((p) => {
    const s = shape(p.shape, p.seg && p.seg.map((n) => Math.max(1, Math.round(n * detail))), p.round), R = rot(p.rot), r = p.r;
    const base = hex(model.palette[p.color]);
    const over = p.over && hex(model.palette[p.over]), under = p.under && hex(model.palette[p.under]);
    const tint = (n) => {
      let c = base;
      if (over) { const k = ramp(0.35, 0.95, n[1]); c = c.map((v, i) => lerp(v, over[i], k)); }
      if (under) { const k = ramp(0.0, -0.75, n[1]); c = c.map((v, i) => lerp(v, under[i], k)); }
      return c;
    };
    const place = (sy) => {
      const N = s.N.map((n) => norm(mul(R, [n[0] / r[0], n[1] / (r[1] * sy), n[2] / r[2]])));
      return {
        P: s.P.map((v) => { const q = mul(R, [v[0] * r[0], v[1] * r[1] * sy, v[2] * r[2]]); return [q[0] + p.c[0], q[1] + p.c[1], q[2] + p.c[2]]; }),
        N, B: N.map(tint),
      };
    };
    return { ...p, base, T: s.T, place, ...place(1) };
  });

  // Parts in one group never move against each other, so a triangle buried inside a neighbour is never seen.
  // Dropping those once makes overlaps (snout in head, chest in torso) clean without a depth buffer. A triangle
  // goes only when all three corners are buried, so the seam keeps both skins and never opens a gap.
  // Eyes and glints squash per frame, so they are left out of this.
  const inside = (q, p) => {
    const R = rot(q.rot), d = [p[0] - q.c[0], p[1] - q.c[1], p[2] - q.c[2]];
    const l = [R[0] * d[0] + R[3] * d[1] + R[6] * d[2], R[1] * d[0] + R[4] * d[1] + R[7] * d[2], R[2] * d[0] + R[5] * d[1] + R[8] * d[2]];
    const u = l.map((x, i) => Math.abs(x / q.r[i]));
    if (q.shape === 'box') return Math.max(...u) < 1;
    if (q.shape === 'cylinder') return u[0] * u[0] + u[2] * u[2] < 1 && u[1] < 1;
    const e = q.round || 1;
    return u.reduce((s, x) => s + Math.pow(x, 2 / e), 0) < 1;
  };
  for (const p of parts) {
    if (p.eye || p.glint) continue;
    const others = parts.filter((q) => q !== p && q.group === p.group && !q.eye && !q.glint);
    p.T = p.T.filter((t) => !others.some((q) => t.every((v) => inside(q, p.P[v]))));
  }

  const ZERO = { t: [0, 0, 0], r: [0, 0, 0], s: [1, 1, 1] };
  const target = (name) => {
    const pose = model.poses[name] || model.poses.idle, g = {};
    for (const k of Object.keys(model.groups)) {
      const q = (pose.groups || {})[k] || {};
      g[k] = { t: q.t || ZERO.t, r: q.r || ZERO.r, s: q.s || ZERO.s, swing: q.swing };
    }
    return { g, eyes: pose.eyes ?? 0.85, root: (pose.root || {}).t || [0, 0, 0], pose };
  };
  const clone = (x) => JSON.parse(JSON.stringify(x));
  let cur = null;

  // Same timing as breathPhase() in breathing_screen.dart: 4 s in, 4 s hold, 6 s out. Returns 0..1.
  const breathPhase = (sec) => { const t = sec % 14; return t < 4 ? t / 4 : t < 8 ? 1 : 1 - (t - 8) / 6; };

  // state: { pose, time (s), dt (s), yaw, pitch (deg, added to the camera's), aspect, zoom, night, breath (0..1 or null), still }
  function frame(st) {
    const tg = target(st.pose);
    if (!cur) cur = clone(tg);
    const k = st.still ? 1 : 1 - Math.exp(-(st.dt || 0) * 9);
    for (const n of Object.keys(tg.g)) for (const f of ['t', 'r', 's']) for (let i = 0; i < 3; i++) cur.g[n][f][i] = lerp(cur.g[n][f][i], tg.g[n][f][i], k);
    for (let i = 0; i < 3; i++) cur.root[i] = lerp(cur.root[i], tg.root[i], k);
    cur.eyes = lerp(cur.eyes, tg.eyes, k);

    const pose = tg.pose, time = st.still ? 0 : st.time;
    let b = st.breath;
    if (b == null) b = pose.breath ? pose.breath.amp * (0.5 - 0.5 * Math.cos(2 * Math.PI * time / pose.breath.period)) : breathPhase(time);
    let eyes = cur.eyes;
    if (pose.blink && !st.still) { const ph = (time % 4.3) / 4.3; if (ph > 0.95) eyes *= Math.abs(ph - 0.975) / 0.025; }

    const L = model.light, mode = st.night ? L.night : L.day, cam = model.camera;
    const K = norm(L.key), F = norm(L.fill), kc = hex(L.keyColor), fc = hex(L.fillColor), rc = hex(L.rimColor);
    const V = mul.bind(null, rot([cam.pitch + (st.pitch || 0), 0, 0]));
    const Y = rot([0, cam.yaw + (st.yaw || 0), 0]);
    const view = (p) => V(mul(Y, [p[0] - cam.target[0], p[1] - cam.target[1], p[2] - cam.target[2]]));
    const f = (st.zoom || 1) / Math.tan(cam.fov * D / 2), dist = cam.distance, aspect = st.aspect || 1;
    // Depth for the depth buffer: 1/d is linear across the screen, so it interpolates correctly.
    const zn = 1 / (dist - 4), zf = 1 / (dist + 4), zc = (d) => 2 * (zn - 1 / d) / (zn - zf) - 1;

    const tris = [];
    const shown = new Set(pose.props || []);
    for (const part of parts) {
      const grp = model.groups[part.group];
      if (grp.prop && !shown.has(part.group)) continue;
      if (part.glint && eyes < 0.45) continue;
      const geo = part.eye ? part.place(Math.max(eyes, 0.08)) : part;
      const g = cur.g[part.group], br = (model.breath[part.group] || {});
      const s = g.s.map((v, i) => v + (br.s ? br.s[i] * b : 0));
      const t = g.t.map((v, i) => v + (br.t ? br.t[i] * b : 0));
      const r = g.r.slice();
      const sw = tg.g[part.group].swing;
      if (sw && !st.still) r[sw.axis] += sw.deg * Math.sin(2 * Math.PI * time / sw.period);
      const R = rot(r), pv = grp.pivot, rt = grp.ground ? [0, 0, 0] : cur.root;
      const vs = geo.P.map((p, i) => {
        const q = mul(R, [(p[0] - pv[0]) * s[0], (p[1] - pv[1]) * s[1], (p[2] - pv[2]) * s[2]]);
        const w = [pv[0] + t[0] + q[0] + rt[0], pv[1] + t[1] + q[1] + rt[1], pv[2] + t[2] + q[2] + rt[2]];
        const n = norm(V(mul(Y, mul(R, [geo.N[i][0] / s[0], geo.N[i][1] / s[1], geo.N[i][2] / s[2]]))));
        const v = view(w), depth = dist - v[2];
        const toCam = norm([-v[0], -v[1], dist - v[2]]);
        const lit = [0, 1, 2].map((c) => mode.ambient + mode.key * Math.max(0, dot(n, K)) * kc[c] + mode.fill * Math.max(0, dot(n, F)) * fc[c]);
        const rim = mode.rim * Math.pow(1 - Math.max(0, dot(n, toCam)), 3);
        const ao = 0.7 + 0.3 * Math.min(1, Math.max(0, w[1] / 0.5));
        const col = [0, 1, 2].map((c) => Math.min(1, (geo.B[i][c] * lit[c] * ao + rim * rc[c]) * mode.exposure));
        return { x: f * v[0] / depth / aspect, y: f * v[1] / depth, z: depth, zc: zc(depth), v, col };
      });
      for (const [a, b2, c] of part.T) {
        const A = vs[a], B = vs[b2], C = vs[c];
        // Geometric face normal, oriented by the smooth normals, tested against the view direction.
        const e1 = [B.v[0] - A.v[0], B.v[1] - A.v[1], B.v[2] - A.v[2]], e2 = [C.v[0] - A.v[0], C.v[1] - A.v[1], C.v[2] - A.v[2]];
        let fn = [e1[1] * e2[2] - e1[2] * e2[1], e1[2] * e2[0] - e1[0] * e2[2], e1[0] * e2[1] - e1[1] * e2[0]];
        if (Math.hypot(fn[0], fn[1], fn[2]) < 1e-12) continue;
        const ctr = [(A.v[0] + B.v[0] + C.v[0]) / 3, (A.v[1] + B.v[1] + C.v[1]) / 3, (A.v[2] + B.v[2] + C.v[2]) / 3];
        const ga = geo.N[a], out = mul(R, ga); // any smooth normal of the triangle tells outside from inside
        const nOut = V(mul(Y, out));
        if (dot(fn, nOut) < 0) fn = fn.map((x) => -x);
        if (dot(fn, [-ctr[0], -ctr[1], dist - ctr[2]]) <= 0) continue;
        tris.push({ z: (A.z + B.z + C.z) / 3 - (part.bias || 0), A, B, C });
      }
    }
    tris.sort((p, q) => q.z - p.z);

    // Soft contact shadow first: a fan from a dark centre to a clear rim, flat on the ground.
    const shadow = [], SEG = 32, sc = view([0, 0.002, 0.2]);
    const proj = (v) => { const d = dist - v[2]; return [f * v[0] / d / aspect, f * v[1] / d]; };
    for (let j = 0; j < SEG; j++) {
      const a0 = 2 * Math.PI * j / SEG, a1 = 2 * Math.PI * (j + 1) / SEG;
      shadow.push([proj(sc), [0, 0, 0, st.night ? 0.55 : 0.22]],
        [proj(view([Math.cos(a0) * 1.05, 0.002, 0.2 + Math.sin(a0) * 1.25])), [0, 0, 0, 0]],
        [proj(view([Math.cos(a1) * 1.05, 0.002, 0.2 + Math.sin(a1) * 1.25])), [0, 0, 0, 0]]);
    }
    const count = shadow.length + tris.length * 3;
    const pos = new Float32Array(count * 3), col = new Float32Array(count * 4);
    let i = 0;
    for (const [p, c] of shadow) { pos.set([p[0], p[1], 1], i * 3); col.set(c, i * 4); i++; }
    for (const t of tris) for (const v of [t.A, t.B, t.C]) { pos[i * 3] = v.x; pos[i * 3 + 1] = v.y; pos[i * 3 + 2] = v.zc; col.set([v.col[0], v.col[1], v.col[2], 1], i * 4); i++; }
    return { pos, col, count, shadowCount: shadow.length, triangles: tris.length };
  }
  return { frame, breathPhase, triangleBudget: parts.reduce((n, p) => n + p.T.length, 0) };
}

// Draws the shadow, then depth-tested coloured triangles. No lighting on the GPU.
function makeTriangleCanvas(canvas) {
  const gl = canvas.getContext('webgl', { antialias: true, depth: true, premultipliedAlpha: false, alpha: true, preserveDrawingBuffer: true });
  const sh = (type, src) => { const s = gl.createShader(type); gl.shaderSource(s, src); gl.compileShader(s); return s; };
  const prog = gl.createProgram();
  gl.attachShader(prog, sh(gl.VERTEX_SHADER, 'attribute vec3 p;attribute vec4 c;varying vec4 v;void main(){gl_Position=vec4(p,1.);v=c;}'));
  gl.attachShader(prog, sh(gl.FRAGMENT_SHADER, 'precision mediump float;varying vec4 v;void main(){gl_FragColor=v;}'));
  gl.linkProgram(prog); gl.useProgram(prog);
  const pb = gl.createBuffer(), cb = gl.createBuffer(), pl = gl.getAttribLocation(prog, 'p'), cl = gl.getAttribLocation(prog, 'c');
  gl.enable(gl.BLEND); gl.blendFunc(gl.SRC_ALPHA, gl.ONE_MINUS_SRC_ALPHA);
  return (out) => {
    gl.viewport(0, 0, canvas.width, canvas.height);
    gl.clearColor(0, 0, 0, 0); gl.clearDepth(1); gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT);
    gl.bindBuffer(gl.ARRAY_BUFFER, pb); gl.bufferData(gl.ARRAY_BUFFER, out.pos, gl.STREAM_DRAW);
    gl.enableVertexAttribArray(pl); gl.vertexAttribPointer(pl, 3, gl.FLOAT, false, 0, 0);
    gl.bindBuffer(gl.ARRAY_BUFFER, cb); gl.bufferData(gl.ARRAY_BUFFER, out.col, gl.STREAM_DRAW);
    gl.enableVertexAttribArray(cl); gl.vertexAttribPointer(cl, 4, gl.FLOAT, false, 0, 0);
    gl.disable(gl.DEPTH_TEST); gl.depthMask(false);
    gl.drawArrays(gl.TRIANGLES, 0, out.shadowCount);
    gl.enable(gl.DEPTH_TEST); gl.depthFunc(gl.LEQUAL); gl.depthMask(true);
    gl.drawArrays(gl.TRIANGLES, out.shadowCount, out.count - out.shadowCount);
  };
}
