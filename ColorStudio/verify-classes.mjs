#!/usr/bin/env node
// Verify that every Tailwind utility class used by index.html compiles through
// MoonBit opraying/tailwind (TailwindSheet) — 0 missed for the studio chrome spec
// AND for the user DesignSystemSpec preview sheet across extreme shape tokens.
//
// Usage: node ColorStudio/verify-classes.mjs   (after ./build.sh)
import { readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const html = readFileSync(join(here, "index.html"), "utf8");
const { compile_tailwind_css_json, style_presets_json } = await import(join(here, "studio.mjs"));

const errors = [];

// 1. Dynamic class strings: the UI table between the @tw-ui markers.
const uiStart = html.indexOf("/* @tw-ui:start");
const uiEnd = html.indexOf("/* @tw-ui:end */");
if (uiStart < 0 || uiEnd < 0) errors.push("missing @tw-ui:start / @tw-ui:end markers");
const uiBlock = html.slice(uiStart, uiEnd);
const UI = {};
for (const m of uiBlock.matchAll(/^\s*(\w+):\s*"([^"]*)",?\s*$/gm)) UI[m[1]] = m[2];

// 2. Every class="…" attribute (static markup and JS template HTML).
const lists = new Set(Object.values(UI));
const interp = /\$\{([^}]*)\}/g;
// Allowed: ${UI.key}, ${cond ? UI.a : UI.b}, or ${UI[expr]} (a dynamic key into the verified UI table).
const allowedExpr = /^\s*(?:[^?]+\?\s*)?UI\.(\w+)(?:\s*:\s*UI\.(\w+))?\s*$/;
const dynamicKey = /^\s*UI\[[^\]]+\]\s*$/;
for (const m of html.matchAll(/\sclass="([^"]*)"/g)) {
  const raw = m[1];
  for (const im of raw.matchAll(interp)) {
    if (dynamicKey.test(im[1])) continue;
    const em = allowedExpr.exec(im[1]);
    if (!em) { errors.push("class attribute interpolates a non-UI expression: ${" + im[1] + "}"); continue; }
    for (const k of [em[1], em[2]].filter(Boolean)) if (!(k in UI)) errors.push("unknown UI key: UI." + k);
  }
  const literal = raw.replace(interp, " ").trim().replace(/\s+/g, " ");
  if (literal) lists.add(literal);
}

// 3. className assignments must only use UI.* strings.
for (const m of html.matchAll(/className\s*=\s*([^;\n]+);/g)) {
  const rhs = m[1].trim();
  const refs = [...rhs.matchAll(/UI\.(\w+)/g)].map((x) => x[1]);
  const stripped = rhs.replace(/UI\.\w+/g, "").replace(/[\w.!=<>&|()?:\s"-]/g, "");
  if (!refs.length || stripped.length) errors.push("className assignment not backed by UI table: " + rhs);
  for (const k of refs) if (!(k in UI)) errors.push("unknown UI key: UI." + k);
}

const classLines = [...lists].sort();
const tokens = new Set(classLines.flatMap((l) => l.split(" ")));
// CSS identifier escaping (leading digits become "\\3X ", like CSS.escape and css_escape_class).
const escapeClass = (t) =>
  t.replace(/[^a-zA-Z0-9_-]/g, (c) => "\\" + c).replace(/^([0-9])/, (d) => "\\3" + d + " ");

function check(label, configJson, scope) {
  const r = JSON.parse(compile_tailwind_css_json(classLines.join("\n"), configJson, scope));
  const noRule = [...tokens].filter((t) => !r.css.includes("." + escapeClass(t)));
  console.log(
    label.padEnd(34) + " rules=" + String(r.ruleCount).padStart(4) + "  bytes=" + String(r.bytes).padStart(6) +
    "  missed=" + r.missed.length + "  no-rule=" + noRule.length,
  );
  if (r.missed.length) errors.push(label + ": missed " + r.missed.join(" "));
  if (noRule.length) errors.push(label + ": compiled but emitted no rule for " + noRule.join(" "));
}

console.log("index.html: " + classLines.length + " class lists, " + tokens.size + " unique utilities, " + Object.keys(UI).length + " UI entries");
check("chrome (fixed spec)", "", "");
const shapes = [
  { spacingUnit: 4, radiusStyle: "default", radiusScale: 1, cornerCurve: "circular", borderWidth: 1, shadowStrength: 1 },
  { spacingUnit: 2, radiusStyle: "sharp", radiusScale: 0, cornerCurve: "square", borderWidth: 0, shadowStrength: 0, fontSans: "ui-serif, Georgia, serif" },
  { spacingUnit: 8, radiusStyle: "pill", radiusScale: 2, cornerCurve: "continuous", borderWidth: 4, shadowStrength: 3, fontMono: "Menlo, monospace" },
];
for (const s of shapes) check("preview " + s.radiusStyle + " spacing=" + s.spacingUnit, JSON.stringify({ shape: s }), "[data-ds-preview]");
// Extreme non-color tokens: radii / border overrides, type scale, durations, and springs.
const extremes = [
  { label: "preview tiny type, stiff springs", shape: { ...shapes[1], radii: { control: 0, panel: 0, card: 0 }, borderCard: 0, borderControl: 0 },
    type: { scale: 0.75, leading: 0.8 }, motion: { durations: { fast: 0, normal: 0, slow: 0 }, springs: { snappy: [1200, 120, 0.1], bouncy: [1200, 1, 0.1], gentle: [10, 1, 10], smooth: [10, 120, 10], interactive: [600, 20, 1] } } },
  { label: "preview huge type, slow springs", shape: { ...shapes[2], radii: { control: 64, panel: 64, card: 64 }, borderCard: 8, borderControl: 8 },
    type: { scale: 1.5, leading: 1.4 }, motion: { durations: { fast: 1000, normal: 1000, slow: 1000 }, springs: { snappy: [20, 1, 5], bouncy: [20, 80, 5], gentle: [1000, 80, 0.2], smooth: [100, 20, 1], interactive: [300, 30, 2] } } },
];
for (const x of extremes) check(x.label, JSON.stringify({ shape: x.shape, type: x.type, motion: x.motion }), "[data-ds-preview]");
// Built-in style recipes (hard-edge lips, pixel offsets, textures, stage curtain) in both appearances.
for (const p of JSON.parse(style_presets_json())) {
  for (const isDark of [false, true]) {
    check("style " + p.id + (isDark ? " dark" : " light"), JSON.stringify({ ...p.config, isDark }), "[data-ds-preview]");
  }
}
check("preview pixel depth=12 grid", JSON.stringify({ shape: { ...shapes[1], surface: "pixel", depth: 12, texture: "grid", textureStrength: 3 }, motion: { durations: { curtain: 1000 } } }), "[data-ds-preview]");
check("preview tactile depth=0", JSON.stringify({ shape: { ...shapes[2], surface: "tactile", depth: 0, texture: "halftone", textureStrength: 0 } }), "[data-ds-preview]");

if (errors.length) {
  console.error("\nFAIL (" + errors.length + "):\n  " + errors.join("\n  "));
  process.exit(1);
}
console.log("\nOK: 100% of " + tokens.size + " utilities compiled by TailwindSheet (0 missed).");