// SPDX-License-Identifier: Apache-2.0
//
// Render the README and demo images of ChipBot from the OpenSCAD model.
//
// 1. OpenSCAD exports every part, in every pose, to build/render/*.stl.
// 2. A tiny local web server serves those STLs, three.js, and scene.html.
// 3. Headless Chromium (Playwright) renders each shot with three.js and
//    saves PNGs; Python (Pillow) composes captions and the turntable GIF.
//
// Usage, from the repository root:
//   cd scripts/render && npm install && cd ../..
//   node scripts/render/render_images.mjs
//
// Needs: openscad, node 18+, python3 with Pillow, ffmpeg (for the GIF).
// Writes docs/images/*.png, docs/images/turntable.gif, docs/images/renders.json.

import { execFileSync } from "node:child_process";
import fs from "node:fs";
import http from "node:http";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { chromium } from "playwright";

const HERE = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(HERE, "..", "..");
const MODEL = path.join(ROOT, "hardware", "chipbot.scad");
const BUILD = path.join(ROOT, "build", "render");
const OUT = path.join(ROOT, "docs", "images");
const FRAMES = path.join(BUILD, "frames");

const modelSrc = fs.readFileSync(MODEL, "utf8");
const modelRev = /model_rev\s*=\s*"([^"]+)"/.exec(modelSrc)[1];
const num = (name) => Number(new RegExp(`^${name}\\s*=\\s*([\\d.]+)`, "m").exec(modelSrc)[1]);
const wheelR = num("wheel_d") / 2;
const tailAngle = num("tail_angle");

// Part index -> name and look. Body parts are safety orange ASA so the robot
// is easy to spot on a road shoulder; the colors are a suggestion, not a spec.
const PARTS = [
  { i: 0, name: "Body tube", color: "#ff6a13", roughness: 0.5 },
  { i: 1, name: "End cap", color: "#e85d0c", roughness: 0.5 },
  { i: 2, name: "End cap", color: "#e85d0c", roughness: 0.5 },
  { i: 3, name: "Wheel", color: "#1e1f21", roughness: 0.85, clearcoat: 0 },
  { i: 4, name: "Wheel", color: "#1e1f21", roughness: 0.85, clearcoat: 0 },
  { i: 5, name: "Tail collar", color: "#3b4148", roughness: 0.45 },
  { i: 6, name: "Tail boom", color: "#3b4148", roughness: 0.45 },
  { i: 7, name: "Coil paddle", color: "#f2c230", roughness: 0.4 },
];

// ---------------------------------------------------------------------------
// 1. Export meshes
// ---------------------------------------------------------------------------
const flipOpen = `translate([0,0,wheel_r]) rotate([0,-(180-2*tail_angle),0]) translate([0,0,-wheel_r])`;
const POSES = {
  assembled: (i) => `placed(${i}, 0);`,
  exploded: (i) => `placed(${i}, 1);`,
  flipped: (i) => (i === 7 ? `${flipOpen} paddle_on_robot(-1);` : `${flipOpen} placed(${i}, 0);`),
};
const GALLERY = ["wheel", "body_tube", "end_cap", "tail_collar", "tail_boom", "paddle_half"];

function exportStl(file, body) {
  if (fs.existsSync(file) && fs.statSync(file).mtimeMs > fs.statSync(MODEL).mtimeMs) return;
  const wrap = path.join(BUILD, "wrap.scad");
  fs.writeFileSync(wrap, `include <${MODEL.replaceAll("\\", "/")}>\n${body}\n`);
  execFileSync("openscad", ["-D", 'part="none"', "-o", file, wrap], { stdio: "ignore" });
}

fs.mkdirSync(BUILD, { recursive: true });
fs.mkdirSync(FRAMES, { recursive: true });
for (const [pose, body] of Object.entries(POSES)) {
  for (const p of PARTS) {
    const f = path.join(BUILD, `${pose}_${p.i}.stl`);
    console.log("export", path.relative(ROOT, f));
    exportStl(f, body(p.i));
  }
}
for (const g of GALLERY) {
  const f = path.join(BUILD, `part_${g}.stl`);
  console.log("export", path.relative(ROOT, f));
  exportStl(f, `${g}();`);
}

// ---------------------------------------------------------------------------
// 2. Local server: only the files the scene needs
// ---------------------------------------------------------------------------
const MIME = { ".html": "text/html", ".js": "text/javascript", ".stl": "model/stl" };
const server = http.createServer((req, res) => {
  const url = decodeURIComponent(req.url.split("?")[0]);
  let file;
  if (url === "/") file = path.join(HERE, "scene.html");
  else if (url.startsWith("/node_modules/")) file = path.join(HERE, url);
  else if (url.startsWith("/stl/")) file = path.join(BUILD, url.slice(5));
  const allowed = file && (file.startsWith(path.join(HERE, "node_modules")) || file.startsWith(BUILD) || file === path.join(HERE, "scene.html"));
  if (!allowed || !fs.existsSync(file)) { res.writeHead(404); res.end(); return; }
  res.writeHead(200, { "Content-Type": MIME[path.extname(file)] || "application/octet-stream" });
  fs.createReadStream(file).pipe(res);
});
await new Promise((r) => server.listen(0, "127.0.0.1", r));
const base = `http://127.0.0.1:${server.address().port}/`;

// ---------------------------------------------------------------------------
// 3. Shots
// ---------------------------------------------------------------------------
const meshes = (pose) => PARTS.map((p) => ({ url: `/stl/${pose}_${p.i}.stl`, id: p.i, color: p.color, roughness: p.roughness, clearcoat: p.clearcoat }));

const browser = await chromium.launch({ args: ["--use-gl=angle", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"] });
const page = await browser.newPage({ deviceScaleFactor: 1 });
page.on("pageerror", (e) => { console.error("page error:", e.message); process.exitCode = 1; });
await page.goto(base);
await page.waitForFunction(() => window.sceneReady === true);

async function shot(file, cfg) {
  await page.setViewportSize({ width: cfg.width, height: cfg.height });
  await page.evaluate((c) => window.renderShot(c), cfg);
  await page.locator("#stage").screenshot({ path: file, omitBackground: !cfg.background });
  console.log("render", path.relative(ROOT, file));
}

const written = [];
const out = (name) => { const f = path.join(OUT, name); written.push(name); return f; };
const tmp = (name) => path.join(BUILD, name);

// Every README image sits on the same warm paper color so it reads in both
// GitHub light and dark themes; compose.py crops each one to its content.
const BG = "#f4f2ee";

// Hero: three-quarter view from behind and to the left, so the tail and the
// coil paddle face the viewer
await shot(tmp("hero_raw.png"), {
  width: 1600, height: 1000, pixelRatio: 1.5, meshes: meshes("assembled"), ground: true, background: BG,
  camera: { position: [-430, -470, 300], target: [-70, 0, 35], fov: 28 },
});

// Both resting poses, side on (composed with captions below)
const side = (pose) => ({
  width: 1000, height: 520, pixelRatio: 1.5, meshes: meshes(pose), ground: true, groundShadowOpacity: 0.22, background: BG,
  camera: { position: [0, -1200, 110], target: [0, 0, 45], ortho: true, halfHeight: 105 },
});
await shot(tmp("pose_a.png"), side("assembled"));
await shot(tmp("pose_b.png"), side("flipped"));

// Exploded view with part labels
await shot(tmp("exploded_raw.png"), {
  width: 1700, height: 1100, pixelRatio: 1.5, meshes: meshes("exploded"), ground: true, groundShadowOpacity: 0.16, background: BG,
  camera: { position: [-520, -620, 520], target: [-70, 0, 40], fov: 30 },
  labels: [
    { id: 4, text: "Wheel: TPU, closed, mud tread", offset: [-230, 110] },
    { id: 2, text: "End cap with N20 motor", offset: [-10, -95] },
    { id: 0, text: "Body tube: batteries and electronics", offset: [250, -20] },
    { id: 5, text: "Tail collar with clevis", offset: [220, -90] },
    { id: 6, text: "Tail boom", offset: [-200, -60] },
    { id: 7, text: "Coil paddle: reads from either face", offset: [-140, -130] },
    { id: 3, text: "Wheel", offset: [140, -60] },
  ],
});

// Parts gallery tiles
for (const g of GALLERY) {
  await shot(tmp(`tile_${g}.png`), {
    width: 560, height: 440, pixelRatio: 1.5, ground: true, groundShadowOpacity: 0.2, background: BG,
    meshes: [{ url: `/stl/part_${g}.stl`, color: g === "wheel" ? "#1e1f21" : g === "paddle_half" ? "#f2c230" : g.startsWith("tail") ? "#3b4148" : "#ff6a13", roughness: g === "wheel" ? 0.85 : 0.5 }],
    camera: { position: [1, -1.3, 1.05].map((v) => v * (g === "wheel" ? 190 : g === "body_tube" ? 230 : g === "paddle_half" ? 160 : 120)), target: null, fov: 30 },
  });
}

// Side profile for the demo page: transparent, no ground
await shot(out("demo_rover.png"), {
  width: 700, height: 300, pixelRatio: 1, meshes: meshes("assembled"), ground: false,
  camera: { position: [0, -1200, 55], target: [-45, 0, 55], ortho: true, halfHeight: 70 },
});

// Turntable frames
const N = 48;
for (let k = 0; k < N; k++) {
  const a = (k / N) * Math.PI * 2 - Math.PI * 0.35;
  const r = 560;
  await page.setViewportSize({ width: 720, height: 440 });
  await page.evaluate((c) => window.renderShot(c), {
    width: 720, height: 440, pixelRatio: 1, meshes: meshes("assembled"), ground: true, background: BG,
    camera: { position: [-70 + r * Math.cos(a), r * Math.sin(a), 260], target: [-70, 0, 30], fov: 30 },
  });
  await page.locator("#stage").screenshot({ path: path.join(FRAMES, `f${String(k).padStart(3, "0")}.png`) });
}
console.log("render", N, "turntable frames");

await browser.close();
server.close();

// ---------------------------------------------------------------------------
// 4. Compose captions, gallery, and GIF with Python
// ---------------------------------------------------------------------------
execFileSync("python3", [path.join(HERE, "compose.py"), BUILD, OUT, modelRev], { stdio: "inherit" });
written.push("hero.png", "exploded.png", "poses.png", "parts.png", "turntable.gif");
execFileSync("ffmpeg", ["-y", "-loglevel", "error", "-framerate", "16", "-i", path.join(FRAMES, "f%03d.png"),
  "-vf", "fps=16,scale=640:-1:flags=lanczos,split[s0][s1];[s0]palettegen=max_colors=128:stats_mode=diff[p];[s1][p]paletteuse=dither=sierra2_4a",
  "-loop", "0", path.join(OUT, "turntable.gif")]);
console.log("render docs/images/turntable.gif");

// The demo page must work as a single downloaded file: embed the renders
execFileSync("python3", [path.join(HERE, "inline_demo.py")], { stdio: "inherit" });

// Manifest: tests check the renders match the model revision
const manifest = { model_rev: modelRev, generator: "scripts/render/render_images.mjs", images: [...new Set(written)].sort() };
fs.writeFileSync(path.join(OUT, "renders.json"), JSON.stringify(manifest, null, 2) + "\n");
console.log("wrote docs/images/renders.json for model", modelRev);
