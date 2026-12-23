// Draws the made-up child that tool/compare_styles.mjs uses as the hero, with no
// dependencies: a flat 512 by 512 standing figure (brown skin, dark curly hair,
// yellow shirt) written as a PNG. It is not a photo of anyone.
//
//   node tool/make_fictional_hero.mjs   (writes tool/fixtures/fictional_hero.png)
import {writeFile} from "node:fs/promises";
import {deflateSync} from "node:zlib";
import {pathToFileURL} from "node:url";

const size = 512;

/** Colours of the made-up child, as [r, g, b]. */
export const palette = {
  backdrop: [250, 243, 228], skin: [168, 108, 68], hair: [38, 26, 22], shirt: [244, 190, 52],
  shorts: [64, 112, 170], shoe: [200, 70, 60], eye: [30, 22, 20], white: [255, 255, 255], mouth: [140, 52, 50], cheek: [196, 108, 84]
};

const ellipse = (cx, cy, rx, ry) => (x, y) => ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1;
const box = (x0, y0, x1, y1, r = 0) => (x, y) => {
  if (x < x0 || x > x1 || y < y0 || y > y1) return false;
  const dx = Math.max(x0 + r - x, 0, x - (x1 - r)), dy = Math.max(y0 + r - y, 0, y - (y1 - r));
  return dx * dx + dy * dy <= r * r;
};
const smile = (cx, cy, r) => (x, y) => Math.abs(Math.hypot(x - cx, y - cy) - r) < 3.2 && y > cy + r * 0.45;

// Painted back to front. Each shape is [colour name, test].
const shapes = [
  ["skin", ellipse(150, 330, 14, 42)], ["skin", ellipse(362, 330, 14, 42)],           // arms
  ["shirt", box(166, 268, 346, 372, 28)],                                              // shirt
  ["shirt", ellipse(160, 300, 24, 48)], ["shirt", ellipse(352, 300, 24, 48)],         // sleeves
  ["skin", box(236, 244, 276, 276, 10)],                                               // neck
  ["shorts", box(176, 366, 336, 426, 14)],
  ["skin", box(190, 420, 238, 470, 8)], ["skin", box(274, 420, 322, 470, 8)],         // legs
  ["shoe", ellipse(212, 482, 34, 16)], ["shoe", ellipse(300, 482, 34, 16)],
  ["hair", ellipse(256, 120, 100, 92)], ["hair", ellipse(176, 118, 44, 44)],          // curly hair
  ["hair", ellipse(336, 118, 44, 44)], ["hair", ellipse(214, 72, 44, 40)], ["hair", ellipse(298, 72, 44, 40)],
  ["skin", ellipse(158, 190, 17, 24)], ["skin", ellipse(354, 190, 17, 24)],           // ears
  ["skin", ellipse(256, 188, 86, 92)],                                                 // face
  ["hair", ellipse(256, 112, 84, 40)],                                                 // fringe
  ["skin", ellipse(256, 168, 80, 36)],
  ["white", ellipse(222, 192, 17, 19)], ["white", ellipse(290, 192, 17, 19)],
  ["eye", ellipse(223, 194, 10, 12)], ["eye", ellipse(289, 194, 10, 12)],
  ["white", ellipse(227, 190, 3.5, 3.5)], ["white", ellipse(293, 190, 3.5, 3.5)],
  ["cheek", ellipse(196, 224, 14, 9)], ["cheek", ellipse(316, 224, 14, 9)],
  ["eye", box(204, 160, 240, 165, 2)], ["eye", box(272, 160, 308, 165, 2)],           // brows
  ["skin", ellipse(256, 214, 8, 6)],
  ["mouth", smile(256, 224, 28)]
];

/** Colour of one sample point. */
function colourAt(x, y) {
  let colour = palette.backdrop;
  for (const [name, inside] of shapes) if (inside(x, y)) colour = palette[name];
  return colour;
}

/** The picture as RGBA bytes, four samples a pixel for soft edges. */
export function render() {
  const raw = Buffer.alloc(size * (size * 4 + 1));
  const offsets = [0.25, 0.75];
  for (let y = 0; y < size; y++) {
    raw[y * (size * 4 + 1)] = 0;
    for (let x = 0; x < size; x++) {
      const sum = [0, 0, 0];
      for (const dy of offsets) for (const dx of offsets) {
        const c = colourAt(x + dx, y + dy);
        sum[0] += c[0]; sum[1] += c[1]; sum[2] += c[2];
      }
      const at = y * (size * 4 + 1) + 1 + x * 4;
      raw[at] = Math.round(sum[0] / 4); raw[at + 1] = Math.round(sum[1] / 4); raw[at + 2] = Math.round(sum[2] / 4); raw[at + 3] = 255;
    }
  }
  return raw;
}

const crcTable = Array.from({length: 256}, (_, n) => { let c = n; for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1; return c >>> 0; });
const crc = bytes => { let c = 0xffffffff; for (const b of bytes) c = crcTable[(c ^ b) & 0xff] ^ (c >>> 8); return (c ^ 0xffffffff) >>> 0; };
function chunk(type, data) {
  const body = Buffer.concat([Buffer.from(type), data]);
  const out = Buffer.alloc(body.length + 8);
  out.writeUInt32BE(data.length, 0); body.copy(out, 4); out.writeUInt32BE(crc(body), body.length + 4);
  return out;
}

/** The PNG file bytes of the made-up hero. */
export function heroPng() {
  const header = Buffer.alloc(13);
  header.writeUInt32BE(size, 0); header.writeUInt32BE(size, 4); header[8] = 8; header[9] = 6;
  return Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk("IHDR", header), chunk("IDAT", deflateSync(render(), {level: 9})), chunk("IEND", Buffer.alloc(0))]);
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  await writeFile(new URL("./fixtures/fictional_hero.png", import.meta.url), heroPng());
  console.log("Wrote tool/fixtures/fictional_hero.png");
}
