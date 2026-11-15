// Rebuild the approved HUD layers and hand-traced, paper-clipped territory mask.
// Usage: node tools/build_map_v4_art.mjs [directory containing sharp and playwright]
import fs from 'node:fs/promises';
import path from 'node:path';
import os from 'node:os';
import { fileURLToPath } from 'node:url';
import { createRequire } from 'node:module';
import buildHud from './map-v4-hud-builder.js';

const project = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const modules = process.argv[2] || path.join(os.homedir(), '.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules');
const require = createRequire(import.meta.url);
const sharp = require(path.join(modules, 'sharp'));
const { chromium } = require(path.join(modules, 'playwright'));
const art = path.join(project, 'Game/Assets/UI/AdventureMap/定稿_v2');
const width = 1671, height = 941;
const regionSvg = await fs.readFile(path.join(project, 'tools/map-v4-mask-source.svg'));
const pageSvg = await fs.readFile(path.join(project, 'tools/map-v4-page-boundary.svg'), 'utf8');
const region = await sharp(regionSvg).blur(7).removeAlpha().raw().toBuffer();
const paper = await sharp(Buffer.from(pageSvg)).ensureAlpha().raw().toBuffer();
// Feather inward and then intersect with the exact paper silhouette: no outside bleed.
const feather = await sharp(Buffer.from(pageSvg.replace('stroke-width="0"', 'stroke-width="10"'))).blur(2.5).ensureAlpha().raw().toBuffer();
const rgba = Buffer.alloc(width * height * 4);
for (let i = 0; i < width * height; i++) {
 rgba[i * 4] = region[i * 3];
 rgba[i * 4 + 1] = region[i * 3 + 1];
 rgba[i * 4 + 2] = region[i * 3 + 2];
 rgba[i * 4 + 3] = Math.round(paper[i * 4 + 3] / 255 * feather[i * 4] * feather[i * 4 + 3] / 255);
}
await sharp(rgba, { raw: { width, height, channels: 4 } }).png().toFile(path.join(art, 'chapter-masks-v4.png'));
const data = async name => 'data:image/png;base64,' + (await fs.readFile(path.join(art, name))).toString('base64');
const browser = await chromium.launch({ executablePath: 'C:/Program Files/Google/Chrome/Application/chrome.exe', headless: true });
try {
 const page = await browser.newPage();
 const results = await page.evaluate(buildHud, { frameData: await data('health-frame.png'), portraitData: await data('portrait-original.png'), fillData: await data('health-fill.png') });
 const names = { frame: 'hud-frame-v4.png', portrait: 'portrait-v4.png', well: 'health-well-v4.png', fill: 'health-fill-v4.png' };
 for (const [key, value] of Object.entries(results)) await fs.writeFile(path.join(art, names[key]), Buffer.from(value.split(',')[1], 'base64'));
} finally {
 await browser.close();
}
console.log('Rebuilt map V4 mask and HUD art at native dimensions.');
